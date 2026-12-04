# Tasks: Liquid Glass UI

- [x] T001 Create Spec Kit docs `specs/003-liquid-glass-ui/{spec.md,plan.md,tasks.md}`
- [x] T002 Add `pywebview>=5.3` to `requirements.txt`, install in `.venv`, and add `ui_glass_mode` to `src/ui_preferences.py` + `tests/test_ui_preferences.py`
- [x] T003 Implement `src/ui_bridge/controller.py` and `src/ui_bridge/webview_host.py`
- [x] T004 Implement lightweight Liquid Glass frontend in `src/webui/` (Shell + Generate + Import)
- [x] T005 Implement backend mixins `src/ui_bridge/{region_mixin,text_mixin,export_mixin}.py` and wire into `LiquidGlassController`
- [x] T006 Implement `Region Paint`, `Text Vinyl`, and `Export` tabs in `src/webui/` (`index.html`, `layout.css`, `js/tabs/{region,text,export_fh6}.js`, `js/app.js`)
- [x] T007 Remove legacy Tkinter UI (`src/text/ui/`, `src/ui/`, `App` in `src/app.py`, `--legacy-ui`)
- [x] T008 Migrate `test_parallel_generation.py` & `test_final_json_selection.py` to `LiquidGlassController`, expand `test_ui_bridge.py`, run full `pytest`, smoke-test, and run `graphify update .`
