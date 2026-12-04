# Graph Report - forza-painter-fh6-main  (2026-12-04)

## Corpus Check
- 151 files · ~191,416 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 1431 file(s) not represented in the graph (top: (none) 1404, .toml 9, .ini 9)
- WARNING: 1431 of 2990 files seen (48%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 2662 nodes · 6555 edges · 123 communities (94 shown, 29 thin omitted)
- Extraction: 94% EXTRACTED · 6% INFERRED · 0% AMBIGUOUS · INFERRED: 392 edges (avg confidence: 0.86)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `c408467d`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- TextVinylWorkspace
- fonts.py
- prepare_generation_copies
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
- controller.py
- decompose_mask_to_rectangles
- curved_trace.py
- geometry.py
- layout_options_from_writing_mode
- Changelog
- 변경 기록
- 更新日志
- Changelog
- sys
- Changelog
- render_text_mask
- opencl_ffi.rs
- struct
- luma_band
- steps
- fh6_typecode_probe.py
- FH6 Layer Dump/Restore Development Notes
- fh6_layer_dump_restore.py
- benchmark_probes.py
- ._build_region_paint_tab
- generator_backend.py
- pathlib
- image_processor.py
- dataclasses
- LiquidGlassController
- CharGridPicker
- README.md
- README.es-MX.md
- ctypes
- README.zh-CN.md
- README.ko-KR.md
- main.rs
- json
- common.ps1
- Tasks: [FEATURE NAME]
- ClContext
- _HelpBubble
- callApi
- gpu_engine.rs
- test_final_json_selection.py
- image_io.rs
- CharacterLibraryDialog
- load_normalized_geometry
- .run_subprocess
- Feature Specification: [FEATURE NAME]
- Implementation Plan: Native GPU Engine (`forza-painter-turbo.exe`)
- Core Principles
- cli.py
- mandarin_chars.py
- Core Principles
- Implementation Plan: [FEATURE]
- image_io.rs
- cl_uint
- Tasks: Native GPU Engine (`forza-painter-turbo.exe`)
- modify_ini
- load_sym
- cli.rs
- ._poll_queue
- [CHECKLIST TYPE] Checklist: [FEATURE NAME]
- batch_select.rs
- Benchmark Results: Legacy vs Turbo GPU (RTX 4080 SUPER)
- forza-painter-turbo
- .create_best_gpu
- re
- Feature Specification: Turbo v0.2.0 Precision & Layer-Efficiency Upgrades
- cl_bitfield
- Benchmark Comparison: Legacy vs Turbo v0.1.0 vs Turbo v0.2.0 (RTX 4080 SUPER)
- 002-turbo-precision-quality/tasks.md
- ClProgram
- mandarin_character_library
- json
- ._tr
- _normalize_color
- test_text_char_libraries.py
- Theme
- ._build_text_entry_section
- build_generator_env
- char_grid_picker.py
- Forza Painter FH6 — Turbo GPU Fork: Confronto con il Progetto Originale
- FakeApp
- fh6_vinyl_resources.py
- StoppingProc
- TestShapeTypeEnum
- 003-liquid-glass-ui/tasks.md

## God Nodes (most connected - your core abstractions)
1. `App` - 198 edges
2. `TextVinylWorkspace` - 116 edges
3. `tr()` - 105 edges
4. `LiquidGlassController` - 80 edges
5. `load_ui_preferences()` - 37 edges
6. `prepare_generation_copies()` - 35 edges
7. `StateManager` - 34 edges
8. `ColorValuesEditor` - 29 edges
9. `Changelog` - 28 edges
10. `변경 기록` - 28 edges

## Surprising Connections (you probably didn't know these)
- `Functional Requirements` --references--> `App`  [INFERRED]
  specs/003-liquid-glass-ui/spec.md → src/app.py
- `Technical Design` --references--> `App`  [INFERRED]
  specs/003-liquid-glass-ui/plan.md → src/app.py
- `v1.6.1 / 2026-05-24` --references--> `luma_band()`  [INFERRED]
  CHANGELOG.md → src/preprocess/luma.py
- `v1.6.6 / 2026-05-26` --references--> `luma_band()`  [INFERRED]
  CHANGELOG.md → src/preprocess/luma.py
- `v1.9.7 / 2026-11-16` --references--> `luma_band()`  [INFERRED]
  CHANGELOG.md → src/preprocess/luma.py

## Import Cycles
- None detected.

## Communities (123 total, 29 thin omitted)

### Community 1 - "fonts.py"
Cohesion: 0.07
Nodes (52): _all_font_entries(), _count_text_chars(), default_font_path_for_script(), default_fonts_for_script(), add(), discover_cjk_fonts(), discover_fonts_for_script(), discover_fonts_for_script_cached() (+44 more)

### Community 2 - "prepare_generation_copies"
Cohesion: 0.13
Nodes (11): final_output_json(), generated_jsons(), prepare_generation_copies(), dirs(), TestConcurrentCopyAllocation, run(), run(), TestExactJsonOwnership (+3 more)

### Community 3 - "stroke_trace.py"
Cohesion: 0.07
Nodes (49): _angle_diff(), _bar_max_width(), _bar_run_coverage(), build_stroke_typecode_shapes(), _clamp_bar_thickness(), _column_has_pixel(), _component_bounds(), _connected_components() (+41 more)

### Community 4 - "fh6_shape_catalog.py"
Cohesion: 0.05
Nodes (44): _candidate_catalog_paths(), catalog_csv_path(), _classify_preview_style(), get_primitive_type_code(), get_square_type_code(), is_known_type_code(), known_type_codes(), load_catalog() (+36 more)

### Community 5 - "char_libraries.py"
Cohesion: 0.20
Nodes (12): _chars_in_ranges(), hangul_library(), hiragana_library(), _is_kana_char(), _is_kanji_char(), kanji_library(), katakana_library(), latin_extended_library() (+4 more)

### Community 6 - "asset_workspace.py"
Cohesion: 0.08
Nodes (52): canonicalize_generator_json_outputs(), clear_all_filter_previews(), clear_all_tier1(), clear_all_tier2(), _clear_directory(), clear_legacy_ephemeral(), clear_legacy_session_cache(), _clear_tree() (+44 more)

### Community 7 - "pixel_art_geometry.py"
Cohesion: 0.09
Nodes (41): _analyze_payload_shapes(), analyze_pixel_art(), analyze_pixel_art_json(), build_typecode_json_from_grid(), build_typecode_json_from_path(), build_typecode_payload(), _clamp_byte(), _color_key() (+33 more)

### Community 8 - "fh6_probe.py"
Cohesion: 0.17
Nodes (39): auto_locate_count_table(), find_best_table_near_count(), find_best_table_near_count_fast(), find_count_candidates(), find_first_pattern_in_typed_regions(), find_table_at_known_group_delta(), format_bytes(), inspect_count_address() (+31 more)

### Community 10 - "ColorValuesEditor"
Cohesion: 0.08
Nodes (16): average_rgb(), ColorFormats, describe_color(), hex_to_rgb(), rgb_to_forza_hsb(), rgb_to_hex(), rgb_to_hsb(), rgb_to_hsl() (+8 more)

### Community 11 - "make_device"
Cohesion: 0.08
Nodes (16): device_env_overrides(), _device_number(), _enumerate_devices(), find_device(), find_device_by_label(), GpuDevice, _info_text(), list_gpu_devices() (+8 more)

### Community 12 - "run"
Cohesion: 0.16
Nodes (5): PreprocessError, run(), TestIncompleteResults, TestOutcomeAggregation, TestWorkerExceptions

### Community 14 - "Theme"
Cohesion: 0.11
Nodes (13): _on_wheel(), bind_hover_help(), _enter(), create_help_button(), guard_combobox_against_mousewheel(), _bind_children(), _bind_wheel_targets(), _on_wheel() (+5 more)

### Community 15 - "load_ui_preferences"
Cohesion: 0.08
Nodes (15): _clamp_channel(), get_last_color(), load_saved_colors(), _normalize_entry(), save_palette(), _serialize_rgba(), SharedColorPalette, _default_preferences() (+7 more)

### Community 16 - "app.py"
Cohesion: 0.09
Nodes (31): worker(), draw_preview_ellipse_pillow(), ensure_dirs(), extract_changelog_section(), _fallback_typecode_polygons(), fetch_text_url(), game_processes(), image_to_photo() (+23 more)

### Community 17 - "StateManager"
Cohesion: 0.09
Nodes (5): StateManager, finalize(), get_status(), prepare_region_pass(), restore_checkpoint()

### Community 18 - "geometry_json.py"
Cohesion: 0.19
Nodes (11): _extract_shapes(), _infer_size(), load_geometry_payload(), _looks_like_background(), _normalize_data(), normalize_geometry_payload(), _normalize_shape(), _normalize_type() (+3 more)

### Community 19 - "pathlib"
Cohesion: 0.13
Nodes (11): _copy_exe_preview(), _draw_shapes_to_canvas(), load_shapes_from_json(), _make_shape_mask_f32(), prune_shapes_for_region(), render_preview(), render_preview_high_quality(), render_shapes_to_array() (+3 more)

### Community 20 - "main.py"
Cohesion: 0.09
Nodes (24): GameProfile, get_profile(), iter_profiles(), calculate_CLivery(), diagnose_livery(), draw_memory_shape(), find_livery_signature(), get_pid() (+16 more)

### Community 21 - "fh6_typecode_import.py"
Cohesion: 0.11
Nodes (38): normalize_typecode_name(), parse_preview_int(), shape_has_typecode_marker(), typecode_preview_type_code(), typecode_preview_word(), clamp_color(), close_handle(), decode() (+30 more)

### Community 22 - "._build_generate_tab"
Cohesion: 0.10
Nodes (10): _on_configure(), _apply_canvas_width(), _bind_mousewheel(), _match_canvas_width(), _update_scroll_region(), _apply_scroll_region(), _bind_mousewheel(), _mousewheel() (+2 more)

### Community 23 - "._run_one_generation"
Cohesion: 0.08
Nodes (5): on_progress(), _reader(), _drain_generator_output(), _read_generator_output(), _job_runner()

### Community 24 - "controller.py"
Cohesion: 0.06
Nodes (10): _is_windows_admin(), _apply_win32_dark_titlebar(), _attach_drag_drop(), launch_liquid_glass_ui(), _on_started(), app_title(), TestBackendEngineResolution, TestEnginePreferences (+2 more)

### Community 26 - "decompose_mask_to_rectangles"
Cohesion: 0.21
Nodes (11): decompose_mask_to_rectangles(), normalize_trace_cell_size(), make_fh6_mask_shape(), build_overflow_bitmap(), build_polish_mask_rectangles(), build_polish_mask_shapes(), estimate_polish_mask_layers(), _load_pillow() (+3 more)

### Community 27 - "curved_trace.py"
Cohesion: 0.16
Nodes (15): build_curved_typecode_shapes(), count_curved_shapes_from_mask(), _decompose_grid_rectangles(), extra_shape_type_codes(), find_convex_corners(), _grid_get(), _make_shape(), _mask_to_grid() (+7 more)

### Community 28 - "geometry.py"
Cohesion: 0.07
Nodes (41): estimate_forza_font_layer_count(), build_typecode_from_text_with_options(), build_typecode_payload_from_mask(), coerce_text_shape_mode_for_ui(), count_drawable_trace_layers_from_mask(), count_trace_layers_from_mask(), estimate_typed_text_layers(), _fh6_type_code_for_shape_mode() (+33 more)

### Community 29 - "layout_options_from_writing_mode"
Cohesion: 0.18
Nodes (9): find_cjk_font(), default_writing_mode_for_script(), layout_options_from_writing_mode(), normalize_writing_mode(), TextLayoutOptions, test_default_writing_mode_is_horizontal_ltr_for_all_scripts(), test_normalize_writing_mode_falls_back_to_ltr(), test_vertical_columns_rtl_changes_horizontal_extent() (+1 more)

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
Nodes (24): Changelog, v1.3.0 / 2026-05-21, v1.4.0 / 2026-05-21, v1.4.1 / 2026-05-21, v1.5.0 / 2026-05-22, v1.5.1 / 2026-05-22, v1.5.2 / 2026-05-22, v1.5.3 / 2026-05-22 (+16 more)

### Community 34 - "sys"
Cohesion: 0.18
Nodes (8): add_colorbar(), build_accumulator(), generate_standalone_heatmap(), main(), render_comparison(), render_heatmap_image(), render_overlay(), render_preview()

### Community 35 - "Changelog"
Cohesion: 0.08
Nodes (25): Changelog, v1.1.1 / 2026-05-20, v1.2.0 / 2026-05-20, v1.3.0 / 2026-05-21, v1.4.0 / 2026-05-21, v1.4.1 / 2026-05-21, v1.5.0 / 2026-05-22, v1.5.1 / 2026-05-22 (+17 more)

### Community 36 - "render_text_mask"
Cohesion: 0.16
Nodes (24): find_font_for_text(), estimate_traced_text_layers(), _glyph_bbox(), _load_pillow(), _load_text_font(), _render_horizontal_ltr_mask(), render_text_mask(), _render_vertical_mask() (+16 more)

### Community 37 - "opencl_ffi.rs"
Cohesion: 0.10
Nodes (29): cl_bool, cl_event, CL_FALSE, cl_int, CL_SUCCESS, CL_TRUE, cl_ulong, FnBuildProgram (+21 more)

### Community 38 - "struct"
Cohesion: 0.22
Nodes (19): close_handle(), content_hash(), decode_layer(), finite(), hx(), layer_fingerprint_item(), log(), main() (+11 more)

### Community 39 - "luma_band"
Cohesion: 0.14
Nodes (12): v1.6.1 / 2026-05-24, v1.6.6 / 2026-05-26, v1.9.7 / 2026-11-16, v1.6.1 / 2026-05-24, v1.6.6 / 2026-05-26, v1.6.1 / 2026-05-24, v1.6.6 / 2026-05-26, v1.6.1 / 2026-05-24 (+4 more)

### Community 40 - "steps"
Cohesion: 0.05
Nodes (37): args, inputs, integration, spec, speckit_review_plan_verdict, speckit_review_spec_verdict, default, prompt (+29 more)

### Community 41 - "fh6_typecode_probe.py"
Cohesion: 0.23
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
Cohesion: 0.17
Nodes (8): _apply_region_scroll_region_1(), _apply_region_scroll_region_2(), _bind_region_mousewheel_1(), _bind_region_mousewheel_2(), _region_mousewheel_1(), _region_mousewheel_2(), _update_region_scroll_region_1(), _update_region_scroll_region_2()

### Community 46 - "generator_backend.py"
Cohesion: 0.12
Nodes (23): best_geometry_jsons(), build_generator_command(), generated_preview_files(), generator_output_base(), generator_output_dir(), generator_preview_path(), geometry_shape_count(), _get_preprocess_mode() (+15 more)

### Community 47 - "pathlib"
Cohesion: 0.21
Nodes (9): drop_duplicate_image_names(), image_name_key(), is_duplicate_image_name(), test_bmp_duplicates_are_rejected_like_other_supported_images(), test_different_extension_is_allowed(), test_drop_keeps_first_occurrence_and_unsupported_files(), test_extension_case_is_normalized(), test_same_stem_and_extension_is_a_duplicate_regardless_of_folder() (+1 more)

### Community 48 - "image_processor.py"
Cohesion: 0.19
Nodes (4): apply_selection_mask(), create_blank_mask(), _draw_shape_on_mask(), mask_from_canvas_shapes()

### Community 49 - "dataclasses"
Cohesion: 0.08
Nodes (12): Color, Shape, get_preset(), normalize_preset_id(), TextVinylPreset, TestColor, TestShape, test_cjk_presets_fit_layer_budget_and_cap_layers() (+4 more)

### Community 50 - "LiquidGlassController"
Cohesion: 0.06
Nodes (19): Implementation Plan: Liquid Glass UI Prototype, Technical Design, Feature Specification: Liquid Glass UI Prototype (`pywebview` + Edge WebView2), Functional Requirements, Goal, Success Criteria, turbo_generator_available(), _app_helpers() (+11 more)

### Community 52 - "README.md"
Cohesion: 0.17
Nodes (11): Experimental Full-Shape Import/Export, Experimental Region Paint, Generate JSON, Import JSON, Important Rules, Parallel images, Preview, Quick Start (+3 more)

### Community 53 - "README.es-MX.md"
Cohesion: 0.20
Nodes (9): Archivos de ejecución, Generar JSON, Importar JSON, Inicio rápido, Pintura por Regiones Experimental (Region Paint), Recursos, Reglas importantes, Solución de problemas (+1 more)

### Community 54 - "ctypes"
Cohesion: 0.38
Nodes (8): close_handle(), hx(), log(), main(), open_process(), parse_int(), read_memory(), write_memory()

### Community 55 - "README.zh-CN.md"
Cohesion: 0.18
Nodes (10): 从源码构建, 实验性区域绘制 (Region Paint), 导入 JSON, 常见问题, 必须注意, 快速开始, 效果预览, 生成 JSON (+2 more)

### Community 56 - "README.ko-KR.md"
Cohesion: 0.18
Nodes (9): JSON 가져오기, JSON 생성, 런타임 파일 위치, 리소스, 문제 해결, 미리보기, 빠른 시작, 실험적 영역 페인트 (Region Paint) (+1 more)

### Community 63 - "main.rs"
Cohesion: 0.12
Nodes (12): gpu_shape_to_record(), GeometryPayload, load_resume_shapes(), replace_file_with_retry(), roundtrips_geometry_json(), save_geometry_atomic(), ShapeRecord, default_output_prefix() (+4 more)

### Community 64 - "json"
Cohesion: 0.20
Nodes (10): load_normalized_geometry(), _apply_preprocess(), compute_quality_metrics(), generate_benchmark_images(), main(), make_logo_image(), make_scene_image(), make_sprite_image() (+2 more)

### Community 65 - "common.ps1"
Cohesion: 0.16
Nodes (20): ConvertTo-AsciiJson(), Find-SpecifyRoot(), Format-SpecKitCommand(), Get-CurrentBranch(), Get-FeaturePathsEnv(), Get-InvokeSeparator(), Get-NormalizedPriority(), Get-Python3Command() (+12 more)

### Community 66 - "Tasks: [FEATURE NAME]"
Cohesion: 0.07
Nodes (26): Dependencies & Execution Order, Format: `[ID] [P?] [Story] Description`, Implementation for User Story 1, Implementation for User Story 2, Implementation for User Story 3, Implementation Strategy, Incremental Delivery, MVP First (User Story 1 Only) (+18 more)

### Community 67 - "ClContext"
Cohesion: 0.13
Nodes (8): cl_command_queue, cl_context, cl_kernel, cl_mem, ClBuffer, ClContext, ClKernel, ClProgram<'a>

### Community 68 - "_HelpBubble"
Cohesion: 0.25
Nodes (3): _HelpBubble, _tip_enter(), _tip_leave()

### Community 69 - "callApi"
Cohesion: 0.10
Nodes (7): LiquidGlassApp, callApi(), listeners, onEvent(), waitForApi(), GenerateTab, ImportTab

### Community 70 - "gpu_engine.rs"
Cohesion: 0.16
Nodes (9): CDF_WG_SIZE, compute_ellipse_bbox(), EVAL_WG_SIZE, GpuEngine, GpuSession, GpuShape, MAX_CANDIDATES_PER_STEP, REDUCE_CHUNK (+1 more)

### Community 71 - "test_final_json_selection.py"
Cohesion: 0.15
Nodes (7): FakeProc, _make_image(), _patch_out_dir(), run_generation(), SelectionApp, TestGenerationSuccessSelection, TestImportListSelection

### Community 72 - "image_io.rs"
Cohesion: 0.23
Nodes (3): GeneratorSettings, parse_bool(), parses_all_ini_keys()

### Community 75 - ".run_subprocess"
Cohesion: 0.25
Nodes (3): clear_session_location(), helper_command(), load_session_location()

### Community 76 - "Feature Specification: [FEATURE NAME]"
Cohesion: 0.15
Nodes (12): Assumptions, Edge Cases, Feature Specification: [FEATURE NAME], Functional Requirements, Key Entities *(include if feature involves data)*, Measurable Outcomes, Requirements *(mandatory)*, Success Criteria *(mandatory)* (+4 more)

### Community 77 - "Implementation Plan: Native GPU Engine (`forza-painter-turbo.exe`)"
Cohesion: 0.15
Nodes (11): Implementation Plan: Native GPU Engine (`forza-painter-turbo.exe`), Project Structure, Summary, Technical Context, Feature Specification: Native GPU Engine (`forza-painter-turbo.exe`), Functional Requirements, Success Criteria, User Scenarios & Testing (+3 more)

### Community 78 - "Core Principles"
Cohesion: 0.18
Nodes (10): Core Principles, Governance, [PRINCIPLE_1_NAME], [PRINCIPLE_2_NAME], [PRINCIPLE_3_NAME], [PRINCIPLE_4_NAME], [PRINCIPLE_5_NAME], [PROJECT_NAME] Constitution (+2 more)

### Community 79 - "cli.py"
Cohesion: 0.18
Nodes (21): main(), parse_color(), format_missing_chars(), validate_text_coverage(), build_geometry_from_mask(), build_geometry_from_text(), build_geometry_from_text_image(), build_typecode_from_text() (+13 more)

### Community 80 - "mandarin_chars.py"
Cohesion: 0.15
Nodes (8): clear_font_discovery_cache(), coverage_message_key(), FontRecommendation, gb2312_level1_chars(), is_cjk_char(), is_hangul_char(), text_contains_hangul(), text_scripts()

### Community 81 - "Core Principles"
Cohesion: 0.22
Nodes (8): Core Principles, Development Workflow, Forza Painter FH6 Constitution, I. Drop-In Compatibility, II. Non-Destructive Legacy Fallback, III. Objective Benchmarks & Gated Progression, IV. Test-First & Contract Verification, V. Standalone Portability & TDR Safety

### Community 82 - "Implementation Plan: [FEATURE]"
Cohesion: 0.22
Nodes (8): Complexity Tracking, Constitution Check, Documentation (this feature), Implementation Plan: [FEATURE], Project Structure, Source Code (repository root), Summary, Technical Context

### Community 83 - "image_io.rs"
Cohesion: 0.20
Nodes (4): load_target_image(), LoadedImage, repeated_preview_overwrites_succeed(), save_preview_png()

### Community 84 - "cl_uint"
Cohesion: 0.17
Nodes (12): CL_DEVICE_BOARD_NAME_AMD, CL_DEVICE_GLOBAL_MEM_SIZE, CL_DEVICE_HOST_UNIFIED_MEMORY, CL_DEVICE_MAX_COMPUTE_UNITS, CL_DEVICE_MAX_WORK_GROUP_SIZE, CL_DEVICE_NAME, CL_DEVICE_TYPE, CL_DEVICE_VENDOR (+4 more)

### Community 85 - "Tasks: Native GPU Engine (`forza-painter-turbo.exe`)"
Cohesion: 0.25
Nodes (7): Phase 0: Setup & Benchmark Baseline, Phase 1: Rust Scaffold, Dynamic OpenCL Loader & Gate 1, Phase 2: Single-Shape 100% GPU Engine (`K = 1`) & Gate 2, Phase 3: Error-Weighted Importance Sampling & Gate 3, Phase 4: Multi-Shape Spatial Non-Overlapping Batching (`Top-K`) & Gate 4, Phase 5: App Integration, Contract Tests & Graphify, Tasks: Native GPU Engine (`forza-painter-turbo.exe`)

### Community 87 - "modify_ini"
Cohesion: 0.20
Nodes (5): v1.9.2 / 2026-06-21, _filter_save_at(), modify_ini(), _p(), prepare_first_pass()

### Community 88 - "load_sym"
Cohesion: 0.53
Nodes (3): GetProcAddress(), load_sym(), LoadLibraryA()

### Community 89 - "cli.rs"
Cohesion: 0.53
Nodes (4): CliArgs, parse_args(), parses_go_compatible_flags(), print_usage()

### Community 91 - "[CHECKLIST TYPE] Checklist: [FEATURE NAME]"
Cohesion: 0.40
Nodes (4): [Category 1], [Category 2], [CHECKLIST TYPE] Checklist: [FEATURE NAME], Notes

### Community 92 - "batch_select.rs"
Cohesion: 0.43
Nodes (6): BatchPolicy, caps_batch_at_save_at_milestone(), effective_batch_limit(), mk_shape(), select_disjoint_batch(), selects_non_overlapping_within_threshold()

### Community 93 - "Benchmark Results: Legacy vs Turbo GPU (RTX 4080 SUPER)"
Cohesion: 0.50
Nodes (3): 500-Layer Comparison (Gates 2, 3, and 4), Benchmark Results: Legacy vs Turbo GPU (RTX 4080 SUPER), Full `balanced` Preset (1800 Layers) on Turbo

### Community 95 - ".create_best_gpu"
Cohesion: 0.32
Nodes (6): cl_device_id, cl_platform_id, device_u32(), device_u64(), device_usize(), DeviceDescriptor

### Community 96 - "re"
Cohesion: 0.16
Nodes (9): _anchor(), _link_labels(), _main(), replace_section(), SectionCandidate, SectionDiagnostic, SectionReplacementError, validate_section_selector() (+1 more)

### Community 97 - "Feature Specification: Turbo v0.2.0 Precision & Layer-Efficiency Upgrades"
Cohesion: 0.25
Nodes (6): Implementation Plan: Turbo v0.2.0 Precision & Layer-Efficiency, Technical Design, Feature Specification: Turbo v0.2.0 Precision & Layer-Efficiency Upgrades, Functional Requirements, Goal, Success Criteria

### Community 99 - "cl_bitfield"
Cohesion: 0.29
Nodes (7): cl_bitfield, CL_DEVICE_TYPE_ALL, CL_DEVICE_TYPE_GPU, CL_MEM_COPY_HOST_PTR, CL_MEM_READ_ONLY, CL_MEM_READ_WRITE, CL_MEM_WRITE_ONLY

### Community 100 - "Benchmark Comparison: Legacy vs Turbo v0.1.0 vs Turbo v0.2.0 (RTX 4080 SUPER)"
Cohesion: 0.50
Nodes (3): 300-Layer & 500-Layer Comparison, Benchmark Comparison: Legacy vs Turbo v0.1.0 vs Turbo v0.2.0 (RTX 4080 SUPER), Full `balanced` Preset (1800 Layers)

### Community 102 - "ClProgram"
Cohesion: 0.33
Nodes (3): cl_program, ClProgram, info_string()

### Community 103 - "mandarin_character_library"
Cohesion: 0.29
Nodes (4): hanzi_library(), filter_mandarin_library(), gb2312_hanzi_chars(), mandarin_character_library()

### Community 105 - "json"
Cohesion: 0.24
Nodes (13): collect_count_addresses(), collect_memory_transition_matches(), compare_count_snapshot(), compare_memory_snapshot(), default_transition_candidates_path(), group_matches_by_address(), load_transition_candidate_addresses(), main() (+5 more)

### Community 108 - "_normalize_color"
Cohesion: 0.24
Nodes (4): _normalize_color(), clamp_byte(), TestClampByte, TestNormalizeColor

### Community 109 - "test_text_char_libraries.py"
Cohesion: 0.18
Nodes (6): filter_library(), paginate_chars(), paginate_library(), test_all_chars_single_codepoint(), test_filter_finds_known_chars(), test_paginate_slice_length()

### Community 111 - "Theme"
Cohesion: 0.29
Nodes (3): Theme, _PreviewTokens, TextVinylThemeAdapter

### Community 113 - "build_generator_env"
Cohesion: 0.36
Nodes (3): build_generator_env(), _filtered_path(), TestGeneratorEnv

### Community 114 - "char_grid_picker.py"
Cohesion: 0.29
Nodes (4): ui_font_name(), filtered_char_count(), library_total(), test_paginate_library_without_full_list()

### Community 116 - "Forza Painter FH6 — Turbo GPU Fork: Confronto con il Progetto Originale"
Cohesion: 0.33
Nodes (5): 1. Confronto Architetturale e Funzionale, 2. Benchmark Reali (NVIDIA GeForce RTX 4080 SUPER), 3. Build e Test del Fork, Forza Painter FH6 — Turbo GPU Fork: Confronto con il Progetto Originale, Preset completo `balanced` (1800 layer a `1400×1400`)

### Community 118 - "fh6_vinyl_resources.py"
Cohesion: 0.70
Nodes (4): load_vinyl_polygons(), resource_path_for_type_code(), type_code_to_resource(), vinyl_resource_roots()

## Knowledge Gaps
- **2 isolated node(s):** `ClProgram<'a>`, `forza-painter-turbo`
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 762 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **29 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `App` connect `App` to `.run_subprocess`, `make_device`, `tr`, `Theme`, `._build_region_paint_tab`, `app.py`, `run`, `LiquidGlassController`, `._build_generate_tab`, `._run_one_generation`, `._region_update_button_states`, `._region_redraw_overlay`, `._poll_queue`?**
  _High betweenness centrality (0.121) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `App` (e.g. with `Technical Design` and `Functional Requirements`) actually correct?**
  _`App` has 3 INFERRED edges - model-reasoned connections that need verification._
- **What connects `ClProgram<'a>`, `forza-painter-turbo` to the rest of the system?**
  _2 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `fonts.py` be split into smaller, more focused modules?**
  _Cohesion score 0.06666666666666667 - nodes in this community are weakly interconnected._
- **Why does `TextVinylWorkspace` connect `TextVinylWorkspace` to `fonts.py`, `._build_options_panel`, `._panel`, `CharacterLibraryDialog`, `ColorValuesEditor`, `._tr`, `.build`, `tr`, `Path`, `Theme`, `app.py`, `mandarin_chars.py`, `._build_text_entry_section`, `load_ui_preferences`, `geometry.py`?**
  _High betweenness centrality (0.070) - this node is a cross-community bridge._
- **Are the 6 inferred relationships involving `TextVinylWorkspace` (e.g. with `Theme` and `DiscoveredFont`) actually correct?**
  _`TextVinylWorkspace` has 6 INFERRED edges - model-reasoned connections that need verification._
- **Should `prepare_generation_copies` be split into smaller, more focused modules?**
  _Cohesion score 0.13225371120107962 - nodes in this community are weakly interconnected._