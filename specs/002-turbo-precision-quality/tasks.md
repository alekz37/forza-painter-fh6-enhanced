# Tasks: Turbo v0.2.0 Precision & Layer-Efficiency

- [x] T001 Commit v0.1.0 milestone cleanly and ignore `engine/target/` & `graphify-out/cache/`
- [x] T002 Create Spec Kit docs `specs/002-turbo-precision-quality/{spec.md,plan.md,tasks.md}`
- [x] T003 Implement `perceptual_energy` in `common.cl`, `eval_candidates.cl`, `hill_climb.cl`, `error_grid.cl`
- [x] T004 Implement Sobel `compute_target_gradients` + 6-alpha edge-aligned sampling in `rasterize.cl` & `eval_candidates.cl`
- [x] T005 Implement 6-round surgical proportional hill-climb + Oklab RGB polish in `hill_climb.cl` & `gpu_engine.rs`
- [x] T006 Update `batch_select.rs` (`rel_delta_threshold=0.65`, `target_k=8`, `hill_climb_pad=48`) and `main.rs`
- [x] T007 Implement front-to-back `mark_visible_shapes` GPU occlusion culling & recycling (disabled under `-resume`)
- [x] T008 Build `bin/forza-painter-turbo.exe`, run `cargo test` & `pytest` (including `-resume` + occlusion tests)
- [x] T009 Benchmark v0.2.0 (300L, 500L, 1800L) vs v0.1.0 & Legacy, update Graphify, and commit v0.2.0
