# Contributing to Kampung Caretakers

Team collaboration workflow for developing **Kampung Caretakers** cleanly across multiple devices using **Godot 4.8**, **Blender** (optional), and **GitHub Desktop**.

---

## 1. Required Tools & Version Alignment

- **Godot Engine `4.8.stable`** — Every groupmate **must** use the exact same major/minor version so `.tscn` and `.import` formats stay consistent.
- **GitHub Desktop** — Recommended for pulling, branching, committing, and pushing changes.
- **Blender `4.x`** *(optional)* — For custom `.glb` props, NPCs, or environment meshes.

> **Important:** Do **not** store the live project folder inside **Google Drive** or **OneDrive** auto-sync — background file locking can corrupt `.godot/` caches and scene files.

---

## 2. Daily GitHub Desktop Routine

1. **Fetch & Pull** latest changes from `origin` **before** opening Godot.
2. **Make changes inside your assigned folder(s)** (see ownership map below).
3. **Test inside Godot 4.8** (`F5` for full game, `F6` on `res://assets/asset_gallery.tscn` for 3D assets, or 2-instance test for Online Co-op).
4. **Save all scenes (`Ctrl + Alt + S`)**, write a clear commit message (e.g. `Add custom Blender wudhu tap model`), **Commit**, and **Push** promptly.

---

## 3. Folder Ownership Map (Avoid `.tscn` Conflicts!)

Godot `.tscn` scene files are painful to merge if two people edit the same scene simultaneously. Divide tasks cleanly by folder:

| Area | Folders Owned | Notes |
|---|---|---|
| **3D Props & Blender Models** | `assets/blender_models/`, `assets/props/` | See [README_BLENDER_IMPORT.md](assets/blender_models/README_BLENDER_IMPORT.md) |
| **Villager NPCs & Materials** | `assets/npcs/`, `assets/materials/` | Shared `.tres` PBR materials & 7 NPC scenes |
| **World Maps & Environment** | `worlds/level_01_*.tscn` .. `level_10_*.tscn`, `assets/environment/` | Assign specific level numbers per teammate |
| **Gameplay, Tasks & Networking** | `systems/`, `tasks/`, `npcs/`, `player/` | Core logic, `NetworkManager`, task spawner & rig |
| **UI, Menus & HUD** | `ui/`, `ui/theme/` | Title screen, split-screen HUD, minimap, mini-game panel |
| **Documentation & Media** | `README.md`, `CONTRIBUTING.md`, `docs/` | Keep `docs/.gdignore` intact |

---

## 4. GDScript & Godot Conventions

- **`@tool` Safety:** Scripts marked `@tool` (like `player/player.gd`) run inside the editor where autoloads are absent. Always look up autoloads safely with `get_node_or_null("/root/...")`.
- **Avoid Shadowed Identifiers:** Do not name local variables or parameters after base-class properties/methods (e.g., avoid `tr` from `Object.tr()` and `basis` from `Node3D.basis`).
- **Keep `*.import` Files Tracked:** Commit `.import` files alongside `.glb`/`.png`/`.svg` assets inside `assets/` or root.
- **Ignore Generated Folders:** Never commit `.godot/`, `builds/`, `export_presets.cfg`, or `*.blend1`/`*.blend2` (already listed in `.gitignore`).
- **Preserve `res://` Paths:** Do not casually move `.gd` or `.tscn` files without updating every `res://` reference inside dependent scenes/scripts.

---

## 5. Pre-Push Checklist

- [ ] No red errors or new GDScript warnings in Godot's Output / Debugger panel.
- [ ] Tested Main Menu (`▶ PLAY LOCAL`) and the affected level(s) with `F5`.
- [ ] If networking scripts changed, ran the 2-instance `127.0.0.1` Online Co-op test.
- [ ] All modified scenes saved (`Ctrl + Alt + S`) and `docs/` screenshots stay inside `docs/screenshots/`.

---

*Related Docs:* [README](README.md) · [Asset Directory Guide](assets/README_ASSETS.md) · [Online Co-op Guide](docs/ONLINE_COOP_GUIDE.md)
