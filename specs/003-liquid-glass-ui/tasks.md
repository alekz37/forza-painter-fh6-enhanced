# Tasks: Liquid Glass UI Prototype

- [x] T001 Create Spec Kit docs `specs/003-liquid-glass-ui/{spec.md,plan.md,tasks.md}`
- [x] T002 Add `pywebview>=5.3` to `requirements.txt`, install in `.venv`, and add `ui_glass_mode` to `src/ui_preferences.py` + `tests/test_ui_preferences.py`
- [x] T003 Implement `src/ui_bridge/controller.py` and `src/ui_bridge/webview_host.py`
- [x] T004 Implement lightweight Liquid Glass frontend in `src/webui/` (Shell + Generate + Import + placeholders)
- [x] T005 Wire `--legacy-ui` and default Liquid Glass launch in `src/app.py`
- [x] T006 Add `tests/test_ui_bridge.py`, run full `pytest`, smoke-test startup, and run `graphify update .`
