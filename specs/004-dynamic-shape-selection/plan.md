# Implementation Plan: Dynamic Shape Selection

## Architecture Overview

1. **Zero-Overhead GPU Selection (`engine/kernels/*.cl`)**
   - `common.cl`: Add `rotated_rect_bbox`, `shape_bbox`, `inside_fh6_rotated_rect`, and `inside_fh6_shape`.
   - `eval_candidates.cl`: Choose `l_shape_type` (`2` or `16`) in `lid == 0` using `shape_mode` (`0 = ellipses`, `1 = dynamic`, `2 = rectangles`), `rect_prob`, and Sobel `grad_mag` (boosting rectangles on strong edges, ellipses on smooth regions). Zero warp divergence across the 64-thread workgroup.
   - `hill_climb.cl`: Preserve `base.shape_type` across rounds and perform a 2-mutation area-matched shape-flip (`16 <-> 2`) during round 0 (`round_scale >= 0.99`) when `shape_mode == 1`.
   - `rasterize.cl`: Extend `rasterize_shapes_region` and `mark_visible_shapes` to `shape_type == 2`.
2. **Rust Engine & Adaptive EMA Scheduler (`engine/src/*.rs`)**
   - `cli.rs` / `ini.rs`: Add `-shape-mode` CLI flag and `shapeMode` INI key (default `"dynamic"`).
   - `gpu_engine.rs`: Add `compute_rotated_rect_bbox`, full/half-extent conversion in `shape_record_to_gpu` / `gpu_shape_to_record`, and bind `shape_mode` / `rect_prob` kernel args.
   - `main.rs`: Track online EMA `rect_ema` blended with phase priors (`0.40 -> 0.30 -> 0.20`) clamped to `[0.08, 0.75]`.
3. **Python Pipeline, Previews, Region Painter & UI (`src/`, `tests/`)**
   - `geometry_json.py`, `main.py`, `app.py`, `ui_bridge/controller.py`, `webui/js/ingame_preview.js`, `webui/js/tabs/generate.js`, `webui/index.html`, `region_painter/preview_renderer.py`, `region_painter/workflow.py`, `tests/benchmarks/bench_generators.py`.
