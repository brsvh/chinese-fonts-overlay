import { createHash } from 'node:crypto';
import { ensure, identifier, matches } from './common.mjs';

const vendorPattern = /^[a-z0-9][a-z0-9_-]*$/;
const packageTrigger =
  /^ci\/(package|packagePreview)\/([^/]+)\/([a-f0-9]{40})\/[a-f0-9-]{36}$/;
const vendorTrigger =
  /^ci\/vendorPreview\/([^/]+)\/([a-f0-9]{40})\/[a-f0-9-]{36}$/;
const gcTrigger = /^ci\/gcPreviews\/([a-f0-9]{40})\/[a-f0-9-]{36}$/;
const retiredPackageTrigger =
  /^ci\/preview\/([^/]+)\/([a-f0-9]{40})\/[a-f0-9-]{36}$/;
const retiredVendorTrigger =
  /^ci\/preview-vendor\/([^/]+)\/([a-f0-9]{40})\/[a-f0-9-]{36}$/;
const retiredGcTrigger = /^ci\/gc-previews\/([a-f0-9]{40})\/[a-f0-9-]{36}$/;

function triggerInfo(tag, allowRetired = false) {
  if (typeof tag === 'string') {
    const pkg = packageTrigger.exec(tag);

    if (pkg && matches(identifier, pkg[2])) {
      return { kind: pkg[1], target: pkg[2], rev: pkg[3] };
    }

    const vendor = vendorTrigger.exec(tag);

    if (vendor && matches(vendorPattern, vendor[1])) {
      return { kind: 'vendorPreview', target: vendor[1], rev: vendor[2] };
    }

    const gc = gcTrigger.exec(tag);

    if (gc) {
      return { kind: 'gcPreviews', target: 'previews', rev: gc[1] };
    }

    if (allowRetired) {
      const retiredPkg = retiredPackageTrigger.exec(tag);

      if (retiredPkg && matches(identifier, retiredPkg[1])) {
        return {
          kind: 'packagePreview',
          target: retiredPkg[1],
          rev: retiredPkg[2],
        };
      }

      const retiredVendor = retiredVendorTrigger.exec(tag);

      if (retiredVendor && matches(vendorPattern, retiredVendor[1])) {
        return {
          kind: 'vendorPreview',
          target: retiredVendor[1],
          rev: retiredVendor[2],
        };
      }

      const retiredGc = retiredGcTrigger.exec(tag);

      if (retiredGc) {
        return { kind: 'gcPreviews', target: 'previews', rev: retiredGc[1] };
      }
    }
  }

  ensure(false, 'Invalid internal trigger');
}

export function triggerKey(tag) {
  triggerInfo(tag);

  return 'trigger-' + createHash('sha256').update(tag).digest('hex');
}

async function reference(api, tag, revision, allowRetired = false) {
  ensure(
    triggerInfo(tag, allowRetired).rev === revision,
    'Trigger revision differs',
  );

  const ref = await api.request('/git/ref/tags/' + tag, { missing: true });
  ensure(
    !ref || (ref.object.type === 'commit' && ref.object.sha === revision),
    'Trigger was moved',
  );

  return ref;
}

export async function createTrigger(api, tag, revision) {
  if (await reference(api, tag, revision)) return;

  try {
    await api.request('/git/refs', {
      method: 'POST',
      body: { ref: 'refs/tags/' + tag, sha: revision },
    });
  } catch (error) {
    // Reconcile a lost response before deciding that creation failed.
    if (!(await reference(api, tag, revision))) throw error;
  }
}

export async function deleteTrigger(api, tag, revision) {
  if (!(await reference(api, tag, revision, true))) return;

  try {
    await api.request('/git/refs/tags/' + tag, { method: 'DELETE' });
  } catch (error) {
    if (await reference(api, tag, revision, true)) throw error;
  }
}
