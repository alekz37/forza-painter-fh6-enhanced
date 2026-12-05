# Graph Report - forza-painter-fh6-main  (2026-12-05)

## Corpus Check
- 154 files · ~189,307 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 1431 file(s) not represented in the graph (top: (none) 1404, .toml 9, .ini 9)
- WARNING: 1431 of 2993 files seen (48%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 2387 nodes · 5798 edges · 112 communities (90 shown, 22 thin omitted)
- Extraction: 94% EXTRACTED · 6% INFERRED · 0% AMBIGUOUS · INFERRED: 357 edges (avg confidence: 0.86)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `da9f19f9`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- TextTab
- prepare_generation_copies
- generator_backend.py
- stroke_trace.py
- forza_fonts.py
- char_libraries.py
- asset_workspace.py
- pixel_art_geometry.py
- fh6_probe.py
- RegionTab
- fh6_shape_catalog.py
- make_device
- run
- tr
- GenerateTab
- load_ui_preferences
- app.py
- StateManager
- geometry_json.py
- geometry.py
- main.py
- fh6_typecode_import.py
- GpuShape
- RegionPaintMixin
- launch_liquid_glass_ui
- .init
- import_template.py
- workflow.py
- layer_masks.py
- curved_trace.py
- Changelog
- 변경 기록
- 更新日志
- Changelog
- sys
- Changelog
- TestBackendEngineResolution
- opencl_ffi.rs
- struct
- luma_band
- steps
- fh6_typecode_probe.py
- FH6 Layer Dump/Restore Development Notes
- fh6_layer_dump_restore.py
- benchmark_probes.py
- callApi
- ShapeCatalog
- pathlib
- image_processor.py
- dataclasses
- LiquidGlassController
- ._run_one_generation
- README.md
- README.es-MX.md
- ctypes
- README.zh-CN.md
- README.ko-KR.md
- LiquidGlassController
- main.rs
- bench_generators.py
- common.ps1
- Tasks: [FEATURE NAME]
- ClContext
- ExportMixin
- InGamePreviewModal
- gpu_engine.rs
- test_final_json_selection.py
- image_io.rs
- text_mixin.py
- load_normalized_geometry
- generator_output_base
- Feature Specification: [FEATURE NAME]
- Implementation Plan: Native GPU Engine (`forza-painter-turbo.exe`)
- Core Principles
- cli.py
- Feature Specification: Dynamic Shape Selection (Rotated Ellipse + Rotated Rectangle)
- Core Principles
- Implementation Plan: [FEATURE]
- image_io.rs
- ImportTab
- Tasks: Native GPU Engine (`forza-painter-turbo.exe`)
- Implementation Plan: Dynamic Shape Selection
- controller.py
- load_sym
- Technical Design
- Tasks: 004-dynamic-shape-selection
- [CHECKLIST TYPE] Checklist: [FEATURE NAME]
- batch_select.rs
- Benchmark Results: Legacy vs Turbo GPU (RTX 4080 SUPER)
- forza-painter-turbo
- clamp_byte
- prepare_first_pass
- Feature Specification: Turbo v0.2.0 Precision & Layer-Efficiency Upgrades
- build_generator_env
- find_font_for_text
- Benchmark Comparison: Legacy vs Turbo v0.1.0 vs Turbo v0.2.0 (RTX 4080 SUPER)
- 002-turbo-precision-quality/tasks.md
- threading
- json_io.rs
- fonts.py
- cl_uint
- json
- .create_best_gpu
- cl_bitfield
- cli.rs
- ClProgram

## God Nodes (most connected - your core abstractions)
1. `LiquidGlassController` - 100 edges
2. `tr()` - 55 edges
3. `callApi()` - 47 edges
4. `StateManager` - 35 edges
5. `prepare_generation_copies()` - 33 edges
6. `InGamePreviewModal` - 31 edges
7. `TextTab` - 30 edges
8. `TextVinylMixin` - 30 edges
9. `Changelog` - 29 edges
10. `load_ui_preferences()` - 29 edges

## Surprising Connections (you probably didn't know these)
- `v1.9.2 / 2026-06-21` --references--> `prepare_first_pass()`  [INFERRED]
  CHANGELOG.md → src/region_painter/workflow.py
- `Technical Design` --references--> `LiquidGlassController`  [INFERRED]
  specs/003-liquid-glass-ui/plan.md → src/ui_bridge/controller.py
- `Tasks: Liquid Glass UI` --references--> `LiquidGlassController`  [INFERRED]
  specs/003-liquid-glass-ui/tasks.md → src/ui_bridge/controller.py
- `v1.9.7 / 2026-11-16` --references--> `luma_band()`  [INFERRED]
  CHANGELOG.md → src/preprocess/luma.py
- `v1.6.6 / 2026-05-26` --references--> `luma_band()`  [INFERRED]
  CHANGELOG.md → src/preprocess/luma.py

## Import Cycles
- None detected.

## Communities (112 total, 22 thin omitted)

### Community 1 - "prepare_generation_copies"
Cohesion: 0.17
Nodes (8): final_output_json(), generated_jsons(), prepare_generation_copies(), _preprocessed_image_path(), TestExactJsonOwnership, TestLegacyOutFolder, TestPrepareGenerationCopies, _write_image()

### Community 2 - "generator_backend.py"
Cohesion: 0.14
Nodes (20): best_geometry_jsons(), build_generator_command(), generated_preview_files(), generator_preview_path(), geometry_shape_count(), _get_preprocess_mode(), _json_belongs_to_image(), load_settings() (+12 more)

### Community 3 - "stroke_trace.py"
Cohesion: 0.07
Nodes (49): _angle_diff(), _bar_max_width(), _bar_run_coverage(), build_stroke_typecode_shapes(), _clamp_bar_thickness(), _column_has_pixel(), _component_bounds(), _connected_components() (+41 more)

### Community 4 - "forza_fonts.py"
Cohesion: 0.14
Nodes (19): ShapeCatalogEntry, build_typecode_from_forza_font(), forza_font_family(), forza_font_label(), _glyph_keys_for_char(), _glyph_lookup_index(), _glyph_shape(), is_forza_latin_text() (+11 more)

### Community 5 - "char_libraries.py"
Cohesion: 0.09
Nodes (25): _chars_in_ranges(), filter_library(), filtered_char_count(), hangul_library(), hanzi_library(), hiragana_library(), _is_kana_char(), _is_kanji_char() (+17 more)

### Community 6 - "asset_workspace.py"
Cohesion: 0.06
Nodes (56): canonicalize_generator_json_outputs(), clear_all_filter_previews(), clear_all_tier1(), clear_all_tier2(), _clear_directory(), clear_legacy_ephemeral(), clear_legacy_session_cache(), _clear_tree() (+48 more)

### Community 7 - "pixel_art_geometry.py"
Cohesion: 0.10
Nodes (39): _analyze_payload_shapes(), analyze_pixel_art(), analyze_pixel_art_json(), build_typecode_json_from_grid(), build_typecode_json_from_path(), build_typecode_payload(), _clamp_byte(), _color_key() (+31 more)

### Community 8 - "fh6_probe.py"
Cohesion: 0.12
Nodes (52): auto_locate_count_table(), collect_count_addresses(), collect_memory_transition_matches(), compare_count_snapshot(), compare_memory_snapshot(), default_transition_candidates_path(), find_best_table_near_count(), find_best_table_near_count_fast() (+44 more)

### Community 10 - "fh6_shape_catalog.py"
Cohesion: 0.22
Nodes (12): _candidate_catalog_paths(), catalog_csv_path(), _classify_preview_style(), get_primitive_type_code(), get_square_type_code(), is_known_type_code(), known_type_codes(), load_catalog() (+4 more)

### Community 11 - "make_device"
Cohesion: 0.08
Nodes (16): device_env_overrides(), _device_number(), _enumerate_devices(), find_device(), find_device_by_label(), GpuDevice, _info_text(), list_gpu_devices() (+8 more)

### Community 12 - "run"
Cohesion: 0.11
Nodes (5): FakeController, run(), TestIncompleteResults, TestOutcomeAggregation, TestWorkerExceptions

### Community 13 - "tr"
Cohesion: 0.17
Nodes (5): tr(), _worker(), _worker(), _job_runner(), _worker()

### Community 15 - "load_ui_preferences"
Cohesion: 0.08
Nodes (16): _clamp_channel(), get_last_color(), load_saved_colors(), _normalize_entry(), save_palette(), _serialize_rgba(), SharedColorPalette, _default_preferences() (+8 more)

### Community 16 - "app.py"
Cohesion: 0.08
Nodes (33): draw_preview_ellipse_pillow(), _fallback_typecode_polygons(), game_processes(), image_to_photo(), is_typecode_json(), is_typecode_payload(), main(), normalize_typecode_name() (+25 more)

### Community 17 - "StateManager"
Cohesion: 0.11
Nodes (4): StateManager, get_status(), prepare_region_pass(), restore_checkpoint()

### Community 18 - "geometry_json.py"
Cohesion: 0.12
Nodes (13): _extract_shapes(), _infer_size(), _looks_like_background(), _normalize_color(), _normalize_data(), normalize_geometry_payload(), _normalize_shape(), _normalize_type() (+5 more)

### Community 19 - "geometry.py"
Cohesion: 0.09
Nodes (41): estimate_forza_font_layer_count(), build_geometry_from_mask(), build_geometry_from_text(), build_geometry_from_text_image(), build_typecode_from_text_image(), build_typecode_from_text_with_options(), build_typecode_payload_from_mask(), coerce_text_shape_mode_for_ui() (+33 more)

### Community 20 - "main.py"
Cohesion: 0.09
Nodes (24): GameProfile, get_profile(), iter_profiles(), calculate_CLivery(), diagnose_livery(), draw_memory_shape(), find_livery_signature(), get_pid() (+16 more)

### Community 21 - "fh6_typecode_import.py"
Cohesion: 0.07
Nodes (42): _anchor(), _link_labels(), _main(), replace_section(), SectionCandidate, SectionDiagnostic, SectionReplacementError, validate_section_selector() (+34 more)

### Community 23 - "RegionPaintMixin"
Cohesion: 0.20
Nodes (3): finalize(), _encode_png_data_url(), RegionPaintMixin

### Community 24 - "launch_liquid_glass_ui"
Cohesion: 0.29
Nodes (3): _apply_win32_dark_titlebar(), _attach_drag_drop(), _on_started()

### Community 26 - "import_template.py"
Cohesion: 0.13
Nodes (13): dominant_template_shape_byte(), _parse_shape_type_code(), required_template_shape_byte(), template_shape_byte_for_generation(), type_code_to_template_shape_byte(), uses_square_template(), test_attach_text_generation_metadata(), test_dominant_template_shape_byte_from_mask_payload() (+5 more)

### Community 27 - "workflow.py"
Cohesion: 0.13
Nodes (11): _copy_exe_preview(), load_shapes_from_json(), _make_shape_mask_f32(), prune_shapes_for_region(), render_preview(), render_preview_high_quality(), render_shapes_to_array(), _scale_shape_data() (+3 more)

### Community 28 - "layer_masks.py"
Cohesion: 0.10
Nodes (23): decompose_mask_to_rectangles(), normalize_trace_cell_size(), append_text_masks_to_payload(), boundary_mask_center_specs(), build_boundary_mask_shapes(), is_fh6_mask_shape(), make_fh6_mask_shape(), partition_payload_shapes() (+15 more)

### Community 29 - "curved_trace.py"
Cohesion: 0.16
Nodes (15): build_curved_typecode_shapes(), count_curved_shapes_from_mask(), _decompose_grid_rectangles(), extra_shape_type_codes(), find_convex_corners(), _grid_get(), _make_shape(), _mask_to_grid() (+7 more)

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
Nodes (26): Changelog, v1.3.0 / 2026-05-21, v1.4.0 / 2026-05-21, v1.4.1 / 2026-05-21, v1.5.0 / 2026-05-22, v1.5.1 / 2026-05-22, v1.5.2 / 2026-05-22, v1.5.3 / 2026-05-22 (+18 more)

### Community 34 - "sys"
Cohesion: 0.18
Nodes (8): add_colorbar(), build_accumulator(), generate_standalone_heatmap(), main(), render_comparison(), render_heatmap_image(), render_overlay(), render_preview()

### Community 35 - "Changelog"
Cohesion: 0.08
Nodes (25): Changelog, v1.1.1 / 2026-05-20, v1.2.0 / 2026-05-20, v1.3.0 / 2026-05-21, v1.4.0 / 2026-05-21, v1.4.1 / 2026-05-21, v1.5.0 / 2026-05-22, v1.5.1 / 2026-05-22 (+17 more)

### Community 37 - "opencl_ffi.rs"
Cohesion: 0.10
Nodes (30): cl_bool, cl_event, CL_FALSE, cl_int, CL_SUCCESS, CL_TRUE, cl_ulong, FnBuildProgram (+22 more)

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

### Community 45 - "callApi"
Cohesion: 0.29
Nodes (5): callApi(), listeners, onEvent(), waitForApi(), ExportTab

### Community 47 - "pathlib"
Cohesion: 0.14
Nodes (11): drop_duplicate_image_names(), image_name_key(), is_duplicate_image_name(), load_pillow(), PreprocessError, test_bmp_duplicates_are_rejected_like_other_supported_images(), test_different_extension_is_allowed(), test_drop_keeps_first_occurrence_and_unsupported_files() (+3 more)

### Community 48 - "image_processor.py"
Cohesion: 0.19
Nodes (4): apply_selection_mask(), create_blank_mask(), _draw_shape_on_mask(), mask_from_canvas_shapes()

### Community 49 - "dataclasses"
Cohesion: 0.08
Nodes (13): average_rgb(), ColorFormats, describe_color(), hex_to_rgb(), rgb_to_forza_hsb(), rgb_to_hex(), rgb_to_hsb(), rgb_to_hsl() (+5 more)

### Community 50 - "LiquidGlassController"
Cohesion: 0.11
Nodes (5): Tasks: Liquid Glass UI, LiquidGlassController, _merged_translations(), _serialize_device(), _serialize_setting()

### Community 51 - "._run_one_generation"
Cohesion: 0.22
Nodes (3): _handle_line(), _drain(), _reader()

### Community 52 - "README.md"
Cohesion: 0.11
Nodes (16): 1. Architectural & Functional Comparison, 2. Real Benchmarks (NVIDIA GeForce RTX 4080 SUPER), 3. Building & Testing the Fork, Forza Painter FH6 — Turbo GPU Fork: Comparison with the Original Project, Full `balanced` Preset (1800 layers at `1400×1400`), Experimental Full-Shape Import/Export, Experimental Region Paint, Generate JSON (+8 more)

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

### Community 63 - "main.rs"
Cohesion: 0.13
Nodes (8): save_preview_png(), default_output_prefix(), flush_stdout(), main(), PreviewSlot, PreviewWorker, resolve_seed(), run()

### Community 64 - "bench_generators.py"
Cohesion: 0.13
Nodes (14): _apply_preprocess(), compute_quality_metrics(), generate_benchmark_images(), main(), make_logo_image(), make_scene_image(), make_sprite_image(), render_geometry_rgba() (+6 more)

### Community 65 - "common.ps1"
Cohesion: 0.16
Nodes (20): ConvertTo-AsciiJson(), Find-SpecifyRoot(), Format-SpecKitCommand(), Get-CurrentBranch(), Get-FeaturePathsEnv(), Get-InvokeSeparator(), Get-NormalizedPriority(), Get-Python3Command() (+12 more)

### Community 66 - "Tasks: [FEATURE NAME]"
Cohesion: 0.07
Nodes (26): Dependencies & Execution Order, Format: `[ID] [P?] [Story] Description`, Implementation for User Story 1, Implementation for User Story 2, Implementation for User Story 3, Implementation Strategy, Incremental Delivery, MVP First (User Story 1 Only) (+18 more)

### Community 67 - "ClContext"
Cohesion: 0.12
Nodes (8): cl_command_queue, cl_context, cl_kernel, cl_mem, ClBuffer, ClContext, ClKernel, ClProgram<'a>

### Community 70 - "gpu_engine.rs"
Cohesion: 0.21
Nodes (10): CDF_WG_SIZE, compute_ellipse_bbox(), compute_rotated_rect_bbox(), EVAL_WG_SIZE, gpu_shape_to_record(), GpuEngine, MAX_CANDIDATES_PER_STEP, REDUCE_CHUNK (+2 more)

### Community 71 - "test_final_json_selection.py"
Cohesion: 0.12
Nodes (8): FakeProc, _make_image(), _patch_out_dir(), run_generation(), SelectionController, StoppingProc, TestGenerationSuccessSelection, TestImportListSelection

### Community 72 - "image_io.rs"
Cohesion: 0.23
Nodes (3): GeneratorSettings, parse_bool(), parses_all_ini_keys()

### Community 73 - "text_mixin.py"
Cohesion: 0.11
Nodes (15): coverage_message_key(), discover_fonts_for_script_cached(), gb2312_level1_chars(), is_cjk_char(), is_hangul_char(), text_contains_hangul(), text_scripts(), get_preset() (+7 more)

### Community 74 - "load_normalized_geometry"
Cohesion: 0.11
Nodes (7): draw_preview_rotated_rect_pillow(), drawable_shape_count(), load_geometry_payload(), load_normalized_geometry(), _draw_shapes_to_canvas(), TestDrawableShapeCount, TestTurboBinaryContracts

### Community 75 - "generator_output_base"
Cohesion: 0.40
Nodes (3): generator_output_base(), generator_output_dir(), image_identity()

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
Cohesion: 0.13
Nodes (18): main(), parse_color(), find_cjk_font(), format_missing_chars(), resolve_font_path(), validate_text_coverage(), build_typecode_from_text(), contains_cjk() (+10 more)

### Community 80 - "Feature Specification: Dynamic Shape Selection (Rotated Ellipse + Rotated Rectangle)"
Cohesion: 0.40
Nodes (4): Feature Specification: Dynamic Shape Selection (Rotated Ellipse + Rotated Rectangle), Mathematical & FH6 Contracts, Quality & Performance Gates, Summary

### Community 81 - "Core Principles"
Cohesion: 0.22
Nodes (8): Core Principles, Development Workflow, Forza Painter FH6 Constitution, I. Drop-In Compatibility, II. Non-Destructive Legacy Fallback, III. Objective Benchmarks & Gated Progression, IV. Test-First & Contract Verification, V. Standalone Portability & TDR Safety

### Community 82 - "Implementation Plan: [FEATURE]"
Cohesion: 0.22
Nodes (8): Complexity Tracking, Constitution Check, Documentation (this feature), Implementation Plan: [FEATURE], Project Structure, Source Code (repository root), Summary, Technical Context

### Community 83 - "image_io.rs"
Cohesion: 0.16
Nodes (11): ALPHA_OPAQUE_THRESHOLD, bleed_transparent_rgb(), bleed_transparent_rgb_propagates_interior_color(), compute_outside_distance_field(), compute_outside_distance_field_measures_chamfer_distance(), load_target_image(), load_target_image_respects_allow_upscale(), load_target_image_with_dims() (+3 more)

### Community 85 - "Tasks: Native GPU Engine (`forza-painter-turbo.exe`)"
Cohesion: 0.25
Nodes (7): Phase 0: Setup & Benchmark Baseline, Phase 1: Rust Scaffold, Dynamic OpenCL Loader & Gate 1, Phase 2: Single-Shape 100% GPU Engine (`K = 1`) & Gate 2, Phase 3: Error-Weighted Importance Sampling & Gate 3, Phase 4: Multi-Shape Spatial Non-Overlapping Batching (`Top-K`) & Gate 4, Phase 5: App Integration, Contract Tests & Graphify, Tasks: Native GPU Engine (`forza-painter-turbo.exe`)

### Community 87 - "controller.py"
Cohesion: 0.11
Nodes (4): Theme, ui_font_name(), _is_windows_admin(), app_title()

### Community 88 - "load_sym"
Cohesion: 0.53
Nodes (3): GetProcAddress(), load_sym(), LoadLibraryA()

### Community 89 - "Technical Design"
Cohesion: 0.25
Nodes (6): Implementation Plan: Liquid Glass UI, Technical Design, Feature Specification: Liquid Glass UI (`pywebview` + Edge WebView2), Functional Requirements, Goal, Success Criteria

### Community 91 - "[CHECKLIST TYPE] Checklist: [FEATURE NAME]"
Cohesion: 0.40
Nodes (4): [Category 1], [Category 2], [CHECKLIST TYPE] Checklist: [FEATURE NAME], Notes

### Community 92 - "batch_select.rs"
Cohesion: 0.43
Nodes (6): BatchPolicy, caps_batch_at_save_at_milestone(), effective_batch_limit(), mk_shape(), select_disjoint_batch(), selects_non_overlapping_within_threshold()

### Community 93 - "Benchmark Results: Legacy vs Turbo GPU (RTX 4080 SUPER)"
Cohesion: 0.50
Nodes (3): 500-Layer Comparison (Gates 2, 3, and 4), Benchmark Results: Legacy vs Turbo GPU (RTX 4080 SUPER), Full `balanced` Preset (1800 Layers) on Turbo

### Community 96 - "prepare_first_pass"
Cohesion: 0.15
Nodes (4): _filter_save_at(), modify_ini(), _p(), prepare_first_pass()

### Community 97 - "Feature Specification: Turbo v0.2.0 Precision & Layer-Efficiency Upgrades"
Cohesion: 0.25
Nodes (6): Implementation Plan: Turbo v0.2.0 Precision & Layer-Efficiency, Technical Design, Feature Specification: Turbo v0.2.0 Precision & Layer-Efficiency Upgrades, Functional Requirements, Goal, Success Criteria

### Community 98 - "build_generator_env"
Cohesion: 0.36
Nodes (3): build_generator_env(), _filtered_path(), TestGeneratorEnv

### Community 99 - "find_font_for_text"
Cohesion: 0.16
Nodes (25): find_font_for_text(), estimate_traced_text_layers(), _glyph_bbox(), _load_pillow(), _load_text_font(), _render_horizontal_ltr_mask(), render_text_mask(), _render_vertical_mask() (+17 more)

### Community 100 - "Benchmark Comparison: Legacy vs Turbo v0.1.0 vs Turbo v0.2.0 (RTX 4080 SUPER)"
Cohesion: 0.50
Nodes (3): 300-Layer & 500-Layer Comparison, Benchmark Comparison: Legacy vs Turbo v0.1.0 vs Turbo v0.2.0 (RTX 4080 SUPER), Full `balanced` Preset (1800 Layers)

### Community 105 - "threading"
Cohesion: 0.16
Nodes (5): dirs(), TestConcurrentCopyAllocation, run(), run(), isolated_prefs()

### Community 107 - "json_io.rs"
Cohesion: 0.26
Nodes (6): GeometryPayload, load_resume_shapes(), replace_file_with_retry(), roundtrips_geometry_json(), save_geometry_atomic(), ShapeRecord

### Community 109 - "fonts.py"
Cohesion: 0.06
Nodes (51): _all_font_entries(), _count_text_chars(), default_font_path_for_script(), default_fonts_for_script(), add(), discover_cjk_fonts(), discover_fonts_for_script(), discover_latin_fonts() (+43 more)

### Community 111 - "cl_uint"
Cohesion: 0.17
Nodes (12): CL_DEVICE_BOARD_NAME_AMD, CL_DEVICE_GLOBAL_MEM_SIZE, CL_DEVICE_HOST_UNIFIED_MEMORY, CL_DEVICE_MAX_COMPUTE_UNITS, CL_DEVICE_MAX_WORK_GROUP_SIZE, CL_DEVICE_NAME, CL_DEVICE_TYPE, CL_DEVICE_VENDOR (+4 more)

### Community 118 - "json"
Cohesion: 0.29
Nodes (7): is_text_vinyl_typecode_json(), load_session_location(), typecode_shape_count(), load_vinyl_polygons(), resource_path_for_type_code(), type_code_to_resource(), vinyl_resource_roots()

### Community 124 - ".create_best_gpu"
Cohesion: 0.32
Nodes (6): cl_device_id, cl_platform_id, device_u32(), device_u64(), device_usize(), DeviceDescriptor

### Community 125 - "cl_bitfield"
Cohesion: 0.29
Nodes (7): cl_bitfield, CL_DEVICE_TYPE_ALL, CL_DEVICE_TYPE_GPU, CL_MEM_COPY_HOST_PTR, CL_MEM_READ_ONLY, CL_MEM_READ_WRITE, CL_MEM_WRITE_ONLY

### Community 127 - "cli.rs"
Cohesion: 0.53
Nodes (4): CliArgs, parse_args(), parses_go_compatible_flags(), print_usage()

### Community 128 - "ClProgram"
Cohesion: 0.33
Nodes (3): cl_program, ClProgram, info_string()

## Knowledge Gaps
- **2 isolated node(s):** `ClProgram<'a>`, `forza-painter-turbo`
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 697 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **22 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `luma_band()` connect `luma_band` to `bench_generators.py`, `pathlib`, `controller.py`?**
  _High betweenness centrality (0.087) - this node is a cross-community bridge._
- **Are the 7 inferred relationships involving `LiquidGlassController` (e.g. with `Technical Design` and `Tasks: Liquid Glass UI`) actually correct?**
  _`LiquidGlassController` has 7 INFERRED edges - model-reasoned connections that need verification._
- **What connects `ClProgram<'a>`, `forza-painter-turbo` to the rest of the system?**
  _2 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `generator_backend.py` be split into smaller, more focused modules?**
  _Cohesion score 0.13548387096774195 - nodes in this community are weakly interconnected._
- **Why does `GpuEngine` connect `gpu_engine.rs` to `ClContext`, `image_io.rs`, `GpuShape`, `main.rs`?**
  _High betweenness centrality (0.041) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `tr()` (e.g. with `.test_failed_run_does_not_import_anything()` and `.test_stopped_run_does_not_import_anything()`) actually correct?**
  _`tr()` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `stroke_trace.py` be split into smaller, more focused modules?**
  _Cohesion score 0.0744466800804829 - nodes in this community are weakly interconnected._