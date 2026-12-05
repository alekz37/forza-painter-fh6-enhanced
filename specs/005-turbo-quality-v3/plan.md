# Implementation Plan: Turbo Quality v3

**Spec**: `specs/005-turbo-quality-v3/spec.md`

## Architecture Overview

### Phase 1: Perceptual Edge & Saliency Error Weighting (Current Implementation Scope)

#### 1. OpenCL Kernels (`engine/kernels/`)
- **`rasterize.cl`**:
  - `compute_pixel_weights(target_lab, target_alpha, grad_mag, pixel_weight, img_w, img_h, perceptual_weight)`:
    - Computes Sobel + 4-neighbor Oklab contrast saliency per opaque pixel, or `1.0f` when `target_alpha < 128 || perceptual_weight <= 0.0f`.
  - `reduce_pixel_weight_sums(target_alpha, pixel_weight, total_pixels, partial_sums, partial_counts)`:
    - 256-workgroup grid-stride reduction to compute total weight sum and opaque pixel count.
  - `scale_pixel_weights(target_alpha, pixel_weight, total_pixels, scale)`:
    - Scales opaque `pixel_weight` by `total_count / total_sum` so mean weight is `1.0`.
- **`error_grid.cl`**:
  - `compute_error_grid_cells(..., __global const float *pixel_weight)` (arg 10):
    - Accumulates `perceptual_energy(canvas_lab[idx], target_lab[idx]) * pixel_weight[idx]`.
- **`eval_candidates.cl`**:
  - `generate_and_eval_candidates(..., __global const float *pixel_weight)` (arg 22):
    - Uses `w = pixel_weight[idx]` in the weighted optimal color solver (`tr, tg, tb, cr, cg, cb, s_cnt, s_e0`) and weighted post-blend `err_m[m]`.
    - Uses `cnt < 1e-3f` guard for weighted sample counts.
- **`hill_climb.cl`**:
  - `hill_climb_step(..., __global const float *pixel_weight)` (arg 18):
    - Uses `w = pixel_weight[idx]` in the first pass (`tr, tg, tb, cr, cg, cb, s_e0, s_cnt`) and second pass (`e1`), with `cnt < 1e-3f` guard.

#### 2. Rust Engine (`engine/src/`)
- **`gpu_engine.rs`**:
  - `init_session(..., perceptual_weight: f32)` allocates `d_pixel_weight` (`total_pixels * 4` bytes), runs `compute_pixel_weights`, and when `perceptual_weight > 0.0` runs the two-stage reduction + `scale_pixel_weights`.
  - `GpuSession` stores `d_pixel_weight` and binds it to `k_err` (10), `k_eval` (22), `k_hc` (18 in both `eval_exact_batch` and `hill_climb_batch`).
- **`ini.rs`**:
  - `GeneratorSettings.perceptual_weight: f32` (default `0.0`, clamped `0.0..=2.0`, key `perceptualWeight`).
- **`cli.rs`**:
  - `CliArgs.perceptual_weight: Option<f32>` (`-perceptual-weight`, clamped `0.0..=2.0`).
- **`main.rs`**:
  - Computes `effective_perceptual_weight`, prints `perceptualWeight={:.2}` in `Settings:` line, and passes it to `init_session`.

#### 3. Python Backend & Presets
- **`src/generator_backend.py`**: Add `"perceptualWeight"` to `SETTING_KEYS`.
- **`config/settings/turbo/*.ini`**: Calibrate `perceptualWeight` based on measured A/B benchmark results.

---

### Phase 2: Contribution-Threshold Occlusion Pruning & Post-Pass Re-Optimization (Planned Next)

- Extend `mark_visible_shapes` in `engine/kernels/rasterize.cl` into `compute_layer_visibility` computing per-layer visible pixel energy / transmittance coverage (`T[px] = prod(1 - alpha_j)` walking backward).
- Add `prunePasses` / `pruneThreshold` in `ini.rs` and `cli.rs`.
- Allow pruning strictly for `index >= resume_prefix_len` so `-resume` prefix immutability holds unconditionally.
- Replay surviving layers via chunked `reset_canvas_and_rasterize` (`< 50 ms` TDR-safe batches) and continue greedy placement for freed slots; optionally run coordinate-descent refinement on high-impact surviving layers in `Turbo Master`.

---

### Phase 3: Additional FH6 Primitives (Planned Future)

- **3A (Rotated Triangle & Half Circle)**:
  - Verify canonical geometry, pivot, scale divisor, and rotation convention from `FH6 Shape Library Data.csv` and FH6 in-game dump/restore.
  - Extend `common.cl`, `eval_candidates.cl`, `hill_climb.cl`, `rasterize.cl`, `gpu_engine.rs`, `main.rs`, `geometry_json.py`, `fh6_typecode_import.py`, `app.py`, `preview_renderer.py`, and `ingame_preview.js`.
  - Pass Gate 1 pixel parity (`PSNR > 45 dB`) for each primitive before enabling in `dynamic` mode.
- **3B (Linear/Radial Gradients)**:
  - Calibrate alpha falloff of `Vinyls/Gradient_Shapes/` and implement spatially varying `alpha(uw, uh)` in the OpenCL color solver and rasterizer.
