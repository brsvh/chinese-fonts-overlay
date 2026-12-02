import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { command, ensure, parseJson, sanitizedEnv } from './common.mjs';

const endpoint = 'https://s3.bingshan.org';

const awsBaseArgs = [
  '--endpoint-url',
  endpoint,
  '--region',
  'garage',
  '--no-cli-pager',
  '--cli-connect-timeout',
  '30',
  '--cli-read-timeout',
  '300',
];

export class GarageBucket {
  constructor(bucket, credentials = {}) {
    const { accessKeyId, secretAccessKey } = credentials ?? {};
    ensure(accessKeyId && secretAccessKey, 'Missing Garage credentials');

    this.bucket = bucket;
    this.directory = fs.mkdtempSync(path.join(os.tmpdir(), 'garage-'));
    const config = path.join(this.directory, 'config');
    fs.writeFileSync(
      config,
      '[default]\ns3 =\n    addressing_style = path\n    max_concurrent_requests = 32\n',
    );

    this.env = sanitizedEnv({
      AWS_ACCESS_KEY_ID: accessKeyId,
      AWS_SECRET_ACCESS_KEY: secretAccessKey,
      AWS_CONFIG_FILE: config,
      AWS_SHARED_CREDENTIALS_FILE: '/dev/null',
      AWS_EC2_METADATA_DISABLED: 'true',
      AWS_MAX_ATTEMPTS: '5',
      AWS_RETRY_MODE: 'standard',
      AWS_REQUEST_CHECKSUM_CALCULATION: 'WHEN_REQUIRED',
      AWS_RESPONSE_CHECKSUM_VALIDATION: 'WHEN_REQUIRED',
    });
  }

  close() {
    fs.rmSync(this.directory, { recursive: true, force: true });
  }

  s3api(output, operation, args) {
    return command(
      'aws',
      [
        ...awsBaseArgs,
        '--output',
        output,
        's3api',
        operation,
        '--bucket',
        this.bucket,
        ...args,
      ],
      { env: this.env },
    );
  }

  call(operation, ...args) {
    const result = this.s3api('json', operation, args);

    return result ? parseJson(result) : {};
  }

  head(key) {
    try {
      return this.call('head-object', '--key', key);
    } catch (error) {
      if (/\((?:404|NoSuchKey)\)|Not Found/.test(error.details ?? '')) {
        return null;
      }

      throw error;
    }
  }

  s3(args, options = {}) {
    return command('aws', [...awsBaseArgs, 's3', ...args], {
      ...options,
      env: this.env,
    });
  }
}
