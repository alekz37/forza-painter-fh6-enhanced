from __future__ import annotations

import io
import json
import subprocess
from pathlib import Path

import cv2
import numpy as np
from PIL import Image

from app import render_source_image
from app_paths import ROOT
from geometry_json import ROTATED_ELLIPSE


TURBO_EXE = ROOT / "bin" / "forza-painter-turbo.exe"


def _make_transparent_png(path: Path) -> None:
    rgba = np.zeros((128, 128, 4), dtype=np.uint8)
    # Centered 48x48 opaque red square [40..88, 40..88]
    rgba[40:88, 40:88] = [220, 40, 40, 255]
    Image.fromarray(rgba, mode="RGBA").save(path)


def test_source_preview_preserves_png_alpha(tmp_path):
    src = tmp_path / "alpha_square.png"
    _make_transparent_png(src)

    png_bytes = render_source_image(src, (256, 256))
    assert png_bytes is not None
    with Image.open(io.BytesIO(png_bytes)) as img:
        assert img.mode == "RGBA"
        assert img.getpixel((0, 0))[3] == 0
        assert img.getpixel((64, 64))[3] == 255


def test_turbo_does_not_bleed_into_transparent_png_regions(tmp_path):
    assert TURBO_EXE.is_file(), f"Missing binary: {TURBO_EXE}"

    src = tmp_path / "alpha_square.png"
    _make_transparent_png(src)

    ini_path = tmp_path / "fast.ini"
    ini_path.write_text(
        "[Settings]\n"
        "stopAt = 20\n"
        "maxResolution = 128\n"
        "randomSamples = 2000\n"
        "mutatedSamples = 512\n"
        "saveAt = 20\n"
        "forceOpaque = false\n"
        "posterizeLevels = 0\n",
        encoding="utf-8",
    )

    out_base = tmp_path / "out"
    proc = subprocess.run(
        [
            str(TURBO_EXE),
            str(src),
            "-settings",
            str(ini_path),
            "-output",
            str(out_base),
        ],
        cwd=ROOT,
        capture_output=True,
        text=True,
        timeout=120,
    )
    assert proc.returncode == 0, f"turbo failed: {proc.stdout}\n{proc.stderr}"

    out_json = Path(f"{out_base}.json")
    assert out_json.is_file()
    payload = json.loads(out_json.read_text(encoding="utf-8"))
    shapes = payload["shapes"]
    assert shapes[0]["color"][3] == 0

    painted_mask = np.zeros((128, 128), dtype=np.uint8)
    for sh in shapes[1:]:
        if int(sh.get("type", 0)) == ROTATED_ELLIPSE and sh["color"][3] > 0:
            x, y, w, h, rot = sh["data"]
            cv2.ellipse(
                painted_mask,
                (int(round(x)), int(round(y))),
                (max(1, int(round(h))), max(1, int(round(w)))),
                -90 + float(rot),
                0.0,
                360.0,
                255,
                thickness=-1,
            )

    # Allow a 4px edge margin around [40..88, 40..88] -> [36..92, 36..92]
    outside_region = np.ones((128, 128), dtype=bool)
    outside_region[36:92, 36:92] = False
    leaked = int(np.count_nonzero(painted_mask[outside_region]))
    total_outside = int(np.count_nonzero(outside_region))
    leak_ratio = leaked / max(1, total_outside)
    assert leak_ratio < 0.01, f"Transparent bleed too high: {leaked}/{total_outside} ({leak_ratio:.2%})"
