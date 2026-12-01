---
name: unity-mcp-orchestrator
description: Operate the Unity Editor through the MCP for Unity server (CoplayDev unity-mcp, tools like manage_gameobject / manage_scene / create_script / batch_execute / manage_camera, resources mcpforunity://...). Use when creating or modifying GameObjects, components, C# scripts, scenes, prefabs, materials, UI, cameras, packages or tests in a Unity project via MCP, or when automating the Unity Editor.
---

# MCP for Unity: operator guide

Verified against `mcpforunityserver` 9.7.1 and package `com.coplaydev.unity-mcp` 9.7.1 (the versions installed on this machine). Upstream moves fast; if a call fails with "Unknown action", trust the error's list of valid actions and the live tool schema over this file.

## Tool groups: only `core` is visible by default

If a tool you need is missing from the tool list, enable its group first:

```python
manage_tools(action="list_groups")
manage_tools(action="activate", group="testing")   # then the tools appear
```

| Group | Tools |
|---|---|
| core (default on) | manage_scene, find_gameobjects, manage_gameobject, manage_components, manage_asset, manage_prefabs, manage_material, manage_editor, execute_menu_item, read_console, refresh_unity, batch_execute, find_in_file, manage_camera, manage_graphics, manage_packages, manage_physics, manage_build |
| always visible | create_script, script_apply_edits, apply_text_edits, validate_script, get_sha, delete_script, manage_script, set_active_instance, execute_custom_tool, manage_tools |
| testing | run_tests, get_test_job |
| ui | manage_ui (UI Toolkit: UXML/USS/UIDocument) |
| docs | unity_reflect, unity_docs |
| vfx | manage_vfx, manage_shader, manage_texture |
| animation | manage_animation |
| probuilder | manage_probuilder (needs com.unity.probuilder) |
| profiling | manage_profiler |
| scripting_ext | manage_scriptable_object, execute_code (arbitrary C#, not sandboxed) |

## Core loop

1. Read `mcpforunity://editor/state`. Proceed only when `advice.ready_for_tools` is true; otherwise wait `advice.recommended_retry_after_ms` (compilation/domain reload in progress: see `compilation.is_compiling`, `advice.blocking_reasons`).
2. Read `mcpforunity://project/info` before UI, input or shader work (`renderPipeline`, `activeInputHandler`, `packages.ugui/textmeshpro/inputsystem`).
3. Find targets with `find_gameobjects` (returns `instanceIDs` + `nextCursor`), then read details from `mcpforunity://scene/gameobject/{id}` or `.../components`.
4. Act. Use `batch_execute` for more than one or two mutations.
5. Verify: `read_console(types=["error"], include_stacktrace=True)` and a screenshot.

## Scripts

- `create_script` and `script_apply_edits` import and request compilation themselves; no `refresh_unity` needed. Wait for `editor/state` to be ready, then check the console before attaching the new component.
- Prefer `script_apply_edits` (structured) over `apply_text_edits` (line/col ranges). Canonical edit keys: `op` (`replace_method`, `insert_method`, `delete_method`, `anchor_insert`, `anchor_replace`, `anchor_delete`, `regex_replace`, `prepend`, `append`), `className`, `methodName`, `replacement`, `position` (`start|end|before|after`), `afterMethodName`/`beforeMethodName`, `anchor` (regex), `text`.
- `manage_script` only has `create | read | delete`; there is no `update`. Overwrite with `apply_text_edits` or edits.
- For range edits pass `precondition_sha256` from `get_sha`. A `stale_file` error means the file changed: re-read, recompute, retry.
- Script URIs: `Assets/...`, `mcpforunity://path/Assets/...`, or `file://...`.

## batch_execute

```python
batch_execute(commands=[
    {"tool": "manage_gameobject", "params": {"action": "create", "name": "A", "primitive_type": "Cube"}},
    {"tool": "manage_components", "params": {"action": "add", "target": "A", "component_type": "Rigidbody"}},
], fail_fast=True)
```

- Default limit 25 commands per batch (editor setting, hard max 100). Not transactional: earlier commands are not rolled back.
- `parallel=True` is only a hint. Use `fail_fast=True` when later commands depend on earlier ones.
- Batch discovery too (several `find_gameobjects` in one call).

## Screenshots (manage_camera)

```python
manage_camera(action="screenshot", include_image=True, max_resolution=512)          # inline PNG
manage_camera(action="screenshot", batch="surround", view_target="Player", max_resolution=256)  # 6-angle sheet
manage_camera(action="screenshot", batch="orbit", view_target="Player", orbit_angles=8)
manage_camera(action="screenshot", view_target="Player", view_position=[0, 10, -10], include_image=True)
manage_camera(action="screenshot", capture_source="scene_view", view_target="Canvas", include_image=True)
```

- Screenshots live in `manage_camera`, not `manage_scene`.
- Omitting `camera` uses ScreenCapture and includes Screen Space - Overlay UI; passing `camera=` renders that camera and excludes overlay canvases.
- Default `max_resolution` is 640; 256 to 512 keeps token cost down. Files default to `Assets/Screenshots` (`output_folder` overrides).
- `scene_view` does not support `batch`, `view_position`/`view_rotation`, `camera` or `screenshot_super_size` > 1.

## Parameter conventions

- Vectors: `[x, y, z]` or the JSON string `"[x, y, z]"`. Booleans also accept `"true"`.
- Colors: `[r, g, b, a]` in 0-1 or 0-255; the server normalizes.
- Targets: name, hierarchy path or instance ID, with `search_method` (`by_id`, `by_name`, `by_path`, ...). Instance IDs are the most reliable.
- Object-reference properties in `manage_components.set_property`: `{"instanceID": n}`, `{"guid": "..."}`, `{"path": "Assets/..."}`, `{"name": "SceneObject"}` (optionally with `"component": "Button"`), or shorthands: an int (instance ID), `"Assets/..."` (asset path), a plain name.
- Prefab instances: `manage_gameobject(action="create", prefab_path="Assets/Prefabs/Enemy.prefab")`; a bare prefab name is looked up with `AssetDatabase.FindAssets`. Prefab stage open/save/close is in `manage_prefabs`, not `manage_editor`.

## Pagination

`manage_scene(action="get_hierarchy", page_size=50, cursor=0)` returns `data.items` and `data.next_cursor` (a string, or null on the last page). `find_gameobjects` returns `instanceIDs` and `nextCursor`. Keep passing the cursor until it is null.

## Tests (enable `testing` first)

```python
job = run_tests(mode="EditMode", test_names=["MyTests.TestA"])      # returns job_id immediately
get_test_job(job_id=job["job_id"], wait_timeout=60, include_failed_tests=True)
```

Test lists: `mcpforunity://tests` and `mcpforunity://tests/{EditMode|PlayMode}`.

## Multiple editors

Read `mcpforunity://instances`, then `set_active_instance(instance="Name@hash")` (a hash prefix also works). Calls that silently hit the wrong project usually mean the wrong active instance.

## Error recovery

| Symptom | Action |
|---|---|
| Busy / not ready | Poll `editor/state` until `advice.ready_for_tools` |
| `stale_file` | `get_sha`, re-read, retry the edit |
| Connection drops after a script change | Domain reload; wait a few seconds and retry |
| Compile errors block tools | `read_console(types=["error"])`, fix the script, wait for ready |
| Tool not found | `manage_tools(action="activate", group=...)` |

## Reference

[references/tools-reference.md](references/tools-reference.md): every tool's actions and key parameters, all resource URIs, and uGUI/Canvas recipes (RectTransform sizing, EventSystem module choice, Slider/InputField/Toggle reference wiring).

Note: this folder carries `.unity-mcp-skill-sync`; running "Unity MCP Skill Install (Sync)" in the Unity editor mirrors upstream and overwrites these files.
