import { createHash } from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { ensure, matches, positiveInteger } from './common.mjs';
import { GarageBucket } from './garage.mjs';

export const previewImageBaseUrl =
  'https://assets.brsvh.org/chinese-fonts-overlay/images/';

const previewBucket = 'chinese-fonts-overlay-previews';
const previewRetentionDays = 14;
const previewKeyPattern = /^[0-9a-f]{64}\.webp$/;
const deleteBatchSize = 1000;
const syncThreshold = 32;
const dayMilliseconds = 24 * 60 * 60 * 1000;

function parseObjectListing(rows) {
  const objects = new Map();

  if (rows === null || rows === undefined) {
    return objects;
  }

  ensure(Array.isArray(rows), 'Invalid preview bucket listing');

  for (const row of rows) {
    ensure(
      Array.isArray(row) && row.length === 2,
      'Invalid preview bucket listing row',
    );

    const [key, size] = row;
    ensure(
      matches(previewKeyPattern, key),
      'Unexpected object in preview bucket: ' + key,
    );
    ensure(positiveInteger(size), 'Invalid preview object size for ' + key);
    ensure(!objects.has(key), 'Duplicate preview object in listing: ' + key);

    objects.set(key, size);
  }

  return objects;
}

function readLocalImages(imagesDirectory) {
  ensure(
    typeof imagesDirectory === 'string' && imagesDirectory.length > 0,
    'Invalid preview images directory',
  );
  ensure(
    fs.existsSync(imagesDirectory) &&
      fs.statSync(imagesDirectory).isDirectory(),
    'Missing preview images directory: ' + imagesDirectory,
  );

  const images = new Map();

  for (const entry of fs.readdirSync(imagesDirectory, {
    withFileTypes: true,
  })) {
    ensure(
      entry.isFile() && matches(previewKeyPattern, entry.name),
      'Unexpected preview image file: ' + entry.name,
    );

    const size = fs.lstatSync(path.join(imagesDirectory, entry.name)).size;
    ensure(positiveInteger(size), 'Empty preview image file: ' + entry.name);

    images.set(entry.name, size);
  }

  return images;
}

function parseOrphanLedger(record) {
  if (!record) {
    return Object.create(null);
  }

  ensure(
    typeof record === 'object' &&
      record.schema === 1 &&
      record.orphans !== null &&
      typeof record.orphans === 'object' &&
      !Array.isArray(record.orphans),
    'Invalid preview orphan ledger',
  );

  const orphans = Object.create(null);

  for (const [key, timestamp] of Object.entries(record.orphans)) {
    ensure(
      matches(previewKeyPattern, key) && positiveInteger(timestamp),
      'Invalid preview orphan entry: ' + key,
    );
    orphans[key] = timestamp;
  }

  return orphans;
}

function planPreviewGc(liveKeys, remoteKeys, existingOrphans, nowMs) {
  const retentionMs = previewRetentionDays * dayMilliseconds;
  const nextOrphans = Object.create(null);
  const expired = [];

  for (const key of remoteKeys) {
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

export class PreviewImageStore extends GarageBucket {
  constructor(credentials) {
    super(previewBucket, credentials);
  }

  objects() {
    const listing = this.call(
      'list-objects-v2',
      '--query',
      'Contents[].[Key,Size]',
    );

    return parseObjectListing(listing);
  }

  uploadImages(imagesDirectory) {
    const localImages = readLocalImages(imagesDirectory);

    if (localImages.size === 0) {
      return 0;
    }

    if (localImages.size <= syncThreshold) {
      let uploaded = 0;

      for (const [key, size] of localImages) {
        const existing = this.head(key);

        if (existing?.ContentLength === size) {
          continue;
        }

        const file = path.join(imagesDirectory, key);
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
          'image/webp',
          '--content-md5',
          md5,
        );

        const verified = this.head(key);
        ensure(
          verified?.ContentLength === size,
          'Preview image missing or size mismatch after upload: ' + key,
        );
        uploaded += 1;
      }

      console.log(
        'Verified ' +
          localImages.size +
          ' preview images in ' +
          this.bucket +
          ' (' +
          uploaded +
          ' uploaded).',
      );

      return localImages.size;
    }

    this.s3(
      [
        'sync',
        imagesDirectory,
        's3://' + this.bucket + '/',
        '--size-only',
        '--content-type',
        'image/webp',
        '--only-show-errors',
      ],
      { stdio: 'inherit' },
    );

    const remoteImages = this.objects();

    for (const [key, size] of localImages) {
      ensure(
        remoteImages.get(key) === size,
        'Preview image missing or size mismatch after sync: ' + key,
      );
    }

    console.log(
      'Verified ' +
        localImages.size +
        ' preview images in ' +
        this.bucket +
        ' (' +
        remoteImages.size +
        ' total objects).',
    );

    return localImages.size;
  }

  async pruneOrphans(
    liveKeys,
    existingLedger,
    saveLedger,
    guard,
    nowMs = Date.now(),
  ) {
    ensure(liveKeys instanceof Set, 'Expected Set for liveKeys');
    ensure(typeof saveLedger === 'function', 'Missing ledger writer');
    ensure(typeof guard === 'function', 'Missing GC freshness guard');

    const existing = parseOrphanLedger(existingLedger);
    const remoteKeys = new Set(this.objects().keys());
    const { nextOrphans, expired } = planPreviewGc(
      liveKeys,
      remoteKeys,
      existing,
      nowMs,
    );

    const remaining = { ...nextOrphans };

    for (const key of expired) {
      remaining[key] = existing[key] ?? nowMs;
    }

    for (let offset = 0; offset < expired.length; offset += deleteBatchSize) {
      await guard();

      const batch = expired.slice(offset, offset + deleteBatchSize);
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
        await saveLedger({ schema: 1, orphans: remaining });
        ensure(
          false,
          'Failed to delete expired preview images: ' +
            errors
              .slice(0, 5)
              .map((entry) => entry.Key + ' (' + entry.Code + ')')
              .join(', '),
        );
      }
    }

    await saveLedger({ schema: 1, orphans: remaining });
    console.log(
      'Preview GC: deleted ' +
        expired.length +
        ' expired objects, tracking ' +
        Object.keys(remaining).length +
        ' orphans.',
    );

    return {
      deleted: expired.length,
      tracking: Object.keys(remaining).length,
    };
  }
}
