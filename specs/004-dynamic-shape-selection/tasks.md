# Tasks: 004-dynamic-shape-selection

- [x] Create Spec Kit artifacts (`spec.md`, `plan.md`, `tasks.md`)
- [x] Update OpenCL kernels (`common.cl`, `eval_candidates.cl`, `hill_climb.cl`, `rasterize.cl`)
- [x] Update Rust engine (`cli.rs`, `ini.rs`, `gpu_engine.rs`, `main.rs`) and rebuild `bin/forza-painter-turbo.exe`
- [x] Update Python geometry, preview renderers, Region Painter, WebUI, and FH6 import tests
- [x] Verify Gate 1 (parity), Gate 2 (benchmark), Gate 3 (`cargo test`, `pytest`), and `graphify update .`

## Verified Gate Results

- `cargo test`: 11 passed, 0 failed
- `pytest -q`: 240 passed, 0 failed
- Gate 2 Benchmark (`300 layers`, `c. balanced - good quality and speed.ini`):
  - `logo`: `ellipses` 1.17s / 28.13 dB / DeltaE 1.24 → `dynamic` 1.13s (-3.4%) / 28.34 dB (+0.21 dB) / DeltaE 1.21 (`rect=53, ell=247`)
  - `scene`: `ellipses` 1.19s / 25.13 dB / DeltaE 6.44 → `dynamic` 1.19s (0.0%) / 25.24 dB (+0.11 dB) / DeltaE 6.26 (`rect=34, ell=266`)
  - `sprite`: `ellipses` 0.80s / 34.34 dB / DeltaE 0.17 → `dynamic` 0.82s (+2.5%) / 34.37 dB (+0.03 dB) / DeltaE 0.16 (`rect=16, ell=284`)
