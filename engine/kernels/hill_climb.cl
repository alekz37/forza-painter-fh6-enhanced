// Parallel GPU hill-climb kernel for K spatially disjoint shapes.

__kernel void hill_climb_step(
    __global const float *target_rgb,
    __global const float3 *target_lab,
    __global const uchar *target_alpha,
    __global const float *canvas_rgb,
    __global const float3 *canvas_lab,
    __global const GpuShape *seeds,
    int num_seeds,
    int mutations_per_seed,
    float step_pos,
    float step_rad,
    float step_rot,
    float step_alpha,
    int img_w,
    int img_h,
    int force_opaque,
    int posterize_levels,
    uint rng_salt,
    __global GpuShape *mutants_out
) {
    int g = get_group_id(0);
    int seed_idx = g / mutations_per_seed;
    int mut_idx = g - seed_idx * mutations_per_seed;
    if (seed_idx >= num_seeds) return;

    int lid = get_local_id(0);

    __local int l_cx, l_cy, l_w, l_h, l_rot, l_alpha;
    __local int l_bx0, l_by0, l_bx1, l_by1, l_stride, l_nx, l_scount;
    __local float l_inv_w2, l_inv_h2, l_sn, l_cs;
    __local float l_opt_r, l_opt_g, l_opt_b;
    __local int l_valid;
    __local float smem[8][EVAL_WG_SIZE];

    if (lid == 0) {
        GpuShape base = seeds[seed_idx];
        int cx = base.x;
        int cy = base.y;
        int ew = max(1, base.w);
        int eh = max(1, base.h);
        int rot = base.rot_deg;
        int al = (int)base.a;

        if (mut_idx > 0) {
            uint rng = pcg32_hash(rng_salt ^ ((uint)seed_idx * 0x9E3779B9u) ^ ((uint)mut_idx * 0x85EBCA6Bu));
            rng_next(&rng);
            float dx = (rng_f01(&rng) * 2.0f - 1.0f) * step_pos;
            float dy = (rng_f01(&rng) * 2.0f - 1.0f) * step_pos;
            float dw = (rng_f01(&rng) * 2.0f - 1.0f) * step_rad;
            float dh = (rng_f01(&rng) * 2.0f - 1.0f) * step_rad;
            float dr = (rng_f01(&rng) * 2.0f - 1.0f) * step_rot;
            cx = clamp(cx + (int)round(dx), 0, img_w - 1);
            cy = clamp(cy + (int)round(dy), 0, img_h - 1);
            ew = clamp(ew + (int)round(dw), 1, img_w);
            eh = clamp(eh + (int)round(dh), 1, img_h);
            rot = ((rot + (int)round(dr)) % 360 + 360) % 360;
            if (!force_opaque) {
                float da = (rng_f01(&rng) * 2.0f - 1.0f) * step_alpha;
                al = clamp(al + (int)round(da), 32, 255);
            } else {
                al = 255;
            }
        } else if (force_opaque) {
            al = 255;
        }

        int bx0, by0, bx1, by1;
        ellipse_bbox(cx, cy, ew, eh, rot, img_w, img_h, &bx0, &by0, &bx1, &by1);
        int bw = max(1, bx1 - bx0 + 1);
        int bh = max(1, by1 - by0 + 1);
        int area = bw * bh;
        // Use stride=1 for small/medium ellipses; mild stride only on giant shapes for TDR safety.
        int stride = (area > 49152) ? clamp((int)ceil(native_sqrt((float)area / 49152.0f)), 1, 4) : 1;
        int nx = (bw + stride - 1) / stride;
        int ny = (bh + stride - 1) / stride;

        float theta = (float)rot * (M_PI_F / 180.0f);
        l_cx = cx;
        l_cy = cy;
        l_w = ew;
        l_h = eh;
        l_rot = rot;
        l_alpha = al;
        l_bx0 = bx0;
        l_by0 = by0;
        l_bx1 = bx1;
        l_by1 = by1;
        l_stride = stride;
        l_nx = nx;
        l_scount = nx * ny;
        l_inv_w2 = 1.0f / ((float)ew * (float)ew);
        l_inv_h2 = 1.0f / ((float)eh * (float)eh);
        l_sn = sin(theta);
        l_cs = cos(theta);
    }
    barrier(CLK_LOCAL_MEM_FENCE);

    int scount = l_scount;
    int nx = l_nx;
    int stride = l_stride;
    int bx0 = l_bx0;
    int by0 = l_by0;
    int cx = l_cx;
    int cy = l_cy;
    float inv_w2 = l_inv_w2;
    float inv_h2 = l_inv_h2;
    float sn = l_sn;
    float cs = l_cs;

    float s_tr = 0.0f, s_tg = 0.0f, s_tb = 0.0f;
    float s_cr = 0.0f, s_cg = 0.0f, s_cb = 0.0f;
    float s_e0 = 0.0f, s_cnt = 0.0f;

    for (int k = lid; k < scount; k += EVAL_WG_SIZE) {
        int gy = k / nx;
        int gx = k - gy * nx;
        int px = bx0 + gx * stride;
        int py = by0 + gy * stride;
        int idx = py * img_w + px;
        if (target_alpha[idx] > 0 && inside_fh6_ellipse(px, py, cx, cy, inv_w2, inv_h2, sn, cs)) {
            s_tr += target_rgb[idx * 3 + 0];
            s_tg += target_rgb[idx * 3 + 1];
            s_tb += target_rgb[idx * 3 + 2];
            s_cr += canvas_rgb[idx * 3 + 0];
            s_cg += canvas_rgb[idx * 3 + 1];
            s_cb += canvas_rgb[idx * 3 + 2];
            s_e0 += oklab_dist(canvas_lab[idx], target_lab[idx]);
            s_cnt += 1.0f;
        }
    }

    smem[0][lid] = s_tr;
    smem[1][lid] = s_tg;
    smem[2][lid] = s_tb;
    smem[3][lid] = s_cr;
    smem[4][lid] = s_cg;
    smem[5][lid] = s_cb;
    smem[6][lid] = s_e0;
    smem[7][lid] = s_cnt;
    barrier(CLK_LOCAL_MEM_FENCE);

    for (int off = EVAL_WG_SIZE >> 1; off > 0; off >>= 1) {
        if (lid < off) {
            for (int c = 0; c < 8; ++c) {
                smem[c][lid] += smem[c][lid + off];
            }
        }
        barrier(CLK_LOCAL_MEM_FENCE);
    }

    if (lid == 0) {
        float cnt = smem[7][0];
        if (cnt < 1.0f) {
            l_valid = 0;
        } else {
            l_valid = 1;
            float af = (float)l_alpha * (1.0f / 255.0f);
            float inv_a = 1.0f - af;
            l_opt_r = quantize_channel((smem[0][0] - inv_a * smem[3][0]) / (af * cnt), posterize_levels);
            l_opt_g = quantize_channel((smem[1][0] - inv_a * smem[4][0]) / (af * cnt), posterize_levels);
            l_opt_b = quantize_channel((smem[2][0] - inv_a * smem[5][0]) / (af * cnt), posterize_levels);
        }
    }
    barrier(CLK_LOCAL_MEM_FENCE);

    if (l_valid == 0) {
        if (lid == 0) {
            GpuShape bad;
            bad.delta = 1e30f;
            bad.a = 0;
            mutants_out[g] = bad;
        }
        return;
    }

    float af = (float)l_alpha * (1.0f / 255.0f);
    float inv_a = 1.0f - af;
    float opt_r = l_opt_r;
    float opt_g = l_opt_g;
    float opt_b = l_opt_b;
    float e1 = 0.0f;

    for (int k = lid; k < scount; k += EVAL_WG_SIZE) {
        int gy = k / nx;
        int gx = k - gy * nx;
        int px = bx0 + gx * stride;
        int py = by0 + gy * stride;
        int idx = py * img_w + px;
        if (target_alpha[idx] > 0 && inside_fh6_ellipse(px, py, cx, cy, inv_w2, inv_h2, sn, cs)) {
            float nr = inv_a * canvas_rgb[idx * 3 + 0] + af * opt_r;
            float ng = inv_a * canvas_rgb[idx * 3 + 1] + af * opt_g;
            float nb = inv_a * canvas_rgb[idx * 3 + 2] + af * opt_b;
            e1 += oklab_dist(rgb255_to_oklab(nr, ng, nb), target_lab[idx]);
        }
    }

    smem[0][lid] = e1;
    barrier(CLK_LOCAL_MEM_FENCE);
    for (int off = EVAL_WG_SIZE >> 1; off > 0; off >>= 1) {
        if (lid < off) {
            smem[0][lid] += smem[0][lid + off];
        }
        barrier(CLK_LOCAL_MEM_FENCE);
    }

    if (lid == 0) {
        float area_scale = (float)(stride * stride);
        float delta = (smem[0][0] - smem[6][0]) * area_scale;
        GpuShape out_sh;
        out_sh.x = cx;
        out_sh.y = cy;
        out_sh.w = l_w;
        out_sh.h = l_h;
        out_sh.rot_deg = l_rot;
        out_sh.shape_type = 16;
        out_sh.r = (uchar)clamp(opt_r, 0.0f, 255.0f);
        out_sh.g = (uchar)clamp(opt_g, 0.0f, 255.0f);
        out_sh.b = (uchar)clamp(opt_b, 0.0f, 255.0f);
        out_sh.a = (uchar)l_alpha;
        out_sh.delta = delta;
        out_sh.bx0 = l_bx0;
        out_sh.by0 = l_by0;
        out_sh.bx1 = l_bx1;
        out_sh.by1 = l_by1;
        mutants_out[g] = out_sh;
    }
}
