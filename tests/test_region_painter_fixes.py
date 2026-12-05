from __future__ import annotations

import json
import numpy as np
from PIL import Image

from region_painter.image_processor import mask_from_canvas_shapes
from region_painter.preview_renderer import prune_shapes_for_region
from region_painter.state_manager import StateManager


def test_mask_from_canvas_shapes_applies_rotated_exclude():
    # Include the whole 100x100 canvas, then exclude a rotated rect at center
    shapes = [
        {"tool": "rect", "exclude": False, "coords": [0, 0, 100, 100], "rotation": 0},
        {"tool": "rect", "exclude": True, "coords": [30, 40, 70, 60], "rotation": 45},
    ]
    mask = mask_from_canvas_shapes(shapes, width=100, height=100, scale=1.0)
    arr = np.array(mask)
    assert arr[5, 5] == 255
    assert arr[50, 50] == 0


def test_prune_shapes_for_region_keeps_elongated_rotated_ellipse():
    # Mask has a single pixel at (100, 160), which is outside unrotated rx=150, ry=10
    # around (100, 100), but inside when rotated 90 degrees!
    mask = Image.new("L", (220, 220), 0)
    mask.putpixel((100, 160), 255)

    shapes = [
        {"type": 1, "data": [0, 0, 220, 220], "color": [0, 0, 0, 255]},
        {"type": 16, "data": [100, 100, 150, 10, 90], "color": [255, 0, 0, 255]},
    ]
    kept, num_drawables = prune_shapes_for_region(shapes, mask, 220, 220)
    assert len(kept) == 2
    assert num_drawables == 1


def test_state_manager_restore_preserves_checkpoint_and_truncates_on_branch(tmp_path):
    work_dir = tmp_path / "work"
    ckpt_dir = work_dir / "checkpoints"
    ckpt_dir.mkdir(parents=True)

    ckpt1 = ckpt_dir / "pass1_attempt1.json"
    ckpt2 = ckpt_dir / "pass2_attempt1.json"
    ckpt1.write_text(json.dumps({"shapes": [{"pass": 1}]}), encoding="utf-8")
    ckpt2.write_text(json.dumps({"shapes": [{"pass": 2}]}), encoding="utf-8")

    sm = StateManager(work_dir)
    sm.init_first_pass("img.png", "s.ini", 3000, 100, 100, 1200, 500)
    sm.add_pass(None, 500, str(ckpt1), pass_num=1, attempt=1)
    sm.add_pass("m1.png", 300, str(ckpt2), pass_num=2, attempt=1)
    assert sm.used_layers == 800

    # Roll back to pass 1
    sm.restore_to_checkpoint(0)
    assert sm.used_layers == 500
    assert sm.base_json == str(work_dir / "base.json")
    assert (work_dir / "base.json").exists()

    # Branch a new pass 2 — discarded pass 2 must not remain or double-count
    ckpt2_b = ckpt_dir / "pass2_attempt2.json"
    ckpt2_b.write_text(json.dumps({"shapes": [{"pass": "2b"}]}), encoding="utf-8")
    sm.add_pass("m2.png", 200, str(ckpt2_b), pass_num=2, attempt=2)
    assert len(sm.passes) == 2
    assert sm.used_layers == 700
