# Kampung Caretakers — Godot Asset Directory Guide

Every visual element in **Kampung Caretakers** is organized into clean, standalone, editable Godot scenes (`.tscn`) and shared PBR materials (`.tres`) — built 100% for **Godot 4.8** and ready for zero-code **Blender (`.glb` / `.gltf`)** swaps.

---

## Quick Inspection (Start Here for Lecturer Demo!)

Double-click **`res://assets/asset_gallery.tscn`** in Godot's FileSystem dock (or press **F6**) to view all **34+ 3D assets** organized in 5 studio-lit rows:
1. **Kampung Buildings (4)** — Surau, Rumah Kampung, Warung Kopi, Balai Raya
2. **Players & Outfits (4)** — P1/P2 Casual, Friday Masjid, Kenduri Festive
3. **Villager NPCs (7)** — Pak Cik, Mak Cik, Ustaz, Offender, Arguer A & B, Kid
4. **3D Task Props (13)** — Wudhu Tap, Prayer Mats, Leaves & Broom, Watering Can, Wallet, Trash Bin, Fire, Fallen Log, Bubur Pot, Groceries, Aid Kit, Kids Ball, Co-op Switch
5. **Nature & Village Furniture (6)** — Coconut Palm, Shade Tree, Plaza Fountain, Street Lamp, Bench, River Sampan

---

## Complete Godot Project Asset Map

| Folder / Scene | Count | Contents & Usage |
|---|---|---|
| `res://assets/asset_gallery.tscn` | 1 | Master 3D Asset Showcase scene (all buildings, players, NPCs, props, nature) |
| `res://player/player.tscn` | 1 | Playable 2P Caretaker rig (`VisualRoot/Body`, `HeadGroup`, `Face/EyeL+R`, `ArmL/R`, `Feet`, 10 outfits via Inspector) |
| `res://worlds/level_01_*.tscn` .. `level_10_*.tscn` | 10 | All 10 Kampung Levels (`Environment`, `Ground`, `Water`, `Plaza`, `Buildings`, `Trees`, `Lamps`, `Colliders`, `Players`) |
| `res://assets/environment/` | 10 | Standalone Kampung Architecture & Nature prefabs (`env_surau`, `env_kampung_house`, `env_warung`, `env_balai_raya`, `env_coconut_palm`, `env_shade_tree`, `env_fountain`, `env_street_lamp`, `env_bench`, `env_sampan`) |
| `res://assets/npcs/` | 7 | Live-spawned Villager NPC scenes (`npc_pak_cik`, `npc_mak_cik`, `npc_ustaz`, `npc_offender`, `npc_arguer_a`, `npc_arguer_b`, `npc_kid`) |
| `res://assets/props/` | 13 | Live-spawned 3D Task Prop scenes (`prop_wudhu_tap`, `prop_prayer_mats`, `prop_leaves`, `prop_water_can`, `prop_wallet`, `prop_trash_bin`, `prop_fire`, `prop_fallen_log`, `prop_bubur_pot`, `prop_groceries`, `prop_aid_kit`, `prop_kids_ball`, `prop_switch`) |
| `res://assets/materials/` | 8 | Shared PBR `.tres` materials (`mat_brass`, `mat_gold_accent`, `mat_kampung_wood`, `mat_emerald`, `mat_steel`, `mat_water_glow`, `mat_flame_glow`, `mat_stone`) |
| `res://assets/blender_models/` | Drop-in | Put exported Blender `.glb` / `.gltf` files here — see [README_BLENDER_IMPORT.md](blender_models/README_BLENDER_IMPORT.md) |

---

## How to Swap Any Asset With a Blender `.glb` (Zero Code Changes!)

1. Export from **Blender** using **File → Export → glTF 2.0 (`.glb`)** into `res://assets/blender_models/`.
2. Open the matching `.tscn` under `res://assets/props/`, `res://assets/npcs/`, or `res://assets/environment/`.
3. Click the **eye icon** on `MeshParts` (or `Visual/MeshParts` for NPCs) to hide the built-in primitive mesh.
4. Drag your `.glb` file from `res://assets/blender_models/` into the scene tree.
5. Save (**Ctrl+S**). All live task props and villager NPCs automatically spawn your Blender model across all 10 levels!

---

*Back to:* [README](../README.md) · [Blender Export Guide](blender_models/README_BLENDER_IMPORT.md) · [CONTRIBUTING](../CONTRIBUTING.md)
