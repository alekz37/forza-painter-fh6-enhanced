# Graph Report - forza-painter-fh6-main  (2026-12-04)

## Corpus Check
- 92 files · ~148,599 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 1419 file(s) not represented in the graph (top: (none) 1402, .ini 9, .bat 6)
- WARNING: 1419 of 2918 files seen (49%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 2055 nodes · 5223 edges · 63 communities (52 shown, 11 thin omitted)
- Extraction: 94% EXTRACTED · 6% INFERRED · 0% AMBIGUOUS · INFERRED: 320 edges (avg confidence: 0.87)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- TextVinylWorkspace
- fonts.py
- generator_backend.py
- stroke_trace.py
- fh6_shape_catalog.py
- char_libraries.py
- asset_workspace.py
- pixel_art_geometry.py
- fh6_probe.py
- App
- ColorValuesEditor
- make_device
- run
- tr
- Theme
- load_ui_preferences
- app.py
- StateManager
- geometry_json.py
- pathlib
- main.py
- fh6_typecode_import.py
- ._build_generate_tab
- ._run_one_generation
- test_final_json_selection.py
- ._poll_queue
- workspace.py
- curved_trace.py
- geometry.py
- cli.py
- Changelog
- 변경 기록
- 更新日志
- Changelog
- sys
- Changelog
- utils.py
- estimate_typed_text_layers
- struct
- luma_band
- fh6_typecode_probe.py
- FH6 Layer Dump/Restore Development Notes
- fh6_layer_dump_restore.py
- benchmark_probes.py
- ._build_region_paint_tab
- find_font_for_text
- is_duplicate_image_name
- image_processor.py
- get_preset
- build_typecode_payload_from_mask
- README.md
- README.es-MX.md
- ctypes
- README.zh-CN.md
- README.ko-KR.md

## God Nodes (most connected - your core abstractions)
1. `App` - 198 edges
2. `TextVinylWorkspace` - 117 edges
3. `tr()` - 76 edges
4. `StateManager` - 35 edges
5. `prepare_generation_copies()` - 33 edges
6. `ColorValuesEditor` - 29 edges
7. `load_ui_preferences()` - 29 edges
8. `Changelog` - 28 edges
9. `변경 기록` - 28 edges
10. `Changelog` - 28 edges

## Surprising Connections (you probably didn't know these)
- `v1.9.2 / 2026-06-21` --references--> `prepare_first_pass()`  [INFERRED]
  CHANGELOG.md → src/region_painter/workflow.py
- `v1.6.1 / 2026-05-24` --references--> `luma_band()`  [INFERRED]
  CHANGELOG.md → src/preprocess/luma.py
- `v1.6.6 / 2026-05-26` --references--> `luma_band()`  [INFERRED]
  CHANGELOG.md → src/preprocess/luma.py
- `v1.9.7 / 2026-11-16` --references--> `luma_band()`  [INFERRED]
  CHANGELOG.md → src/preprocess/luma.py
- `v1.6.1 / 2026-05-24` --references--> `luma_band()`  [INFERRED]
  README.es-MX.md → src/preprocess/luma.py

## Import Cycles
- None detected.

## Communities (63 total, 11 thin omitted)

### Community 0 - "TextVinylWorkspace"
Cohesion: 0.06
Nodes (3): TextVinylWorkspace, _on_change(), on_ready()

### Community 1 - "fonts.py"
Cohesion: 0.05
Nodes (61): _all_font_entries(), clear_font_discovery_cache(), _count_text_chars(), coverage_message_key(), default_font_path_for_script(), default_fonts_for_script(), add(), discover_cjk_fonts() (+53 more)

### Community 2 - "generator_backend.py"
Cohesion: 0.06
Nodes (36): best_geometry_jsons(), build_generator_command(), build_generator_env(), _filtered_path(), final_output_json(), generated_jsons(), generated_preview_files(), generator_output_base() (+28 more)

### Community 3 - "stroke_trace.py"
Cohesion: 0.07
Nodes (56): _angle_diff(), _bar_max_width(), _bar_run_coverage(), build_stroke_typecode_shapes(), _clamp_bar_thickness(), _column_has_pixel(), _component_bounds(), _connected_components() (+48 more)

### Community 4 - "fh6_shape_catalog.py"
Cohesion: 0.05
Nodes (45): _candidate_catalog_paths(), catalog_csv_path(), _classify_preview_style(), get_primitive_type_code(), get_square_type_code(), is_known_type_code(), known_type_codes(), load_catalog() (+37 more)

### Community 5 - "char_libraries.py"
Cohesion: 0.05
Nodes (28): ui_font_name(), _chars_in_ranges(), filter_library(), filtered_char_count(), hangul_library(), hanzi_library(), hiragana_library(), _is_kana_char() (+20 more)

### Community 6 - "asset_workspace.py"
Cohesion: 0.08
Nodes (50): canonicalize_generator_json_outputs(), clear_all_filter_previews(), clear_all_tier1(), clear_all_tier2(), _clear_directory(), clear_legacy_ephemeral(), clear_legacy_session_cache(), _clear_tree() (+42 more)

### Community 7 - "pixel_art_geometry.py"
Cohesion: 0.09
Nodes (41): _analyze_payload_shapes(), analyze_pixel_art(), analyze_pixel_art_json(), build_typecode_json_from_grid(), build_typecode_json_from_path(), build_typecode_payload(), _clamp_byte(), _color_key() (+33 more)

### Community 8 - "fh6_probe.py"
Cohesion: 0.13
Nodes (52): auto_locate_count_table(), collect_count_addresses(), collect_memory_transition_matches(), compare_count_snapshot(), compare_memory_snapshot(), default_transition_candidates_path(), find_best_table_near_count(), find_best_table_near_count_fast() (+44 more)

### Community 10 - "ColorValuesEditor"
Cohesion: 0.08
Nodes (16): average_rgb(), ColorFormats, describe_color(), hex_to_rgb(), rgb_to_forza_hsb(), rgb_to_hex(), rgb_to_hsb(), rgb_to_hsl() (+8 more)

### Community 11 - "make_device"
Cohesion: 0.08
Nodes (16): device_env_overrides(), _device_number(), _enumerate_devices(), find_device(), find_device_by_label(), GpuDevice, _info_text(), list_gpu_devices() (+8 more)

### Community 12 - "run"
Cohesion: 0.06
Nodes (9): Color, Shape, TestColor, TestShape, FakeApp, run(), TestIncompleteResults, TestOutcomeAggregation (+1 more)

### Community 14 - "Theme"
Cohesion: 0.07
Nodes (19): _on_wheel(), Theme, _PreviewTokens, TextVinylThemeAdapter, bind_hover_help(), _enter(), create_help_button(), guard_combobox_against_mousewheel() (+11 more)

### Community 15 - "load_ui_preferences"
Cohesion: 0.08
Nodes (15): _clamp_channel(), get_last_color(), load_saved_colors(), _normalize_entry(), save_palette(), _serialize_rgba(), SharedColorPalette, _default_preferences() (+7 more)

### Community 16 - "app.py"
Cohesion: 0.08
Nodes (27): clear_session_location(), ensure_dirs(), extract_changelog_section(), _fallback_typecode_polygons(), fetch_text_url(), game_processes(), is_text_vinyl_typecode_json(), is_typecode_json() (+19 more)

### Community 17 - "StateManager"
Cohesion: 0.08
Nodes (5): StateManager, finalize(), get_status(), prepare_region_pass(), restore_checkpoint()

### Community 18 - "geometry_json.py"
Cohesion: 0.09
Nodes (18): drawable_shape_count(), _extract_shapes(), _infer_size(), load_geometry_payload(), _looks_like_background(), _normalize_color(), _normalize_data(), normalize_geometry_payload() (+10 more)

### Community 19 - "pathlib"
Cohesion: 0.08
Nodes (15): _filter_save_at(), modify_ini(), _copy_exe_preview(), _draw_shapes_to_canvas(), load_shapes_from_json(), _make_shape_mask_f32(), prune_shapes_for_region(), render_preview() (+7 more)

### Community 20 - "main.py"
Cohesion: 0.09
Nodes (23): GameProfile, get_profile(), iter_profiles(), calculate_CLivery(), diagnose_livery(), draw_memory_shape(), find_livery_signature(), get_pid() (+15 more)

### Community 21 - "fh6_typecode_import.py"
Cohesion: 0.13
Nodes (32): clamp_color(), close_handle(), decode(), decode_partial(), hx(), infer_font_block(), is_transparent_canvas_sentinel(), legacy_geometry_shape() (+24 more)

### Community 22 - "._build_generate_tab"
Cohesion: 0.10
Nodes (10): _on_configure(), _apply_canvas_width(), _bind_mousewheel(), _match_canvas_width(), _update_scroll_region(), _apply_scroll_region(), _bind_mousewheel(), _mousewheel() (+2 more)

### Community 23 - "._run_one_generation"
Cohesion: 0.09
Nodes (5): on_progress(), _reader(), _drain_generator_output(), _read_generator_output(), _job_runner()

### Community 24 - "test_final_json_selection.py"
Cohesion: 0.12
Nodes (8): FakeProc, _make_image(), _patch_out_dir(), run_generation(), SelectionApp, StoppingProc, TestGenerationSuccessSelection, TestImportListSelection

### Community 26 - "workspace.py"
Cohesion: 0.12
Nodes (19): append_text_masks_to_payload(), boundary_mask_center_specs(), build_boundary_mask_shapes(), is_fh6_mask_shape(), make_fh6_mask_shape(), partition_payload_shapes(), shape_mask_enabled(), shape_mask_role() (+11 more)

### Community 27 - "curved_trace.py"
Cohesion: 0.12
Nodes (19): build_curved_typecode_shapes(), count_curved_shapes_from_mask(), _decompose_grid_rectangles(), extra_shape_type_codes(), find_convex_corners(), _grid_get(), _make_shape(), _mask_to_grid() (+11 more)

### Community 28 - "geometry.py"
Cohesion: 0.16
Nodes (24): estimate_forza_font_layer_count(), build_geometry_from_mask(), build_geometry_from_text(), build_geometry_from_text_image(), build_typecode_from_text_image(), coerce_text_shape_mode_for_ui(), _fh6_type_code_for_shape_mode(), _glyph_bbox() (+16 more)

### Community 29 - "cli.py"
Cohesion: 0.12
Nodes (15): main(), parse_color(), find_cjk_font(), format_missing_chars(), build_typecode_from_text(), contains_cjk(), template_hint_for_shape_mode(), text_shape_mode_choices() (+7 more)

### Community 30 - "Changelog"
Cohesion: 0.08
Nodes (26): Changelog, v1.1.1 / 2026-05-20, v1.2.0 / 2026-05-20, v1.3.0 / 2026-05-21, v1.4.0 / 2026-05-21, v1.4.1 / 2026-05-21, v1.5.0 / 2026-05-22, v1.5.1 / 2026-05-22 (+18 more)

### Community 31 - "변경 기록"
Cohesion: 0.08
Nodes (26): v1.1.1 / 2026-05-20, v1.2.0 / 2026-05-20, v1.3.0 / 2026-05-21, v1.4.0 / 2026-05-21, v1.4.1 / 2026-05-21, v1.5.0 / 2026-05-22, v1.5.1 / 2026-05-22, v1.5.2 / 2026-05-22 (+18 more)

### Community 32 - "更新日志"
Cohesion: 0.08
Nodes (26): v1.1.1 / 2026-05-20, v1.2.0 / 2026-05-20, v1.3.0 / 2026-05-21, v1.4.0 / 2026-05-21, v1.4.1 / 2026-05-21, v1.5.0 / 2026-05-22, v1.5.1 / 2026-05-22, v1.5.2 / 2026-05-22 (+18 more)

### Community 33 - "Changelog"
Cohesion: 0.08
Nodes (25): Changelog, v1.3.0 / 2026-05-21, v1.4.0 / 2026-05-21, v1.4.1 / 2026-05-21, v1.5.0 / 2026-05-22, v1.5.1 / 2026-05-22, v1.5.2 / 2026-05-22, v1.5.3 / 2026-05-22 (+17 more)

### Community 34 - "sys"
Cohesion: 0.12
Nodes (12): add_colorbar(), build_accumulator(), generate_standalone_heatmap(), main(), render_comparison(), render_heatmap_image(), render_overlay(), render_preview() (+4 more)

### Community 35 - "Changelog"
Cohesion: 0.08
Nodes (25): Changelog, v1.1.1 / 2026-05-20, v1.2.0 / 2026-05-20, v1.3.0 / 2026-05-21, v1.4.0 / 2026-05-21, v1.4.1 / 2026-05-21, v1.5.0 / 2026-05-22, v1.5.1 / 2026-05-22 (+17 more)

### Community 36 - "utils.py"
Cohesion: 0.16
Nodes (15): worker(), draw_preview_ellipse_pillow(), image_to_photo(), pil_to_photo(), preview_scale(), preview_size_tuple(), render_geometry_json(), render_geometry_json_pillow() (+7 more)

### Community 37 - "estimate_typed_text_layers"
Cohesion: 0.16
Nodes (15): build_typecode_from_text_with_options(), count_drawable_trace_layers_from_mask(), count_trace_layers_from_mask(), estimate_typed_text_layers(), normalize_text_trace_method(), resolve_cell_size_for_layer_budget(), resolve_text_trace_pipeline(), text_trace_method_choices() (+7 more)

### Community 38 - "struct"
Cohesion: 0.23
Nodes (19): close_handle(), content_hash(), decode_layer(), finite(), hx(), layer_fingerprint_item(), log(), main() (+11 more)

### Community 39 - "luma_band"
Cohesion: 0.12
Nodes (14): v1.6.1 / 2026-05-24, v1.6.6 / 2026-05-26, v1.9.7 / 2026-11-16, v1.6.1 / 2026-05-24, v1.6.6 / 2026-05-26, v1.6.1 / 2026-05-24, v1.6.6 / 2026-05-26, v1.6.1 / 2026-05-24 (+6 more)

### Community 41 - "fh6_typecode_probe.py"
Cohesion: 0.21
Nodes (16): build_contains(), close_handle(), find_pid(), finite(), hx(), is_rw(), iter_regions(), layer_summary() (+8 more)

### Community 42 - "FH6 Layer Dump/Restore Development Notes"
Cohesion: 0.11
Nodes (16): Commands, Current Status, FH6 Layer Dump/Restore Development Notes, Known Stable Fields, Main App Boundary, Next Research Steps, Shape Findings, Unsafe Or Failed Approaches (+8 more)

### Community 43 - "fh6_layer_dump_restore.py"
Cohesion: 0.31
Nodes (17): build_parser(), compare_dumps(), copy_shape_from_layer(), export_dump(), fh6_modules(), find_pid(), iter_layer_pointers(), load_dump_blobs() (+9 more)

### Community 44 - "benchmark_probes.py"
Cohesion: 0.16
Nodes (8): benchmark_texts_for_script(), japanese_benchmark_examples(), JapaneseBenchmarkExample, primary_benchmark_text(), random_benchmark_text(), test_benchmark_texts_for_script(), test_random_benchmark_text_japanese(), test_random_benchmark_text_latin_pool()

### Community 45 - "._build_region_paint_tab"
Cohesion: 0.15
Nodes (8): _apply_region_scroll_region_1(), _apply_region_scroll_region_2(), _bind_region_mousewheel_1(), _bind_region_mousewheel_2(), _region_mousewheel_1(), _region_mousewheel_2(), _update_region_scroll_region_1(), _update_region_scroll_region_2()

### Community 46 - "find_font_for_text"
Cohesion: 0.19
Nodes (12): find_font_for_text(), estimate_traced_text_layers(), count_stroke_layers_from_mask(), _nearest_cardinal_angle(), test_normalize_strokes_mode(), test_overlap_latin_string_uses_cardinal_angles_only(), test_overlap_mode_fewer_layers_than_grid_for_latin(), test_skeleton_trace_method_uses_stroke_payload() (+4 more)

### Community 47 - "is_duplicate_image_name"
Cohesion: 0.21
Nodes (9): drop_duplicate_image_names(), image_name_key(), is_duplicate_image_name(), test_bmp_duplicates_are_rejected_like_other_supported_images(), test_different_extension_is_allowed(), test_drop_keeps_first_occurrence_and_unsupported_files(), test_extension_case_is_normalized(), test_same_stem_and_extension_is_a_duplicate_regardless_of_folder() (+1 more)

### Community 48 - "image_processor.py"
Cohesion: 0.19
Nodes (4): apply_selection_mask(), create_blank_mask(), _draw_shape_on_mask(), mask_from_canvas_shapes()

### Community 49 - "get_preset"
Cohesion: 0.22
Nodes (8): get_preset(), normalize_preset_id(), TextVinylPreset, test_cjk_presets_fit_layer_budget_and_cap_layers(), test_efficient_cjk_uses_rectangles(), test_normalize_preset_id_migrates_legacy_ids(), test_smooth_cjk_extra_enables_extra_shapes(), test_soft_cjk_uses_ellipses()

### Community 51 - "build_typecode_payload_from_mask"
Cohesion: 0.21
Nodes (10): build_typecode_payload_from_mask(), estimate_layer_count(), is_text_typecode_payload(), test_build_typecode_from_mask_circles(), test_build_typecode_from_mask_rectangles_use_square(), test_build_typecode_from_mask_triangles(), test_coerce_text_shape_mode_for_ui_maps_hidden_modes(), test_estimate_layer_count_typecode_payload() (+2 more)

### Community 52 - "README.md"
Cohesion: 0.17
Nodes (11): Experimental Full-Shape Import/Export, Experimental Region Paint, Generate JSON, Import JSON, Important Rules, Parallel images, Preview, Quick Start (+3 more)

### Community 53 - "README.es-MX.md"
Cohesion: 0.18
Nodes (9): Archivos de ejecución, Generar JSON, Importar JSON, Inicio rápido, Pintura por Regiones Experimental (Region Paint), Recursos, Reglas importantes, Solución de problemas (+1 more)

### Community 54 - "ctypes"
Cohesion: 0.38
Nodes (8): close_handle(), hx(), log(), main(), open_process(), parse_int(), read_memory(), write_memory()

### Community 55 - "README.zh-CN.md"
Cohesion: 0.18
Nodes (10): 从源码构建, 实验性区域绘制 (Region Paint), 导入 JSON, 常见问题, 必须注意, 快速开始, 效果预览, 生成 JSON (+2 more)

### Community 56 - "README.ko-KR.md"
Cohesion: 0.20
Nodes (9): JSON 가져오기, JSON 생성, 런타임 파일 위치, 리소스, 문제 해결, 미리보기, 빠른 시작, 실험적 영역 페인트 (Region Paint) (+1 more)

## Knowledge Gaps
- **11 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `App` connect `App` to `TextVinylWorkspace`, `utils.py`, `._region_redraw_overlay`, `make_device`, `run`, `tr`, `Theme`, `._build_region_paint_tab`, `app.py`, `StateManager`, `._on_language`, `._build_generate_tab`, `._run_one_generation`, `._poll_queue`?**
  _High betweenness centrality (0.187) - this node is a cross-community bridge._
- **Are the 5 inferred relationships involving `App` (e.g. with `Theme` and `StateManager`) actually correct?**
  _`App` has 5 INFERRED edges - model-reasoned connections that need verification._
- **Should `TextVinylWorkspace` be split into smaller, more focused modules?**
  _Cohesion score 0.059049207673060884 - nodes in this community are weakly interconnected._
- **Why does `TextVinylWorkspace` connect `TextVinylWorkspace` to `fonts.py`, `estimate_typed_text_layers`, `char_libraries.py`, `App`, `ColorValuesEditor`, `tr`, `Theme`, `load_ui_preferences`, `app.py`, `workspace.py`?**
  _High betweenness centrality (0.108) - this node is a cross-community bridge._
- **Are the 7 inferred relationships involving `TextVinylWorkspace` (e.g. with `App` and `Theme`) actually correct?**
  _`TextVinylWorkspace` has 7 INFERRED edges - model-reasoned connections that need verification._
- **Should `fonts.py` be split into smaller, more focused modules?**
  _Cohesion score 0.05350140056022409 - nodes in this community are weakly interconnected._
- **Are the 7 inferred relationships involving `tr()` (e.g. with `._tr()` and `._tr()`) actually correct?**
  _`tr()` has 7 INFERRED edges - model-reasoned connections that need verification._