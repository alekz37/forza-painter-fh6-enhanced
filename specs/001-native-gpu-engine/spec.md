# Feature Specification: Native GPU Engine (`forza-painter-turbo.exe`)

**Feature Branch**: `001-native-gpu-engine`
**Created**: 2026-12-04
**Status**: In Progress

## User Scenarios & Testing

### User Story 1 - High-Speed Single-Image Generation on Discrete GPUs (Priority: P1)
A user selects an image and quality preset in `Generate JSON` (or invokes the CLI directly) on a discrete GPU such as an NVIDIA RTX 4080 SUPER and generates 500–3000 FH6 rotated-ellipse layers significantly faster than the legacy `forza-painter-geometrize-go.exe` while maintaining equivalent visual quality.

**Acceptance Scenarios**:
1. **Given** a 1400×1400 or 2000×2000 input image and a preset INI (`balanced` / `slow`), **When** `forza-painter-turbo.exe` runs, **Then** it selects the discrete GPU via OpenCL, keeps all candidate generation, evaluation, hill-climbing, and rasterization on GPU, and produces valid FH6 geometry JSON.
2. **Given** mid/detail layers where ellipses are small and spatially localized, **When** `batch-k` is enabled (`auto`), **Then** multiple spatially disjoint non-overlapping ellipses are refined and committed per step without seams or quality loss.

### User Story 2 - Drop-In Compatibility with App UI, ETA Logs, and Region Paint (Priority: P1)
The desktop UI (`src/app.py`) and `Region Paint` (`src/region_painter/workflow.py`) can select between `Turbo GPU (Native)` and `Legacy (Geometrize-Go)` without changing workflow behavior, ETA tracking, preview snapshots, or `-resume` shape preservation.

**Acceptance Scenarios**:
1. **Given** a `-resume` checkpoint JSON (including Region Paint pruned shapes), **When** `forza-painter-turbo.exe` runs up to `stopAt`, **Then** all resumed shapes remain intact in their original prefix order and exact `stopAt` count is reached.
2. **Given** `forza-painter-turbo.exe` is missing from `bin/`, **When** the app resolves the generator binary, **Then** it automatically falls back to `bin/forza-painter-geometrize-go.exe`.

### User Story 3 - Benchmarkable & Deterministically Reproducible Output (Priority: P2)
Developers can benchmark `forza-painter-turbo.exe` against `forza-painter-geometrize-go.exe` on identical images, INI profiles, and seeds.

## Functional Requirements
- **FR-001**: Implement a standalone Rust + OpenCL C binary `bin/forza-painter-turbo.exe` loading `OpenCL.dll` dynamically at runtime.
- **FR-002**: Match FH6 rotated ellipse rasterization (`cv2.ellipse` with `(-90 + rot_deg)` and `(h, w)` semi-axes) and `src/geometry_json.py` JSON schema.
- **FR-003**: Support all 18 INI keys (`maxResolution`, `maxPreviewSize`, `stopAt`, `saveAt`, `saveEvery`, `previewEvery`, `randomSamples`, `mutatedSamples`, `errorGridSize`, `forceOpaqueShapes`, `posterizeLevels`, `progressiveSampling*`, `preprocessMode`, `maxThreads`) and CLI flags (`-settings`, `-output`, `-preview`, `-resume`, `-seed`, `-backend`, `-batch-k`, `-importance-ratio`).
- **FR-004**: Implement GPU-resident Oklab/perceptual scoring, closed-form optimal color/alpha evaluation, GPU error-grid CDF importance sampling, and non-overlapping Top-K batching with parallel GPU hill-climb.
- **FR-005**: Expose engine selection (`turbo` / `legacy`) in `src/generator_backend.py`, `src/ui_preferences.py`, `src/i18n.py`, and `src/app.py`.

## Success Criteria
- **SC-001 (Gate 1)**: Rotated-ellipse GPU rasterization achieves > 99.0% pixel IoU and `< 3.0 / 255` mean pixel diff vs `cv2.ellipse`.
- **SC-002 (Gate 2)**: Single-shape mode (`-batch-k 1`) matches or beats legacy `PSNR` / `DeltaE` at 500 layers.
- **SC-003 (Gate 4)**: Auto batch mode achieves substantial speedup (`10×–30×` target on `1800–2500` layers at `1400×1400`/`2000×2000` on RTX 4080 SUPER) with `PSNR` / `DeltaE` within 2% of or better than legacy.
- **SC-004**: All `cargo test` and `pytest` tests pass.
