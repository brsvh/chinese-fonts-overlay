import { createHash, randomUUID } from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { ensure, matches, parseJson, positiveInteger } from './common.mjs';
import { GarageBucket } from './garage.mjs';

export const assetsBaseUrl =
  'https://assets.brsvh.org/chinese-fonts-overlay/assets/';

const assetsBucket = 'chinese-fonts-overlay-webfonts';
const publicPrefix = 'public/';
const orphanLedgerKey = 'meta/orphans.json';
const assetRetentionDays = 14;
const deleteBatchSize = 1000;
const syncThreshold = 32;
const dayMilliseconds = 24 * 60 * 60 * 1000;

const relativeAssetPattern =
  /^(?:[a-z0-9_-]+\.[0-9a-f]{16}\.(?:css|js|ttf|woff2|svg|pdf)|hoot\/[0-9a-f]{16}\/(?:reflect\.js|reflect\.wasm|wtf8\.wasm|main\.wasm)|packages\/[0-9a-f]{64}\.json)$/;
const publicKeyPattern =
  /^public\/(?:[a-z0-9_-]+\.[0-9a-f]{16}\.(?:css|js|ttf|woff2|svg|pdf)|hoot\/[0-9a-f]{16}\/(?:reflect\.js|reflect\.wasm|wtf8\.wasm|main\.wasm)|packages\/[0-9a-f]{64}\.json)$/;

function contentTypeFor(relative) {
  if (relative.endsWith('.css')) {
    return 'text/css; charset=utf-8';
  }

  if (relative.endsWith('.js')) {
    return 'text/javascript; charset=utf-8';
  }

  if (relative.endsWith('.json')) {
    return 'application/json; charset=utf-8';
  }

  if (relative.endsWith('.ttf')) {
    return 'font/ttf';
  }

  if (relative.endsWith('.woff2')) {
    return 'font/woff2';
  }

  if (relative.endsWith('.wasm')) {
    return 'application/wasm';
  }

  if (relative.endsWith('.svg')) {
    return 'image/svg+xml';
  }

  if (relative.endsWith('.pdf')) {
    return 'application/pdf';
  }

  ensure(false, 'Unsupported site asset type: ' + relative);
}

function parseObjectListing(rows) {
  const objects = new Map();

  if (rows === null || rows === undefined) {
    return objects;
  }

  ensure(Array.isArray(rows), 'Invalid assets bucket listing');

  for (const row of rows) {
    ensure(
      Array.isArray(row) && row.length === 2,
      'Invalid assets bucket listing row',
    );

    const [key, size] = row;
    ensure(
      matches(publicKeyPattern, key),
      'Unexpected object under public/ in assets bucket: ' + key,
    );
    ensure(positiveInteger(size), 'Invalid asset object size for ' + key);
    ensure(!objects.has(key), 'Duplicate asset object in listing: ' + key);

    objects.set(key, size);
  }

  return objects;
}

function readLocalAssets(assetsDirectory) {
  ensure(
    typeof assetsDirectory === 'string' && assetsDirectory.length > 0,
    'Invalid site assets directory',
  );
  ensure(
    fs.existsSync(assetsDirectory) &&
      fs.statSync(assetsDirectory).isDirectory(),
    'Missing site assets directory: ' + assetsDirectory,
  );

  const assets = new Map();

  function walk(current, prefix) {
    for (const entry of fs.readdirSync(current, { withFileTypes: true })) {
      const full = path.join(current, entry.name);
      const relative = prefix ? prefix + '/' + entry.name : entry.name;
      const info = fs.lstatSync(full);

      if (info.isDirectory()) {
        walk(full, relative);
        continue;
      }

      ensure(
        info.isFile() && matches(relativeAssetPattern, relative),
        'Unexpected site asset file: ' + relative,
      );
      ensure(positiveInteger(info.size), 'Empty site asset file: ' + relative);

      assets.set(relative, { file: full, size: info.size });
    }
  }

  walk(assetsDirectory, '');
  ensure(assets.size > 0, 'Empty site assets directory: ' + assetsDirectory);

  return assets;
}

function parseOrphanLedger(record) {
  ensure(
    record !== null &&
      typeof record === 'object' &&
      !Array.isArray(record) &&
      record.schema === 1 &&
      record.orphans !== null &&
      typeof record.orphans === 'object' &&
      !Array.isArray(record.orphans),
    'Invalid asset orphan ledger',
  );

  const orphans = Object.create(null);

  for (const [key, timestamp] of Object.entries(record.orphans)) {
    ensure(
      matches(publicKeyPattern, key) && positiveInteger(timestamp),
      'Invalid asset orphan entry: ' + key,
    );
    orphans[key] = timestamp;
  }

  return orphans;
}

function planAssetGc(liveKeys, remoteKeys, existingOrphans, nowMs) {
  const retentionMs = assetRetentionDays * dayMilliseconds;
  const nextOrphans = Object.create(null);
  const expired = [];

  for (const key of remoteKeys) {
    ensure(
      matches(publicKeyPattern, key),
      'Refusing to evaluate non-public asset key for GC: ' + key,
    );

    if (liveKeys.has(key)) {
      continue;
    }

    const firstMissing = Object.hasOwn(existingOrphans, key)
      ? existingOrphans[key]
      : nowMs;

    if (nowMs - firstMissing >= retentionMs) {
      expired.push(key);
    } else {
      nextOrphans[key] = firstMissing;
    }
  }

  expired.sort();

  return { nextOrphans, expired };
}

export class SiteAssetsStore extends GarageBucket {
  constructor(credentials) {
    super(assetsBucket, credentials);
  }

  publicObjects() {
    const listing = this.call(
      'list-objects-v2',
      '--prefix',
      publicPrefix,
      '--query',
      'Contents[].[Key,Size]',
    );

    return parseObjectListing(listing);
  }

  putCheckedObject(key, file, contentType, expectedSize) {
    ensure(
      matches(publicKeyPattern, key),
      'Refusing to upload non-public asset key: ' + key,
    );

    const md5 = createHash('md5')
      .update(fs.readFileSync(file))
      .digest('base64');

    this.call(
      'put-object',
      '--key',
      key,
      '--body',
      file,
      '--content-type',
      contentType,
      '--content-md5',
      md5,
    );

    const verified = this.head(key);
    ensure(
      verified?.ContentLength === expectedSize,
      'Site asset missing or size mismatch after upload: ' + key,
    );
  }

  readOrphanLedger() {
    if (!this.head(orphanLedgerKey)) {
      return Object.create(null);
    }

    const target = path.join(
      this.directory,
      'orphans-' + randomUUID() + '.json',
    );

    try {
      this.call('get-object', '--key', orphanLedgerKey, target);

      return parseOrphanLedger(parseJson(fs.readFileSync(target, 'utf8')));
    } finally {
      fs.rmSync(target, { force: true });
    }
  }

  writeOrphanLedger(orphans) {
    const payload = JSON.stringify({ schema: 1, orphans }) + '\n';
    const target = path.join(
      this.directory,
      'orphans-' + randomUUID() + '.json',
    );
    fs.writeFileSync(target, payload);

    try {
      const md5 = createHash('md5').update(payload).digest('base64');

      this.call(
        'put-object',
        '--key',
        orphanLedgerKey,
        '--body',
        target,
        '--content-type',
        'application/json; charset=utf-8',
        '--content-md5',
        md5,
      );
    } finally {
      fs.rmSync(target, { force: true });
    }
  }

  publishAssets(assetsDirectory, nowMs = Date.now()) {
    const localAssets = readLocalAssets(assetsDirectory);
    const existingRemote = this.publicObjects();

    const missingOther = [];
    const missingPackages = [];

    for (const [relative, entry] of localAssets) {
      const key = publicPrefix + relative;

      if (existingRemote.get(key) === entry.size) {
        continue;
      }

      if (relative.startsWith('packages/')) {
        missingPackages.push([relative, key, entry]);
      } else {
        missingOther.push([relative, key, entry]);
      }
    }

    for (const [relative, key, entry] of missingOther) {
      this.putCheckedObject(
        key,
        entry.file,
        contentTypeFor(relative),
        entry.size,
      );
    }

    if (missingPackages.length > syncThreshold) {
      this.s3(
        [
          'sync',
          path.join(assetsDirectory, 'packages'),
          's3://' + this.bucket + '/' + publicPrefix + 'packages/',
          '--size-only',
          '--content-type',
          'application/json; charset=utf-8',
          '--only-show-errors',
        ],
        { stdio: 'inherit' },
      );
    } else {
      for (const [relative, key, entry] of missingPackages) {
        this.putCheckedObject(
          key,
          entry.file,
          contentTypeFor(relative),
          entry.size,
        );
      }
    }

    const remoteAfterUpload = this.publicObjects();
    const liveKeys = new Set();

    for (const [relative, entry] of localAssets) {
      const key = publicPrefix + relative;
      liveKeys.add(key);
      ensure(
        remoteAfterUpload.get(key) === entry.size,
        'Site asset missing or size mismatch after publish: ' + key,
      );
    }

    console.log(
      'Verified ' +
        localAssets.size +
        ' site assets in ' +
        this.bucket +
        ' (' +
        (missingOther.length + missingPackages.length) +
        ' uploaded, ' +
        remoteAfterUpload.size +
        ' total public objects).',
    );

    const existingOrphans = this.readOrphanLedger();
    const { nextOrphans, expired } = planAssetGc(
      liveKeys,
      new Set(remoteAfterUpload.keys()),
      existingOrphans,
      nowMs,
    );

    const remaining = Object.assign(Object.create(null), nextOrphans);

    for (const key of expired) {
      remaining[key] = existingOrphans[key] ?? nowMs;
    }

    for (let offset = 0; offset < expired.length; offset += deleteBatchSize) {
      const batch = expired.slice(offset, offset + deleteBatchSize);

      for (const key of batch) {
        ensure(
          matches(publicKeyPattern, key),
          'Refusing to delete non-public asset key: ' + key,
        );
      }

      const requestFile = path.join(
        this.directory,
        'delete-' + offset + '.json',
      );
      fs.writeFileSync(
        requestFile,
        JSON.stringify({
          Objects: batch.map((Key) => ({ Key })),
          Quiet: true,
        }),
      );

      let response;
      try {
        response = this.call(
          'delete-objects',
          '--delete',
          'file://' + requestFile,
        );
      } finally {
        fs.rmSync(requestFile, { force: true });
      }

      const errors = response.Errors ?? [];
      const failed = new Set(errors.map((entry) => entry.Key));

      for (const key of batch) {
        if (!failed.has(key)) {
          delete remaining[key];
        }
      }

      if (errors.length > 0) {
        this.writeOrphanLedger(remaining);
        ensure(
          false,
          'Failed to delete expired site assets: ' +
            errors
              .slice(0, 5)
              .map((entry) => entry.Key + ' (' + entry.Code + ')')
              .join(', '),
        );
      }
    }

    this.writeOrphanLedger(remaining);
    console.log(
      'Site asset GC: deleted ' +
        expired.length +
        ' expired objects, tracking ' +
        Object.keys(remaining).length +
        ' orphans.',
    );

    return {
      uploaded: missingOther.length + missingPackages.length,
      deleted: expired.length,
      tracking: Object.keys(remaining).length,
    };
  }
}
