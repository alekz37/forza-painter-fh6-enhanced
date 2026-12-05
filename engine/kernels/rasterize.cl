// Batched rasterization, Sobel gradient precomputation, occlusion culling, and canvas setup kernels.

__kernel void init_target_and_canvas(
    __global const uchar *target_rgba,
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

__kernel void reset_canvas_to_bg(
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
    float alpha = bg_a * (1.0f / 255.0f);
    float cr = bg_r * alpha;
    float cg = bg_g * alpha;
    float cb = bg_b * alpha;
    canvas_rgb[idx * 3 + 0] = cr;
    canvas_rgb[idx * 3 + 1] = cg;
    canvas_rgb[idx * 3 + 2] = cb;
    canvas_lab[idx] = rgb255_to_oklab(cr, cg, cb);
}

__kernel void compute_target_gradients(
    __global const float3 *target_lab,
    __global const uchar *target_alpha,
    __global float *grad_angle_deg,
    __global float *grad_mag,
    int img_w,
    int img_h
) {
    int px = get_global_id(0);
    int py = get_global_id(1);
    if (px >= img_w || py >= img_h) return;

    int idx = py * img_w + px;
    if (px == 0 || py == 0 || px >= img_w - 1 || py >= img_h - 1 || target_alpha[idx] < 128) {
        grad_angle_deg[idx] = 0.0f;
        grad_mag[idx] = 0.0f;
        return;
    }

    int xm = px - 1, xp = px + 1;
    int ym = py - 1, yp = py + 1;
    bool a_ok =
        (target_alpha[ym * img_w + xm] >= 128) &&
        (target_alpha[ym * img_w + px] >= 128) &&
        (target_alpha[ym * img_w + xp] >= 128) &&
        (target_alpha[py * img_w + xm] >= 128) &&
        (target_alpha[py * img_w + xp] >= 128) &&
        (target_alpha[yp * img_w + xm] >= 128) &&
        (target_alpha[yp * img_w + px] >= 128) &&
        (target_alpha[yp * img_w + xp] >= 128);
    if (!a_ok) {
        grad_angle_deg[idx] = 0.0f;
        grad_mag[idx] = 0.0f;
        return;
    }

    float l00 = target_lab[ym * img_w + xm].x;
    float l01 = target_lab[ym * img_w + px].x;
    float l02 = target_lab[ym * img_w + xp].x;
    float l10 = target_lab[py * img_w + xm].x;
    float l12 = target_lab[py * img_w + xp].x;
    float l20 = target_lab[yp * img_w + xm].x;
    float l21 = target_lab[yp * img_w + px].x;
    float l22 = target_lab[yp * img_w + xp].x;

    float gx = (l02 + 2.0f * l12 + l22) - (l00 + 2.0f * l10 + l20);
    float gy = (l20 + 2.0f * l21 + l22) - (l00 + 2.0f * l01 + l02);
    float mag = native_sqrt(gx * gx + gy * gy) * 0.25f;
    float ang = (mag > 1e-4f) ? (atan2(gy, gx) * (180.0f / M_PI_F)) : 0.0f;

    grad_mag[idx] = mag;
    grad_angle_deg[idx] = ang;
}

__kernel void compute_pixel_weights(
    __global const float3 *target_lab,
    __global const uchar *target_alpha,
    __global const float *grad_mag,
    __global float *pixel_weight,
    int img_w,
    int img_h,
    float perceptual_weight
) {
    int px = get_global_id(0);
    int py = get_global_id(1);
    if (px >= img_w || py >= img_h) return;

    int idx = py * img_w + px;
    if (target_alpha[idx] < 128 || perceptual_weight <= 0.0f) {
        pixel_weight[idx] = 1.0f;
        return;
    }

    float e_norm = clamp(grad_mag[idx] * (1.0f / 12.0f), 0.0f, 1.0f);
    float3 c_lab = target_lab[idx];
    float csum = 0.0f;
    int ncount = 0;
    if (px > 0) {
        int n_idx = idx - 1;
        if (target_alpha[n_idx] >= 128) {
            csum += oklab_dist(c_lab, target_lab[n_idx]);
            ncount++;
        }
    }
    if (px + 1 < img_w) {
        int n_idx = idx + 1;
        if (target_alpha[n_idx] >= 128) {
            csum += oklab_dist(c_lab, target_lab[n_idx]);
            ncount++;
        }
    }
    if (py > 0) {
        int n_idx = idx - img_w;
        if (target_alpha[n_idx] >= 128) {
            csum += oklab_dist(c_lab, target_lab[n_idx]);
            ncount++;
        }
    }
    if (py + 1 < img_h) {
        int n_idx = idx + img_w;
        if (target_alpha[n_idx] >= 128) {
            csum += oklab_dist(c_lab, target_lab[n_idx]);
            ncount++;
        }
    }

    float c_norm = (ncount > 0)
        ? clamp((csum / (float)ncount) * (1.0f / 15.0f), 0.0f, 1.0f)
        : 0.0f;
    float saliency = clamp(0.65f * e_norm + 0.35f * c_norm, 0.0f, 1.0f);
    pixel_weight[idx] = 1.0f + perceptual_weight * 2.5f * saliency;
}

__kernel void reduce_pixel_weight_sums(
    __global const uchar *target_alpha,
    __global const float *pixel_weight,
    int total_pixels,
    __global float *partial_sums,
    __global float *partial_counts
) {
    int lid = get_local_id(0);
    int gid = get_group_id(0);
    int stride = get_num_groups(0) * 256;

    __local float l_sum[256];
    __local float l_cnt[256];

    float acc_sum = 0.0f;
    float acc_cnt = 0.0f;
    for (int i = gid * 256 + lid; i < total_pixels; i += stride) {
        if (target_alpha[i] >= 128) {
            acc_sum += pixel_weight[i];
            acc_cnt += 1.0f;
        }
    }
    l_sum[lid] = acc_sum;
    l_cnt[lid] = acc_cnt;
    barrier(CLK_LOCAL_MEM_FENCE);

    for (int off = 128; off > 0; off >>= 1) {
        if (lid < off) {
            l_sum[lid] += l_sum[lid + off];
            l_cnt[lid] += l_cnt[lid + off];
        }
        barrier(CLK_LOCAL_MEM_FENCE);
    }

    if (lid == 0) {
        partial_sums[gid] = l_sum[0];
        partial_counts[gid] = l_cnt[0];
    }
}

__kernel void scale_pixel_weights(
    __global const uchar *target_alpha,
    __global float *pixel_weight,
    int total_pixels,
    float scale
) {
    int idx = get_global_id(0);
    if (idx < total_pixels && target_alpha[idx] >= 128) {
        pixel_weight[idx] *= scale;
    }
}

__kernel void rasterize_shapes_region(
    __global float *canvas_rgb,
    __global float3 *canvas_lab,
    __global const GpuShape *shapes,
    int num_shapes,
    int img_w,
    int ux0,
    int uy0,
    int ux1,
    int uy1
) {
    __local float l_sn[64];
    __local float l_cs[64];
    __local float l_iw2[64];
    __local float l_ih2[64];

    int lid = get_local_id(1) * get_local_size(0) + get_local_id(0);
    if (lid < num_shapes && lid < 64) {
        GpuShape sh = shapes[lid];
        if (sh.shape_type == 16 || sh.shape_type == 2 || sh.shape_type == 4 || sh.shape_type == 32) {
            float theta = (float)sh.rot_deg * (M_PI_F / 180.0f);
            l_sn[lid] = sin(theta);
            l_cs[lid] = cos(theta);
            float fw = max(1.0f, (float)sh.w);
            float fh = max(1.0f, (float)sh.h);
            if (sh.shape_type == 2) {
                l_iw2[lid] = fw;
                l_ih2[lid] = fh;
            } else if (sh.shape_type == 4 || sh.shape_type == 32) {
                l_iw2[lid] = 1.0f / fw;
                l_ih2[lid] = 1.0f / fh;
            } else {
                l_iw2[lid] = 1.0f / (fw * fw);
                l_ih2[lid] = 1.0f / (fh * fh);
            }
        }
    }
    barrier(CLK_LOCAL_MEM_FENCE);

    int px = ux0 + get_global_id(0);
    int py = uy0 + get_global_id(1);
    if (px > ux1 || py > uy1) return;

    int idx = py * img_w + px;
    float cr = 0.0f;
    float cg = 0.0f;
    float cb = 0.0f;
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
        } else if (sh.shape_type == 2 || sh.shape_type == 4 || sh.shape_type == 16 || sh.shape_type == 32) {
            hit = inside_fh6_shape(sh.shape_type, px, py, sh.x, sh.y, l_iw2[s_i], l_ih2[s_i], l_sn[s_i], l_cs[s_i]);
        }

        if (hit) {
            if (!touched) {
                cr = canvas_rgb[idx * 3 + 0];
                cg = canvas_rgb[idx * 3 + 1];
                cb = canvas_rgb[idx * 3 + 2];
                touched = true;
            }
            float alpha = (float)sh.a * (1.0f / 255.0f);
            float inv_a = 1.0f - alpha;
            cr = inv_a * cr + alpha * (float)sh.r;
            cg = inv_a * cg + alpha * (float)sh.g;
            cb = inv_a * cb + alpha * (float)sh.b;
        }
    }

    if (touched) {
        canvas_rgb[idx * 3 + 0] = cr;
        canvas_rgb[idx * 3 + 1] = cg;
        canvas_rgb[idx * 3 + 2] = cb;
        canvas_lab[idx] = rgb255_to_oklab(cr, cg, cb);
    }
}

__kernel void mark_visible_shapes(
    __global const uchar *target_alpha,
    __global const GpuShape *shapes,
    int num_shapes,
    __global uint *vis_flags,
    int img_w,
    int img_h
) {
    int px = get_global_id(0);
    int py = get_global_id(1);
    if (px >= img_w || py >= img_h) return;
    int idx = py * img_w + px;
    if (target_alpha[idx] < 128) return;

    float trans = 1.0f;
    for (int s_i = num_shapes - 1; s_i >= 0; --s_i) {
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
        } else if (sh.shape_type == 2) {
            float theta = (float)sh.rot_deg * (M_PI_F / 180.0f);
            float sn = sin(theta);
            float cs = cos(theta);
            float fw = max(1.0f, (float)sh.w);
            float fh = max(1.0f, (float)sh.h);
            hit = inside_fh6_rotated_rect(px, py, sh.x, sh.y, fw, fh, sn, cs);
        } else if (sh.shape_type == 4) {
            float theta = (float)sh.rot_deg * (M_PI_F / 180.0f);
            float sn = sin(theta);
            float cs = cos(theta);
            float fw = max(1.0f, (float)sh.w);
            float fh = max(1.0f, (float)sh.h);
            hit = inside_fh6_rotated_triangle(px, py, sh.x, sh.y, 1.0f / fw, 1.0f / fh, sn, cs);
        } else if (sh.shape_type == 32) {
            float theta = (float)sh.rot_deg * (M_PI_F / 180.0f);
            float sn = sin(theta);
            float cs = cos(theta);
            float fw = max(1.0f, (float)sh.w);
            float fh = max(1.0f, (float)sh.h);
            hit = inside_fh6_half_circle(px, py, sh.x, sh.y, 1.0f / fw, 1.0f / fh, sn, cs);
        } else if (sh.shape_type == 16) {
            float theta = (float)sh.rot_deg * (M_PI_F / 180.0f);
            float sn = sin(theta);
            float cs = cos(theta);
            float fw = max(1.0f, (float)sh.w);
            float fh = max(1.0f, (float)sh.h);
            hit = inside_fh6_ellipse(px, py, sh.x, sh.y, 1.0f / (fw * fw), 1.0f / (fh * fh), sn, cs);
        }

        if (hit) {
            if (vis_flags[s_i] == 0u) {
                atomic_xchg(&vis_flags[s_i], 1u);
            }
            trans *= (1.0f - (float)sh.a * (1.0f / 255.0f));
            if (trans <= 0.004f) {
                break;
            }
        }
    }
}
