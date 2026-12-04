# Feature Specification: Liquid Glass UI (`pywebview` + Edge WebView2)

**Feature Branch**: `003-liquid-glass-ui`  
**Created**: 2026-12-04  
**Status**: Completed

## Goal
Provide a lightweight, modern iOS 26–inspired **Liquid Glass** desktop UI for Forza Painter FH6 using `pywebview` (Windows native Edge WebView2), featuring **Dark Obsidian Liquid Glass + Eco Mode (Reduced Blur)**, a compact floating shell, and complete end-to-end parity across all tabs (**Generate JSON**, **Import**, **Region Paint**, **Text Vinyl**, **Export**, and **Tutorial**), replacing the legacy Tkinter UI.

## Functional Requirements
- **FR-001 (Lightweight Liquid Glass Shell)**: Render a compact top floating bar (brand/version, capsule tab dock, live FH6 process pill, Eco Mode toggle, 6-language switcher, update indicator) and a bottom collapsible telemetry & log drawer to maximize workspace area.
- **FR-002 (Restrained Visual Effects)**: Use subtle static ambient gradients, `backdrop-filter: blur(16px) saturate(160%)` only on primary glass surfaces/dock/modals/drawer, 1px specular top/rim borders, and an **Eco Mode** (`ui_glass_mode = "eco"`) that disables blur and transitions for zero GPU overhead while gaming.
- **FR-003 (Generate JSON Parity)**: Support image queue (browse + drag-and-drop), duplicate filename prevention, quality preset selection, Turbo/Legacy GPU engine switch, OpenCL GPU selector & refresh, parallel job selector (`1..4`), custom settings toggle + preset import/save, live preview (Source + JSON), interactive In-Game Preview modal, live ETA/progress, and Stop.
- **FR-004 (Import Parity)**: Support game profile (`fh6`), live PID refresh, template layer count validation, JSON queue (`Add JSON`, `Remove`, `Use generated JSON`, drag-and-drop), JSON live preview, standard & full-shape typecode import, manual count/table addresses, and Auto-Locate FH6.
- **FR-005 (Region Paint Parity)**: Support image selection, budget & pass configuration, interactive HTML5 canvas region tools (Rectangle, Ellipse, Brush, Polygon, Include/Exclude mode, rotation, brush size), first pass & region pass streaming with live preview/heatmap views, checkpoint history & rollback, and result JSON export.
- **FR-006 (Text Vinyl Parity)**: Support Typed Text (Latin, Japanese, Korean, Chinese) and Trace Image modes, system/custom font discovery & search, glyph coverage validation & recommendations, live font preview, Character Library picker modal, presets & advanced trace/mask options, live layer count estimate, RGBA/Hex/Forza H/S/B color editor with saved swatches, and direct handoff to Import.
- **FR-007 (Export Parity)**: Support FH6 full-shape group probing with strict candidate validation, JSON export, export folder & diagnostic `.zip` report export, live preview, and handoff to Import.
- **FR-008 (Admin-Safe WebView2 & Legacy Removal)**: Store WebView2 user profile under `runtime/webview2-profile/` for UAC/Admin safety; remove the legacy Tkinter `App` and `src/text/ui/` modules cleanly.

## Success Criteria
- **SC-001**: All `pytest` contract and UI bridge tests pass without requiring `tkinter`.
- **SC-002**: `src/app.py` launches the Liquid Glass UI directly with zero Tkinter imports.
- **SC-003**: All 6 supported languages (`en`, `pt-br`, `zh`, `zh-tw`, `ko`, `es`) switch live without page reload or broken layouts.
