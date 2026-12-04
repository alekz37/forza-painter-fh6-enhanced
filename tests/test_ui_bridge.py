from __future__ import annotations

import pytest
from PIL import Image

import ui_preferences
from ui_bridge.controller import LiquidGlassController


@pytest.fixture
def isolated_prefs(tmp_path, monkeypatch):
    path = tmp_path / "settings" / "ui_preferences.json"
    monkeypatch.setattr(ui_preferences, "PREFERENCES_PATH", path)
    return path


class TestLiquidGlassController:
    def test_initial_state_shape(self, isolated_prefs):
        ctrl = LiquidGlassController()
        state = ctrl.get_initial_state()
        assert state["glass_mode"] == "full"
        assert state["lang"] == "en"
        assert isinstance(state["settings"], list)
        assert isinstance(state["engines"], list) and len(state["engines"]) == 2
        assert "generate_tab" in state["translations"]
        assert "import_tab" in state["translations"]
        assert len(state["languages"]) == 6

    def test_preferences_roundtrip(self, isolated_prefs):
        ctrl = LiquidGlassController()
        lang_res = ctrl.set_language("es")
        assert lang_res["lang"] == "es"
        assert "generate_tab" in lang_res["translations"]

        glass_res = ctrl.set_glass_mode("eco")
        assert glass_res["glass_mode"] == "eco"

        eng_res = ctrl.set_engine("legacy")
        assert eng_res["selected_engine"] == "legacy"

        jobs_res = ctrl.set_parallel_jobs(3)
        assert jobs_res["parallel_jobs"] == 3

        reloaded = ui_preferences.load_ui_preferences()
        assert reloaded["ui_language"] == "es"
        assert reloaded["ui_glass_mode"] == "eco"
        assert reloaded["generator_engine"] == "legacy"
        assert reloaded["generator_parallel_jobs"] == 3

    def test_image_and_json_queue_dedup(self, isolated_prefs, tmp_path):
        img1 = tmp_path / "dir_a" / "car.png"
        img2 = tmp_path / "dir_b" / "car.png"
        img1.parent.mkdir(parents=True)
        img2.parent.mkdir(parents=True)
        Image.new("RGB", (32, 32), (20, 120, 240)).save(img1)
        Image.new("RGB", (32, 32), (240, 80, 20)).save(img2)

        ctrl = LiquidGlassController()
        res = ctrl.add_image_paths([str(img1), str(img2)])
        assert len(res["images"]) == 1
        assert res["warning"] != ""

        rm_res = ctrl.remove_image(str(img1))
        assert rm_res["images"] == []

        json_file = tmp_path / "sample.json"
        json_file.write_text('{"shapes":[]}', encoding="utf-8")
        j_res = ctrl.add_json_paths([str(json_file), str(json_file)])
        assert len(j_res["json_files"]) == 1
        assert ctrl.remove_json(str(json_file))["json_files"] == []

    def test_get_preview_returns_png_data_url(self, isolated_prefs, tmp_path):
        img = tmp_path / "preview.png"
        Image.new("RGB", (48, 32), (66, 165, 255)).save(img)

        ctrl = LiquidGlassController()
        res = ctrl.get_preview("image", str(img))
        assert res["ok"] is True
        assert res["data_url"].startswith("data:image/png;base64,")
