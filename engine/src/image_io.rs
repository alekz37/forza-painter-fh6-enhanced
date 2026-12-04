use crate::json_io::replace_file_with_retry;
use image::imageops::FilterType;
use image::{DynamicImage, GenericImageView, ImageBuffer, Rgba, RgbaImage};
use std::fs;
use std::path::Path;

pub struct LoadedImage {
    pub width: u32,
    pub height: u32,
    pub rgba: Vec<u8>,
    pub has_transparency: bool,
    pub background_color: [u8; 4],
}

pub fn load_target_image(path: &Path, max_resolution: u32) -> Result<LoadedImage, String> {
    let img = image::open(path)
        .map_err(|e| format!("failed to open image {}: {e}", path.display()))?;
    let (orig_w, orig_h) = img.dimensions();
    let max_dim = orig_w.max(orig_h);

    let resized: DynamicImage = if max_resolution > 0 && max_dim > max_resolution {
        let ratio = max_resolution as f64 / max_dim as f64;
        let new_w = ((orig_w as f64 * ratio).round() as u32).max(1);
        let new_h = ((orig_h as f64 * ratio).round() as u32).max(1);
        img.resize_exact(new_w, new_h, FilterType::Lanczos3)
    } else {
        img
    };

    let rgba_img: RgbaImage = resized.to_rgba8();
    let (width, height) = rgba_img.dimensions();
    let rgba = rgba_img.into_raw();

    let mut has_transparency = false;
    let mut sum_r: u64 = 0;
    let mut sum_g: u64 = 0;
    let mut sum_b: u64 = 0;
    let mut count: u64 = 0;

    for px in rgba.chunks_exact(4) {
        if px[3] < 255 {
            has_transparency = true;
        }
        if px[3] > 0 {
            sum_r += px[0] as u64;
            sum_g += px[1] as u64;
            sum_b += px[2] as u64;
            count += 1;
        }
    }

    let background_color = if has_transparency || count == 0 {
        [0, 0, 0, 0]
    } else {
        [
            (sum_r / count).min(255) as u8,
            (sum_g / count).min(255) as u8,
            (sum_b / count).min(255) as u8,
            255,
        ]
    };

    Ok(LoadedImage {
        width,
        height,
        rgba,
        has_transparency,
        background_color,
    })
}

pub fn save_preview_png(
    path: &Path,
    width: u32,
    height: u32,
    canvas_rgb_f32: &[f32],
    target_rgba: &[u8],
    has_transparency: bool,
    max_preview_size: u32,
) -> Result<(), String> {
    if let Some(parent) = path.parent() {
        if !parent.as_os_str().is_empty() {
            fs::create_dir_all(parent)
                .map_err(|e| format!("failed to create preview dir {}: {e}", parent.display()))?;
        }
    }

    let mut out = vec![0u8; (width as usize) * (height as usize) * 4];
    for i in 0..(width as usize * height as usize) {
        let r = canvas_rgb_f32[i * 3].round().clamp(0.0, 255.0) as u8;
        let g = canvas_rgb_f32[i * 3 + 1].round().clamp(0.0, 255.0) as u8;
        let b = canvas_rgb_f32[i * 3 + 2].round().clamp(0.0, 255.0) as u8;
        let a = if has_transparency {
            target_rgba[i * 4 + 3]
        } else {
            255
        };
        out[i * 4] = r;
        out[i * 4 + 1] = g;
        out[i * 4 + 2] = b;
        out[i * 4 + 3] = a;
    }

    let img: RgbaImage = ImageBuffer::<Rgba<u8>, _>::from_raw(width, height, out)
        .ok_or_else(|| "invalid preview buffer size".to_string())?;
    let max_dim = width.max(height);
    let final_img = if max_preview_size > 0 && max_dim > max_preview_size {
        let ratio = max_preview_size as f64 / max_dim as f64;
        let pw = ((width as f64 * ratio).round() as u32).max(1);
        let ph = ((height as f64 * ratio).round() as u32).max(1);
        DynamicImage::ImageRgba8(img).resize_exact(pw, ph, FilterType::Triangle)
    } else {
        DynamicImage::ImageRgba8(img)
    };

    let tmp_name = format!(
        "{}.{}.tmp.png",
        path.file_stem()
            .and_then(|s| s.to_str())
            .unwrap_or("preview"),
        std::process::id()
    );
    let tmp_path = path.with_file_name(tmp_name);
    final_img
        .save_with_format(&tmp_path, image::ImageFormat::Png)
        .map_err(|e| format!("failed to write preview {}: {e}", tmp_path.display()))?;
    replace_file_with_retry(&tmp_path, path, 6, 20)
        .map_err(|e| format!("failed to rename preview {}: {e}", path.display()))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn repeated_preview_overwrites_succeed() {
        let dir = std::env::temp_dir().join("fp_turbo_preview_test");
        let _ = fs::create_dir_all(&dir);
        let p = dir.join("prev.png");
        let canvas = vec![128.0f32; 8 * 8 * 3];
        let rgba = vec![255u8; 8 * 8 * 4];
        for _ in 0..5 {
            save_preview_png(&p, 8, 8, &canvas, &rgba, false, 64).unwrap();
        }
        assert!(p.is_file());
        let _ = fs::remove_dir_all(&dir);
    }
}
