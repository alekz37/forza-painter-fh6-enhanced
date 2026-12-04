// Thin IPC bridge to pywebview.api + event bus

const listeners = new Map();

window.__fpEvent = (name, payload) => {
  const handlers = listeners.get(name);
  if (!handlers) return;
  for (const fn of handlers) {
    try {
      fn(payload);
    } catch (err) {
      console.error(`Event handler error for ${name}:`, err);
    }
  }
};

export function onEvent(name, handler) {
  if (!listeners.has(name)) {
    listeners.set(name, new Set());
  }
  listeners.get(name).add(handler);
}

export function waitForApi() {
  if (window.pywebview && window.pywebview.api) {
    return Promise.resolve(window.pywebview.api);
  }
  return new Promise((resolve) => {
    window.addEventListener(
      "pywebviewready",
      () => resolve(window.pywebview.api),
      { once: true }
    );
  });
}

export async function callApi(method, ...args) {
  const api = await waitForApi();
  if (!api || typeof api[method] !== "function") {
    throw new Error(`Missing bridge method: ${method}`);
  }
  return api[method](...args);
}
