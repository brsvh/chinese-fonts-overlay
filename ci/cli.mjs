import { parseArgs } from 'node:util';
import { ensure, readJson, writeJson } from './common.mjs';
import { publishBadges, writeBadges } from './badges.mjs';
import { inventory } from './inventory.mjs';
import { GitHub } from './github.mjs';
import { validatePlan } from './records.mjs';
import { buildShard, preparePlan } from './builds.mjs';
import { recordBuilds } from './receipts.mjs';
import { checkLanguages } from './languages.mjs';

try {
  const { values, positionals } = parseArgs({
    allowPositionals: true,
    options: {
      root: { type: 'string', default: '.' },
      directory: { type: 'string', default: '.ci-work' },
      output: { type: 'string' },
      publish: { type: 'boolean', default: false },
      'cache-url': { type: 'string' },
      plan: { type: 'string' },
      audit: { type: 'string' },
      shard: { type: 'string' },
    },
  });

  ensure(positionals.length === 1, 'Exactly one command is required');
  const [command] = positionals;

  if (command === 'inventory') {
    ensure(values.output, 'Missing --output path');
    writeJson(values.output, inventory(values.root));
  } else if (command === 'badges') {
    ensure(
      Boolean(values.output) !== values.publish,
      'Specify either --output or --publish',
    );

    const result = values.publish
      ? await publishBadges(values.root, values['cache-url'])
      : await writeBadges(values.root, values.output, values['cache-url']);

    console.log(JSON.stringify(result, null, 2));
  } else if (command === 'pr-plan') {
    ensure(process.env.GITHUB_EVENT_PATH, 'Missing GITHUB_EVENT_PATH');
    await preparePlan(
      values.root,
      values.directory,
      readJson(process.env.GITHUB_EVENT_PATH),
      new GitHub(process.env.GITHUB_TOKEN),
    );
  } else if (command === 'pr-build') {
    ensure(values.plan, 'Missing --plan path');
    ensure(process.env.GITHUB_EVENT_PATH, 'Missing GITHUB_EVENT_PATH');
    ensure(
      typeof values.shard === 'string' && /^\d+$/.test(values.shard),
      'Invalid shard',
    );
    const shard = Number(values.shard);
    ensure(Number.isSafeInteger(shard) && shard >= 0, 'Invalid shard');

    const ok = buildShard(
      values.root,
      validatePlan(readJson(values.plan)),
      shard,
      values.directory,
      readJson(process.env.GITHUB_EVENT_PATH),
      values.audit ? readJson(values.audit) : null,
    );

    process.exitCode = ok ? 0 : 1;
  } else if (command === 'pr-check-languages') {
    ensure(process.env.GITHUB_EVENT_PATH, 'Missing GITHUB_EVENT_PATH');
    checkLanguages(
      values.root,
      values.directory,
      readJson(process.env.GITHUB_EVENT_PATH),
    );
  } else if (command === 'record-builds') {
    await recordBuilds(values.root);
  } else {
    throw new Error('Unknown command: ' + command);
  }
} catch (error) {
  console.error(error.message, error.details ?? '');
  process.exitCode = 1;
}
