# Feature Specification: Liquid Glass UI Prototype (`pywebview` + Edge WebView2)

**Feature Branch**: `003-liquid-glass-ui`  
**Created**: 2026-12-04  
**Status**: In Progress

## Goal
Provide a lightweight, modern iOS 26–inspired **Liquid Glass** desktop UI prototype for Forza Painter FH6 using `pywebview` (Windows native Edge WebView2), featuring **Dark Obsidian Liquid Glass + Eco Mode (Reduced Blur)**, a compact floating shell, and full end-to-end parity for **Generate JSON** and **Import**, while keeping `--legacy-ui` (Tkinter) 100% intact as a fallback.

## Functional Requirements
- **FR-001 (Lightweight Liquid Glass Shell)**: Render a compact top floating bar (brand/version, capsule tab dock, live FH6 process pill, Eco Mode toggle, 6-language switcher, update indicator) and a bottom collapsible telemetry & log drawer to maximize workspace area.
- **FR-002 (Restrained Visual Effects)**: Use subtle static ambient gradients, `backdrop-filter: blur(16px) saturate(160%)` only on primary glass surfaces/dock/modals/drawer, 1px specular top/rim borders, and an **Eco Mode** (`ui_glass_mode = "eco"`) that disables blur and transitions for zero GPU overhead while gaming.
- **FR-003 (Generate JSON Parity)**: Support image queue (browse + drag-and-drop), duplicate filename prevention, quality preset selection, Turbo/Legacy GPU engine switch, OpenCL GPU selector & refresh, parallel job selector (`1..4`), custom settings toggle + preset import/save, live preview (Source + JSON), live ETA/progress, and Stop.
- **FR-004 (Import Parity)**: Support game profile (`fh6`), live PID refresh, template layer count validation, JSON queue (`Add JSON`, `Remove`, `Use generated JSON`, drag-and-drop), JSON live preview, standard & full-shape typecode import, manual count/table addresses, and Auto-Locate FH6.
- **FR-005 (Admin-Safe WebView2 & Legacy Fallback)**: Store WebView2 user profile under `runtime/webview2-profile/` for UAC/Admin safety, expose `--legacy-ui` to launch the Tkinter `App`, and automatically fall back to Tkinter if `pywebview` is unavailable.
- **FR-006 (Prototype Bridge to Remaining Tabs)**: Display clean prototype placeholders for Region Paint, Text Vinyl, Export, and Tutorial with a 1-click button to launch the Classic UI (`--legacy-ui`).

## Success Criteria
- **SC-001**: All existing `pytest` contract tests pass alongside new unit tests for `ui_preferences` (`ui_glass_mode`) and `ui_bridge.controller`.
- **SC-002**: `src/app.py` launches the Liquid Glass prototype by default and launches Tkinter with `--legacy-ui`.
- **SC-003**: All 6 supported languages (`en`, `pt-br`, `zh`, `zh-tw`, `ko`, `es`) switch live without page reload or broken layouts.
