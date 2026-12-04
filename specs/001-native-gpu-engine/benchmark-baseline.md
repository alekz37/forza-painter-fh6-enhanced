# Benchmark Results: Legacy vs Turbo GPU (RTX 4080 SUPER)

Measured on `NVIDIA GeForce RTX 4080 SUPER` (`80` CU, `16375 MB` VRAM) with `c. balanced - good quality and speed.ini` (`maxResolution=1400`, `randomSamples=120000`, `mutatedSamples=5000`).

## 500-Layer Comparison (Gates 2, 3, and 4)

| Engine / Mode | Image | Resolution | Layers | Elapsed | ms / layer | Speedup | PSNR (dB) | RMSE | Mean DeltaE |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `forza-painter-geometrize-go.exe` (Legacy) | `bench_logo` | `1400x1400` | 500 | `70.36 s` | `140.72` | 1.0x | `28.04` | `10.11` | `2.46` |
| `forza-painter-turbo.exe` (`-batch-k 1 -importance-ratio 0.0`) | `bench_logo` | `1400x1400` | 500 | `7.69 s` | `15.38` | 9.1x | `29.24` | `8.80` | `0.67` |
| `forza-painter-turbo.exe` (`-batch-k 1 -importance-ratio 0.8`) | `bench_logo` | `1400x1400` | 500 | `3.05 s` | `6.10` | 23.1x | `29.35` | `8.69` | `0.74` |
| `forza-painter-turbo.exe` (`-batch-k 0`, Auto Top-K) | `bench_logo` | `1400x1400` | 500 | `1.21 s` | `2.43` | **58.0x** | `28.80` | `9.26` | `0.86` |
| `forza-painter-geometrize-go.exe` (Legacy) | `bench_scene` | `1400x1400` | 500 | `65.90 s` | `131.80` | 1.0x | `27.47` | `10.79` | `5.71` |
| `forza-painter-turbo.exe` (`-batch-k 0`, Auto Top-K) | `bench_scene` | `1400x1400` | 500 | `1.21 s` | `2.42` | **54.4x** | `27.01` | `11.38` | `4.57` |
| `forza-painter-geometrize-go.exe` (Legacy) | `bench_sprite` | `1024x1024` | 500 | `43.19 s` | `86.37` | 1.0x | `32.84` | `5.82` | `0.50` |
| `forza-painter-turbo.exe` (`-batch-k 0`, Auto Top-K) | `bench_sprite` | `1024x1024` | 500 | `1.09 s` | `2.18` | **39.6x** | `34.70` | `4.70` | `0.17` |

## Full `balanced` Preset (1800 Layers) on Turbo

| Engine / Mode | Image | Resolution | Layers | Elapsed | ms / layer | PSNR (dB) | RMSE | Mean DeltaE |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `forza-painter-turbo.exe` (Auto Top-K) | `bench_logo` | `1400x1400` | 1800 | `3.58 s` | `1.99` | `30.16` | `7.92` | `0.35` |
| `forza-painter-turbo.exe` (Auto Top-K) | `bench_scene` | `1400x1400` | 1800 | `3.59 s` | `2.00` | `31.82` | `6.54` | `1.81` |
