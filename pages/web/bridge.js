// Browser APIs exposed to the Hoot preview runtime.
const visibilityCallbacks = new WeakMap();
// Each fixed-size option owns its callback for this static page's lifetime.
const sizeCallbacks = new WeakMap();

const sizeObserver = new ResizeObserver((entries) => {
  for (const entry of entries) {
    if (entry.contentRect.width > 0 && entry.contentRect.height > 0) {
      sizeCallbacks.get(entry.target)?.();
    }
  }
});

const visibilityObserver = new IntersectionObserver(
  (entries) => {
    for (const entry of entries) {
      visibilityCallbacks.get(entry.target)?.(entry.isIntersecting ? 1 : 0);
    }
  },
  {
    rootMargin: '500px',
  },
);

async function fetchJSON(url, signal, siteRoot) {
  const response = await fetch(new URL(url, siteRoot), {
    signal,
  });

  if (!response.ok) {
    await response.body?.cancel();
    throw new Error(`HTTP ${response.status}`);
  }

  const data = await response.json();

  if (data === null || typeof data !== 'object' || Array.isArray(data)) {
    throw new Error('Invalid JSON object');
  }

  return data;
}

function catalogImports(view, pushURL, siteRoot) {
  const body = view.body;

  return {
    document: {
      getElementById: (id) => body.querySelector(`#${CSS.escape(id)}`),
      querySelectorAll: (selector) => body.querySelectorAll(selector),
      createElement: (tag) => document.createElement(tag),
    },

    collection: {
      length: (collection) => collection.length,
      ref: (collection, index) => collection[index],
    },

    element: {
      value: (element) => element.value,
      checked: (element) => (element.checked ? 1 : 0),
      open: (element) => (element.open ? 1 : 0),
      imageStatus: (element) =>
        element.complete ? (element.naturalWidth > 0 ? 1 : -1) : 0,
      attribute: (element, name) => element.getAttribute(name) ?? '',
      text: (element) => element.textContent,
      query: (element, selector) => element.querySelector(selector),
      has: (element, selector) => (element.querySelector(selector) ? 1 : 0),

      setValue: (element, value) => {
        element.value = value;
      },
      setChecked: (element, value) => {
        element.checked = value !== 0;
      },
      setIndeterminate: (element, value) => {
        element.indeterminate = value !== 0;
      },
      setHidden: (element, value) => {
        element.hidden = value !== 0;
      },
      setInert: (element, value) => {
        element.inert = value !== 0;
      },

      inViewport: (element, margin) => {
        if (element.closest('details:not([open])')) return 0;

        const rect = element.getBoundingClientRect();
        const visible =
          rect.width > 0 &&
          rect.height > 0 &&
          rect.bottom > -margin &&
          rect.top < innerHeight + margin;

        return visible ? 1 : 0;
      },

      setDisabled: (element, value) => {
        element.disabled = value !== 0;
      },
      setText: (element, value) => {
        element.textContent = value;
      },
      setAttribute: (element, name, value) =>
        element.setAttribute(
          name,
          name === 'src' ? new URL(value, siteRoot).href : value,
        ),
      setStyle: (element, name, value) =>
        element.style.setProperty(name, value),

      // Firefox rounds scroll sizes up and client sizes to the nearest
      // pixel, so fractional content can appear to overflow by one pixel.
      textFits: (element) =>
        element.scrollWidth <= element.clientWidth + 1 &&
        element.scrollHeight <= element.clientHeight + 1
          ? 1
          : 0,

      observeSize: (element, callback) => {
        sizeCallbacks.set(element, callback);
        sizeObserver.observe(element);
      },

      onEvent: (element, name, callback) =>
        element.addEventListener(name, () => callback()),

      onClickTarget: (element, selector, callback) => {
        element.addEventListener('click', (event) => {
          const match = event.target.closest(selector);
          if (match && element.contains(match)) callback(match);
        });
      },

      onToggleTarget: (element, selector, callback) => {
        element.addEventListener(
          'toggle',
          (event) => {
            if (
              event.target instanceof Element &&
              event.target.matches(selector)
            )
              callback(event.target);
          },
          true,
        );
      },

      clear: (element) => element.replaceChildren(),
      append: (element, child) => element.append(child),
      prepend: (element, child) => element.prepend(child),
      remove: (element) => element.remove(),

      observe: (element, callback) => {
        visibilityCallbacks.set(element, callback);
        visibilityObserver.observe(element);
      },

      unobserve: (element) => {
        visibilityCallbacks.delete(element);
        visibilityObserver.unobserve(element);
      },
    },

    json: {
      parse: (text) => JSON.parse(text),
      empty: (value) =>
        value !== null &&
        typeof value === 'object' &&
        !Array.isArray(value) &&
        Object.keys(value).length === 0
          ? 1
          : 0,
      object: (value, key) =>
        value !== null &&
        typeof value === 'object' &&
        !Array.isArray(value) &&
        Object.hasOwn(value, key) &&
        value[key] !== null &&
        typeof value[key] === 'object' &&
        !Array.isArray(value[key])
          ? value[key]
          : {},
      array: (value, key) =>
        value !== null &&
        typeof value === 'object' &&
        !Array.isArray(value) &&
        Object.hasOwn(value, key) &&
        Array.isArray(value[key])
          ? value[key]
          : [],
      arrayRef: (value, index) =>
        Array.isArray(value) && index >= 0 && index < value.length
          ? value[index]
          : {},
      at: (value, index) =>
        Array.isArray(value) && index >= 0 && index < value.length
          ? String(value[index] ?? '')
          : '',
      length: (value) => (Array.isArray(value) ? value.length : 0),
      text: (value, key) =>
        value !== null &&
        typeof value === 'object' &&
        !Array.isArray(value) &&
        Object.hasOwn(value, key) &&
        typeof value[key] === 'string'
          ? value[key]
          : '',
    },

    browser: {
      afterPaint: (callback) => {
        if (document.hidden) queueMicrotask(() => callback());
        else
          requestAnimationFrame(() => requestAnimationFrame(() => callback()));
      },
      onPresentationReady: (callback) =>
        window.sitePresentationReady
          .then(() => callback())
          .catch(console.error),
      finishStartup: () => {
        window.finishSiteStartup();
        body.dispatchEvent(new Event('catalog-settled'));
      },

      url: () => new URL(view.href),
      parameter: (url, key, fallback) => url.searchParams.get(key) ?? fallback,
      setParameter: (url, key, value) => url.searchParams.set(key, value),
      deleteParameter: (url, key) => url.searchParams.delete(key),
      pushURL,

      copyText: (text, success, failure) => {
        try {
          Promise.resolve(navigator.clipboard.writeText(text))
            .then(
              () => success(),
              () => failure(),
            )
            .catch(console.error);
        } catch {
          queueMicrotask(() => failure());
        }
      },

      onHistory: (callback) =>
        body.addEventListener('catalog-location', () => callback()),
      timer: (delay, callback) => setTimeout(() => callback(), delay),
      clearTimer: (id) => clearTimeout(id),
      now: () => String(Date.now()),

      fetchJSON: (url, success, failure) => {
        const controller = new AbortController();

        fetchJSON(url, controller.signal, siteRoot)
          .then(
            (data) => success(data),
            () => failure(),
          )
          .catch(console.error);

        return controller;
      },
      abort: (controller) => controller.abort(),
    },
  };
}

export async function startCatalogRuntime(
  view,
  pushURL,
  siteRoot = new URL('.', location.href),
) {
  const hootBase = new URL(view.body.dataset.hootBase || '.', siteRoot);

  await new Promise((resolve, reject) => {
    const runtime = document.createElement('script');
    runtime.src = new URL('reflect.js', hootBase).href;
    runtime.crossOrigin = 'anonymous';
    runtime.onload = resolve;
    runtime.onerror = reject;

    document.head.append(runtime);
  });

  await Scheme.load_main(new URL('main.wasm', hootBase).href, {
    reflect_wasm_dir: hootBase.href.replace(/\/$/, ''),
    user_imports: catalogImports(view, pushURL, siteRoot),
  });
}
