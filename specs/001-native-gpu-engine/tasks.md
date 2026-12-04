# Tasks: Native GPU Engine (`forza-painter-turbo.exe`)

## Phase 0: Setup & Benchmark Baseline
- [x] T001 Fill `.specify/memory/constitution.md` and create `specs/001-native-gpu-engine/{spec.md,plan.md,tasks.md}`
- [x] T002 Setup Python `.venv` with `requirements.txt`, `requirements-preview.txt`, and `pytest`
- [x] T003 Create `tests/benchmarks/bench_generators.py` and record legacy baseline on RTX 4080 SUPER

## Phase 1: Rust Scaffold, Dynamic OpenCL Loader & Gate 1
- [x] T004 Create `engine/Cargo.toml` and core modules (`cli.rs`, `ini.rs`, `json_io.rs`, `image_io.rs`)
- [x] T005 Implement dynamic Win32 `OpenCL.dll` FFI & device selector in `engine/src/opencl_ffi.rs`
- [x] T006 Implement `engine/kernels/common.cl` & `engine/kernels/rasterize.cl` (exact FH6 rotated ellipse)
- [x] T007 Build `bin/forza-painter-turbo.exe` and pass Gate 1 rasterization parity vs `cv2.ellipse`

## Phase 2: Single-Shape 100% GPU Engine (`K = 1`) & Gate 2
- [x] T008 Implement `engine/kernels/eval_candidates.cl` (Philox/PCG32 RNG + work-group optimal color + Oklab/DeltaE)
- [x] T009 Implement `engine/kernels/hill_climb.cl` and full generation loop in `gpu_engine.rs` / `main.rs`
- [x] T010 Pass Gate 2 single-shape (`-batch-k 1`) parity benchmark at 500 layers vs legacy

## Phase 3: Error-Weighted Importance Sampling & Gate 3
- [x] T011 Implement `engine/kernels/error_grid.cl` (grid + dirty bbox update + CDF prefix sum)
- [x] T012 Wire importance sampling (`80%` CDF / `20%` uniform) in `eval_candidates.cl` and pass Gate 3

## Phase 4: Multi-Shape Spatial Non-Overlapping Batching (`Top-K`) & Gate 4
- [x] T013 Implement GPU chunk reduction + `eval_exact_batch` + `engine/src/batch_select.rs` (expanded bbox overlap guard + exact `saveAt`)
- [x] T014 Update `hill_climb.cl` & `rasterize.cl` for parallel K-shape refinement/commit and pass Gate 4 benchmark

## Phase 5: App Integration, Contract Tests & Graphify
- [x] T015 Update `src/generator_backend.py`, `src/ui_preferences.py`, `src/i18n.py`, `src/app.py`
- [x] T016 Add `tests/test_turbo_engine_contract.py` and run `cargo test` + `pytest`
- [x] T017 Verify `scripts/make_exe_release.ps1` includes `bin/` and run `graphify update .`
