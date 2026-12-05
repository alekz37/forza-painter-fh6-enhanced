"""Benchmark harness comparing legacy and turbo geometry generators.

Generates deterministic synthetic test images (sharp geometric logo, complex
multi-frequency scene, transparent alpha sprite), runs one or more generator
executables, and reports wall-clock time, ms/layer, RMSE, PSNR, and mean Lab
DeltaE against the target image.
"""

from __future__ import annotations

import argparse
import json
import math
import subprocess
import sys
import tempfile
import time
from pathlib import Path

import cv2
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "src"
if str(SRC) not in sys.path:
    sys.path.insert(0, str(SRC))

from geometry_json import load_normalized_geometry  # noqa: E402
from region_painter.ini_manager import modify_ini  # noqa: E402


def make_logo_image(size: int = 1400) -> np.ndarray:
    """Create a deterministic high-contrast geometric logo (BGRA, opaque)."""
    img = np.zeros((size, size, 4), dtype=np.uint8)
    img[:, :, 3] = 255
    # Vertical twilight background gradient
    y_grad = np.linspace(0.0, 1.0, size, dtype=np.float32)[:, None]
    img[:, :, 0] = np.clip(45 + 90 * (1.0 - y_grad), 0, 255).astype(np.uint8)
    img[:, :, 1] = np.clip(22 + 35 * y_grad, 0, 255).astype(np.uint8)
    img[:, :, 2] = np.clip(20 + 60 * y_grad, 0, 255).astype(np.uint8)

    cx, cy = size // 2, size // 2
    cv2.circle(img, (cx, cy), int(size * 0.36), (25, 195, 245, 255), thickness=-1)
    cv2.circle(img, (cx, cy), int(size * 0.28), (35, 30, 32, 255), thickness=-1)
    cv2.ellipse(
        img, (cx, cy), (int(size * 0.32), int(size * 0.11)),
        -28, 0, 360, (240, 240, 245, 255), thickness=-1,
    )
    cv2.ellipse(
        img, (cx, cy), (int(size * 0.27), int(size * 0.08)),
        -28, 0, 360, (60, 75, 235, 255), thickness=-1,
    )
    # Sharp diagonal accent stripes
    for idx in range(-2, 3):
        off = idx * int(size * 0.065)
        pts = np.array([
            [int(size * 0.14), int(size * 0.82) + off],
            [int(size * 0.40), int(size * 0.64) + off],
            [int(size * 0.43), int(size * 0.67) + off],
            [int(size * 0.17), int(size * 0.85) + off],
        ], dtype=np.int32)
        cv2.fillConvexPoly(img, pts, (255, 210, 60, 255))
    return img


def make_scene_image(size: int = 1400) -> np.ndarray:
    """Create a deterministic multi-frequency complex scene (BGRA, opaque)."""
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    nx = xx / size
    ny = yy / size
    r = 128.0 + 70.0 * np.sin(nx * 9.0) * np.cos(ny * 7.0) + 45.0 * np.cos((nx + ny) * 23.0)
    g = 115.0 + 65.0 * np.cos(nx * 13.0 - ny * 5.0) + 40.0 * np.sin(nx * 31.0)
    b = 135.0 + 75.0 * np.sin(ny * 11.0) + 35.0 * np.cos((nx - ny) * 19.0)
    img = np.zeros((size, size, 4), dtype=np.uint8)
    img[:, :, 0] = np.clip(b, 0, 255).astype(np.uint8)
    img[:, :, 1] = np.clip(g, 0, 255).astype(np.uint8)
    img[:, :, 2] = np.clip(r, 0, 255).astype(np.uint8)
    img[:, :, 3] = 255

    rng = np.random.default_rng(42)
    for _ in range(45):
        cx = int(rng.integers(size // 10, size - size // 10))
        cy = int(rng.integers(size // 10, size - size // 10))
        rx = int(rng.integers(size // 40, size // 7))
        ry = int(rng.integers(size // 50, size // 9))
        ang = float(rng.uniform(0.0, 180.0))
        col = tuple(int(v) for v in rng.integers(20, 245, size=3)) + (255,)
        cv2.ellipse(img, (cx, cy), (rx, ry), ang, 0, 360, col, thickness=-1)
    return img


def make_sprite_image(size: int = 1024) -> np.ndarray:
    """Create a deterministic transparent-background sprite (BGRA)."""
    img = np.zeros((size, size, 4), dtype=np.uint8)
    cx, cy = size // 2, size // 2
    cv2.ellipse(
        img, (cx, cy), (int(size * 0.34), int(size * 0.24)),
        22, 0, 360, (45, 140, 255, 255), thickness=-1,
    )
    cv2.ellipse(
        img, (cx - int(size * 0.08), cy - int(size * 0.05)),
        (int(size * 0.16), int(size * 0.10)),
        -35, 0, 360, (235, 245, 255, 255), thickness=-1,
    )
    cv2.circle(
        img, (cx + int(size * 0.10), cy + int(size * 0.04)),
        int(size * 0.11), (80, 220, 140, 255), thickness=-1,
    )
    return img


def generate_benchmark_images(work_dir: Path) -> dict[str, Path]:
    work_dir.mkdir(parents=True, exist_ok=True)
    builders = {
        "logo": (make_logo_image, 1400),
        "scene": (make_scene_image, 1400),
        "sprite": (make_sprite_image, 1024),
    }
    paths: dict[str, Path] = {}
    for name, (fn, size) in builders.items():
        path = work_dir / f"bench_{name}.png"
        if not path.exists():
            cv2.imwrite(str(path), fn(size))
        paths[name] = path
    return paths


def render_geometry_rgba(json_path: Path, width: int, height: int) -> np.ndarray:
    """Render normalized geometry JSON into BGR uint8 using FH6 conventions."""
    payload = load_normalized_geometry(json_path)
    shapes = payload["shapes"]
    canvas = np.zeros((height, width, 3), dtype=np.float32)
    bg_color = shapes[0].get("color", [0, 0, 0, 0])
    if len(bg_color) == 4 and int(bg_color[3]) > 0:
        r, g, b, _a = [int(c) for c in bg_color]
        canvas[:, :] = (b, g, r)

    for shape in shapes[1:]:
        color = shape.get("color", [])
        if len(color) != 4 or int(color[3]) <= 0:
            continue
        r, g, b, a = [int(c) for c in color]
        stype = int(shape["type"])
        data = shape["data"]
        mask = np.zeros((height, width), dtype=np.uint8)
        if stype == 1:
            x, y, w, h = data[:4]
            x0, y0 = int(round(x - w / 2)), int(round(y - h / 2))
            x1, y1 = int(round(x + w / 2)), int(round(y + h / 2))
            cv2.rectangle(mask, (x0, y0), (x1, y1), 1, thickness=-1)
        elif stype == 2:
            x, y, w, h, rot_deg = data[:5]
            box = cv2.boxPoints(((float(x), float(y)), (float(w), float(h)), float(rot_deg)))
            cv2.fillPoly(mask, [np.rint(box).astype(np.int32)], 1)
        elif stype == 16:
            x, y, w, h, rot_deg = data[:5]
            cv2.ellipse(
                mask, (int(x), int(y)), (int(h), int(w)),
                -90 + rot_deg, 0.0, 360.0, 1, thickness=-1,
            )
        else:
            continue
        where = mask > 0
        if not np.any(where):
            continue
        if a >= 255:
            canvas[where] = (b, g, r)
        else:
            alpha = a / 255.0
            canvas[where] = (1.0 - alpha) * canvas[where] + alpha * np.array([b, g, r], dtype=np.float32)
    return np.clip(np.rint(canvas), 0, 255).astype(np.uint8)


def compute_quality_metrics(target_bgra: np.ndarray, rendered_bgr: np.ndarray) -> dict[str, float]:
    """Compute RMSE, PSNR, and mean CIE76 Lab DeltaE over non-transparent pixels."""
    alpha_mask = target_bgra[:, :, 3] > 0
    if not np.any(alpha_mask):
        return {"rmse": 0.0, "psnr": 100.0, "delta_e": 0.0}

    t_bgr = target_bgra[:, :, :3]
    diff = rendered_bgr[alpha_mask].astype(np.float64) - t_bgr[alpha_mask].astype(np.float64)
    mse = float(np.mean(diff * diff))
    rmse = math.sqrt(mse)
    psnr = 100.0 if mse <= 1e-12 else 20.0 * math.log10(255.0 / rmse)

    t_lab = cv2.cvtColor(t_bgr, cv2.COLOR_BGR2Lab).astype(np.float32)
    r_lab = cv2.cvtColor(rendered_bgr, cv2.COLOR_BGR2Lab).astype(np.float32)
    # OpenCV Lab: L in [0..255] (scaled *255/100), a/b shifted +128
    d_l = (r_lab[alpha_mask, 0] - t_lab[alpha_mask, 0]) * (100.0 / 255.0)
    d_a = r_lab[alpha_mask, 1] - t_lab[alpha_mask, 1]
    d_b = r_lab[alpha_mask, 2] - t_lab[alpha_mask, 2]
    delta_e = float(np.mean(np.sqrt(d_l * d_l + d_a * d_a + d_b * d_b)))
    return {"rmse": rmse, "psnr": psnr, "delta_e": delta_e}


def run_benchmark(
    exe_path: Path,
    image_path: Path,
    settings_path: Path,
    work_dir: Path,
    *,
    layers: int | None = None,
    extra_args: list[str] | None = None,
    seed: int = 12345,
) -> dict:
    run_dir = work_dir / f"run_{exe_path.stem}_{image_path.stem}"
    run_dir.mkdir(parents=True, exist_ok=True)
    ini_path = run_dir / "bench.ini"
    if layers is not None:
        modify_ini(settings_path, ini_path, stop_at=layers, save_at=[layers])
    else:
        ini_path.write_text(settings_path.read_text(encoding="utf-8"), encoding="utf-8")

    out_prefix = run_dir / "output"
    json_path = out_prefix.with_suffix(".json")
    if json_path.exists():
        json_path.unlink()
    preview_path = run_dir / "preview.png"

    cmd = [
        str(exe_path),
        str(image_path),
        "-settings", str(ini_path),
        "-output", str(out_prefix),
        "-preview", str(preview_path),
        "-seed", str(seed),
    ]
    if extra_args:
        cmd.extend(extra_args)

    t0 = time.perf_counter()
    proc = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace")
    elapsed = time.perf_counter() - t0
    if proc.returncode != 0 or not json_path.is_file():
        raise RuntimeError(
            f"Generator failed ({proc.returncode}): {' '.join(cmd)}\nSTDOUT:\n{proc.stdout}\nSTDERR:\n{proc.stderr}"
        )

    target_bgra = cv2.imread(str(image_path), cv2.IMREAD_UNCHANGED)
    if target_bgra.shape[2] == 3:
        alpha = np.full(target_bgra.shape[:2] + (1,), 255, dtype=np.uint8)
        target_bgra = np.concatenate([target_bgra, alpha], axis=2)

    payload = load_normalized_geometry(json_path)
    bg_w, bg_h = [int(v) for v in payload["shapes"][0]["data"][2:4]]
    if (bg_w, bg_h) != (target_bgra.shape[1], target_bgra.shape[0]):
        target_bgra = cv2.resize(target_bgra, (bg_w, bg_h), interpolation=cv2.INTER_AREA)

    rendered_bgr = render_geometry_rgba(json_path, bg_w, bg_h)
    metrics = compute_quality_metrics(target_bgra, rendered_bgr)
    drawable = max(0, len(payload["shapes"]) - 1)
    return {
        "exe": exe_path.name,
        "image": image_path.stem,
        "resolution": f"{bg_w}x{bg_h}",
        "layers": drawable,
        "elapsed_s": elapsed,
        "ms_per_layer": (elapsed * 1000.0) / max(1, drawable),
        **metrics,
    }


def main():
    parser = argparse.ArgumentParser(description="Benchmark Forza Painter generators.")
    parser.add_argument("--exe", action="append", required=True, help="Generator executable path(s)")
    parser.add_argument("--settings", default=str(ROOT / "config" / "settings" / "c. balanced - good quality and speed.ini"))
    parser.add_argument("--layers", type=int, default=None, help="Override stopAt layer count")
    parser.add_argument("--images", nargs="*", default=["logo", "scene", "sprite"], choices=["logo", "scene", "sprite"])
    parser.add_argument("--work-dir", default=None)
    parser.add_argument("--extra", default="", help="Extra CLI args string passed to generator")
    args = parser.parse_args()

    extra_args = args.extra.split() if args.extra else []
    tmp_ctx = None
    if args.work_dir:
        work_dir = Path(args.work_dir)
    else:
        tmp_ctx = tempfile.TemporaryDirectory(prefix="fp_bench_")
        work_dir = Path(tmp_ctx.name)

    try:
        images = generate_benchmark_images(work_dir)
        settings_path = Path(args.settings)
        rows = []
        for exe in args.exe:
            exe_path = Path(exe)
            for name in args.images:
                res = run_benchmark(
                    exe_path,
                    images[name],
                    settings_path,
                    work_dir,
                    layers=args.layers,
                    extra_args=extra_args,
                )
                rows.append(res)
                print(
                    f"{res['exe']} | {res['image']} ({res['resolution']}) | "
                    f"{res['layers']} layers | {res['elapsed_s']:.2f}s ({res['ms_per_layer']:.2f} ms/layer) | "
                    f"PSNR={res['psnr']:.2f} dB | RMSE={res['rmse']:.2f} | DeltaE={res['delta_e']:.2f}",
                    flush=True,
                )
        print(json.dumps(rows, indent=2))
    finally:
        if tmp_ctx is not None:
            tmp_ctx.cleanup()


if __name__ == "__main__":
    main()
