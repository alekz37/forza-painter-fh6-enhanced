# Benchmark Comparison: Legacy vs Turbo v0.1.0 vs Turbo v0.2.0 (RTX 4080 SUPER)

Measured on `NVIDIA GeForce RTX 4080 SUPER` (`80` CU, `16375 MB` VRAM) with `c. balanced - good quality and speed.ini` (`maxResolution=1400`, `randomSamples=120000`, `mutatedSamples=5000`).

## 300-Layer & 500-Layer Comparison

| Engine / Version | Image | Layers | Elapsed | ms / layer | Speedup vs Legacy 500L | PSNR (dB) | RMSE | Mean DeltaE |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Legacy (`geometrize-go`) | `bench_logo` | 500 | `70.36 s` | `140.72` | 1.0x | `28.04` | `10.11` | `2.46` |
| Turbo v0.1.0 | `bench_logo` | 500 | `1.21 s` | `2.43` | 58.0x | `28.80` | `9.26` | `0.86` |
| Turbo v0.2.0 (300L) | `bench_logo` | 300 | `1.55 s` | `5.18` | 45.4x | `27.67` | `10.54` | `1.40` |
| Turbo v0.2.0 (500L) | `bench_logo` | 500 | `2.26 s` | `4.52` | 31.1x | `29.21` | `8.83` | `0.87` |
| **Turbo v0.2.0 opt (500L)** | `bench_logo` | 500 | **`1.49 s`** | `2.99` | **47.2x** | **`29.26`** | **`8.78`** | **`0.82`** |
| Legacy (`geometrize-go`) | `bench_scene` | 500 | `65.90 s` | `131.80` | 1.0x | `27.47` | `10.79` | `5.71` |
| Turbo v0.1.0 | `bench_scene` | 500 | `1.21 s` | `2.42` | 54.4x | `27.01` | `11.38` | `4.57` |
| Turbo v0.2.0 (300L) | `bench_scene` | 300 | `1.56 s` | `5.21` | 42.2x | `25.31` | `13.84` | `6.29` |
| Turbo v0.2.0 (500L) | `bench_scene` | 500 | `2.16 s` | `4.32` | 30.5x | `27.57` | `10.67` | `4.29` |
| **Turbo v0.2.0 opt (500L)** | `bench_scene` | 500 | **`1.51 s`** | `3.02` | **43.6x** | **`27.48`** | **`10.78`** | **`4.30`** |
| Legacy (`geometrize-go`) | `bench_sprite` | 500 | `43.19 s` | `86.37` | 1.0x | `32.84` | `5.82` | `0.50` |
| Turbo v0.1.0 | `bench_sprite` | 500 | `1.09 s` | `2.18` | 39.6x | `34.70` | `4.70` | `0.17` |
| Turbo v0.2.0 (300L) | `bench_sprite` | 300 | `1.40 s` | `4.66` | 30.8x | `34.15` | `5.00` | `0.18` |
| Turbo v0.2.0 (500L) | `bench_sprite` | 500 | `1.97 s` | `3.94` | 21.9x | `34.57` | `4.76` | `0.18` |
| **Turbo v0.2.0 opt (500L)** | `bench_sprite` | 500 | **`1.66 s`** | `3.33` | **26.0x** | **`34.20`** | **`4.97`** | **`0.18`** |

## Full `balanced` Preset (1800 Layers)

| Engine / Version | Image | Layers | Elapsed | ms / layer | PSNR (dB) | RMSE | Mean DeltaE |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Turbo v0.1.0 | `bench_logo` | 1800 | `3.58 s` | `1.99` | `30.16` | `7.92` | `0.35` |
| Turbo v0.2.0 | `bench_logo` | 1800 | `6.53 s` | `3.63` | `29.92` | `8.13` | `0.35` |
| **Turbo v0.2.0 opt** | `bench_logo` | 1800 | **`4.46 s`** | `2.48` | **`29.99`** | **`8.07`** | **`0.34`** |
| Turbo v0.1.0 | `bench_scene` | 1800 | `3.59 s` | `2.00` | `31.82` | `6.54` | `1.81` |
| Turbo v0.2.0 | `bench_scene` | 1800 | `6.05 s` | `3.36` | `32.00` | `6.40` | `1.77` |
| **Turbo v0.2.0 opt** | `bench_scene` | 1800 | **`4.06 s`** | `2.25` | **`32.06`** | **`6.36`** | **`1.75`** |
