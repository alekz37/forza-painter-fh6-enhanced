# Feature Specification: Turbo v0.2.0 Precision & Layer-Efficiency Upgrades

**Feature Branch**: `002-turbo-precision-quality`
**Created**: 2026-12-04
**Status**: In Progress

## Goal
Increase visual fidelity (`PSNR` and perceptual `DeltaE`) **per layer** in `forza-painter-turbo.exe` so that fewer layers produce cleaner, sharper results while keeping generation speed >= 15x–35x faster than `forza-painter-geometrize-go.exe`.

## Functional Requirements
- **FR-001 (Hybrid Perceptual Energy)**: Combine Oklab `DeltaE` with a quadratic outlier penalty (`d + 0.025 * d * d`) so both smooth gradients and sharp edges converge cleanly.
- **FR-002 (Sobel Gradient Edge-Aligned Sampling)**: Precompute target Oklab-L Sobel gradient magnitude and orientation on GPU, aligning ~38% of candidate ellipses along detected edge tangents with elongated aspect ratios and 6-level alpha search.
- **FR-003 (Surgical Proportional Hill-Climb + Oklab Color Polish)**: Run 6 decaying coarse-to-fine GPU rounds with proportional step scaling and surgical mutation families (pos-only, size-only, one-edge-locked sliding, rot/alpha, combined, and final Oklab RGB micro-polish).
- **FR-004 (Quality-First Batching)**: Tighten `rel_delta_threshold` to `0.65`, set auto `target_k = 8`, raise macro warmup, and increase importance-sampled candidate floor to `16384`.
- **FR-005 (Lossless Occlusion Recycling)**: Detect and recycle fully occluded layers via front-to-back GPU transmittance traversal on fresh runs (`resume_path` absent, `stop_at >= 200`), keeping `-resume` prefixes strictly immutable.

## Success Criteria
- **SC-001**: `forza-painter-turbo.exe` v0.2.0 achieves higher `PSNR` and lower `DeltaE` than both Legacy and v0.1.0 at equal 500-layer counts across `bench_logo`, `bench_scene`, and `bench_sprite`.
- **SC-002**: 300–400 layers of Turbo v0.2.0 approach or surpass Legacy's 500-layer fidelity (`~27.5–28.0+ dB`), demonstrating genuine layer-budget savings.
- **SC-003**: Runtime stays >= 15x faster than Legacy on RTX 4080 SUPER, and all `cargo test` + `pytest` contract tests pass.
