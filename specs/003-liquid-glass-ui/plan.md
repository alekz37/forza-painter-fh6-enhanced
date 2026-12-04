# Implementation Plan: Liquid Glass UI

**Branch**: `003-liquid-glass-ui` | **Date**: 2026-12-04 | **Spec**: [spec.md](spec.md)

## Technical Design
1. **Preferences & Dependency (`requirements.txt`, `src/ui_preferences.py`)**: `pywebview>=5.3` and persisted `ui_glass_mode` (`"full"` | `"eco"`).
2. **Modular Python Controller (`src/ui_bridge/`)**:
   - `controller.py` (`LiquidGlassController`) composed with `RegionPaintMixin` (`region_mixin.py`), `TextVinylMixin` (`text_mixin.py`), and `ExportMixin` (`export_mixin.py`).
   - `webview_host.py` initializes Edge WebView2 with `WEBVIEW2_USER_DATA_FOLDER` / `storage_path` in `runtime/webview2-profile/`, applies Win32 DWM dark titlebar, forwards OS drag-and-drop paths, and wires window closing cleanup.
3. **Zero-Build Web Frontend (`src/webui/`)**:
   - `styles/{tokens,glass,layout}.css`: Dark Obsidian Liquid Glass tokens, Eco Mode overrides, restrained `backdrop-filter`, sliding capsule dock, interactive canvas/grid/swatch styles, and collapsible telemetry/log drawer.
   - `js/{bridge,app,ingame_preview}.js` & `js/tabs/{generate,import_fh6,region,text,export_fh6}.js`: Pure ES modules driving state bootstrap, live i18n, drag-and-drop file paths, interactive Region Paint mask canvas, Text Vinyl studio + Character Library modal, Full-Shape Export, and In-Game Preview modal.
4. **Entrypoint & Cleanup (`src/app.py`)**: Remove `class App`, `src/text/ui/`, `src/ui/`, and all Tkinter dependencies; `src/app.py` keeps shared non-Tk helpers and launches Liquid Glass UI directly.
