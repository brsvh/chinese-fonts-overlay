import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { createHash, randomUUID } from 'node:crypto';
import { pathToFileURL } from 'node:url';
import {
  command,
  ensure,
  identifier,
  matches,
  policy,
  readJson,
  repository,
  sanitizedEnv,
  schema,
  sha,
  storePattern,
  writeJson,
} from './common.mjs';
import {
  applyPolicy,
  auditClosure,
  derivationGraph,
  pathInfo,
} from './inventory.mjs';
import { ApiError, fetchResponse, request } from './http.mjs';
import { GitHub, Superseded } from './github.mjs';
import { same } from './records.mjs';
import { createTrigger, deleteTrigger, triggerKey } from './triggers.mjs';
import { PreviewImageStore } from './pages-previews.mjs';
import {
  collectRecordImageKeys,
  maxPreviewRecordBytes,
  notifyPreviewStateUpdated,
  parsePreviewRecord,
  previewPackageFromPath,
  previewRecordPath,
  readPreviewRecord,
  readPreviewTree,
  updatePreviewState,
  validPreviewTreeEntry,
} from './preview-state.mjs';

const planKey = 'main-plan';
const orphanLedgerKey = 'preview-orphans';
const previewGcKey = 'preview-gc';
const vendorBatchThreshold = 8;
const gcIntervalMilliseconds = 24 * 60 * 60 * 1000;

class State {
  constructor(token, baseUrl, guard) {
    const url = new URL(baseUrl);
    ensure(url.protocol === 'https:' && token, 'Invalid state connection');
    ensure(typeof guard === 'function', 'Missing state write guard');

    this.token = token;
    this.url = baseUrl.replace(/\/$/, '') + '/api/v1/current-task/state/';
    this.guard = guard;
  }

  async access(name, value) {
    ensure(/^[a-z0-9-]+$/.test(name), 'Invalid state key');

    return request(this.url + name + '/data', this.token, {
      method: value === undefined ? 'GET' : 'PUT',
      body: value,
      missing: value === undefined,
      limit: 32 * 1024 * 1024,
      contentType: 'application/octet-stream',
      headers: {
        accept:
          value === undefined ? 'application/octet-stream' : 'application/json',
      },
      retryPut: this.guard,
    });
  }

  get(name) {
    return this.access(name);
  }

  put(name, value) {
    return this.access(name, value);
  }
}

function publicationKey(name) {
  ensure(matches(identifier, name), 'Invalid state name');

  return 'cache-' + createHash('sha256').update(name).digest('hex');
}

function previewReceiptKey(name) {
  ensure(matches(identifier, name), 'Invalid preview state name');

  return 'preview-' + createHash('sha256').update(name).digest('hex');
}

async function current(api, revision) {
  ensure(matches(sha, revision), 'Invalid main revision');

  const ref = await api.request('/git/ref/heads/main');

  if (ref.object.sha !== revision) {
    throw new Superseded('A newer main revision exists');
  }
}

async function rootsAvailable(outputs, cache) {
  for (const value of outputs) {
    ensure(storePattern.test(value), 'Invalid cache output');
    const hash = path.basename(value).slice(0, 32);
    const response = await fetchResponse(cache.url + '/' + hash + '.narinfo', {
      method: 'HEAD',
      redirect: 'manual',
    });

    if (response.status === 404) {
      return false;
    }

    if (!response.ok) {
      throw new ApiError(response.status, 'HEAD', cache.url);
    }
  }

  return outputs.length > 0;
}

function cacheIdentity(closure) {
  return Object.fromEntries(
    Object.entries(closure).map(([name, item]) => [
      name,
      {
        narHash: item.narHash,
        narSize: item.narSize,
        references: [...item.references].sort(),
      },
    ]),
  );
}

function verifyCache(outputs, cache, source) {
  const target = pathInfo(outputs, cache.url);
  ensure(
    same(cacheIdentity(source), cacheIdentity(target)),
    'Public cache metadata differs from the built closure',
  );

  const args = [
    'store',
    'verify',
    '--sigs-needed',
    '1',
    '--store',
    cache.url,
    '--option',
    'trusted-public-keys',
    cache.publicKey,
  ];
  command('nix', [...args, '--recursive', '--no-contents', '--', ...outputs]);

  const probe = [...outputs].sort(
    (a, b) => source[a].narSize - source[b].narSize,
  )[0];
  command('nix', [...args, '--', probe]);
}

async function publishCache(outputs, denied, cache, netrc, guard) {
  const source = auditClosure(outputs, denied);
  await guard();

  try {
    verifyCache(outputs, cache, source);
  } catch {
    ensure(
      typeof netrc === 'string' && netrc.length > 0,
      'Missing public-cache-upload netrc',
    );

    const directory = fs.mkdtempSync(path.join(os.tmpdir(), 'font-cache-'));

    try {
      const file = path.join(directory, 'netrc');
      fs.writeFileSync(file, netrc, { mode: 0o600 });
      await guard();
      command('nix', [
        'copy',
        '--to',
        cache.url + '?compression=zstd',
        '--option',
        'netrc-file',
        file,
        '--',
        ...outputs,
      ]);
    } finally {
      fs.rmSync(directory, { recursive: true, force: true });
    }

    verifyCache(outputs, cache, source);
  }

  await guard();
}

function eligibleCache(item) {
  return (
    item?.cacheable === true && item.windows === false && item.apple !== true
  );
}

function cacheCandidates(baseline, inventory, pending) {
  return Object.entries(inventory.packages)
    .filter(
      ([name, item]) =>
        eligibleCache(item) &&
        (baseline.packages[name]?.buildKey !== item.buildKey ||
          pending.includes(name)),
    )
    .map(([name]) => name)
    .sort();
}

async function verifyPreviewEntries(api, state, inventory, previous, tree) {
  const previousBlobs = previous?.previewBlobs ?? {};
  const previewBlobs = Object.create(null);
  const pendingPreview = [];
  const stalePaths = [];

  for (const file of Object.keys(tree.entries)) {
    const name = previewPackageFromPath(file);

    if (name && !inventory.packages[name]?.previewable) {
      stalePaths.push(file);
    }
  }

  for (const name of Object.keys(inventory.packages).sort()) {
    const item = inventory.packages[name];

    if (!item.previewable) {
      continue;
    }

    const file = previewRecordPath(name);
    const entry = tree.entries[file];

    if (!validPreviewTreeEntry(entry)) {
      pendingPreview.push(name);
      continue;
    }

    const known = previousBlobs[name];

    if (known?.blobSha === entry.sha && known?.previewKey === item.previewKey) {
      previewBlobs[name] = known;
      continue;
    }

    const receipt = await state.get(previewReceiptKey(name));

    if (
      receipt?.schema === schema &&
      receipt.package === name &&
      receipt.previewKey === item.previewKey &&
      receipt.blobSha === entry.sha
    ) {
      previewBlobs[name] = {
        previewKey: item.previewKey,
        blobSha: entry.sha,
      };
      continue;
    }

    const raw = await api.blob(entry, maxPreviewRecordBytes);

    try {
      const record = parsePreviewRecord(raw, name);

      if (record.previewKey === item.previewKey) {
        previewBlobs[name] = {
          previewKey: item.previewKey,
          blobSha: entry.sha,
        };
        continue;
      }
    } catch {
      // Invalid or corrupted record triggers a fresh render.
    }

    pendingPreview.push(name);
  }

  return { previewBlobs, pendingPreview, stalePaths };
}

async function plan(api, state, metadata, inventory) {
  const revision = metadata.rev;
  await current(api, revision);

  const previous = await state.get(planKey);
  ensure(
    !previous || (previous.schema === schema && previous.policy === policy),
    'Main state requires explicit migration',
  );

  const baseline = previous?.inventory ?? { packages: {} };

  if (previous) {
    ensure(matches(sha, previous.observedRev), 'Invalid baseline revision');
    const comparison = await api.request(
      '/compare/' + previous.observedRev + '...' + revision,
    );
    ensure(
      ['ahead', 'identical'].includes(comparison.status),
      'Main baseline is not an ancestor',
    );
  }

  const selectedCache = cacheCandidates(
    baseline,
    inventory,
    previous?.pending?.cache ?? [],
  );
  const pendingCache = [];

  for (const name of selectedCache) {
    const item = inventory.packages[name];
    const published = await state.get(publicationKey(name));
    const complete =
      published?.schema === schema &&
      published.policy === policy &&
      published.package === name &&
      published.buildKey === item.buildKey &&
      same(published.cache, metadata.cache) &&
      (await rootsAvailable(Object.values(item.outputs), metadata.cache));

    if (!complete) {
      pendingCache.push(name);
    }
  }

  const previewTree = await readPreviewTree(api);
  let previewHead = previewTree.parent;
  const { previewBlobs, pendingPreview, stalePaths } =
    await verifyPreviewEntries(api, state, inventory, previous, previewTree);

  if (stalePaths.length > 0) {
    const removed = await updatePreviewState(
      api,
      new Map(),
      stalePaths,
      'Remove previews for deleted font packages',
      () => current(api, revision),
    );
    previewHead = removed.sha;

    if (removed.changed) {
      await notifyPreviewStateUpdated(api);
    }
  }

  const requests = {};
  const previousRequests = previous?.requests ?? {};
  const cacheSet = new Set(pendingCache);
  const vendorTotals = new Map();

  for (const item of Object.values(inventory.packages)) {
    if (item.previewable) {
      vendorTotals.set(item.vendor, (vendorTotals.get(item.vendor) ?? 0) + 1);
    }
  }

  const pendingByVendor = new Map();

  for (const name of pendingPreview) {
    const item = inventory.packages[name];
    const entries = pendingByVendor.get(item.vendor) ?? {};
    entries[name] = item.previewKey;
    pendingByVendor.set(item.vendor, entries);
  }

  const batchedPreview = new Set();

  for (const vendor of [...pendingByVendor.keys()].sort()) {
    const packages = pendingByVendor.get(vendor);
    const count = Object.keys(packages).length;
    const total = vendorTotals.get(vendor) ?? 0;

    if (count > vendorBatchThreshold || (count > 1 && count === total)) {
      const key = 'vendorPreview:' + vendor;
      const old = previousRequests[key];
      requests[key] =
        old?.rev === revision && same(old.packages, packages)
          ? old
          : {
              kind: 'vendorPreview',
              vendor,
              rev: revision,
              packages,
              tag:
                'ci/vendorPreview/' +
                vendor +
                '/' +
                revision +
                '/' +
                randomUUID(),
            };

      for (const name of Object.keys(packages)) {
        batchedPreview.add(name);
      }
    }
  }

  const individualPreviewSet = new Set(
    pendingPreview.filter((name) => !batchedPreview.has(name)),
  );
  const individualTargets = [
    ...new Set([...pendingCache, ...individualPreviewSet]),
  ].sort();

  for (const name of individualTargets) {
    const item = inventory.packages[name];
    const needCache = cacheSet.has(name);
    const needPreview = individualPreviewSet.has(name);

    if (needCache) {
      const key = 'package:' + name;
      const old = previousRequests[key] ?? previousRequests['cache:' + name];
      const tasks = needPreview ? ['cache', 'preview'] : ['cache'];
      const previewKey = needPreview ? item.previewKey : null;
      requests[key] =
        old?.rev === revision &&
        old.buildKey === item.buildKey &&
        (old.previewKey ?? null) === previewKey &&
        same(old.tasks, tasks)
          ? old
          : {
              kind: 'package',
              name,
              rev: revision,
              buildKey: item.buildKey,
              previewKey,
              tasks,
              tag: 'ci/package/' + name + '/' + revision + '/' + randomUUID(),
            };
    } else {
      const key = 'packagePreview:' + name;
      const old = previousRequests[key];
      requests[key] =
        old?.rev === revision && old.previewKey === item.previewKey
          ? old
          : {
              kind: 'packagePreview',
              name,
              rev: revision,
              previewKey: item.previewKey,
              tasks: ['preview'],
              tag:
                'ci/packagePreview/' +
                name +
                '/' +
                revision +
                '/' +
                randomUUID(),
            };
    }
  }

  if (
    pendingPreview.length === 0 &&
    Object.keys(previewBlobs).length > 0 &&
    previewHead
  ) {
    const gcState = await state.get(previewGcKey);
    const lastGcAt = gcState?.lastGcAt ?? 0;

    if (Date.now() - lastGcAt >= gcIntervalMilliseconds) {
      const old = previousRequests.gcPreviews;
      requests.gcPreviews =
        old?.rev === revision
          ? old
          : {
              kind: 'gcPreviews',
              rev: revision,
              tag: 'ci/gcPreviews/' + revision + '/' + randomUUID(),
            };
    }
  }

  const activeTags = new Set(Object.values(requests).map((item) => item.tag));
  const retired = [...(previous?.retired ?? [])];

  for (const item of Object.values(previousRequests)) {
    if (!activeTags.has(item.tag)) {
      retired.push(item);
    }
  }

  const observed = {
    schema,
    policy,
    observedRev: revision,
    inventory,
    previewBlobs,
    pending: { cache: pendingCache, preview: pendingPreview },
    requests,
    retired,
  };
  await current(api, revision);
  await state.put(planKey, observed);

  for (const trigger of retired) {
    await current(api, revision);
    await deleteTrigger(api, trigger.tag, trigger.rev);
  }

  observed.retired = [];
  await current(api, revision);
  await state.put(planKey, observed);

  for (const item of Object.values(requests)) {
    await current(api, revision);
    if (item.queued) continue;

    const accepted = await state.get(triggerKey(item.tag));

    if (accepted) {
      ensure(
        accepted.tag === item.tag && accepted.rev === revision,
        'Accepted request differs from the plan',
      );
    } else {
      await createTrigger(api, item.tag, revision);
    }

    item.queued = true;
    await current(api, revision);
    await state.put(planKey, observed);
    console.log('Scheduled', item.kind, item.name ?? item.vendor ?? 'previews');
  }

  return observed;
}

async function verifyCacheRequest(api, state, metadata, inventory) {
  await current(api, metadata.rev);
  const item = inventory.packages[metadata.name];
  ensure(eligibleCache(item), 'Package cannot enter the public cache pipeline');

  const observed = await state.get(planKey);
  const selected =
    observed?.requests?.['package:' + metadata.name] ??
    observed?.requests?.['cache:' + metadata.name];

  if (
    !selected ||
    selected.tag !== metadata.tag ||
    selected.rev !== metadata.rev ||
    selected.buildKey !== item.buildKey ||
    (selected.tasks && !selected.tasks.includes('cache'))
  ) {
    throw new Superseded('This cache request was replaced or never scheduled');
  }

  return item;
}

async function publishFont(api, state, metadata, inventory, secrets) {
  const item = await verifyCacheRequest(api, state, metadata, inventory);
  const guard = () => verifyCacheRequest(api, state, metadata, inventory);
  await state.put(triggerKey(metadata.tag), {
    tag: metadata.tag,
    rev: metadata.rev,
  });

  // Delete with the fresh job credential, before a long cache transfer.
  await deleteTrigger(api, metadata.tag, metadata.rev);

  const record = {
    schema,
    policy,
    package: metadata.name,
    buildKey: item.buildKey,
    rev: metadata.rev,
    cache: metadata.cache,
  };

  await publishCache(
    Object.values(item.outputs),
    inventory.forbiddenPaths,
    metadata.cache,
    secrets['public-cache']?.data.netrc,
    guard,
  );

  await guard();
  await state.put(publicationKey(metadata.name), record);
}

async function verifyPreviewRequest(api, state, metadata, inventory) {
  await current(api, metadata.rev);
  const observed = await state.get(planKey);

  if (metadata.vendor) {
    const selected = observed?.requests?.['vendorPreview:' + metadata.vendor];

    if (
      !selected ||
      selected.tag !== metadata.tag ||
      selected.rev !== metadata.rev
    ) {
      throw new Superseded(
        'This vendor preview request was replaced or never scheduled',
      );
    }

    const targets = [];

    for (const [name, expectedKey] of Object.entries(selected.packages)) {
      const item = inventory.packages[name];
      ensure(
        item?.previewable && item.previewKey === expectedKey,
        'Vendor preview plan differs from inventory: ' + name,
      );
      targets.push({ name, item });
    }

    return targets;
  }

  const item = inventory.packages[metadata.name];
  ensure(item?.previewable, 'Package does not support previews');

  const selected =
    observed?.requests?.['package:' + metadata.name] ??
    observed?.requests?.['packagePreview:' + metadata.name];

  if (
    selected?.tag === metadata.tag &&
    selected.rev === metadata.rev &&
    Array.isArray(selected.tasks) &&
    !selected.tasks.includes('preview')
  ) {
    return null;
  }

  if (
    !selected ||
    selected.tag !== metadata.tag ||
    selected.rev !== metadata.rev ||
    selected.previewKey !== item.previewKey ||
    !selected.tasks?.includes('preview')
  ) {
    throw new Superseded(
      'This preview request was replaced or never scheduled',
    );
  }

  return [{ name: metadata.name, item }];
}

async function publishPreview(api, state, metadata, inventory, secrets) {
  const targets = await verifyPreviewRequest(api, state, metadata, inventory);

  if (!targets) {
    console.log('Preview was not scheduled for this trigger');
    return;
  }

  const guard = async () => {
    const active = await verifyPreviewRequest(api, state, metadata, inventory);

    if (!active) {
      throw new Superseded(
        'This preview request was replaced or never scheduled',
      );
    }
  };

  await state.put(triggerKey(metadata.tag), {
    tag: metadata.tag,
    rev: metadata.rev,
  });
  await deleteTrigger(api, metadata.tag, metadata.rev);

  const pagesRoot = process.env.PAGES_ROOT;
  ensure(
    typeof pagesRoot === 'string' && pagesRoot.length > 0,
    'Missing PAGES_ROOT environment variable',
  );

  const work = fs.mkdtempSync(path.join(os.tmpdir(), 'font-preview-'));
  let previews = null;

  try {
    previews = new PreviewImageStore(secrets.previewImages?.data);

    const specFile = path.join(work, 'spec.json');
    const outputDir = path.join(work, 'out');
    const spec = targets.map(({ name, item }) => ({
      id: name,
      languages: item.languages,
      renderPath: item.outputs.out ?? Object.values(item.outputs)[0],
      previewKey: item.previewKey,
    }));
    writeJson(specFile, spec);

    command(
      'guile',
      [
        '--no-auto-compile',
        '-L',
        path.join(pagesRoot, 'pages/module'),
        path.join(pagesRoot, 'pages/build-aux/render-package.scm'),
        specFile,
        outputDir,
      ],
      {
        stdio: 'inherit',
        env: sanitizedEnv({
          FONT_PAGES_DATA: path.join(pagesRoot, 'pages/etc'),
          FONT_PAGES_INSPECTOR: process.env.FONT_PAGES_INSPECTOR,
          FONT_PAGES_RENDERER: process.env.FONT_PAGES_RENDERER,
        }),
      },
    );

    await guard();
    previews.uploadImages(path.join(outputDir, 'images'));

    const updates = new Map();

    for (const { name } of targets) {
      const file = path.join(outputDir, previewRecordPath(name));
      updates.set(name, readJson(file));
    }

    const label = metadata.vendor
      ? 'Update previews for ' + metadata.vendor + ' (' + targets.length + ')'
      : 'Update preview for ' + metadata.name;
    const result = await updatePreviewState(api, updates, [], label, guard);

    await notifyPreviewStateUpdated(api);
    await guard();

    for (const { name, item } of targets) {
      await state.put(previewReceiptKey(name), {
        schema,
        package: name,
        previewKey: item.previewKey,
        blobSha: result.blobShas[name],
      });
    }
  } finally {
    previews?.close();
    fs.rmSync(work, { recursive: true, force: true });
  }
}

async function verifyGcRequest(api, state, metadata) {
  await current(api, metadata.rev);
  const observed = await state.get(planKey);
  const selected = observed?.requests?.gcPreviews;

  if (
    !selected ||
    selected.tag !== metadata.tag ||
    selected.rev !== metadata.rev
  ) {
    throw new Superseded(
      'This preview GC request was replaced or never scheduled',
    );
  }
}

async function gcPreviews(api, state, metadata, inventory, secrets) {
  await verifyGcRequest(api, state, metadata);
  const guard = () => verifyGcRequest(api, state, metadata);

  await state.put(triggerKey(metadata.tag), {
    tag: metadata.tag,
    rev: metadata.rev,
  });
  await deleteTrigger(api, metadata.tag, metadata.rev);

  const tree = await readPreviewTree(api);
  const expected = Object.entries(inventory.packages)
    .filter(([, item]) => item.previewable)
    .map(([name, item]) => ({ name, item }));

  const liveKeys = new Set();
  const batchSize = 6;

  for (let offset = 0; offset < expected.length; offset += batchSize) {
    const slice = expected.slice(offset, offset + batchSize);
    const records = await Promise.all(
      slice.map(async ({ name, item }) => {
        const entry = tree.entries[previewRecordPath(name)];

        if (!validPreviewTreeEntry(entry)) {
          await guard();
          ensure(
            false,
            'Cannot run preview GC while package is missing or invalid: ' +
              name,
          );
        }

        let record;

        try {
          record = await readPreviewRecord(api, entry, name);
        } catch (error) {
          await guard();
          throw error;
        }

        if (record.previewKey !== item.previewKey) {
          await guard();
          ensure(
            false,
            'Cannot run preview GC while package preview is stale: ' + name,
          );
        }

        return record;
      }),
    );

    for (const record of records) {
      for (const key of collectRecordImageKeys(record)) {
        liveKeys.add(key);
      }
    }
  }

  ensure(liveKeys.size > 0, 'Refusing preview GC with empty live image set');

  const existingLedger = await state.get(orphanLedgerKey);
  const previews = new PreviewImageStore(secrets.previewImages?.data);

  try {
    await previews.pruneOrphans(
      liveKeys,
      existingLedger,
      async (ledger) => {
        await guard();
        await state.put(orphanLedgerKey, ledger);
      },
      guard,
    );
  } finally {
    previews.close();
  }

  await guard();
  await state.put(previewGcKey, { schema: 1, lastGcAt: Date.now() });
}

async function run(metadata) {
  ensure(
    process.env.HERCULES_CI_PROJECT_PATH === 'github/' + repository &&
      metadata.repository === repository,
    'Not the upstream Hercules project',
  );

  const secrets = readJson(process.env.HERCULES_CI_SECRETS_JSON);
  const api = new GitHub(secrets.git.data.token, true);
  const state = new State(
    secrets['hercules-ci'].data.token,
    process.env.HERCULES_CI_API_BASE_URL,
    () => current(api, metadata.rev),
  );

  const raw = metadata.inventory;
  const inventory = applyPolicy(raw, derivationGraph(raw.packages));

  try {
    if (metadata.action === 'plan') {
      await plan(api, state, metadata, inventory);
    } else if (metadata.action === 'publishFont') {
      await publishFont(api, state, metadata, inventory, secrets);
    } else if (metadata.action === 'publishPreview') {
      await publishPreview(api, state, metadata, inventory, secrets);
    } else if (metadata.action === 'gcPreviews') {
      await gcPreviews(api, state, metadata, inventory, secrets);
    } else {
      throw new Error('Unknown Hercules action: ' + metadata.action);
    }
  } catch (error) {
    if (!(error instanceof Superseded)) {
      throw error;
    }

    if (metadata.action !== 'plan' && metadata.tag) {
      await deleteTrigger(api, metadata.tag, metadata.rev);
    }

    console.log(error.message);
  }
}

if (
  process.argv[1] &&
  import.meta.url === pathToFileURL(process.argv[1]).href
) {
  try {
    await run(readJson(process.argv[2]));
  } catch (error) {
    console.error(error.message, error.details ?? '');
    process.exitCode = 1;
  }
}
