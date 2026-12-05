# Feature Specification: Dynamic Shape Selection (Rotated Ellipse + Rotated Rectangle)

**Feature Branch**: `004-dynamic-shape-selection`  
**Status**: In Progress

## Summary

Extend `forza-painter-turbo` and the full Forza Painter FH6 pipeline (normalizer, previews, Region Painter, WebUI, FH6 importer, and benchmarks) to support dynamic per-layer selection between **Rotated Ellipse (`type = 16`)** and **Rotated Rectangle (`type = 2`)** as the default generation mode, with zero extra GPU passes and negligible runtime overhead (`±5%`).

## Mathematical & FH6 Contracts

- `type = 1`: Axis-aligned rectangle `[0, 0, W, H]` (background) or `[cx, cy, w, h]`.
- `type = 2`: Rotated rectangle `[cx, cy, full_w, full_h, rot_deg]` -> FH6 Square (`0x0065` / byte `101`), scale divisor `127.0`, rotation `360 - rot_deg`.
- `type = 16`: Rotated ellipse `[cx, cy, semi_w, semi_h, rot_deg]` -> FH6 Circle (`0x0066` / byte `102`), scale divisor `63.0`, rotation `360 - rot_deg`.
- Internal `GpuShape` keeps its 48-byte layout (`w`, `h` = half-extents for both `type = 2` and `type = 16`).

## Quality & Performance Gates

- **Gate 1 (Rasterization Parity)**: `-render-only` on mixed `type = 2` + `type = 16` shapes across angles `(0, 30, 45, 90, 135, 270)` matches OpenCV/Pillow at `PSNR > 45 dB`.
- **Gate 2 (Benchmark Speed & Quality)**: `dynamic` vs `ellipses` on `logo`, `scene`, and `sprite` within `±5%` wall-clock time, with clear PSNR / DeltaE gain on `logo` and no regression (`> 0.1 dB`) on `scene` / `sprite`.
- **Gate 3 (Full Suite & Contract)**: `cargo test`, `pytest`, `-resume` prefix immutability, occlusion culling, and FH6 importer parity all pass.
