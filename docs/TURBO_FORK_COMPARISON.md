# Forza Painter FH6 — Turbo GPU Fork: Comparison with the Original Project

This fork introduces **`forza-painter-turbo.exe`** (a native **Rust + OpenCL C** engine compiled into a single standalone executable with zero external SDK dependencies) while maintaining **100% compatibility** with the original project (`forza-painter-fh6`), `Region Paint`, Forza Horizon 6 import, and the legacy engine (`forza-painter-geometrize-go.exe`) always available as a fallback in the UI.

---

## 1. Architectural & Functional Comparison

| Area | Original Project (`Geometrize-Go`) | This Fork (`Turbo GPU v0.2.0`) | Practical Benefit for the User |
| --- | --- | --- | --- |
| **GPU Utilization** | Alternates single-threaded CPU (sampling + mutations) and GPU (scoring): the GPU sits **idle ~40–43% of the time** on a single image. | **100% VRAM-resident pipeline**: `PCG32` RNG, sampling, scoring, hill-climb reduction (`reduce_hc_winners`, zero PCIe round-trips between rounds), and union bounding-box rasterization all run entirely on the GPU. | Truly saturates discrete GPUs (e.g., RTX 4080 SUPER) with zero CPU idle gaps. |
| **Sampling Strategy** | Uniform random sampling across the entire canvas (requires `120k–350k` samples/layer). | **Error-Weighted Importance Sampling** (`80%` error-grid guided + GPU prefix-sum CDF, `20%` exploration) + **Sobel Edge-Aligned Sampling** (`50%` edge-aligned) + transparent contour protection (`trans_dist` + `bleed_transparent_rgb`). | Fewer wasted samples on already-solved backgrounds; crisp edges, clean PNG contours, and zero halos on transparent borders. |
| **Shape Optimization (Hill-Climb)** | Simultaneous random mutation across all axes. | **6-round proportional surgical hill-climb**: dedicated lanes for position-only, size-only, *one-edge-locked sliding*, rotation/alpha-only, combined mutation, and final **Oklab RGB micro-polish**. | Pixel-locked ellipses along edges and more accurate colors without sRGB halos. |
| **Single-Image Parallelism** | Strictly **1 layer at a time** (`K = 1`). | **Disjoint spatial batching (Top-K)**: accepts and refines up to `8` non-overlapping ellipses in parallel per step (with `hill_climb_pad = 48` enforced during hill-climb as well). | Drastically reduces sequential step count with no seams or tiling artifacts. |
| **Layer Budget Efficiency (3000 max FH6)** | No guaranteed recycling across all phases. | **Lossless atomic GPU Occlusion Culling** (at 60% and 88% on fresh runs): removes completely covered layers (`transmittance ≤ 0.4%`) and recycles slots into new detail. | Every layer counts; higher quality at the same layer count (or same quality with fewer layers). |
| **Quality Metric** | Standard `DeltaE`. | **Hybrid Oklab perceptual energy** (`d + 0.025·d²`) accelerated via `native_powr` SFU, **4-level alpha** coarse grid (`64..255`) with continuous `32..255` refinement and `alpha == 255` opaque fast-path. | Maximum GPU speed while preserving high color fidelity (`DeltaE`) and sharpness (`PSNR`). |
| **Windows Stability & Preview** | Unchanged. | **Retry/backoff on Windows file locks** (`os error 5`), **async preview PNG saving on a dedicated thread**, non-fatal preview on lock, and `< 50 ms` kernel chunking (anti-TDR). | Zero `Access is denied` crashes and zero GPU stalls during preview polling. |
| **UI Integration & Compatibility** | `forza-painter-geometrize-go.exe` engine only + legacy Tkinter UI. | **Liquid Glass UI** (`pywebview` + WebView2) with **In-Game Vinyl Preview Modal**, `GPU engine` selector (`Turbo GPU` / `Legacy`), consistent `-resume` support even on `< 768 px` images, and automatic fallback to Legacy engine. | Modern experience with interactive in-game preview and zero regressions on existing workflows. |

---

## 2. Real Benchmarks (NVIDIA GeForce RTX 4080 SUPER)

Measured with [`tests/benchmarks/bench_generators.py`](../tests/benchmarks/bench_generators.py) using the `c. balanced - good quality and speed.ini` profile (`1400×1400` for `logo`/`scene`, `1024×1024` transparent for `sprite`):

| Test / Image | Original (`Legacy`, 500 layers) | **Turbo v0.2.0 baseline (500L)** | **Turbo v0.2.0 optimized (500L)** | Gain vs Original (`Legacy`) |
| --- | --- | --- | --- | --- |
| **`bench_logo`** (`1400×1400`) | `70.36 s` · `28.04 dB` · `ΔE 2.46` | `2.26 s` · `29.21 dB` · `ΔE 0.87` | **`1.49 s` · `29.26 dB` · `ΔE 0.82`** | **47.2× faster**, **+1.22 dB PSNR**, **3.0× lower color error** |
| **`bench_scene`** (`1400×1400`) | `65.90 s` · `27.47 dB` · `ΔE 5.71` | `2.16 s` · `27.57 dB` · `ΔE 4.29` | **`1.51 s` · `27.48 dB` · `ΔE 4.30`** | **43.6× faster**, **+0.01 dB PSNR**, **25% lower color error** |
| **`bench_sprite`** (`1024×1024` alpha) | `43.19 s` · `32.84 dB` · `ΔE 0.50` | `1.97 s` · `34.57 dB` · `ΔE 0.18` | **`1.66 s` · `34.20 dB` · `ΔE 0.18`** *(1.42–1.50 s · 34.65 dB across seeds)* | **26.0× faster**, **+1.36 dB PSNR**, **2.8× lower color error** |

### Full `balanced` Preset (1800 layers at `1400×1400`)
- **`bench_logo` (1800 layers)**: **`4.46 s`** (`2.48 ms/layer`) — `PSNR = 29.99 dB`, `RMSE = 8.07`, `DeltaE = 0.34` (vs `6.53 s` in v0.2.0 baseline and ~4 minutes estimated on the original engine).
- **`bench_scene` (1800 layers)**: **`4.06 s`** (`2.25 ms/layer`) — `PSNR = 32.06 dB`, `RMSE = 6.36`, `DeltaE = 1.75` (vs `6.05 s` in v0.2.0 baseline).

---

## 3. Building & Testing the Fork

```powershell
# Test and build the native Rust + OpenCL engine
cargo test --manifest-path engine\Cargo.toml
cargo build --release --manifest-path engine\Cargo.toml
Copy-Item engine\target\release\forza-painter-turbo.exe bin\forza-painter-turbo.exe -Force

# Python contract test suite
.\.venv\Scripts\python.exe -m pytest tests/test_turbo_engine_contract.py -v
```
