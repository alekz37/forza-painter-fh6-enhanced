# Tasks: 005-turbo-quality-v3

## Phase 1 — Perceptual Edge & Saliency Error Weighting
- [x] Create Spec Kit artifacts (`spec.md`, `plan.md`, `tasks.md`)
- [x] Update OpenCL kernels (`rasterize.cl`, `error_grid.cl`, `eval_candidates.cl`, `hill_climb.cl`) with `pixel_weight` computation, mean-normalization, and weighted scoring
- [x] Update Rust engine (`gpu_engine.rs`, `ini.rs`, `cli.rs`, `main.rs`) and `src/generator_backend.py`
- [x] Build release binary (`bin/forza-painter-turbo.exe`) and run `cargo test` + `pytest`
- [x] Add `-perceptual-weight` / `perceptualWeight` contract test in `tests/test_turbo_engine_contract.py`
- [x] Run A/B benchmark (`perceptualWeight` `0.0` vs `0.5` vs `0.8`) and document results in `benchmark-phase1.md`
- [x] Calibrate `perceptualWeight` in `config/settings/turbo/*.ini` presets if A/B benchmark confirms gains, re-run `pytest`, and update `graphify-out/`

## Phase 2 — Contribution-Threshold Occlusion Pruning & Refinement
- [ ] Design & implement `compute_layer_visibility` transmittance/contribution kernel in `rasterize.cl`
- [ ] Add `prunePasses` / `pruneThreshold` INI & CLI flags with strict `index >= resume_prefix_len` guard
- [ ] Implement post-prune greedy refill and optional coordinate-descent refinement pass (`Turbo Master`)
- [ ] Verify `-resume` prefix immutability, `cargo test`, `pytest`, and A/B benchmark at 2950-layer cap

## Phase 3 — Additional FH6 Primitives
- [x] **3A**: Verify FH6 `Triangle` & `Half Circle` geometry/pivot/scale divisors against `FH6 Shape Library Data.csv`
- [x] **3A**: Implement OpenCL + Rust + Python/WebUI preview + FH6 importer support with Gate 1 parity tests (`IoU >= 0.93`, `PSNR > 25 dB` against FH6 meshes)
- [ ] **3B**: Calibrate `Vinyls/Gradient_Shapes/` falloff and implement spatially varying alpha solver/rasterizer
