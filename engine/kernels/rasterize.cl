// Batched rasterization & initial target/canvas setup kernels.

__kernel void init_target_and_canvas(
    __global const uchar *target_rgba,
    __global float *target_rgb,
    __global float3 *target_lab,
    __global uchar *target_alpha,
    __global float *canvas_rgb,
    __global float3 *canvas_lab,
    int total_pixels,
    float bg_r,
    float bg_g,
    float bg_b,
    float bg_a
) {
    int idx = get_global_id(0);
    if (idx >= total_pixels) return;

    float tr = (float)target_rgba[idx * 4 + 0];
    float tg = (float)target_rgba[idx * 4 + 1];
    float tb = (float)target_rgba[idx * 4 + 2];
    uchar ta = target_rgba[idx * 4 + 3];

    target_rgb[idx * 3 + 0] = tr;
    target_rgb[idx * 3 + 1] = tg;
    target_rgb[idx * 3 + 2] = tb;
    target_lab[idx] = rgb255_to_oklab(tr, tg, tb);
    target_alpha[idx] = ta;

    float alpha = bg_a * (1.0f / 255.0f);
    float cr = bg_r * alpha;
    float cg = bg_g * alpha;
    float cb = bg_b * alpha;
    canvas_rgb[idx * 3 + 0] = cr;
    canvas_rgb[idx * 3 + 1] = cg;
    canvas_rgb[idx * 3 + 2] = cb;
    canvas_lab[idx] = rgb255_to_oklab(cr, cg, cb);
}

__kernel void rasterize_shapes_region(
    __global float *canvas_rgb,
    __global float3 *canvas_lab,
    __global const GpuShape *shapes,
    int num_shapes,
    int img_w,
    int img_h
) {
    int px = get_global_id(0);
    int py = get_global_id(1);
    if (px >= img_w || py >= img_h) return;

    int idx = py * img_w + px;
    float cr = canvas_rgb[idx * 3 + 0];
    float cg = canvas_rgb[idx * 3 + 1];
    float cb = canvas_rgb[idx * 3 + 2];
    bool touched = false;

    for (int s_i = 0; s_i < num_shapes; ++s_i) {
        GpuShape sh = shapes[s_i];
        if (sh.a == 0) continue;
        if (px < sh.bx0 || px > sh.bx1 || py < sh.by0 || py > sh.by1) continue;

        bool hit = false;
        if (sh.shape_type == 1) {
            float hw = 0.5f * (float)sh.w;
            float hh = 0.5f * (float)sh.h;
            float fpx = (float)px;
            float fpy = (float)py;
            hit = (fpx >= (float)sh.x - hw) && (fpx <= (float)sh.x + hw)
               && (fpy >= (float)sh.y - hh) && (fpy <= (float)sh.y + hh);
        } else if (sh.shape_type == 16) {
            float theta = (float)sh.rot_deg * (M_PI_F / 180.0f);
            float sn = sin(theta);
            float cs = cos(theta);
            float fw = max(1.0f, (float)sh.w);
            float fh = max(1.0f, (float)sh.h);
            hit = inside_fh6_ellipse(px, py, sh.x, sh.y, 1.0f / (fw * fw), 1.0f / (fh * fh), sn, cs);
        }

        if (hit) {
            float alpha = (float)sh.a * (1.0f / 255.0f);
            float inv_a = 1.0f - alpha;
            cr = inv_a * cr + alpha * (float)sh.r;
            cg = inv_a * cg + alpha * (float)sh.g;
            cb = inv_a * cb + alpha * (float)sh.b;
            touched = true;
        }
    }

    if (touched) {
        canvas_rgb[idx * 3 + 0] = cr;
        canvas_rgb[idx * 3 + 1] = cg;
        canvas_rgb[idx * 3 + 2] = cb;
        canvas_lab[idx] = rgb255_to_oklab(cr, cg, cb);
    }
}
