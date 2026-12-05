# Feature Specification: Turbo Quality v3 (Perceptual Weighting, Occlusion Pruning & Additional FH6 Primitives)

**Feature Branch**: `005-turbo-quality-v3`  
**Status**: In Progress

## Summary

Upgrade `forza-painter-turbo` quality beyond candidate-count saturation across three complementary algorithmic phases while preserving full drop-in compatibility with Forza Horizon 6, `-resume`, and the legacy fallback engine:

1. **Phase 1 — Perceptual Edge & Saliency Error Weighting**: Weight Oklab DeltaE error, error-grid CDF importance sampling, GPU color solver, and hill-climbing by a mean-normalized per-pixel saliency map derived from Oklab Sobel gradient magnitude and 4-neighbor local chromatic contrast.
2. **Phase 2 — Contribution-Threshold Occlusion Pruning & Post-Pass Re-Optimization**: Extend existing binary occlusion culling (`mark_visible_shapes`) with effective visible-contribution scoring (`T[px] * delta_contrib`) and optional post-pass coordinate-descent refinement (`prunePasses`, `pruneThreshold`), strictly preserving `-resume` prefix immutability (`index >= resume_prefix_len`).
3. **Phase 3 — Additional FH6 Primitives**:
   - **3A**: Rotated Triangle (`Triangle`) and Half Circle (`Half Circle`) mapped against `FH6 Shape Library Data.csv` with Gate 1 pixel parity across OpenCL, Python/OpenCV/Pillow previews, WebUI preview, and FH6 memory import.
   - **3B**: Linear and radial gradient primitives (`Vinyls/Gradient_Shapes/`) with calibrated spatially varying alpha falloff.

## Constitution & Compatibility Invariants

- **Drop-In Compatibility**: Default `perceptualWeight = 0.0` produces bit-equivalent/behavior-equivalent scoring to v0.2.x; JSON schema, stdout ETA/log lines, and legacy `.ini` presets remain unbroken.
- **Non-Destructive Legacy Fallback**: `bin/forza-painter-geometrize-go.exe` remains untouched.
- **Objective Benchmarks & Gated Progression**: Each phase is validated via `cargo test`, `pytest`, and reproducible A/B benchmarks (`tests/benchmarks/bench_generators.py` or controlled CLI A/B harness) measuring wall-clock time, global PSNR/RMSE, and edge-region PSNR/DeltaE.
- **`-resume` Prefix Immutability**: Any pruning or re-optimization MUST never alter or remove shapes from the resumed prefix (`index < resume_prefix_len`).
- **TDR Safety (`< 50 ms`)**: All new GPU kernels and canvas replays execute in bounded dispatches well below the Windows TDR limit.

## Phase 1 Requirements

- **INI key**: `perceptualWeight` (`f32`, clamped `0.0..=2.0`, default `0.0`).
- **CLI flag**: `-perceptual-weight <float>` (overrides INI `perceptualWeight`, clamped `0.0..=2.0`).
- **Python Backend**: Expose `"perceptualWeight"` in `SETTING_KEYS` in `src/generator_backend.py`.
- **Per-Pixel Weight Map**:
  - `e_norm = clamp(grad_mag / 12.0, 0.0, 1.0)`
  - `c_norm = clamp(mean_4neighbor_oklab_dist / 15.0, 0.0, 1.0)`
  - `saliency = clamp(0.65 * e_norm + 0.35 * c_norm, 0.0, 1.0)`
  - `raw_weight = 1.0 + perceptual_weight * 2.5 * saliency`
  - Normalized over opaque target pixels (`target_alpha >= 128`) so `mean(pixel_weight) == 1.0`, preserving calibration of the transparent-spill penalty (`420.0`).
- **Acceptance**:
  - `perceptualWeight = 0.0` yields `pixel_weight == 1.0` everywhere and identical behavior to baseline.
  - GPU overhead `< 2%`.
  - Objective A/B benchmark demonstrates improved edge sharpness (edge-region PSNR / DeltaE) without regressing global reconstruction quality.
