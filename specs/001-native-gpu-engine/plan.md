# Implementation Plan: Native GPU Engine (`forza-painter-turbo.exe`)

**Branch**: `001-native-gpu-engine` | **Date**: 2026-12-04 | **Spec**: [spec.md](spec.md)

## Summary
Build a standalone Rust + OpenCL C native GPU generator (`engine/` -> `bin/forza-painter-turbo.exe`) that eliminates single-threaded CPU bottlenecks via 100% GPU-resident Philox sampling, GPU error-grid CDF importance sampling, parallel GPU hill-climbing, and spatially disjoint Top-K multi-shape batching, while remaining drop-in compatible with `forza-painter-fh6-main`.

## Technical Context
- **Language/Version**: Rust 1.100.1 (`x86_64-pc-windows-msvc`), OpenCL 1.2 C kernels embedded via `include_str!()`, Python 3.11+ for host UI & tests
- **Primary Dependencies**: `image` (PNG/JPG/BMP), `serde` / `serde_json`, dynamic Win32 `OpenCL.dll` FFI; Python (`pillow`, `opencv-python`, `numpy`, `psutil`, `pywin32`, `pytest`)
- **Target Platform**: Windows x86_64 (RTX 4080 SUPER Ada Lovelace verified; portable across OpenCL GPUs)
- **Performance Goals**: 10x–30x faster generation on RTX 4080 SUPER vs `forza-painter-geometrize-go.exe` at 1800–2500 layers with equal or better perceptual quality
- **Constraints**: Zero external GPU SDK at build/runtime, Windows TDR safety (`< 50 ms` per kernel launch), exact FH6 ellipse axis/rotation parity, immutable `-resume` prefix

## Project Structure
- `engine/` — Rust crate + embedded `engine/kernels/*.cl`
- `bin/forza-painter-turbo.exe` — compiled standalone binary
- `src/` — backend/UI/i18n/workflow integration
- `tests/` — unit, contract, and benchmark scripts
