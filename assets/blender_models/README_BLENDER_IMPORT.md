# Blender `.glb` / `.gltf` Export & Swap Guide

All 3D characters, props, NPCs, and buildings in **Kampung Caretakers** are built as standalone Godot 4.8 `.tscn` scenes so you can replace any built-in primitive model with a **Blender `.glb` / `.gltf`** model with **zero code changes**.

---

## 1. Blender 4.x Export Checklist

Before exporting from Blender (`File → Export → glTF 2.0 (.glb/.gltf)`):

1. **Format:** Choose **`glTF Binary (.glb)`** (bundles meshes + textures cleanly into one file).
2. **Scale & Units:** Keep Blender units in **Meters** (`1 unit = 1 m`), and apply transforms with **`Ctrl + A → Rotation & Scale`**.
   - Characters / NPCs: **`~1.6 – 1.8 m` tall**
   - Task Props: **`~0.6 – 1.2 m`**
   - Village Buildings: **`~6.0 – 8.0 m` wide**
3. **Origin / Pivot:** Place the object origin at the **bottom-center touching the floor (`Y = 0` in Godot, `Z = 0` in Blender)** so models sit cleanly on the ground.
4. **Export Settings:**
   - Check **`+Y Up`** *(enabled by default in glTF exporter)*.
   - Under *Include*, check **`Limit to → Selected Objects`** if your `.blend` contains multiple props.
   - Under *Data → Mesh*, check **`Apply Modifiers`** and **`UVs / Normals / Materials`**.
5. **Save Destination:** Export directly into:
   ```text
   res://assets/blender_models/<your_model_name>.glb
   ```

---

## 2. Zero-Code Swap Inside Godot 4.8

1. Switch to **Godot 4.8** and wait 1–2 seconds for it to auto-import the `.glb` file.
2. Open the matching standalone scene under:
   - `res://assets/props/prop_*.tscn` *(13 task props)*
   - `res://assets/npcs/npc_*.tscn` *(7 villager NPCs)*
   - `res://assets/environment/env_*.tscn` *(10 buildings, trees & village furniture)*
3. In the **Scene** tree dock, click the **eye icon** next to `MeshParts` (or `Visual/MeshParts` for NPCs) to hide the default primitive mesh.
4. Drag your `.glb` file from `res://assets/blender_models/` into the scene tree as a child of the root (or `Visual`).
5. Adjust position/scale if needed, save with **`Ctrl + S`**, and preview all assets together in **`res://assets/asset_gallery.tscn`** (`F6`).

> Your swapped Blender model automatically appears across **all 10 Kampung Levels** wherever that prop, NPC, or building spawns!

---

## 3. Team Git Tip (`.import` Files)

Always **commit the generated `*.glb.import` files** alongside your `.glb` files in GitHub Desktop so every groupmate gets identical texture compression and import settings. Avoid committing Blender backup files (`*.blend1`, `*.blend2` — already ignored in `.gitignore`).

---

*Related Docs:* [Asset Directory Guide](../README_ASSETS.md) · [README](../../README.md) · [CONTRIBUTING](../../CONTRIBUTING.md)
