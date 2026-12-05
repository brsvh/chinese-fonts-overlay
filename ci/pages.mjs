import { createHash, randomUUID } from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import {
  command,
  ensure,
  fingerprint,
  matches,
  readJson,
  repository,
  sha,
} from './common.mjs';
import { GitHub, output } from './github.mjs';
import { GarageBucket } from './garage.mjs';
import { evaluate, previewKeyFor } from './inventory.mjs';
import { assetsBaseUrl, SiteAssetsStore } from './pages-assets.mjs';
import { previewImageBaseUrl } from './pages-previews.mjs';
import {
  maxPreviewRecordBytes,
  parsePreviewRecord,
  previewRecordPath,
  previewStateBranch,
} from './preview-state.mjs';
import { safePath } from './records.mjs';

const root = fileURLToPath(new URL('..', import.meta.url));
const deployWorkflow = '.github/workflows/deploy.yml';

// Keep in sync with on.push.paths in .github/workflows/deploy.yml.
const deployFiles = new Set([
  'default.nix',
  'flake.lock',
  'flake.nix',
  'tools/default.nix',
  'tools/flake.lock',
  'tools/flake.nix',
  'ci/common.mjs',
  'ci/default.nix',
  'ci/garage.mjs',
  'ci/github.mjs',
  'ci/http.mjs',
  'ci/inventory.mjs',
  'ci/pages.mjs',
  'ci/pages-assets.mjs',
  'ci/pages-previews.mjs',
  'ci/preview-state.mjs',
  'ci/records.mjs',
  deployWorkflow,
]);

const deployPrefixes = ['lib/', 'overlays/', 'packages/', 'pages/'];

function affectsPages(filename) {
  return (
    typeof filename === 'string' &&
    (deployFiles.has(filename) ||
      deployPrefixes.some((prefix) => filename.startsWith(prefix)))
  );
}

function environment(name) {
  ensure(process.env[name], 'Missing environment variable: ' + name);

  return process.env[name];
}

async function mainRevision(api) {
  const ref = await api.request('/git/ref/heads/main');
  ensure(
    ref.object.type === 'commit' && sha.test(ref.object.sha),
    'Invalid main reference',
  );

  return ref.object.sha;
}

function actionsApi() {
  ensure(
    environment('GITHUB_REPOSITORY') === repository &&
      environment('GITHUB_REF') === 'refs/heads/main' &&
      environment('GITHUB_WORKFLOW_REF') ===
        repository + '/' + deployWorkflow + '@refs/heads/main',
    'Unexpected publication workflow context',
  );

  return new GitHub(environment('GITHUB_TOKEN'));
}

async function hasPreviewBranch() {
  const ref = await actionsApi().request(
    '/git/ref/heads/' + previewStateBranch,
    { missing: true },
  );

  output({ exists: Boolean(ref) });
}

function inspectPreviewDirectory(previewDirectory) {
  ensure(
    typeof previewDirectory === 'string' && previewDirectory.length > 0,
    'Invalid preview directory',
  );
  const trimmed = previewDirectory.replace(/\/+$/, '') || '/';

  try {
    const info = fs.statSync(trimmed);
    ensure(info.isDirectory(), 'Preview path is not a directory: ' + trimmed);

    return trimmed;
  } catch (error) {
    if (error?.code !== 'ENOENT') {
      throw error;
    }

    let linkInfo = null;

    try {
      linkInfo = fs.lstatSync(trimmed);
    } catch (linkError) {
      if (linkError?.code !== 'ENOENT') {
        throw linkError;
      }
    }

    ensure(!linkInfo, 'Preview directory is a dangling symlink: ' + trimmed);

    return null;
  }
}

function regularPreviewFile(previewDirectory, relative) {
  const parts = relative.split('/');
  const packagesDir = path.join(previewDirectory, parts[0]);
  const vendorDir = path.join(packagesDir, parts[1]);
  const file = path.join(vendorDir, parts[2]);

  for (const dir of [packagesDir, vendorDir]) {
    let info;

    try {
      info = fs.lstatSync(dir);
    } catch (error) {
      if (error?.code === 'ENOENT') {
        return null;
      }

      throw error;
    }

    if (!info.isDirectory()) {
      return false;
    }
  }

  let info;

  try {
    info = fs.lstatSync(file);
  } catch (error) {
    if (error?.code === 'ENOENT') {
      return null;
    }

    throw error;
  }

  return info.isFile() && info.size <= maxPreviewRecordBytes ? file : false;
}

function checkPreviewState(sourceRoot, previewDirectory) {
  const resolvedRoot = path.resolve(sourceRoot);
  const source = command('git', ['-C', resolvedRoot, 'rev-parse', 'HEAD']);
  ensure(sha.test(source), 'Invalid source revision');

  const resolvedPreview = inspectPreviewDirectory(previewDirectory);
  const raw = evaluate(resolvedRoot, 'inventory');
  const previewable = Object.entries(raw.packages)
    .filter(([, item]) => item.previewable)
    .sort(([left], [right]) => (left < right ? -1 : left > right ? 1 : 0));

  if (resolvedPreview === null) {
    ensure(
      previewable.length > 0,
      'Missing preview state directory: ' + previewDirectory,
    );
  }

  const missing = [];
  const stale = [];

  for (const [name, item] of previewable) {
    if (resolvedPreview === null) {
      missing.push(name);
      continue;
    }

    const expectedKey = previewKeyFor(name, item, raw.previewEnvironment);
    const file = regularPreviewFile(resolvedPreview, previewRecordPath(name));

    if (file === null) {
      missing.push(name);
      continue;
    }

    if (file === false) {
      stale.push(name);
      continue;
    }

    const data = fs.readFileSync(file);

    try {
      const record = parsePreviewRecord(data, name);

      if (record.previewKey !== expectedKey) {
        stale.push(name);
      }
    } catch {
      stale.push(name);
    }
  }

  const pending = [...missing, ...stale];

  if (pending.length > 0) {
    const sample = pending.slice(0, 20).join(', ');
    const message =
      'Waiting for Hercules preview updates: ' +
      missing.length +
      ' missing, ' +
      stale.length +
      ' stale (' +
      sample +
      (pending.length > 20 ? ', ...' : '') +
      ').';
    console.log(message);

    if (process.env.GITHUB_STEP_SUMMARY) {
      fs.appendFileSync(process.env.GITHUB_STEP_SUMMARY, message + '\n');
    }

    output({ ready: false, source });

    return;
  }

  console.log(
    'All ' + previewable.length + ' preview records match ' + source + '.',
  );
  output({
    ready: true,
    source,
    imageBaseUrl: previewImageBaseUrl,
    assetsBaseUrl,
  });
}

function downloadWebfonts(destination) {
  const resolved = path.resolve(destination);
  const manifest = readJson(path.join(root, 'pages/etc/webfonts.json'));
  ensure(
    manifest !== null &&
      typeof manifest === 'object' &&
      !Array.isArray(manifest) &&
      Array.isArray(manifest.faces) &&
      manifest.faces.length > 0,
    'Invalid webfonts manifest',
  );
  const prefix = safePath(manifest.prefix);

  const bucket = new GarageBucket('chinese-fonts-overlay-webfonts', {
    accessKeyId: environment('WEBFONTS_S3_ACCESS_KEY_ID'),
    secretAccessKey: environment('WEBFONTS_S3_SECRET_ACCESS_KEY'),
  });

  try {
    for (const face of manifest.faces) {
      ensure(
        face !== null &&
          typeof face === 'object' &&
          !Array.isArray(face) &&
          matches(fingerprint, face.sha256),
        'Invalid webfont entry',
      );
      const relative = safePath(face.path);
      const name = path.basename(relative);
      const file = path.join(resolved, relative);
      const directory = path.dirname(file);
      fs.mkdirSync(directory, { recursive: true });

      const temporary = path.join(
        directory,
        '.' + name + '.' + randomUUID() + '.tmp',
      );

      try {
        bucket.call('get-object', '--key', prefix + '/' + relative, temporary);

        const actual = createHash('sha256')
          .update(fs.readFileSync(temporary))
          .digest('hex');
        ensure(actual === face.sha256, 'Webfont digest differs: ' + name);

        fs.renameSync(temporary, file);
      } catch (error) {
        fs.rmSync(temporary, { force: true });
        throw error;
      }
    }
  } finally {
    bucket.close();
  }
}

function publishAssets(assetsDirectory) {
  const store = new SiteAssetsStore({
    accessKeyId: environment('ASSETS_S3_ACCESS_KEY_ID'),
    secretAccessKey: environment('ASSETS_S3_SECRET_ACCESS_KEY'),
  });

  try {
    store.publishAssets(path.resolve(assetsDirectory));
  } finally {
    store.close();
  }
}

async function checkDeploymentRevision(source) {
  ensure(sha.test(source), 'Invalid deployment source');
  const api = actionsApi();
  const current = await mainRevision(api);

  if (source === current) {
    output({ ready: true });
    return;
  }

  const comparison = await api.request('/compare/' + source + '...' + current);

  if (comparison.status !== 'ahead' || !Array.isArray(comparison.files)) {
    console.log(
      'Skipping deployment for ' + source + ': main moved to ' + current + '.',
    );
    output({ ready: false });
    return;
  }

  const truncated = comparison.files.length >= 300;
  const superseded =
    truncated ||
    comparison.files.some(
      (file) =>
        typeof file?.filename !== 'string' ||
        affectsPages(file.filename) ||
        affectsPages(file.previous_filename),
    );

  if (superseded) {
    console.log(
      'Skipping deployment for ' +
        source +
        ': newer website-affecting changes exist on ' +
        current +
        '.',
    );
  }

  output({ ready: !superseded });
}

if (
  process.argv[1] &&
  import.meta.url === pathToFileURL(process.argv[1]).href
) {
  try {
    const [action, ...args] = process.argv.slice(2);

    if (action === 'hasPreviewBranch') {
      ensure(args.length === 0, 'Unexpected arguments for hasPreviewBranch');
      await hasPreviewBranch();
    } else if (action === 'checkPreviewState') {
      ensure(args.length === 2, 'Expected source root and preview directory');
      checkPreviewState(args[0], args[1]);
    } else if (action === 'downloadWebfonts') {
      ensure(args.length === 1, 'Expected destination directory');
      downloadWebfonts(args[0]);
    } else if (action === 'publishAssets') {
      ensure(args.length === 1, 'Expected site assets directory');
      publishAssets(args[0]);
    } else if (action === 'checkDeploymentRevision') {
      ensure(args.length === 1, 'Expected source revision');
      await checkDeploymentRevision(args[0]);
    } else {
      throw new Error(
        'Expected hasPreviewBranch, checkPreviewState, downloadWebfonts, publishAssets or checkDeploymentRevision',
      );
    }
  } catch (error) {
    console.error(error.message, error.details ?? '');
    process.exitCode = 1;
  }
}
