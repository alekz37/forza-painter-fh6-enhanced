# Forza Painter FH6 Constitution

## Core Principles

### I. Drop-In Compatibility
Every new generator engine MUST remain CLI-, INI-, JSON-, and stdout-log-compatible with `forza-painter-geometrize-go.exe`, `src/geometry_json.py`, `src/generator_backend.py`, `src/region_painter/workflow.py`, and `src/app.py`. Existing `-resume` workflows and Forza Horizon 6 rotated-ellipse rasterization conventions (`cv2.ellipse` with `(-90 + rot_deg)` and `(h, w)` axes) are non-negotiable invariants.

### II. Non-Destructive Legacy Fallback
`bin/forza-painter-geometrize-go.exe` MUST remain untouched as the legacy fallback engine. UI selection defaults gracefully to `legacy` if `bin/forza-painter-turbo.exe` is absent, and all existing tests must continue passing without modification to legacy assertions.

### III. Objective Benchmarks & Gated Progression
Every performance claim MUST be backed by reproducible benchmarks (`tests/benchmarks/bench_generators.py`) measuring wall-clock time, `ms/layer`, `PSNR`, `RMSE`, and perceptual `DeltaE` against the legacy generator on the same hardware. Progression follows hard gates: Gate 1 (rasterization parity), Gate 2 (single-shape quality parity), Gate 3 (importance sampling), Gate 4 (Top-K spatial batching speedup & quality).

### IV. Test-First & Contract Verification
Rust unit tests (`cargo test`) and Python contract tests (`pytest`) MUST verify CLI argument parsing, INI handling, JSON schema validity, rotated-ellipse pixel parity, `-resume` prefix immutability, and stdout ETA log lines.

### V. Standalone Portability & TDR Safety
Native binaries MUST load `OpenCL.dll` dynamically at runtime with zero build-time GPU SDK dependencies, compile to a single portable `.exe` with embedded `.cl` kernels, and chunk GPU dispatches under `< 50 ms` per enqueue to prevent Windows TDR resets.

## Development Workflow
- Follow GitHub Spec Kit artifacts in `specs/<feature>/` (`spec.md`, `plan.md`, `tasks.md`).
- Keep `graphify-out/` synchronized with `graphify update .` after structural changes.

**Version**: 1.0.0 | **Ratified**: 2026-12-04 | **Last Amended**: 2026-12-04
