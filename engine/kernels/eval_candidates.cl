// GPU-side candidate generation (error-weighted + Sobel edge-aligned),
// 6-alpha optimal color solver, and hybrid perceptual Oklab DeltaE scoring.

#define EVAL_WG_SIZE 64

__kernel void generate_and_eval_candidates(
    __global const uchar4 *target_rgba,
    __global const float3 *target_lab,
    __global const float *canvas_rgb,
    __global const float3 *canvas_lab,
    __global const float *error_cdf,
    __global const float *grad_angle_deg,
    __global const float *grad_mag,
    int grid_size,
    float importance_ratio,
    int img_w,
    int img_h,
    int cur_layer,
    int stop_at,
    int force_opaque,
    int posterize_levels,
    uint seed_lo,
    uint seed_hi,
    int candidate_offset,
    __global GpuShape *candidates_out,
    __global const float *trans_dist,
    int shape_mode,
    float rect_prob,
    __global const float *pixel_weight
) {
    int g = get_group_id(0);
    int lid = get_local_id(0);

    __local int l_cx, l_cy, l_w, l_h, l_rot, l_shape_type;
    __local int l_bx0, l_by0, l_bx1, l_by1, l_stride, l_nx, l_sample_count;
    __local float l_inv_w2, l_inv_h2, l_sn, l_cs;
    __local float l_opt_r[6], l_opt_g[6], l_opt_b[6], l_alphas[6];
    __local float3 l_opaque_lab;
    __local int l_num_alphas;

    __local float smem[9][EVAL_WG_SIZE];

    if (lid == 0) {
        int cand_id = candidate_offset + g;
        uint rng = pcg32_hash(seed_lo ^ ((uint)cur_layer * 0x9E3779B9u) ^ ((uint)cand_id * 0x85EBCA6Bu));
        rng ^= pcg32_hash(seed_hi ^ ((uint)cand_id * 0xC2B2AE35u));
        rng_next(&rng);

        float use_imp = rng_f01(&rng);
        int cx, cy;
        if (grid_size > 0 && use_imp < importance_ratio) {
            float u = rng_f01(&rng);
            int total_cells = grid_size * grid_size;
            int lo = 0;
            int hi = total_cells - 1;
            while (lo < hi) {
                int mid = (lo + hi) >> 1;
                if (error_cdf[mid] < u) {
                    lo = mid + 1;
                } else {
                    hi = mid;
                }
            }
            int cell_y = lo / grid_size;
            int cell_x = lo - cell_y * grid_size;
            float cw = (float)img_w / (float)grid_size;
            float ch = (float)img_h / (float)grid_size;
            cx = clamp((int)(((float)cell_x + rng_f01(&rng)) * cw), 0, img_w - 1);
            cy = clamp((int)(((float)cell_y + rng_f01(&rng)) * ch), 0, img_h - 1);
        } else {
            cx = clamp((int)(rng_f01(&rng) * (float)img_w), 0, img_w - 1);
            cy = clamp((int)(rng_f01(&rng) * (float)img_h), 0, img_h - 1);
        }

        float progress = (stop_at > 0) ? clamp((float)cur_layer / (float)stop_at, 0.0f, 1.0f) : 0.0f;
        float max_dim = (float)max(img_w, img_h);
        float r_min = (progress < 0.75f)
            ? max(1.5f, max_dim * 0.0028f)
            : max(1.0f, max_dim * 0.0018f);
        float mode_u = rng_f01(&rng);
        float r_max;
        if (mode_u < 0.10f) {
            r_max = max(12.0f, max_dim * 0.45f);
        } else if (mode_u < 0.55f) {
            r_max = max(8.0f, max_dim * mix(0.35f, 0.08f, progress));
        } else {
            r_max = max(6.0f, max_dim * mix(0.12f, 0.025f, progress));
        }
        float log_min = log(r_min);
        float log_max = log(max(r_min + 1.0f, r_max));

        int ew, eh, rot, stype;
        int p_idx = cy * img_w + cx;
        float gmag = grad_mag[p_idx];
        bool edge_aligned = (gmag > 3.0f && rng_f01(&rng) < 0.50f);
        if (edge_aligned) {
            // Edge-aligned candidate: stretch w along edge tangent (grad_angle + 90 deg)
            float gang = grad_angle_deg[p_idx];
            float jitter = (rng_f01(&rng) * 2.0f - 1.0f) * 10.0f;
            rot = (((int)round(gang + 90.0f + jitter)) % 360 + 360) % 360;
            if (rng_f01(&rng) < 0.5f) {
                rot = (rot + 180) % 360;
            }
            ew = max(2, (int)round(exp(mix(log_min, log_max, rng_f01(&rng)))));
            float ratio = mix(0.08f, 0.42f, rng_f01(&rng));
            eh = max(1, (int)round((float)ew * ratio));
        } else {
            ew = max(1, (int)round(exp(mix(log_min, log_max, rng_f01(&rng)))));
            eh = max(1, (int)round(exp(mix(log_min, log_max, rng_f01(&rng)))));
            rot = ((int)(rng_f01(&rng) * 360.0f)) % 360;
        }

        if (shape_mode == 0) {
            stype = 16;
        } else if (shape_mode == 2) {
            stype = 2;
        } else if (shape_mode == 3) {
            stype = 4;
        } else if (shape_mode == 4) {
            stype = 32;
        } else {
            float p_non_ellipse = edge_aligned
                ? clamp(rect_prob * 1.75f, 0.25f, 0.85f)
                : clamp(rect_prob * 0.85f, 0.15f, 0.70f);
            float u_sh = rng_f01(&rng);
            if (u_sh >= p_non_ellipse) {
                stype = 16;
            } else {
                float sub = u_sh / max(1e-4f, p_non_ellipse);
                if (sub < 0.45f) stype = 2;
                else if (sub < 0.75f) stype = 4;
                else stype = 32;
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
        int stride = 1;
        if (area > 4096) {
            stride = clamp((int)ceil(native_sqrt((float)area / 4096.0f)), 1, 12);
        }
        int nx = (bw + stride - 1) / stride;
        int ny = (bh + stride - 1) / stride;

        l_cx = cx;
        l_cy = cy;
        l_w = ew;
        l_h = eh;
        l_rot = rot;
        l_shape_type = stype;
        l_bx0 = bx0;
        l_by0 = by0;
        l_bx1 = bx1;
        l_by1 = by1;
        l_stride = stride;
        l_nx = nx;
        l_sample_count = nx * ny;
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
    }
    barrier(CLK_LOCAL_MEM_FENCE);

    int scount = l_sample_count;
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
                s_tr += w * (float)trgba.x;
                s_tg += w * (float)trgba.y;
                s_tb += w * (float)trgba.z;
                s_cr += w * canvas_rgb[idx * 3 + 0];
                s_cg += w * canvas_rgb[idx * 3 + 1];
                s_cb += w * canvas_rgb[idx * 3 + 2];
                s_e0 += w * perceptual_energy(canvas_lab[idx], target_lab[idx]);
                s_cnt += w;
            } else {
                float td = trans_dist[idx];
                s_trans_cnt += (1.0f + 0.65f * td * td);
            }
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
    smem[8][lid] = s_trans_cnt;
    barrier(CLK_LOCAL_MEM_FENCE);

    for (int off = EVAL_WG_SIZE >> 1; off > 0; off >>= 1) {
        if (lid < off) {
            for (int c = 0; c < 9; ++c) {
                smem[c][lid] += smem[c][lid + off];
            }
        }
        barrier(CLK_LOCAL_MEM_FENCE);
    }

    if (lid == 0) {
        float cnt = smem[7][0];
        if (cnt < 1e-3f) {
            l_num_alphas = 0;
        } else {
            float tr = smem[0][0], tg = smem[1][0], tb = smem[2][0];
            float cr = smem[3][0], cg = smem[4][0], cb = smem[5][0];
            if (force_opaque) {
                l_num_alphas = 1;
                l_alphas[0] = 255.0f;
                l_opt_r[0] = quantize_channel(tr / cnt, posterize_levels);
                l_opt_g[0] = quantize_channel(tg / cnt, posterize_levels);
                l_opt_b[0] = quantize_channel(tb / cnt, posterize_levels);
            } else {
                const float cand_a[4] = {64.0f, 128.0f, 192.0f, 255.0f};
                l_num_alphas = 4;
                for (int m = 0; m < 4; ++m) {
                    float a_u8 = cand_a[m];
                    float af = a_u8 * (1.0f / 255.0f);
                    float inv_a = 1.0f - af;
                    l_alphas[m] = a_u8;
                    l_opt_r[m] = quantize_channel((tr - inv_a * cr) / (af * cnt), posterize_levels);
                    l_opt_g[m] = quantize_channel((tg - inv_a * cg) / (af * cnt), posterize_levels);
                    l_opt_b[m] = quantize_channel((tb - inv_a * cb) / (af * cnt), posterize_levels);
                }
            }
            int om = l_num_alphas - 1;
            l_opaque_lab = rgb255_to_oklab(l_opt_r[om], l_opt_g[om], l_opt_b[om]);
        }
    }
    barrier(CLK_LOCAL_MEM_FENCE);

    int num_alphas = l_num_alphas;
    if (num_alphas == 0) {
        if (lid == 0) {
            GpuShape empty_sh;
            empty_sh.x = cx;
            empty_sh.y = cy;
            empty_sh.w = l_w;
            empty_sh.h = l_h;
            empty_sh.rot_deg = l_rot;
            empty_sh.shape_type = stype;
            empty_sh.r = 0;
            empty_sh.g = 0;
            empty_sh.b = 0;
            empty_sh.a = 0;
            empty_sh.delta = 1e30f;
            empty_sh.bx0 = l_bx0;
            empty_sh.by0 = l_by0;
            empty_sh.bx1 = l_bx1;
            empty_sh.by1 = l_by1;
            candidates_out[candidate_offset + g] = empty_sh;
        }
        return;
    }

    float e0_saved = smem[6][0];
    float trans_cnt_saved = smem[8][0];
    float err_m[6] = {0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f};
    float3 olab = l_opaque_lab;
    float r_af[4], r_inva[4], r_or[4], r_og[4], r_ob[4];
    for (int m = 0; m < num_alphas - 1 && m < 4; ++m) {
        float af_v = l_alphas[m] * (1.0f / 255.0f);
        r_af[m] = af_v;
        r_inva[m] = 1.0f - af_v;
        r_or[m] = l_opt_r[m];
        r_og[m] = l_opt_g[m];
        r_ob[m] = l_opt_b[m];
    }
    for (int k = lid; k < scount; k += EVAL_WG_SIZE) {
        int gy = k / nx;
        int gx = k - gy * nx;
        int px = bx0 + gx * stride;
        int py = by0 + gy * stride;
        int idx = py * img_w + px;
        if (inside_fh6_shape(stype, px, py, cx, cy, inv_w2, inv_h2, sn, cs) && target_rgba[idx].w >= 128) {
            float w = pixel_weight[idx];
            float3 tlab = target_lab[idx];
            if (num_alphas > 1) {
                float cr = canvas_rgb[idx * 3 + 0];
                float cg = canvas_rgb[idx * 3 + 1];
                float cb = canvas_rgb[idx * 3 + 2];
                for (int m = 0; m < num_alphas - 1; ++m) {
                    float af = r_af[m];
                    float inv_a = r_inva[m];
                    float nr = inv_a * cr + af * r_or[m];
                    float ng = inv_a * cg + af * r_og[m];
                    float nb = inv_a * cb + af * r_ob[m];
                    err_m[m] += w * perceptual_energy(rgb255_to_oklab(nr, ng, nb), tlab);
                }
            }
            err_m[num_alphas - 1] += w * perceptual_energy(olab, tlab);
        }
    }

    for (int m = 0; m < num_alphas; ++m) {
        smem[m][lid] = err_m[m];
    }
    barrier(CLK_LOCAL_MEM_FENCE);

    for (int off = EVAL_WG_SIZE >> 1; off > 0; off >>= 1) {
        if (lid < off) {
            for (int m = 0; m < num_alphas; ++m) {
                smem[m][lid] += smem[m][lid + off];
            }
        }
        barrier(CLK_LOCAL_MEM_FENCE);
    }

    if (lid == 0) {
        float area_scale = (float)(stride * stride);
        int best_m = 0;
        float af_0 = l_alphas[0] * (1.0f / 255.0f);
        float spill_alpha_0 = 0.40f + 0.60f * af_0;
        float spill_0 = trans_cnt_saved * spill_alpha_0 * 420.0f;
        float best_delta = (smem[0][0] + spill_0 - e0_saved) * area_scale;
        for (int m = 1; m < num_alphas; ++m) {
            float af_m = l_alphas[m] * (1.0f / 255.0f);
            float spill_alpha_m = 0.40f + 0.60f * af_m;
            float spill_m = trans_cnt_saved * spill_alpha_m * 420.0f;
            float d = (smem[m][0] + spill_m - e0_saved) * area_scale;
            if (d < best_delta) {
                best_delta = d;
                best_m = m;
            }
        }
        GpuShape out_sh;
        out_sh.x = cx;
        out_sh.y = cy;
        out_sh.w = l_w;
        out_sh.h = l_h;
        out_sh.rot_deg = l_rot;
        out_sh.shape_type = stype;
        out_sh.r = (uchar)clamp(l_opt_r[best_m], 0.0f, 255.0f);
        out_sh.g = (uchar)clamp(l_opt_g[best_m], 0.0f, 255.0f);
        out_sh.b = (uchar)clamp(l_opt_b[best_m], 0.0f, 255.0f);
        out_sh.a = (uchar)clamp(l_alphas[best_m], 0.0f, 255.0f);
        out_sh.delta = best_delta;
        out_sh.bx0 = l_bx0;
        out_sh.by0 = l_by0;
        out_sh.bx1 = l_bx1;
        out_sh.by1 = l_by1;
        candidates_out[candidate_offset + g] = out_sh;
    }
}

// Reduce N candidates to Top-M best per chunk (1 work-group per chunk of 64 candidates)
__kernel void reduce_best_per_chunk(
    __global const GpuShape *candidates,
    int total_candidates,
    __global GpuShape *reduced_out
) {
    int g = get_group_id(0);
    int lid = get_local_id(0);
    int start = g * 64;
    int end = min(total_candidates, start + 64);

    __local float l_delta[EVAL_WG_SIZE];
    __local int l_idx[EVAL_WG_SIZE];

    float best_d = 1e30f;
    int best_i = -1;
    for (int i = start + lid; i < end; i += EVAL_WG_SIZE) {
        float d = candidates[i].delta;
        if (d < best_d) {
            best_d = d;
            best_i = i;
        }
    }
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

    if (lid == 0) {
        int win = l_idx[0];
        if (win >= 0) {
            reduced_out[g] = candidates[win];
        } else {
            GpuShape empty_sh;
            empty_sh.delta = 1e30f;
            empty_sh.a = 0;
            reduced_out[g] = empty_sh;
        }
    }
}
