# MCP for Unity: tools and resources (server 9.7.1)

Action lists below are copied from the server source. Parameters listed are the commonly needed ones; the live tool schema has the rest. Group names are in brackets (see SKILL.md for enabling groups).

## Resources

| URI | Content |
|---|---|
| `mcpforunity://editor/state` | Readiness: `advice.ready_for_tools`, `advice.blocking_reasons`, `advice.recommended_retry_after_ms`, `compilation.is_compiling`, `compilation.is_domain_reload_pending`, `play_mode`, `active_scene`, `tests`, `settings.batch_execute_max_commands` |
| `mcpforunity://project/info` | `projectRoot`, `unityVersion`, `platform`, `renderPipeline` (BuiltIn/Universal/HighDefinition/Custom), `activeInputHandler` (Old/New/Both), `packages.{ugui,textmeshpro,inputsystem,uiToolkit,screenCapture}` |
| `mcpforunity://project/tags`, `mcpforunity://project/layers` | Tags, layers |
| `mcpforunity://instances` | Running editors (`Name@hash`) |
| `mcpforunity://scene/gameobject-api` | Docs for the GameObject resources |
| `mcpforunity://scene/gameobject/{instance_id}` | One GameObject |
| `mcpforunity://scene/gameobject/{instance_id}/components` | Its components (paged; `include_properties`) |
| `mcpforunity://scene/gameobject/{instance_id}/component/{component_name}` | One component's properties |
| `mcpforunity://scene/cameras` | Unity + Cinemachine cameras, brain status |
| `mcpforunity://scene/volumes` | Volume components |
| `mcpforunity://rendering/stats` | Draw calls, batches, memory |
| `mcpforunity://pipeline/renderer-features` | URP renderer features |
| `mcpforunity://prefab-api`, `mcpforunity://prefab/{encoded_path}`, `.../hierarchy` | Prefab info (URL-encode the asset path) |
| `mcpforunity://editor/prefab-stage`, `editor/selection`, `editor/active-tool`, `editor/windows` | Editor state details |
| `mcpforunity://menu-items` | Menu paths for `execute_menu_item` |
| `mcpforunity://tests`, `mcpforunity://tests/{EditMode or PlayMode}` | Test list |
| `mcpforunity://custom-tools` | Project custom tools for `execute_custom_tool` |
| `mcpforunity://tool-groups` | Tool groups and their state |

## Scene and objects

**manage_scene** [core]: `create | load | save | get_hierarchy | get_active | get_build_settings | scene_view_frame | close_scene | set_active_scene | get_loaded_scenes | move_to_scene | validate`. Params: `name`, `path`, `build_index`, `scene_view_target`, `page_size`, `cursor`, `max_depth`, `max_nodes`, `include_transform`, `scene_name`, `scene_path`, `target`, `additive`, `remove_scene`, `template` (create), `auto_repair` (validate). Build-scene list lives in `manage_build(action="scenes")`.

**find_gameobjects** [core]: `search_term`, `search_method` = `by_name | by_tag | by_layer | by_component | by_path | by_id`, `include_inactive`, `page_size`, `cursor`. Returns `instanceIDs`, `nextCursor`.

**manage_gameobject** [core]: `create | modify | delete | duplicate | move_relative | look_at`.
- create: `name`, `primitive_type` (Cube/Sphere/Capsule/Cylinder/Plane/Quad), `prefab_path` (instantiate), `parent`, `position`, `rotation`, `scale`, `components_to_add`, `save_as_prefab`, `prefab_folder`, `tag`, `layer`.
- modify: `target`, `search_method`, transform fields, `new_name`, `set_active`, `is_static`, `components_to_add`, `components_to_remove`, `component_properties={"Rigidbody": {"mass": 10}}`.
- duplicate: `new_name`, `offset`. move_relative: `reference_object`, `direction` (left/right/up/down/forward/back), `distance`, `world_space`. look_at: `look_at_target` (name or `[x,y,z]`), `look_at_up`.

**manage_components** [core]: `add | remove | set_property`. `target`, `component_type`, `search_method`, `property` + `value` or `properties={...}`, `component_index` (duplicate components). Vector2 values accept `[x, y]` or `{"x":..,"y":..}`.

**manage_prefabs** [core]: `create_from_gameobject | get_info | get_hierarchy | modify_contents | open_prefab_stage | save_prefab_stage | close_prefab_stage`. `prefab_path`, `target`, `allow_overwrite`, `unlink_if_instance`; modify_contents (headless) also takes transform fields, `components_to_add/remove`, `component_properties`, `create_child` (dict), `delete_child` (name/path or list).

## Scripts and code

| Tool | Key params |
|---|---|
| `create_script` | `path`, `contents`, `script_type`, `namespace` |
| `script_apply_edits` | `name` (no .cs), `path` (folder), `edits`, `options` (`validate`: basic/standard, `refresh`: immediate/debounced) |
| `apply_text_edits` | `uri`, `edits=[{startLine,startCol,endLine,endCol,newText}]` (1-based), `precondition_sha256`, `strict` |
| `validate_script` | `uri`, `level` (basic/standard), `include_diagnostics` |
| `get_sha` | `uri` (returns sha256 + metadata, no contents) |
| `delete_script` | `uri` |
| `manage_script` | legacy router: `create | read | delete` |
| `find_in_file` [core] | `uri`, `pattern` (regex), `max_results`, `ignore_case` |
| `manage_scriptable_object` [scripting_ext] | `create | modify`; `type_name`, `folder_path`, `asset_name`, `target`, `patches`, `dry_run` |
| `execute_code` [scripting_ext] | `execute | get_history | replay | clear_history`; `code` (method body, `return` sends data back), `safety_checks`, `compiler` (auto/roslyn/codedom) |

script_apply_edits examples:

```python
edits=[
  {"op": "replace_method", "className": "Player", "methodName": "Update",
   "replacement": "void Update() { transform.Rotate(Vector3.up); }"},
  {"op": "insert_method", "className": "Player", "position": "after", "afterMethodName": "Start",
   "replacement": "void OnEnable() { }"},
  {"op": "anchor_insert", "anchor": "void Start\\(\\)", "position": "before", "text": "// note\n"},
  {"op": "regex_replace", "pattern": "Debug\\.Log\\(", "replacement": "Debug.LogWarning("},
]
```

## Assets, materials, textures

**manage_asset** [core]: `import | create | modify | delete | duplicate | move | rename | search | get_info | create_folder | get_components`. `path`, `asset_type`, `properties`, `destination`, `search_pattern`, `filter_type`, `filter_date_after`, `page_size`, `page_number` (1-based), `generate_preview` (keep false to avoid base64 bloat).

**manage_material** [core]: `ping | create | set_material_shader_property | set_material_color | assign_material_to_renderer | set_renderer_color | get_material_info`. `material_path`, `shader`, `property`, `value`, `color`, `target`, `slot`, `mode` for set_renderer_color: `property_block` (not saved), `shared` (changes the shared material), `instance` (runtime only), `create_unique` (writes a .mat per object). Shader names depend on `renderPipeline`: `Standard` / `Universal Render Pipeline/Lit` / `HDRP/Lit`.

**manage_texture** [vfx]: `create | modify | delete | create_sprite | apply_pattern | apply_gradient | apply_noise | set_import_settings`. `path`, `width`, `height`, `fill_color`, `pattern` (checkerboard, stripes, stripes_h, stripes_v, stripes_diag, dots, grid, brick), `palette`, `pattern_size`, `gradient_type` (linear/radial), `gradient_angle`, `noise_scale`, `octaves`, `as_sprite`, `import_settings`.

**manage_shader** [vfx]: `create | read | update | delete`; `name`, `path`, `contents`.

## Editor, console, packages, build

**manage_editor** [core]: `play | pause | stop | set_active_tool | add_tag | remove_tag | add_layer | remove_layer | deploy_package | restore_package | undo | redo | telemetry_status | telemetry_ping`. `deploy_package` copies the MCPForUnity source path set in the window's Advanced Settings into the project and keeps a backup; `restore_package` rolls back.

**execute_menu_item** [core]: `menu_path` (see `mcpforunity://menu-items`).

**read_console** [core]: `get | clear`; `types` (error/warning/log/all), `count`, `filter_text`, `page_size`, `cursor`, `format` (plain/detailed/json), `include_stacktrace`.

**refresh_unity** [core]: `mode` (if_dirty/force), `scope` (assets/scripts/all), `compile` (none/request), `wait_for_ready`. Needed after files change outside MCP, not after create_script/script_apply_edits.

**manage_packages** [core]: `list_packages | search_packages | get_package_info | ping | status | add_package | remove_package | embed_package | resolve_packages | add_registry | remove_registry | list_registries`. `package`, `query`, `job_id` (poll long operations with `status`), `force` (remove despite dependents), registry `name`, `url`, `scopes`. Git URLs produce a trust warning.

**manage_build** [core]: `build | status | platform | settings | scenes | profiles | batch | cancel`. `target`, `output_path`, `scenes`, `development`, `scripting_backend`, `profile`, `job_id`.

## Camera, graphics, physics

**manage_camera** [core]: `ping | ensure_brain | get_brain_status | create_camera | set_target | set_priority | set_lens | set_body | set_aim | set_noise | add_extension | remove_extension | set_blend | force_camera | release_override | list_cameras | screenshot | screenshot_multiview`. Most config goes in `properties={...}`. `create_camera` presets: third_person, freelook, follow, dolly, static, top_down, side_scroller (falls back to a plain Camera without Cinemachine; `ping` reports Cinemachine availability). `screenshot_multiview` = surround batch with inline image.

**manage_graphics** [core], 40 actions:
- `ping`
- volume: `volume_create, volume_add_effect, volume_set_effect, volume_remove_effect, volume_get_info, volume_set_properties, volume_list_effects, volume_create_profile`
- bake (edit mode): `bake_start, bake_cancel, bake_status, bake_clear, bake_reflection_probe, bake_get_settings, bake_set_settings, bake_create_light_probe_group, bake_create_reflection_probe, bake_set_probe_positions`
- stats: `stats_get, stats_list_counters, stats_set_scene_debug, stats_get_memory`
- pipeline: `pipeline_get_info, pipeline_set_quality, pipeline_get_settings, pipeline_set_settings`
- URP renderer features: `feature_list, feature_add, feature_remove, feature_configure, feature_toggle, feature_reorder`
- skybox/environment: `skybox_get, skybox_set_material, skybox_set_properties, skybox_set_ambient, skybox_set_fog, skybox_set_reflection, skybox_set_sun`

**manage_physics** [core]: `ping, get_settings, set_settings, get_collision_matrix, set_collision_matrix, create_physics_material, configure_physics_material, assign_physics_material, add_joint, configure_joint, remove_joint, raycast, raycast_all, linecast, shapecast, overlap, validate, simulate_step, apply_force, get_rigidbody, configure_rigidbody`. `dimension` selects 2D/3D. Trigger callbacks need a Rigidbody on at least one of the two colliders.

## Optional groups

**run_tests / get_test_job** [testing]: `run_tests(mode, test_names, group_names, category_names, assembly_names, include_failed_tests, include_details)` returns `job_id`; `get_test_job(job_id, wait_timeout, include_failed_tests, include_details)`.

**manage_ui** [ui]: `ping | create | read | update | delete | attach_ui_document | detach_ui_document | create_panel_settings | update_panel_settings | get_visual_tree | render_ui | link_stylesheet | list | modify_visual_element`. `path` + `contents` for UXML/USS files, `target`, `source_asset`, `panel_settings`, `scale_mode`, `reference_resolution`, `max_depth`. In UXML use `<ui:Style src="..."/>` with the `ui:` prefix.

**unity_reflect** [docs]: `search | get_type | get_member`; `class_name`, `member_name`, `query`, `scope` (unity/packages/project/all). Reflects the running editor, so it is the ground truth for APIs.
**unity_docs** [docs]: `get_doc` (`class_name`, `member_name`, `version`), `get_manual` (`slug`), `get_package_doc` (`package`, `page`, `pkg_version`), `lookup` (`query` or `queries`; searches all sources in parallel). Works without an editor connection.

**manage_probuilder** [probuilder], 36 actions: `create_shape, create_poly_shape`, mesh edits (`extrude_faces, extrude_edges, bevel_edges, subdivide, delete_faces, bridge_edges, connect_elements, detach_faces, flip_normals, merge_faces, combine_meshes, merge_objects, duplicate_and_flip, create_polygon`), vertices (`merge_vertices, weld_vertices, split_vertices, move_vertices, insert_vertex, append_vertices_to_edge`), `select_faces`, `set_face_material, set_face_color, set_face_uvs`, `get_mesh_info, convert_to_probuilder`, `set_smoothing, auto_smooth`, `center_pivot, freeze_transform, set_pivot, validate_mesh, repair_mesh`. Face indices change after every edit: call `get_mesh_info` again before each index-based edit.

**manage_animation** [animation]: `animator_*` (get_info, get_parameter, play, crossfade, set_parameter, set_speed, set_enabled), `controller_*` (create, add_state, add_transition, add_parameter, get_info, assign, add_layer, remove_layer, set_layer_weight, create_blend_tree_1d/2d, add_blend_tree_child), `clip_*` (create, get_info, add_curve, set_curve, set_vector_curve, create_preset, assign, add_event, remove_event).

**manage_vfx** [vfx]: prefixes `particle_*` (create, set_main/emission/shape/..., play/stop, bursts), `vfx_*` (VFX Graph assets and exposed properties, events, playback), `line_*` (LineRenderer positions, shapes: line/circle/arc/bezier), `trail_*`. An unknown action returns the full list.

**manage_profiler** [profiling]: `ping, profiler_start, profiler_stop, profiler_status, profiler_set_areas, get_frame_timing, get_counters, get_object_memory, memory_take_snapshot, memory_list_snapshots, memory_compare_snapshots` (snapshots need com.unity.memoryprofiler), `frame_debugger_enable, frame_debugger_disable, frame_debugger_get_events`.

## uGUI (Canvas) recipes

Use `manage_ui` for UI Toolkit. For uGUI, build with `batch_execute(fail_fast=True, ...)` using `manage_gameobject` + `manage_components`; check `project_info.packages` first (TextMeshPro: use `TextMeshProUGUI` / `TMP_InputField`).

- **Canvas**: GameObject with `Canvas`, `CanvasScaler`, `GraphicRaycaster`. `Canvas.renderMode` 0 = ScreenSpaceOverlay, 1 = ScreenSpaceCamera, 2 = WorldSpace. `CanvasScaler.uiScaleMode` 1 = ScaleWithScreenSize, then `referenceResolution` `[1920, 1080]`.
- **EventSystem** (one per scene, otherwise nothing is clickable): `EventSystem` plus `StandaloneInputModule` when `activeInputHandler` is `Old`, or `InputSystemUIInputModule` when it is `New` or `Both` with the Input System package installed. Using the old module under `New` throws input exceptions at runtime.
- **RectTransform sizing**: set explicitly on every UI child.

```python
{"tool": "manage_components", "params": {"action": "set_property", "target": "Panel",
  "component_type": "RectTransform",
  "properties": {"anchorMin": [0, 0], "anchorMax": [1, 1], "sizeDelta": [0, 0], "anchoredPosition": [0, 0]}}}
# centered fixed size: anchorMin = anchorMax = [0.5, 0.5], sizeDelta = [300, 50]
# top bar: anchorMin [0, 1], anchorMax [1, 1], sizeDelta [0, 60], anchoredPosition [0, -30]
```

- **Reference wiring** (controls do not work until set; use `{"name": "ChildName"}` values):

| Component | Properties to wire |
|---|---|
| `Slider` | `fillRect`, `handleRect` (and `targetGraphic`) |
| `Toggle` | `graphic` (checkmark Image), `targetGraphic` |
| `TMP_InputField` | `textViewport`, `textComponent`, `placeholder` |
| `Button` | `targetGraphic` (its Image) |

- Layout: `VerticalLayoutGroup` / `HorizontalLayoutGroup` / `GridLayoutGroup` on the parent position children automatically.
- Verify with `manage_camera(action="screenshot", include_image=True)` without `camera`, so overlay canvases are captured.
