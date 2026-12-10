import { setTimeout as delay } from 'node:timers/promises';
import { ensure, maxData, parseJson } from './common.mjs';

export async function bounded(response, limit = maxData) {
  const parts = [];
  let size = 0;

  for await (const part of response.body ?? []) {
    size += part.length;
    ensure(size <= limit, 'HTTP response exceeds size limit');
    parts.push(part);
  }

  return Buffer.concat(parts);
}

export class ApiError extends Error {
  constructor(status, method, url) {
    super(method + ' ' + new URL(url).origin + ' returned HTTP ' + status);
    this.status = status;
  }
}

const maxAttempts = 4;
const maxRetryDelayMs = 60000;
const retryableStatuses = [429, 500, 502, 503, 504];
const transientErrorCodes = [
  'ECONNRESET',
  'EPIPE',
  'ETIMEDOUT',
  'EAI_AGAIN',
  'UND_ERR_CONNECT_TIMEOUT',
  'UND_ERR_HEADERS_TIMEOUT',
  'UND_ERR_BODY_TIMEOUT',
  'UND_ERR_SOCKET',
  'TimeoutError',
];

function retryDelayMs(response, attempt) {
  const defaultDelay = 1000 * 2 ** (attempt - 1);
  const header = response?.headers?.get('retry-after')?.trim();

  if (!header) {
    return defaultDelay;
  }

  const seconds = Number(header);

  if (Number.isFinite(seconds) && seconds >= 0) {
    const wait = Math.ceil(seconds * 1000);
    return wait <= maxRetryDelayMs ? Math.max(wait, defaultDelay) : null;
  }

  const targetTime = Date.parse(header);

  if (Number.isFinite(targetTime)) {
    const wait = Math.max(0, targetTime - Date.now());
    return wait <= maxRetryDelayMs ? Math.max(wait, defaultDelay) : null;
  }

  return defaultDelay;
}

export async function fetchResponse(url, options = {}) {
  const target = new URL(url);
  const {
    method = 'GET',
    timeout = 30000,
    retryPut,
    retryPost = false,
    ...rest
  } = options;
  const guardedPut = method === 'PUT' && typeof retryPut === 'function';
  const idempotentPost = method === 'POST' && retryPost === true;
  const retryable =
    ['GET', 'HEAD'].includes(method) || guardedPut || idempotentPost;

  for (let attempt = 1; ; attempt += 1) {
    if (attempt > 1 && guardedPut) {
      await retryPut();
    }

    let response;

    try {
      response = await fetch(target, {
        ...rest,
        method,
        signal: AbortSignal.timeout(timeout),
      });
    } catch (error) {
      const code = error.cause?.code ?? error.name;
      const transient = transientErrorCodes.includes(code);
      const context = method + ' ' + target.origin + ' failed (' + code + ')';

      // Only guarded state PUTs and explicitly idempotent POSTs replay writes.
      if (!retryable || !transient || attempt >= maxAttempts) {
        throw new Error(context, { cause: error });
      }

      const wait = retryDelayMs(null, attempt);
      console.error(context + '; retry ' + attempt + '/' + (maxAttempts - 1));
      await delay(wait);
      continue;
    }

    if (
      !retryable ||
      !retryableStatuses.includes(response.status) ||
      attempt >= maxAttempts
    ) {
      return response;
    }

    const wait = retryDelayMs(response, attempt);

    if (wait === null) {
      return response;
    }

    await response.body?.cancel();

    const context = method + ' ' + target.origin + ' returned HTTP ';
    console.error(
      context +
        response.status +
        '; retry ' +
        attempt +
        '/' +
        (maxAttempts - 1),
    );
    await delay(wait);
  }
}

export async function request(url, token, options = {}) {
  const { method = 'GET', body, missing = false } = options;
  const target = new URL(url);
  ensure(
    target.protocol === 'https:' && !target.username && !target.password,
    'Invalid API URL',
  );

  const response = await fetchResponse(target, {
    method,
    retryPut: options.retryPut,
    retryPost: options.retryPost,
    ...(options.timeout === undefined ? {} : { timeout: options.timeout }),
    headers: {
      accept: 'application/vnd.github+json',
      'user-agent': 'chinese-fonts-overlay-ci',
      ...(token ? { authorization: 'Bearer ' + token } : {}),
      ...(body === undefined
        ? {}
        : {
            'content-type': options.contentType ?? 'application/json',
          }),
      ...options.headers,
    },
    body: body === undefined ? undefined : JSON.stringify(body),
    redirect: 'manual',
  });

  if (!response.ok) {
    await response.body?.cancel();
    if (missing && response.status === 404) return null;

    throw new ApiError(response.status, method, target);
  }

  const data = await bounded(response, options.limit);
  return data.length ? parseJson(data) : null;
}
