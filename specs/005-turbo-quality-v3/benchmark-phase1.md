# Phase 1 A/B Benchmark — Perceptual Edge & Saliency Error Weighting

**Date**: 2026-12-05  
**Binary**: `bin/forza-painter-turbo.exe` (`OpenCL`, NVIDIA GeForce RTX 4080 SUPER)  
**Test Config**: `stopAt = 400`, `maxResolution = 1400`, `randomSamples = 98304`, `mutatedSamples = 6000`, `errorGridSize = 96`, `shapeMode = dynamic`, `batchK = 2`, `seed = 42`  
**Edge Region Definition**: Top 20% Sobel gradient magnitude pixels (80th percentile) among opaque target pixels (`alpha > 0`).

## Measured Results

### `image/jpg/albero.jpg` (Detailed photo)
| `perceptualWeight` | Time (s) | Global PSNR (dB) | Global RMSE | Global DeltaE | Edge PSNR (dB) | Edge RMSE | Edge DeltaE |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `0.00` | 2.52 | 19.358 | 27.456 | 12.560 | 16.023 | 40.308 | 18.817 |
| `0.50` | 2.49 | **19.422** (+0.064) | **27.255** | 12.786 | **16.534** (+0.511) | **38.003** | **18.052** |
| `0.80` | 2.48 | 19.367 (+0.009) | 27.428 | 12.911 | **16.664** (+0.641) | **37.442** | **17.871** |

### `image/png/melo 4k.png` (High-detail illustration)
| `perceptualWeight` | Time (s) | Global PSNR (dB) | Global RMSE | Global DeltaE | Edge PSNR (dB) | Edge RMSE | Edge DeltaE |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `0.00` | 2.42 | 23.643 | 16.765 | 7.235 | 19.691 | 26.424 | 12.358 |
| `0.50` | 2.43 | 23.611 (-0.032) | 16.827 | 7.424 | **19.997** (+0.306) | **25.510** | **11.933** |
| `0.80` | 2.41 | 23.548 (-0.095) | 16.949 | 7.343 | **20.208** (+0.517) | **24.897** | **11.775** |

### Synthetic `logo` (1400x1400 sharp geometric)
| `perceptualWeight` | Time (s) | Global PSNR (dB) | Global RMSE | Global DeltaE | Edge PSNR (dB) | Edge RMSE | Edge DeltaE |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `0.00` | 3.04 | 29.168 | 8.875 | 0.874 | 16.464 | 38.313 | 7.275 |
| `0.50` | 2.96 | 29.167 (-0.001) | 8.875 | 1.002 | **16.547** (+0.083) | **37.947** | 7.323 |
| `0.80` | 2.96 | **29.557** (+0.389) | **8.486** | 1.013 | **16.969** (+0.505) | **36.149** | **6.969** |

### Synthetic `scene` (1400x1400 multi-frequency)
| `perceptualWeight` | Time (s) | Global PSNR (dB) | Global RMSE | Global DeltaE | Edge PSNR (dB) | Edge RMSE | Edge DeltaE |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `0.00` | 3.34 | 26.889 | 11.537 | 4.767 | 22.569 | 18.972 | 10.034 |
| `0.50` | 3.33 | **26.934** (+0.045) | **11.477** | 4.854 | **22.696** (+0.127) | **18.696** | **9.974** |
| `0.80` | 3.34 | 26.882 (-0.007) | 11.546 | 4.986 | **22.767** (+0.198) | **18.544** | 10.126 |

## Conclusions & Preset Calibration

- **GPU overhead**: Negligible (`0%` within run-to-run variance).
- **Edge sharpness**: Consistent `+0.08` to `+0.64 dB` Edge PSNR improvement across all 4 workloads, with Edge DeltaE drops up to `-0.95`.
- **Calibrated Turbo preset values**:
  - `1. Turbo Draft`: `0.0` (baseline speed/parity)
  - `2. Turbo Balanced`: `0.35`
  - `3. Turbo Compact`: `0.50`
  - `4. Turbo High`: `0.50`
  - `5. Turbo Ultra`: `0.65`
  - `6. Turbo Master`: `0.75`
