// Surgical proportional multi-family GPU hill-climb + Oklab RGB micro-polish.

__kernel void hill_climb_step(
    __global const uchar4 *target_rgba,
    __global const float3 *target_lab,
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
    __global const float *trans_dist,
    int shape_mode,
    __global const float *pixel_weight
) {
    int g = get_group_id(0);
    int seed_idx = g / mutations_per_seed;
    int mut_idx = g - seed_idx * mutations_per_seed;
    if (seed_idx >= num_seeds) return;

    int lid = get_local_id(0);

    __local int l_cx, l_cy, l_w, l_h, l_rot, l_alpha, l_shape_type;
    __local int l_bx0, l_by0, l_bx1, l_by1, l_stride, l_nx, l_scount;
    __local float l_inv_w2, l_inv_h2, l_sn, l_cs;
    __local float l_opt_r, l_opt_g, l_opt_b;
    __local float3 l_opaque_lab;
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
        int stype = (base.shape_type == 2 || base.shape_type == 4 || base.shape_type == 32)
            ? base.shape_type
            : 16;
        int fixed_color = 0;
        float fr = (float)base.r;
        float fg = (float)base.g;
        float fb = (float)base.b;

        if (mut_idx > 0) {
            if (shape_mode == 1 && round_scale >= 0.99f && mut_idx >= 1 && mut_idx <= 3) {
                // Zero-cost shape flip on round 0: test all 3 other primitives with area-matched scaling
                int prims[4] = {16, 2, 4, 32};
                int seen = 0;
                int next_stype = stype;
                for (int pi = 0; pi < 4; ++pi) {
                    if (prims[pi] != stype) {
                        seen++;
                        if (seen == mut_idx) {
                            next_stype = prims[pi];
                            break;
                        }
                    }
                }
                if (stype == 16 && next_stype == 2) {
                    ew = clamp((int)round((float)ew * 0.886f), 1, img_w);
                    eh = clamp((int)round((float)eh * 0.886f), 1, img_h);
                } else if (stype == 2 && next_stype == 16) {
                    ew = clamp((int)round((float)ew * 1.128f), 1, img_w);
                    eh = clamp((int)round((float)eh * 1.128f), 1, img_h);
                } else if (stype == 16 && (next_stype == 4 || next_stype == 32)) {
                    ew = clamp((int)round((float)ew * 1.18f), 1, img_w);
                    eh = clamp((int)round((float)eh * 1.18f), 1, img_h);
                } else if ((stype == 4 || stype == 32) && next_stype == 16) {
                    ew = clamp((int)round((float)ew * 0.85f), 1, img_w);
                    eh = clamp((int)round((float)eh * 0.85f), 1, img_h);
                }
                stype = next_stype;
            } else if (round_scale >= 0.99f && mut_idx == 4 && (stype == 4 || stype == 32)) {
                rot = (rot + 180) % 360;
            } else {
            uint rng = pcg32_hash(rng_salt ^ ((uint)seed_idx * 0x9E3779B9u) ^ ((uint)mut_idx * 0x85EBCA6Bu));
            rng_next(&rng);

            float scale_r = clamp(0.18f * (float)max(ew, eh), 3.0f, max_drift);
            float pos_step = max(1.0f, scale_r * round_scale);
            float rad_step = max(1.0f, scale_r * round_scale);
            float rot_step = max(1.5f, 24.0f * round_scale);
            float alpha_step = max(3.0f, 36.0f * round_scale);

            int denom = max(1, mutations_per_seed - 1);
            int fam = ((mut_idx - 1) * 96) / denom;
            if (fam >= 96) fam = 95;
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

        float theta = (float)rot * (M_PI_F / 180.0f);
        float sn = sin(theta);
        float cs = cos(theta);
        int bx0, by0, bx1, by1;
        shape_bbox_sc(stype, cx, cy, ew, eh, sn, cs, img_w, img_h, &bx0, &by0, &bx1, &by1);
        int bw = max(1, bx1 - bx0 + 1);
        int bh = max(1, by1 - by0 + 1);
        int area = bw * bh;
        int max_px = (round_scale >= 0.25f) ? 12288 : 49152;
        int stride = (area > max_px) ? clamp((int)ceil(native_sqrt((float)area / (float)max_px)), 1, 4) : 1;
        int nx = (bw + stride - 1) / stride;
        int ny = (bh + stride - 1) / stride;

        l_cx = cx;
        l_cy = cy;
        l_w = ew;
        l_h = eh;
        l_rot = rot;
        l_alpha = al;
        l_shape_type = stype;
        l_bx0 = bx0;
        l_by0 = by0;
        l_bx1 = bx1;
        l_by1 = by1;
        l_stride = stride;
        l_nx = nx;
        l_scount = nx * ny;
        if (stype == 2) {
            l_inv_w2 = (float)ew;
            l_inv_h2 = (float)eh;
        } else if (stype == 4 || stype == 32) {
            l_inv_w2 = 1.0f / max(1.0f, (float)ew);
            l_inv_h2 = 1.0f / max(1.0f, (float)eh);
        } else {
            l_inv_w2 = 1.0f / ((float)ew * (float)ew);
            l_inv_h2 = 1.0f / ((float)eh * (float)eh);
        }
        l_sn = sn;
        l_cs = cs;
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
    int stype = l_shape_type;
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
        if (inside_fh6_shape(stype, px, py, cx, cy, inv_w2, inv_h2, sn, cs)) {
            uchar4 trgba = target_rgba[idx];
            if (trgba.w >= 128) {
                float w = pixel_weight[idx];
                if (l_fixed_color == 0) {
                    s_tr += w * (float)trgba.x;
                    s_tg += w * (float)trgba.y;
                    s_tb += w * (float)trgba.z;
                    s_cr += w * canvas_rgb[idx * 3 + 0];
                    s_cg += w * canvas_rgb[idx * 3 + 1];
                    s_cb += w * canvas_rgb[idx * 3 + 2];
                }
                s_e0 += w * perceptual_energy(canvas_lab[idx], target_lab[idx]);
                s_cnt += w;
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
        if (cnt < 1e-3f) {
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
            if (l_alpha == 255) {
                l_opaque_lab = rgb255_to_oklab(l_opt_r, l_opt_g, l_opt_b);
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

    if (l_alpha == 255) {
        float3 olab = l_opaque_lab;
        for (int k = lid; k < scount; k += EVAL_WG_SIZE) {
            int gy = k / nx;
            int gx = k - gy * nx;
            int px = bx0 + gx * stride;
            int py = by0 + gy * stride;
            int idx = py * img_w + px;
            if (inside_fh6_shape(stype, px, py, cx, cy, inv_w2, inv_h2, sn, cs) && target_rgba[idx].w >= 128) {
                e1 += pixel_weight[idx] * perceptual_energy(olab, target_lab[idx]);
            }
        }
    } else {
        for (int k = lid; k < scount; k += EVAL_WG_SIZE) {
            int gy = k / nx;
            int gx = k - gy * nx;
            int px = bx0 + gx * stride;
            int py = by0 + gy * stride;
            int idx = py * img_w + px;
            if (inside_fh6_shape(stype, px, py, cx, cy, inv_w2, inv_h2, sn, cs) && target_rgba[idx].w >= 128) {
                float nr = inv_a * canvas_rgb[idx * 3 + 0] + af * opt_r;
                float ng = inv_a * canvas_rgb[idx * 3 + 1] + af * opt_g;
                float nb = inv_a * canvas_rgb[idx * 3 + 2] + af * opt_b;
                e1 += pixel_weight[idx] * perceptual_energy(rgb255_to_oklab(nr, ng, nb), target_lab[idx]);
            }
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
        out_sh.shape_type = stype;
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

__kernel void reduce_hc_winners(
    __global const GpuShape *mutants,
    __global GpuShape *seeds,
    __global const int *orig_boxes,
    int num_seeds,
    int mutations_per_seed,
    int enforce_pad
) {
    int seed_idx = get_group_id(0);
    if (seed_idx >= num_seeds) return;
    int lid = get_local_id(0);

    int obx0 = 0, oby0 = 0, obx1 = 0, oby1 = 0;
    if (enforce_pad != 0) {
        obx0 = orig_boxes[seed_idx * 4 + 0] - 48;
        oby0 = orig_boxes[seed_idx * 4 + 1] - 48;
        obx1 = orig_boxes[seed_idx * 4 + 2] + 48;
        oby1 = orig_boxes[seed_idx * 4 + 3] + 48;
    }

    int base = seed_idx * mutations_per_seed;
    float best_d = 1e30f;
    int best_i = -1;
    for (int i = lid; i < mutations_per_seed; i += EVAL_WG_SIZE) {
        GpuShape m = mutants[base + i];
        if (m.a > 0
            && isfinite(m.delta)
            && (enforce_pad == 0 || (m.bx0 >= obx0 && m.by0 >= oby0 && m.bx1 <= obx1 && m.by1 <= oby1)))
        {
            if (m.delta < best_d) {
                best_d = m.delta;
                best_i = i;
            }
        }
    }

    __local float l_delta[EVAL_WG_SIZE];
    __local int l_idx[EVAL_WG_SIZE];
    l_delta[lid] = best_d;
    l_idx[lid] = best_i;
    barrier(CLK_LOCAL_MEM_FENCE);

    for (int off = EVAL_WG_SIZE >> 1; off > 0; off >>= 1) {
        if (lid < off) {
            if (l_delta[lid + off] < l_delta[lid]) {
                l_delta[lid] = l_delta[lid + off];
                l_idx[lid] = l_idx[lid + off];
            }
        }
        barrier(CLK_LOCAL_MEM_FENCE);
    }

    if (lid == 0 && l_idx[0] >= 0) {
        seeds[seed_idx] = mutants[base + l_idx[0]];
    }
}
