import path from 'node:path';
import { setTimeout as delay } from 'node:timers/promises';
import {
  bytes,
  command,
  ensure,
  matches,
  repository,
  sha,
  storePattern,
  writeJson,
} from './common.mjs';
import { blobSha, GitHub, Superseded } from './github.mjs';
import { ApiError, fetchResponse } from './http.mjs';
import { inventory } from './inventory.mjs';

const badgesBranch = 'badges';
const badgesWorkflow = '.github/workflows/badges.yml';
const defaultCacheUrl = 'https://cache.brsvh.org';
const probeConcurrency = 8;

const theme = {
  cacheSeconds: 300,
  labelColor: '595959',
  logoColor: 'ffffff',
  schemaVersion: 1,
  style: 'flat-square',
};

function nonNegativeInteger(value) {
  return Number.isSafeInteger(value) && value >= 0;
}

function normalizeCacheUrl(rawUrl) {
  ensure(
    typeof rawUrl === 'string' && rawUrl.length > 0,
    'Invalid binary cache URL',
  );

  let target;

  try {
    target = new URL(rawUrl);
  } catch (error) {
    throw new Error('Invalid binary cache URL', { cause: error });
  }

  ensure(
    target.protocol === 'https:' &&
      !target.username &&
      !target.password &&
      !target.search &&
      !target.hash,
    'Invalid binary cache URL',
  );

  return target.href.replace(/\/+$/, '');
}

function storeHash(outputPath) {
  ensure(storePattern.test(outputPath), 'Invalid store path: ' + outputPath);

  return path.basename(outputPath).slice(0, 32);
}

async function probeNarinfo(cacheUrl, hash) {
  const url = cacheUrl + '/' + hash + '.narinfo';
  const response = await fetchResponse(url, {
    method: 'HEAD',
    redirect: 'manual',
  });

  try {
    if (response.status === 404) {
      return false;
    }

    if (!response.ok) {
      throw new ApiError(response.status, 'HEAD', url);
    }

    return true;
  } finally {
    await response.body?.cancel();
  }
}

async function probeStoreHashes(cacheUrl, hashes) {
  const results = new Map();
  let nextIndex = 0;
  let firstError = null;

  async function worker() {
    while (!firstError && nextIndex < hashes.length) {
      const index = nextIndex;
      nextIndex += 1;

      const hash = hashes[index];

      try {
        results.set(hash, await probeNarinfo(cacheUrl, hash));
      } catch (error) {
        firstError ??= error;
      }
    }
  }

  const workerCount = Math.min(probeConcurrency, hashes.length);
  const workers = Array.from({ length: workerCount }, () => worker());
  await Promise.all(workers);

  if (firstError) {
    throw firstError;
  }

  return results;
}

export async function collectBadgeMetrics(root, cacheUrl = defaultCacheUrl) {
  const normalizedCacheUrl = normalizeCacheUrl(cacheUrl);
  const data = inventory(root, { includePreview: false });
  const catalogPackages = Object.values(data.packages).filter(
    (item) => item.previewable,
  );
  const vendors = new Set(catalogPackages.map((item) => item.vendor));
  const cacheablePackages = catalogPackages.filter((item) => item.cacheable);

  const uniqueHashes = [
    ...new Set(
      cacheablePackages.flatMap((item) =>
        Object.values(item.outputs).map(storeHash),
      ),
    ),
  ].sort();

  const availability = await probeStoreHashes(normalizedCacheUrl, uniqueHashes);

  let cached = 0;

  for (const item of cacheablePackages) {
    const outputs = Object.values(item.outputs);
    const available =
      outputs.length > 0 &&
      outputs.every((output) => availability.get(storeHash(output)) === true);

    if (available) {
      cached += 1;
    }
  }

  return {
    cacheable: cacheablePackages.length,
    cached,
    fonts: catalogPackages.length,
    vendors: vendors.size,
  };
}

function cacheBadgeColor(cached, cacheable) {
  if (cacheable > 0 && cached === cacheable) {
    return '00663f';
  }

  if (cached > 0) {
    return '005e8b';
  }

  return '8a290f';
}

export function renderBadges(metrics) {
  ensure(
    metrics !== null &&
      typeof metrics === 'object' &&
      !Array.isArray(metrics) &&
      nonNegativeInteger(metrics.fonts) &&
      nonNegativeInteger(metrics.vendors) &&
      nonNegativeInteger(metrics.cacheable) &&
      nonNegativeInteger(metrics.cached) &&
      metrics.cached <= metrics.cacheable,
    'Invalid badge metrics',
  );

  return {
    'cache.json': {
      ...theme,
      color: cacheBadgeColor(metrics.cached, metrics.cacheable),
      label: 'binary cache',
      message: metrics.cached + '/' + metrics.cacheable,
      namedLogo: 'nixos',
    },
    'fonts.json': {
      ...theme,
      color: '0031a9',
      label: 'fonts',
      message: String(metrics.fonts),
      namedLogo: 'nixos',
    },
    'vendors.json': {
      ...theme,
      color: '721045',
      label: 'vendors',
      message: String(metrics.vendors),
      namedLogo: 'nixos',
    },
  };
}

export async function writeBadges(
  root,
  outputDirectory,
  cacheUrl = defaultCacheUrl,
) {
  ensure(
    typeof outputDirectory === 'string' && outputDirectory.length > 0,
    'Missing output directory',
  );

  const metrics = await collectBadgeMetrics(root, cacheUrl);
  const files = renderBadges(metrics);

  for (const [name, payload] of Object.entries(files)) {
    writeJson(path.join(outputDirectory, name), payload);
  }

  return metrics;
}

async function readBadgesTree(api) {
  const ref = await api.request('/git/ref/heads/' + badgesBranch, {
    missing: true,
  });

  if (!ref) {
    return { parent: null, entries: Object.create(null) };
  }

  ensure(
    ref.object?.type === 'commit' && matches(sha, ref.object?.sha),
    'Invalid badges branch revision',
  );

  const commit = await api.request('/git/commits/' + ref.object.sha);
  ensure(matches(sha, commit.tree?.sha), 'Invalid badges branch tree revision');

  const tree = await api.request(
    '/git/trees/' + commit.tree.sha + '?recursive=1',
  );
  ensure(
    !tree.truncated && Array.isArray(tree.tree),
    'Invalid or truncated badges tree',
  );

  const entries = Object.create(null);

  for (const entry of tree.tree) {
    if (entry.type !== 'tree') {
      entries[entry.path] = entry;
    }
  }

  return { parent: ref.object.sha, entries };
}

function checkoutHead(root) {
  const revision = command('git', [
    '-C',
    path.resolve(root),
    'rev-parse',
    'HEAD',
  ]);
  ensure(matches(sha, revision), 'Invalid checkout HEAD revision');

  return revision;
}

async function verifyMainHead(api, expectedSha) {
  ensure(matches(sha, expectedSha), 'Invalid expected main revision');

  const ref = await api.request('/git/ref/heads/main');
  ensure(
    ref.object?.type === 'commit' && matches(sha, ref.object?.sha),
    'Invalid main branch revision',
  );

  if (ref.object.sha !== expectedSha) {
    throw new Superseded('A newer main revision exists');
  }
}

export async function publishBadges(root, cacheUrl = defaultCacheUrl) {
  ensure(
    process.env.GITHUB_REPOSITORY === repository &&
      process.env.GITHUB_REF === 'refs/heads/main' &&
      process.env.GITHUB_WORKFLOW_REF ===
        repository + '/' + badgesWorkflow + '@refs/heads/main',
    'Unexpected badge publication workflow context',
  );
  ensure(process.env.GITHUB_TOKEN, 'Missing GITHUB_TOKEN');

  const expectedSha = checkoutHead(root);
  const api = new GitHub(process.env.GITHUB_TOKEN, true);

  try {
    await verifyMainHead(api, expectedSha);

    const metrics = await collectBadgeMetrics(root, cacheUrl);
    const files = renderBadges(metrics);
    const encoded = Object.keys(files)
      .sort()
      .map((name) => {
        const data = bytes(files[name]);

        return { data, digest: blobSha(data), name };
      });
    const uploaded = new Set();

    for (let attempt = 0; attempt < 5; attempt += 1) {
      await verifyMainHead(api, expectedSha);

      const { parent, entries } = await readBadgesTree(api);
      const existingNames = Object.keys(entries).sort();
      const unchanged =
        existingNames.length === encoded.length &&
        encoded.every(
          (item, index) =>
            existingNames[index] === item.name &&
            entries[item.name]?.type === 'blob' &&
            entries[item.name]?.mode === '100644' &&
            entries[item.name]?.sha === item.digest,
        );

      if (unchanged) {
        return { ...metrics, commit: parent, updated: false };
      }

      const treeEntries = [];

      for (const item of encoded) {
        const exists =
          entries[item.name]?.type === 'blob' &&
          entries[item.name]?.sha === item.digest;

        if (!exists && !uploaded.has(item.digest)) {
          const blob = await api.request('/git/blobs', {
            method: 'POST',
            retryPost: true,
            body: { encoding: 'base64', content: item.data.toString('base64') },
          });
          ensure(
            blob?.sha === item.digest,
            'Uploaded badge blob integrity error',
          );
          uploaded.add(item.digest);
        }

        treeEntries.push({
          mode: '100644',
          path: item.name,
          sha: item.digest,
          type: 'blob',
        });
      }

      const createdTree = await api.request('/git/trees', {
        method: 'POST',
        retryPost: true,
        body: { tree: treeEntries },
      });
      ensure(matches(sha, createdTree?.sha), 'Invalid created badges tree');

      const commit = await api.request('/git/commits', {
        method: 'POST',
        retryPost: true,
        body: {
          message: 'Update README badge data',
          parents: parent ? [parent] : [],
          tree: createdTree.sha,
        },
      });
      ensure(matches(sha, commit?.sha), 'Invalid created badges commit');

      await verifyMainHead(api, expectedSha);

      try {
        if (parent) {
          await api.request('/git/refs/heads/' + badgesBranch, {
            method: 'PATCH',
            body: { force: false, sha: commit.sha },
          });
        } else {
          await api.request('/git/refs', {
            method: 'POST',
            body: { ref: 'refs/heads/' + badgesBranch, sha: commit.sha },
          });
        }

        return { ...metrics, commit: commit.sha, updated: true };
      } catch (error) {
        if (
          !(error instanceof ApiError) ||
          ![409, 422].includes(error.status)
        ) {
          throw error;
        }

        if (attempt < 4) {
          await delay(500 * (attempt + 1));
        }
      }
    }

    throw new Error('Concurrent badge updates; retry publication');
  } catch (error) {
    if (!(error instanceof Superseded)) {
      throw error;
    }

    console.error(error.message);

    return { superseded: true, updated: false };
  }
}
