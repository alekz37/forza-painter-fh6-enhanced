# Implementation Plan: Turbo v0.2.0 Precision & Layer-Efficiency

**Branch**: `002-turbo-precision-quality` | **Date**: 2026-12-04 | **Spec**: [spec.md](spec.md)

## Technical Design
1. **Perceptual Energy (`engine/kernels/common.cl`)**: Introduce `perceptual_energy(a, b) = d + 0.025f * d * d` across `eval_candidates.cl`, `hill_climb.cl`, and `error_grid.cl`.
2. **Edge-Aligned Candidate Sampling (`rasterize.cl`, `eval_candidates.cl`, `gpu_engine.rs`)**: Add `compute_target_gradients` kernel computing 3x3 Sobel `grad_angle_deg` and `grad_mag` on `target_lab.x`; steer ~38% of candidates on edges along the edge tangent with 6 candidate alphas `{48, 96, 144, 192, 224, 255}`.
3. **Surgical Hill-Climb (`hill_climb.cl`, `gpu_engine.rs`)**: 6-round proportional decay (`[1.0, 0.55, 0.28, 0.14, 0.07, 0.035]`) across surgical mutation families (pos, size, one-edge-locked slide, rot/alpha, combined, and final-round Oklab RGB micro-polish).
4. **Quality-First Batching (`batch_select.rs`, `main.rs`)**: `rel_delta_threshold = 0.65`, `target_k = 8`, `hill_climb_pad = 48`, `warmup = (stop_at / 12).clamp(30, 80)`, candidate floor `16384`.
5. **Occlusion Culling (`rasterize.cl`, `gpu_engine.rs`, `main.rs`)**: Front-to-back `mark_visible_shapes` kernel triggered up to twice per fresh run (`60%` and `88%` progress, disabled when `-resume` is set) with `saved_checkpoints` tracking.
