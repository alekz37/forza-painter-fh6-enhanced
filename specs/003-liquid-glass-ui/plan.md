# Implementation Plan: Liquid Glass UI Prototype

**Branch**: `003-liquid-glass-ui` | **Date**: 2026-12-04 | **Spec**: [spec.md](spec.md)

## Technical Design
1. **Preferences & Dependency (`requirements.txt`, `src/ui_preferences.py`)**: Add `pywebview>=5.3` and persist `ui_glass_mode` (`"full"` | `"eco"`).
2. **Decoupled Python Controller (`src/ui_bridge/controller.py`, `src/ui_bridge/webview_host.py`)**:
   - `LiquidGlassController` wraps existing backend helpers (`generator_backend.py`, `gpu_devices.py`, `game_profiles.py`, `i18n.py`, `ui_preferences.py`, and non-Tk helper functions in `src/app.py`) with thread-safe background workers and `evaluate_js` push events.
   - `webview_host.py` initializes Edge WebView2 with `WEBVIEW2_USER_DATA_FOLDER` / `storage_path` in `runtime/webview2-profile/`, applies Win32 DWM dark titlebar, and wires window closing cleanup.
3. **Zero-Build Web Frontend (`src/webui/`)**:
   - `styles/{tokens,glass,layout}.css`: Dark Obsidian Liquid Glass tokens, Eco Mode overrides, restrained `backdrop-filter`, sliding capsule dock, collapsible telemetry/log drawer.
   - `js/{bridge,app}.js` & `js/tabs/{generate,import_fh6}.js`: Pure ES modules driving state bootstrap, live i18n, drag-and-drop file paths, base64 preview rendering, progress/ETA, and modals.
4. **Entrypoint Routing (`src/app.py`)**: Add `--legacy-ui` flag in `main()`, launching Liquid Glass UI by default with automatic fallback to Tkinter `App` on import/runtime failure.
