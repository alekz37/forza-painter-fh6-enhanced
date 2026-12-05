// Common structs, RNG, color space, and FH6 rotated-ellipse math.

#ifndef M_PI_F
#define M_PI_F 3.14159265358979323846f
#endif

typedef struct __attribute__((aligned(16))) {
    int x;
    int y;
    int w;
    int h;
    int rot_deg;
    int shape_type; // 1 = rectangle, 2 = rotated rectangle, 4 = rotated triangle, 16 = rotated ellipse, 32 = half circle
    uchar r;
    uchar g;
    uchar b;
    uchar a;
    float delta;
    int bx0;
    int by0;
    int bx1;
    int by1;
} GpuShape;

inline uint pcg32_hash(uint state) {
    state = state * 747796405u + 2891336453u;
    uint word = ((state >> ((state >> 28u) + 4u)) ^ state) * 277803737u;
    return (word >> 22u) ^ word;
}

inline uint rng_next(uint *state) {
    *state = (*state) * 747796405u + 2891336453u;
    uint word = (((*state) >> (((*state) >> 28u) + 4u)) ^ (*state)) * 277803737u;
    return (word >> 22u) ^ word;
}

inline float rng_f01(uint *state) {
    return (float)(rng_next(state) & 0x00FFFFFFu) * (1.0f / 16777216.0f);
}

inline float srgb_to_linear_c(float u) {
    float x = u * (1.0f / 255.0f);
    return (x <= 0.04045f) ? (x * (1.0f / 12.92f)) : native_powr((x + 0.055f) * (1.0f / 1.055f), 2.4f);
}

inline float3 rgb255_to_oklab(float r, float g, float b) {
    float lr = srgb_to_linear_c(clamp(r, 0.0f, 255.0f));
    float lg = srgb_to_linear_c(clamp(g, 0.0f, 255.0f));
    float lb = srgb_to_linear_c(clamp(b, 0.0f, 255.0f));

    float l = 0.4122214708f * lr + 0.5363325363f * lg + 0.0514459929f * lb;
    float m = 0.2119034982f * lr + 0.6806995451f * lg + 0.1073969566f * lb;
    float s = 0.0883024619f * lr + 0.2817188376f * lg + 0.6299787005f * lb;

    float l_ = (l > 1e-12f) ? native_powr(l, 0.33333334f) : 0.0f;
    float m_ = (m > 1e-12f) ? native_powr(m, 0.33333334f) : 0.0f;
    float s_ = (s > 1e-12f) ? native_powr(s, 0.33333334f) : 0.0f;

    float L = 0.2104542553f * l_ + 0.7936177850f * m_ - 0.0040720468f * s_;
    float A = 1.9779984951f * l_ - 2.4285922050f * m_ + 0.4505937099f * s_;
    float B = 0.0259040371f * l_ + 0.7827717662f * m_ - 0.8086757660f * s_;
    return (float3)(L * 100.0f, A * 100.0f, B * 100.0f);
}

inline float oklab_dist(float3 a, float3 b) {
    float3 d = a - b;
    return native_sqrt(dot(d, d));
}

inline float perceptual_energy(float3 a, float3 b) {
    float d = oklab_dist(a, b);
    return d + 0.025f * d * d;
}

inline void ellipse_bbox_sc(
    int cx, int cy, int w, int h, float s, float c,
    int img_w, int img_h,
    int *bx0, int *by0, int *bx1, int *by1
) {
    float fw = (float)w;
    float fh = (float)h;
    int hx = (int)ceil(native_sqrt(fw * fw * c * c + fh * fh * s * s)) + 1;
    int hy = (int)ceil(native_sqrt(fw * fw * s * s + fh * fh * c * c)) + 1;
    *bx0 = max(0, cx - hx);
    *by0 = max(0, cy - hy);
    *bx1 = min(img_w - 1, cx + hx);
    *by1 = min(img_h - 1, cy + hy);
}

inline void ellipse_bbox(
    int cx, int cy, int w, int h, int rot_deg,
    int img_w, int img_h,
    int *bx0, int *by0, int *bx1, int *by1
) {
    float theta = (float)rot_deg * (M_PI_F / 180.0f);
    ellipse_bbox_sc(cx, cy, w, h, sin(theta), cos(theta), img_w, img_h, bx0, by0, bx1, by1);
}

inline bool inside_fh6_ellipse(
    int px, int py,
    int cx, int cy, float inv_w2, float inv_h2, float s, float c
) {
    float dx = (float)(px - cx);
    float dy = (float)(py - cy);
    float uw = dx * c + dy * s;
    float uh = dx * s - dy * c;
    return (uw * uw * inv_w2 + uh * uh * inv_h2) <= 1.0f;
}

inline void rotated_rect_bbox_sc(
    int cx, int cy, int hw, int hh, float s, float c,
    int img_w, int img_h,
    int *bx0, int *by0, int *bx1, int *by1
) {
    float fw = (float)hw;
    float fh = (float)hh;
    int hx = (int)ceil(fabs(fw * c) + fabs(fh * s)) + 1;
    int hy = (int)ceil(fabs(fw * s) + fabs(fh * c)) + 1;
    *bx0 = max(0, cx - hx);
    *by0 = max(0, cy - hy);
    *bx1 = min(img_w - 1, cx + hx);
    *by1 = min(img_h - 1, cy + hy);
}

inline void rotated_rect_bbox(
    int cx, int cy, int hw, int hh, int rot_deg,
    int img_w, int img_h,
    int *bx0, int *by0, int *bx1, int *by1
) {
    float theta = (float)rot_deg * (M_PI_F / 180.0f);
    rotated_rect_bbox_sc(cx, cy, hw, hh, sin(theta), cos(theta), img_w, img_h, bx0, by0, bx1, by1);
}

inline void shape_bbox_sc(
    int shape_type, int cx, int cy, int w, int h, float s, float c,
    int img_w, int img_h,
    int *bx0, int *by0, int *bx1, int *by1
) {
    if (shape_type == 2 || shape_type == 4 || shape_type == 32) {
        rotated_rect_bbox_sc(cx, cy, w, h, s, c, img_w, img_h, bx0, by0, bx1, by1);
    } else {
        ellipse_bbox_sc(cx, cy, w, h, s, c, img_w, img_h, bx0, by0, bx1, by1);
    }
}

inline void shape_bbox(
    int shape_type, int cx, int cy, int w, int h, int rot_deg,
    int img_w, int img_h,
    int *bx0, int *by0, int *bx1, int *by1
) {
    float theta = (float)rot_deg * (M_PI_F / 180.0f);
    shape_bbox_sc(shape_type, cx, cy, w, h, sin(theta), cos(theta), img_w, img_h, bx0, by0, bx1, by1);
}

inline bool inside_fh6_rotated_rect(
    int px, int py,
    int cx, int cy, float hw, float hh, float s, float c
) {
    float dx = (float)(px - cx);
    float dy = (float)(py - cy);
    float uw = dx * c + dy * s;
    float uh = dx * s - dy * c;
    return (fabs(uw) <= hw + 1e-4f) && (fabs(uh) <= hh + 1e-4f);
}

inline bool inside_fh6_rotated_triangle(
    int px, int py,
    int cx, int cy, float inv_hw, float inv_hh, float s, float c
) {
    float dx = (float)(px - cx);
    float dy = (float)(py - cy);
    float u = (dx * c + dy * s) * inv_hw;
    float v = (-dx * s + dy * c) * inv_hh;
    return (v >= -1.0f - 1e-4f) && (v <= 1.0f + 1e-4f) && (fabs(u) <= 0.5f * (v + 1.0f) + 1e-4f);
}

inline bool inside_fh6_half_circle(
    int px, int py,
    int cx, int cy, float inv_hw, float inv_hh, float s, float c
) {
    float dx = (float)(px - cx);
    float dy = (float)(py - cy);
    float u = (dx * c + dy * s) * inv_hw;
    float v = (-dx * s + dy * c) * inv_hh;
    if (v < -1.0f - 1e-4f || v > 1.0f + 1e-4f) return false;
    float t = 0.5f * (v + 1.0f);
    return (u * u + t * t) <= 1.0f + 1e-4f;
}

inline bool inside_fh6_shape(
    int shape_type,
    int px, int py,
    int cx, int cy, float w_param, float h_param, float s, float c
) {
    if (shape_type == 2) {
        return inside_fh6_rotated_rect(px, py, cx, cy, w_param, h_param, s, c);
    } else if (shape_type == 4) {
        return inside_fh6_rotated_triangle(px, py, cx, cy, w_param, h_param, s, c);
    } else if (shape_type == 32) {
        return inside_fh6_half_circle(px, py, cx, cy, w_param, h_param, s, c);
    }
    return inside_fh6_ellipse(px, py, cx, cy, w_param, h_param, s, c);
}

inline float quantize_channel(float val, int posterize_levels) {
    (void)posterize_levels;
    return round(clamp(val, 0.0f, 255.0f));
}
