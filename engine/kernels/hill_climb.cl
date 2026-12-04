// Surgical proportional multi-family GPU hill-climb + Oklab RGB micro-polish.

__kernel void hill_climb_step(
    __global const float *target_rgb,
    __global const float3 *target_lab,
    __global const uchar *target_alpha,
    __global const float *canvas_rgb,
    __global const float3 *canvas_lab,
    __global const GpuShape *seeds,
    int num_seeds,
    int mutations_per_seed,
    float round_scale,
    float max_drift,
    int polish_color,
    int img_w,
    int img_h,
    int force_opaque,
    int posterize_levels,
    uint rng_salt,
    __global GpuShape *mutants_out,
    __global const float *trans_dist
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
    __local int l_valid, l_fixed_color;
    __local float smem[9][EVAL_WG_SIZE];

    if (lid == 0) {
        GpuShape base = seeds[seed_idx];
        int cx = base.x;
        int cy = base.y;
        int ew = max(1, base.w);
        int eh = max(1, base.h);
        int rot = base.rot_deg;
        int al = (int)base.a;
        int fixed_color = 0;
        float fr = (float)base.r;
        float fg = (float)base.g;
        float fb = (float)base.b;

        if (mut_idx > 0) {
            uint rng = pcg32_hash(rng_salt ^ ((uint)seed_idx * 0x9E3779B9u) ^ ((uint)mut_idx * 0x85EBCA6Bu));
            rng_next(&rng);

            float scale_r = clamp(0.18f * (float)max(ew, eh), 3.0f, max_drift);
            float pos_step = max(1.0f, scale_r * round_scale);
            float rad_step = max(1.0f, scale_r * round_scale);
            float rot_step = max(1.5f, 24.0f * round_scale);
            float alpha_step = max(3.0f, 36.0f * round_scale);

            int fam = (mut_idx - 1) % 96;
            if (polish_color != 0 && fam >= 72) {
                // Keep geometry fixed and micro-polish RGB in Oklab space to remove sRGB bias
                fixed_color = 1;
                fr = clamp(fr + round((rng_f01(&rng) * 2.0f - 1.0f) * 10.0f), 0.0f, 255.0f);
                fg = clamp(fg + round((rng_f01(&rng) * 2.0f - 1.0f) * 10.0f), 0.0f, 255.0f);
                fb = clamp(fb + round((rng_f01(&rng) * 2.0f - 1.0f) * 10.0f), 0.0f, 255.0f);
            } else if (fam < 16) {
                // Position-only surgical shift
                float dx = (rng_f01(&rng) * 2.0f - 1.0f) * pos_step;
                float dy = (rng_f01(&rng) * 2.0f - 1.0f) * pos_step;
                cx = clamp(cx + (int)round(dx), 0, img_w - 1);
                cy = clamp(cy + (int)round(dy), 0, img_h - 1);
            } else if (fam < 32) {
                // Size-only surgical resize (both, w-only, or h-only)
                int sub = fam % 3;
                if (sub != 1) {
                    ew = clamp(ew + (int)round((rng_f01(&rng) * 2.0f - 1.0f) * rad_step), 1, img_w);
                }
                if (sub != 0) {
                    eh = clamp(eh + (int)round((rng_f01(&rng) * 2.0f - 1.0f) * rad_step), 1, img_h);
                }
            } else if (fam < 48) {
                // One-edge-locked sliding along rotated semi-axis w or h
                float th0 = (float)rot * (M_PI_F / 180.0f);
                float sn0 = sin(th0);
                float cs0 = cos(th0);
                float d = (rng_f01(&rng) * 2.0f - 1.0f) * rad_step;
                float sgn = (rng_f01(&rng) < 0.5f) ? 1.0f : -1.0f;
                if ((fam & 1) == 0) {
                    int new_w = clamp(ew + (int)round(d), 1, img_w);
                    float dd = (float)(new_w - ew);
                    ew = new_w;
                    cx = clamp(cx + (int)round(sgn * cs0 * dd), 0, img_w - 1);
                    cy = clamp(cy + (int)round(sgn * sn0 * dd), 0, img_h - 1);
                } else {
                    int new_h = clamp(eh + (int)round(d), 1, img_h);
                    float dd = (float)(new_h - eh);
                    eh = new_h;
                    cx = clamp(cx + (int)round(sgn * sn0 * dd), 0, img_w - 1);
                    cy = clamp(cy + (int)round(sgn * (-cs0) * dd), 0, img_h - 1);
                }
            } else if (fam < 64) {
                // Rotation & alpha surgical adjustment
                if ((fam & 1) == 0 || force_opaque) {
                    float dr = (rng_f01(&rng) * 2.0f - 1.0f) * rot_step;
                    rot = ((rot + (int)round(dr)) % 360 + 360) % 360;
                } else {
                    float da = (rng_f01(&rng) * 2.0f - 1.0f) * alpha_step;
                    al = clamp(al + (int)round(da), 32, 255);
                }
            } else {
                // Combined geometry + alpha
                float dx = (rng_f01(&rng) * 2.0f - 1.0f) * pos_step;
                float dy = (rng_f01(&rng) * 2.0f - 1.0f) * pos_step;
                float dw = (rng_f01(&rng) * 2.0f - 1.0f) * rad_step;
                float dh = (rng_f01(&rng) * 2.0f - 1.0f) * rad_step;
                float dr = (rng_f01(&rng) * 2.0f - 1.0f) * rot_step;
                cx = clamp(cx + (int)round(dx), 0, img_w - 1);
                cy = clamp(cy + (int)round(dy), 0, img_h - 1);
                ew = clamp(ew + (int)round(dw), 1, img_w);
                eh = clamp(eh + (int)round(dh), 1, img_h);
                rot = ((rot + (int)round(dr)) % 360 + 360) % 360;
                if (!force_opaque) {
                    float da = (rng_f01(&rng) * 2.0f - 1.0f) * alpha_step;
                    al = clamp(al + (int)round(da), 32, 255);
                } else {
                    al = 255;
                }
            }
        } else {
            // mut_idx == 0: exact evaluation of the seed shape (keep exact color if polish_color)
            if (polish_color != 0) {
                fixed_color = 1;
            }
            if (force_opaque) {
                al = 255;
            }
        }

        int bx0, by0, bx1, by1;
        ellipse_bbox(cx, cy, ew, eh, rot, img_w, img_h, &bx0, &by0, &bx1, &by1);
        int bw = max(1, bx1 - bx0 + 1);
        int bh = max(1, by1 - by0 + 1);
        int area = bw * bh;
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
        l_fixed_color = fixed_color;
        l_opt_r = fr;
        l_opt_g = fg;
        l_opt_b = fb;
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
    float s_e0 = 0.0f, s_cnt = 0.0f, s_trans_cnt = 0.0f;

    for (int k = lid; k < scount; k += EVAL_WG_SIZE) {
        int gy = k / nx;
        int gx = k - gy * nx;
        int px = bx0 + gx * stride;
        int py = by0 + gy * stride;
        int idx = py * img_w + px;
        if (inside_fh6_ellipse(px, py, cx, cy, inv_w2, inv_h2, sn, cs)) {
            if (target_alpha[idx] >= 128) {
                if (l_fixed_color == 0) {
                    s_tr += target_rgb[idx * 3 + 0];
                    s_tg += target_rgb[idx * 3 + 1];
                    s_tb += target_rgb[idx * 3 + 2];
                    s_cr += canvas_rgb[idx * 3 + 0];
                    s_cg += canvas_rgb[idx * 3 + 1];
                    s_cb += canvas_rgb[idx * 3 + 2];
                }
                s_e0 += perceptual_energy(canvas_lab[idx], target_lab[idx]);
                s_cnt += 1.0f;
            } else {
                float td = trans_dist[idx];
                s_trans_cnt += (1.0f + 0.65f * td * td);
            }
        }
    }

    if (l_fixed_color == 0) {
        smem[0][lid] = s_tr;
        smem[1][lid] = s_tg;
        smem[2][lid] = s_tb;
        smem[3][lid] = s_cr;
        smem[4][lid] = s_cg;
        smem[5][lid] = s_cb;
    }
    smem[6][lid] = s_e0;
    smem[7][lid] = s_cnt;
    smem[8][lid] = s_trans_cnt;
    barrier(CLK_LOCAL_MEM_FENCE);

    for (int off = EVAL_WG_SIZE >> 1; off > 0; off >>= 1) {
        if (lid < off) {
            if (l_fixed_color == 0) {
                for (int c = 0; c < 6; ++c) {
                    smem[c][lid] += smem[c][lid + off];
                }
            }
            smem[6][lid] += smem[6][lid + off];
            smem[7][lid] += smem[7][lid + off];
            smem[8][lid] += smem[8][lid + off];
        }
        barrier(CLK_LOCAL_MEM_FENCE);
    }

    if (lid == 0) {
        float cnt = smem[7][0];
        if (cnt < 1.0f) {
            l_valid = 0;
        } else {
            l_valid = 1;
            if (l_fixed_color == 0) {
                float af = (float)l_alpha * (1.0f / 255.0f);
                float inv_a = 1.0f - af;
                l_opt_r = quantize_channel((smem[0][0] - inv_a * smem[3][0]) / (af * cnt), posterize_levels);
                l_opt_g = quantize_channel((smem[1][0] - inv_a * smem[4][0]) / (af * cnt), posterize_levels);
                l_opt_b = quantize_channel((smem[2][0] - inv_a * smem[5][0]) / (af * cnt), posterize_levels);
            }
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
        if (target_alpha[idx] >= 128 && inside_fh6_ellipse(px, py, cx, cy, inv_w2, inv_h2, sn, cs)) {
            float nr = inv_a * canvas_rgb[idx * 3 + 0] + af * opt_r;
            float ng = inv_a * canvas_rgb[idx * 3 + 1] + af * opt_g;
            float nb = inv_a * canvas_rgb[idx * 3 + 2] + af * opt_b;
            e1 += perceptual_energy(rgb255_to_oklab(nr, ng, nb), target_lab[idx]);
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
        float spill_alpha = 0.40f + 0.60f * af;
        float spill = smem[8][0] * spill_alpha * 420.0f;
        float delta = (smem[0][0] + spill - smem[6][0]) * area_scale;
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
