import fs from 'node:fs';
import path from 'node:path';
import {
  ensure,
  matches,
  positiveInteger,
  readJson,
  writeJson,
} from './common.mjs';
import { GarageBucket } from './garage.mjs';

export const previewImageBaseUrl =
  'https://assets.brsvh.org/chinese-fonts-overlay/images/';
export const previewRetentionDays = 14;

const previewBucket = 'chinese-fonts-overlay-previews';
const previewKeyPattern = /^[0-9a-f]{64}\.webp$/;
const deleteBatchSize = 1000;
const dayMilliseconds = 24 * 60 * 60 * 1000;

export function parseObjectListing(text) {
  const objects = new Map();

  if (!text || text === 'None') {
    return objects;
  }

  for (const line of text.split('\n')) {
    if (!line) {
      continue;
    }

    const parts = line.split('\t');
    ensure(parts.length === 2, 'Invalid preview bucket listing row');

    const [key, rawSize] = parts;
    ensure(
      matches(previewKeyPattern, key),
      'Unexpected object in preview bucket: ' + key,
    );

    const size = Number(rawSize);
    ensure(
      positiveInteger(size) && String(size) === rawSize,
      'Invalid preview object size for ' + key,
    );
    ensure(!objects.has(key), 'Duplicate preview object in listing: ' + key);

    objects.set(key, size);
  }

  return objects;
}

export function readLocalImages(imagesDirectory) {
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

export function readOrphanLedger(file) {
  if (!fs.existsSync(file)) {
    return {};
  }

  const record = readJson(file);
  ensure(
    record !== null &&
      typeof record === 'object' &&
      record.schema === 1 &&
      record.orphans !== null &&
      typeof record.orphans === 'object' &&
      !Array.isArray(record.orphans),
    'Invalid preview orphan ledger',
  );

  const orphans = {};

  for (const [key, timestamp] of Object.entries(record.orphans)) {
    ensure(
      matches(previewKeyPattern, key) && positiveInteger(timestamp),
      'Invalid preview orphan entry: ' + key,
    );
    orphans[key] = timestamp;
  }

  return orphans;
}

export function planPreviewGc(
  localKeys,
  remoteKeys,
  existingOrphans,
  nowMs,
  retentionMs = previewRetentionDays * dayMilliseconds,
) {
  ensure(localKeys instanceof Set, 'Expected Set for localKeys');
  ensure(remoteKeys instanceof Set, 'Expected Set for remoteKeys');
  ensure(positiveInteger(nowMs), 'Invalid GC timestamp');
  ensure(positiveInteger(retentionMs), 'Invalid GC retention window');

  const nextOrphans = {};
  const expired = [];

  for (const key of remoteKeys) {
    ensure(
      matches(previewKeyPattern, key),
      'Unexpected object in preview bucket: ' + key,
    );

    if (localKeys.has(key)) {
      continue;
    }

    const firstMissing = Object.hasOwn(existingOrphans, key)
      ? existingOrphans[key]
      : nowMs;
    ensure(positiveInteger(firstMissing), 'Invalid orphan timestamp: ' + key);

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
    const listing = this.callText(
      'list-objects-v2',
      '--query',
      'Contents[].[Key,Size]',
    );

    return parseObjectListing(listing);
  }

  sync(imagesDirectory) {
    const localImages = readLocalImages(imagesDirectory);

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

    return {
      localKeys: new Set(localImages.keys()),
      remoteKeys: new Set(remoteImages.keys()),
    };
  }

  pruneOrphans(localKeys, remoteKeys, ledgerFile, nowMs = Date.now()) {
    const existing = readOrphanLedger(ledgerFile);
    const { nextOrphans, expired } = planPreviewGc(
      localKeys,
      remoteKeys,
      existing,
      nowMs,
    );

    const remaining = { ...nextOrphans };

    for (const key of expired) {
      remaining[key] = existing[key] ?? nowMs;
    }

    for (let offset = 0; offset < expired.length; offset += deleteBatchSize) {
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
        writeJson(ledgerFile, { schema: 1, orphans: remaining });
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

    writeJson(ledgerFile, { schema: 1, orphans: remaining });
    console.log(
      'Preview GC: deleted ' +
        expired.length +
        ' expired objects, tracking ' +
        Object.keys(remaining).length +
        ' orphans.',
    );
  }
}
