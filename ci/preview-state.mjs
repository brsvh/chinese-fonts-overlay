import { setTimeout as delay } from 'node:timers/promises';
import {
  bytes,
  ensure,
  fingerprint,
  identifier,
  matches,
  parseJson,
  positiveInteger,
  sha,
} from './common.mjs';
import { blobSha } from './github.mjs';
import { ApiError } from './http.mjs';

export const previewStateBranch = 'font-preview-state';
export const maxPreviewRecordBytes = 8 * 1024 * 1024;

const previewRecordSchema = 1;
const previewPathPattern =
  /^packages\/([a-z0-9][a-z0-9_-]*)\/([a-z0-9][a-z0-9_+-]*)\.json$/;
const emptyTreeMarker = Buffer.from(
  'Generated font preview records for chinese-fonts-overlay.\n',
);
const emptyTreeMarkerDigest = blobSha(emptyTreeMarker);

export function validPreviewTreeEntry(entry) {
  return Boolean(
    entry &&
      entry.mode === '100644' &&
      entry.type === 'blob' &&
      matches(sha, entry.sha) &&
      Number.isSafeInteger(entry.size) &&
      entry.size >= 0 &&
      entry.size <= maxPreviewRecordBytes,
  );
}

export function previewRecordPath(name) {
  ensure(matches(identifier, name), 'Invalid preview package identifier');
  const dot = name.indexOf('.');
  const vendor = name.slice(0, dot);
  const pkg = name.slice(dot + 1);

  return 'packages/' + vendor + '/' + pkg + '.json';
}

export function previewPackageFromPath(file) {
  const match = typeof file === 'string' ? previewPathPattern.exec(file) : null;

  return match ? match[1] + '.' + match[2] : null;
}

export function validatePreviewRecord(record, expectedPackage) {
  ensure(
    record !== null && typeof record === 'object' && !Array.isArray(record),
    'Invalid preview record object',
  );
  ensure(
    record.schema === previewRecordSchema &&
      matches(identifier, record.package) &&
      (!expectedPackage || record.package === expectedPackage) &&
      matches(fingerprint, record.previewKey) &&
      Array.isArray(record.faces) &&
      record.faces.length > 0,
    'Invalid preview record identity: ' + (expectedPackage ?? record.package),
  );

  for (const face of record.faces) {
    ensure(
      face !== null &&
        typeof face === 'object' &&
        !Array.isArray(face) &&
        typeof face.name === 'string' &&
        typeof face.weight === 'number' &&
        Number.isFinite(face.weight) &&
        (face.style === 'normal' || face.style === 'italic') &&
        face.samples !== null &&
        typeof face.samples === 'object' &&
        !Array.isArray(face.samples),
      'Invalid preview face in ' + record.package,
    );

    const sampleKeys = Object.keys(face.samples);
    ensure(
      sampleKeys.length === 0
        ? face.defaultLanguage === null
        : typeof face.defaultLanguage === 'string' &&
            Object.hasOwn(face.samples, face.defaultLanguage),
      'Invalid preview defaultLanguage in ' + record.package,
    );

    for (const [tag, entry] of Object.entries(face.samples)) {
      ensure(
        typeof tag === 'string' &&
          tag.length > 0 &&
          Array.isArray(entry) &&
          (entry.length === 3 || entry.length === 4) &&
          matches(fingerprint, entry[0]) &&
          positiveInteger(entry[1]) &&
          positiveInteger(entry[2]) &&
          (entry.length === 3 ||
            (Number.isSafeInteger(entry[3]) && entry[3] >= 0)),
        'Invalid preview sample entry for ' + record.package + ' ' + tag,
      );
    }
  }

  return record;
}

export function collectRecordImageKeys(record) {
  const keys = [];

  for (const face of record.faces) {
    for (const entry of Object.values(face.samples)) {
      keys.push(entry[0] + '.webp');
    }
  }

  return keys;
}

export async function readPreviewTree(api) {
  const ref = await api.request('/git/ref/heads/' + previewStateBranch, {
    missing: true,
  });

  if (!ref) {
    return { parent: null, tree: null, entries: Object.create(null) };
  }

  ensure(matches(sha, ref.object.sha), 'Invalid preview branch revision');

  const commit = await api.request('/git/commits/' + ref.object.sha);
  ensure(
    matches(sha, commit.tree?.sha),
    'Invalid preview branch tree revision',
  );

  const tree = await api.request(
    '/git/trees/' + commit.tree.sha + '?recursive=1',
  );
  ensure(!tree.truncated, 'Preview state tree is truncated');

  const entries = Object.create(null);

  for (const entry of tree.tree) {
    if (entry.type === 'blob') {
      entries[entry.path] = entry;
    }
  }

  return { parent: ref.object.sha, tree: commit.tree.sha, entries };
}

export function parsePreviewRecord(data, expectedPackage) {
  return validatePreviewRecord(parseJson(data), expectedPackage);
}

export async function readPreviewRecord(api, entry, expectedPackage) {
  return parsePreviewRecord(
    await api.blob(entry, maxPreviewRecordBytes),
    expectedPackage,
  );
}

export async function updatePreviewState(
  api,
  updates,
  removals,
  message,
  guard,
) {
  ensure(api.writable, 'Preview state branch writes are disabled');

  const prepared = new Map();

  for (const [name, record] of updates) {
    validatePreviewRecord(record, name);
    const file = previewRecordPath(name);
    const data = bytes(record);
    prepared.set(file, { name, data, digest: blobSha(data) });
  }

  const removeSet = new Set(removals);
  const uploaded = new Set();

  for (let attempt = 0; attempt < 20; attempt += 1) {
    await guard();

    const { parent, tree, entries } = await readPreviewTree(api);
    const nextEntries = new Map();

    for (const [file, entry] of Object.entries(entries)) {
      if (!removeSet.has(file)) {
        nextEntries.set(file, entry.sha);
      }
    }

    const toUpload = [];
    const changedItems = [];
    const blobShas = Object.create(null);

    for (const [file, item] of prepared) {
      blobShas[item.name] = item.digest;

      const existing = entries[file];
      const sameBlob = existing?.sha === item.digest;
      const sameMode = existing?.mode === '100644';

      if (!sameBlob || !sameMode) {
        changedItems.push({ file, digest: item.digest });

        if (!sameBlob && !uploaded.has(item.digest)) {
          toUpload.push(item);
        }
      }

      nextEntries.set(file, item.digest);
    }

    let changed = nextEntries.size !== Object.keys(entries).length;

    if (!changed) {
      for (const [file, digest] of nextEntries) {
        if (
          entries[file]?.sha !== digest ||
          (prepared.has(file) && entries[file]?.mode !== '100644')
        ) {
          changed = true;
          break;
        }
      }
    }

    if (!changed) {
      return { sha: parent, changed: false, blobShas };
    }

    if (nextEntries.size === 0) {
      nextEntries.set('README', emptyTreeMarkerDigest);

      if (
        entries.README?.sha !== emptyTreeMarkerDigest &&
        !uploaded.has(emptyTreeMarkerDigest)
      ) {
        toUpload.push({
          name: 'README',
          data: emptyTreeMarker,
          digest: emptyTreeMarkerDigest,
        });
      }
    }

    for (const item of toUpload) {
      const blob = await api.request('/git/blobs', {
        method: 'POST',
        retryPost: true,
        body: { encoding: 'base64', content: item.data.toString('base64') },
      });
      ensure(blob.sha === item.digest, 'Uploaded preview blob integrity error');
      uploaded.add(item.digest);
    }

    let treeBody;

    if (removeSet.size === 0 && tree) {
      treeBody = {
        base_tree: tree,
        tree: changedItems
          .sort((left, right) =>
            left.file < right.file ? -1 : left.file > right.file ? 1 : 0,
          )
          .map(({ file, digest }) => ({
            path: file,
            mode: '100644',
            type: 'blob',
            sha: digest,
          })),
      };
    } else {
      treeBody = {
        tree: [...nextEntries.entries()]
          .sort(([left], [right]) => (left < right ? -1 : left > right ? 1 : 0))
          .map(([file, digest]) => ({
            path: file,
            mode: '100644',
            type: 'blob',
            sha: digest,
          })),
      };
    }

    const created = await api.request('/git/trees', {
      method: 'POST',
      retryPost: true,
      body: treeBody,
    });
    const commit = await api.request('/git/commits', {
      method: 'POST',
      retryPost: true,
      body: {
        message,
        tree: created.sha,
        parents: parent ? [parent] : [],
      },
    });
    await guard();

    try {
      if (parent) {
        await api.request('/git/refs/heads/' + previewStateBranch, {
          method: 'PATCH',
          body: { sha: commit.sha, force: false },
        });
      } else {
        await api.request('/git/refs', {
          method: 'POST',
          body: {
            ref: 'refs/heads/' + previewStateBranch,
            sha: commit.sha,
          },
        });
      }

      return { sha: commit.sha, changed: true, blobShas };
    } catch (error) {
      if (!(error instanceof ApiError) || ![409, 422].includes(error.status)) {
        throw error;
      }

      const backoff = Math.min(4000, 200 * 2 ** Math.min(attempt, 5));
      await delay(backoff + Math.floor(Math.random() * backoff));
    }
  }

  throw new Error('Concurrent preview state updates; retry publishPreview');
}

export async function notifyPreviewStateUpdated(api) {
  for (let attempt = 0; attempt < 4; attempt += 1) {
    try {
      await api.request('/dispatches', {
        method: 'POST',
        body: { event_type: 'preview-state-updated' },
      });
      return;
    } catch (error) {
      const transient =
        (error instanceof ApiError &&
          [500, 502, 503, 504].includes(error.status)) ||
        (!(error instanceof ApiError) &&
          (error?.cause ||
            error?.name === 'TimeoutError' ||
            error?.name === 'AbortError'));

      if (!transient || attempt === 3) {
        throw error;
      }

      await delay(500 * 2 ** attempt);
    }
  }
}
