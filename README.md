<div align="center">

![Kampung Caretakers Hero Banner](docs/images/banner.svg)

# Kampung Caretakers

**A 2-Player Split-Screen & Online Co-op 3D Game in Godot 4.8**  
*Inspired by **Amar Ma'ruf Nahi Mungkar** (enjoining good & forbidding wrong) in a lively Malaysian kampung.*

[![Godot 4.8](https://img.shields.io/badge/Engine-Godot%204.8-478CBF?logo=godotengine&logoColor=white)](https://godotengine.org/)
[![Players](https://img.shields.io/badge/Players-2P%20Split--Screen%20%26%20Online%20Co--op-10b981)](docs/ONLINE_COOP_GUIDE.md)
[![Levels](https://img.shields.io/badge/Levels-10%20Unique%20Kampungs-f59e0b)](docs/KAMPUNG_MAP_REFERENCE.md)
[![Tasks](https://img.shields.io/badge/Tasks-31%20Tasks%20%E2%80%A2%2010%20Mini--Games-38bdf8)](docs/TASK_LIST_REFERENCE.md)
[![Blender](https://img.shields.io/badge/3D%20Pipeline-Blender%20.glb%20Ready-ea7600?logo=blender&logoColor=white)](assets/blender_models/README_BLENDER_IMPORT.md)

[Quick Start](#quick-start) • [Showcase & Screenshots](#visual-showcase--gameplay-screenshots) • [Levels](#10-unique-kampung-levels) • [Controls](#controls) • [Online Co-op](#online-split-screen-co-op-enet) • [Project Structure](#organized-project-structure) • [Docs](#documentation-index)

</div>

---

## About the Game

**Kampung Caretakers** challenges two players — locally on one PC or **online across two PCs** while **both keep the 2-Player Split-Screen view** — to protect *Kampung Harmony* across **10 handcrafted Malaysian village chapters**. Balance **Amar Ma'ruf** (acts of kindness, relays, cooking & charity) with **Nahi Mungkar** (stopping waste, open burning, gossip, scams & guiding neighbours with *hikmah*).

- **Pure Godot 4.8** (Jolt Physics, Forward+ renderer) with **zero-code Blender `.glb` asset swaps**.
- **31 Tasks & 10 Mechanics:** Overcooked-style prep→pass→deliver chains, river toss relays, dual sync switches, asymmetric tool+interact roles, 2P key combos, **10 interactive *Among Us*-style mini-games**, and **2 branching moral advice choices**.
- **34+ Organized 3D Assets:** View all buildings, players, 7 villager NPCs, 13 task props, trees & village furniture in one studio scene (`res://assets/asset_gallery.tscn`).

---

## Visual Showcase & Gameplay Screenshots

### 2-Player Split-Screen HUD & Camera Layout
![Kampung Caretakers 2-Player Split-Screen HUD Layout](docs/images/preview_split_screen.svg)

### Interactive Mini-Games & Moral Advice Choices
![Mini-Games and Moral Advice Choices](docs/images/preview_minigames_agency.svg)

### Gameplay Screenshots (`docs/screenshots/`)

> 📸 **Adding live Godot 4.8 screenshots:** Capture 4 PNGs (`01_title_screen.png`, `02_split_screen_gameplay.png`, `03_minigame_moral_choice.png`, `04_online_coop_lobby.png`) following **[docs/screenshots/README.md](docs/screenshots/README.md)**, drop them into `docs/screenshots/`, and uncomment the 2×2 gallery block below.

<!-- Uncomment once 4 PNGs are placed in docs/screenshots/:
| Main Menu (Golden-Hour Title Screen) | 2-Player Split-Screen Gameplay (TPP Cam) |
| :---: | :---: |
| ![Main Menu](docs/screenshots/01_title_screen.png) | ![Split-Screen Gameplay](docs/screenshots/02_split_screen_gameplay.png) |
| **Mini-Game & Moral Advice Choice** | **Online Split-Screen Co-op Lobby** |
| ![Mini-Game & Moral Choice](docs/screenshots/03_minigame_moral_choice.png) | ![Online Co-op Lobby](docs/screenshots/04_online_coop_lobby.png) |
-->

---

## 4 Pillars of Game Agency

| Pillar | How It Works in Kampung Caretakers |
|---|---|
| **Mechanical** | 10 distinct task mechanics, voluntary `1.5×` 2P bonuses, combo multipliers (`×1.2` / `×1.5` / `×2.0`), 10 mini-games & urgency risk-reward. |
| **Spatial** | 10 unique kampung layouts (`63 × 43.4 m`) with rivers, bridges, paddies, beaches & canals, 3 cameras (`[V]`: TPP / High / Top), minimap & `[M]` full map. |
| **Narrative** | 10 chapter story briefings, branching **Moral Advice Choices** (*Hikmah*, *Lead by Example*, *Firm Reminder*), and **7 dynamic shift-end epilogues**. |
| **Expressive** | Custom P1/P2 names on 3D tags & epilogues, 10 automatic situational kampung outfits, and 5 live waving emotes with villager replies. |

> Full lecturer-ready design breakdown & code traceability: **[docs/GAME_AGENCY_DESIGN.md](docs/GAME_AGENCY_DESIGN.md)**

---

## 10 Unique Kampung Levels

| Lv | Level Title | Map Layout | Lighting Mood | Situational Outfit | Shift | Max Tasks |
|---:|---|---|---|---|---:|---:|
| 1 | **Kampung Damai** | Village Square | Morning | Casual Kampung | 115 s | 3 |
| 2 | **Jambatan Sungai** | Twin Bridges (River) | Morning | River Safety Vest | 125 s | 4 |
| 3 | **Sawah Padi Indah** | Paddy Terraces | Midday | Paddy Farmer & Terendak | 130 s | 4 |
| 4 | **Hari Jumaat di Masjid** | Masjid Courtyard *(Urgent Crises)* | Midday | Friday Jubah & Kopiah | 135 s | 4 |
| 5 | **Pasar Pagi Sibuk** | Market Aisles *(Prep→Pass Chains)* | Afternoon | Market Apron | 140 s | 5 |
| 6 | **Dusun Buah & Bukit** | Fruit Orchard *(2P Key Combos)* | Afternoon | Orchard Explorer | 145 s | 5 |
| 7 | **Pesisir Pantai & Jeti** | Coastal Jetty & Beach | Golden Sunset | Coastal Batik | 150 s | 5 |
| 8 | **Gotong-Royong Parit** | Twin Canals (4 Quadrants) | Twilight | Flood Rescue Raincoat | 155 s | 5 |
| 9 | **Bazar Ramadan** | Lantern-Lit Night Bazaar | Night Lanterns | Ramadan Festive | 165 s | 6 |
| 10 | **Kenduri Agung Kampung** | Grand Kenduri *(All 31 Tasks)* | Festive Finale | Kenduri Songket | 175 s | 6 |

> Full level maps, building rosters, terrain zones, starter tasks & briefings: **[docs/KAMPUNG_MAP_REFERENCE.md](docs/KAMPUNG_MAP_REFERENCE.md)**  
> All 31 tasks, drain rates, rewards & mini-game specs: **[docs/TASK_LIST_REFERENCE.md](docs/TASK_LIST_REFERENCE.md)**

---

## Controls

| Action | Player 1 (Left Viewport) | Player 2 (Right Viewport) |
|---|---|---|
| Move | `W` / `S` *(or `WASD` in High/Top cam)* | `Up` / `Down` *(or `Arrows` in High/Top cam)* |
| Turn *(TPP Cam)* | `A` / `D` | `Left` / `Right` |
| Interact / Play Task | `E` or `Space` | `Enter` |
| Tool Action | `F` | `/` or `Right Shift` |
| Toss Parcel / Cancel Mini-Game | `Q` | `.` or `;` |
| Dash | `Left Shift` or `C` | `,` or `Right Ctrl` or `Numpad 0` |
| Emote (Wave & Greet) | `R` | `'` or `Backspace` or `Numpad 1` |

- **Shared Shortcuts:** `[M]` Full Map · `[T]` Task Reference · `[V]` Switch Camera · `[ESC]` Pause · `[F11]` Toggle Fullscreen
- **Online Client (P2) Bonus:** On the Client's own PC, **both** `WASD / E / F / Q / Shift / R` **and** `Arrows / Enter / / / . / , / '` control Player 2!
- **Gamepads:** Controllers are auto-bound for both P1 and P2.

---

## Quick Start

1. Install **Godot Engine `4.8`** (all groupmates should match the same version).
2. Open Godot → **Import** → select **`project.godot`** inside this repository.
3. Press **`F5`** to launch from the full-screen Title Screen (`▶ PLAY LOCAL` or `ONLINE CO-OP (2P)`).
4. **Inspect All 34+ 3D Assets:** Double-click **`res://assets/asset_gallery.tscn`** in Godot and press **`F6`**.

---

## Online Split-Screen Co-op (*Among Us*-Style Room Codes — Ready-Made!)

Play **Kampung Caretakers** online with a random **6-letter Room Code** (e.g. `H X Q M P R`) — **zero links to paste, zero server deployment, zero accounts, zero IP/VPN setup** — while **both Host and Client keep the 2-Player Split-Screen view** (`Left = P1`, `Right = P2`).

![Online Split-Screen Co-op Architecture](docs/images/online_coop_architecture.svg)

1. From the Main Menu, click **`ONLINE CO-OP  (2P)`**.
2. Choose your **Mode**:
   - **`Online Internet — Anywhere (Ready-Made)`** *(Default)*: Works out of the box across **different Wi-Fi, houses, campuses & mobile hotspots** using a built-in pure-GDScript MQTT-over-WSS client with automatic 3-broker cloud failover (`EMQX` → `HiveMQ` → `Mosquitto`).
   - **`Local / Same Wi-Fi Only (No Internet)`**: Offline direct play via Godot 4.8 **`ENetMultiplayerPeer`** (UDP `7777`) + automatic UDP Room Code discovery (UDP `7778`).
3. **Host (P1):** Click **`Create Room`**, click **`Copy Code`**, pick a level (1–10), and click **`▶  START ONLINE SHIFT`**.
4. **Client (P2):** Type the 6-letter Room Code and click **`Join Room`**.

> Full setup, 1-PC dual-instance testing & Firewall tips: **[docs/ONLINE_COOP_GUIDE.md](docs/ONLINE_COOP_GUIDE.md)** *(Optional self-hostable backup relay remains in **[relay_server/DEPLOY_GUIDE.md](relay_server/DEPLOY_GUIDE.md)**.)*

---

## Organized Project Structure

All Godot scenes and scripts are separated by domain so teammates can browse Player, Worlds, NPCs, Tasks, Assets, UI, Relay Server, and Documentation independently without breaking any `res://` path:

```text
kampung-caretakers/
├── project.godot                # Godot 4.8 config & autoloads (GameManager, SfxManager, NetworkManager)
├── icon.svg                     # Game icon
├── README.md                    # Main project overview & showcase
├── CONTRIBUTING.md              # Team GitHub Desktop workflow & folder ownership
├── .gitignore                   # Ignores .godot/, builds/, export_presets.cfg, node_modules/, *.blend1/2
│
├── assets/                      # Standalone editable 3D assets & PBR materials
│   ├── asset_gallery.tscn       # Studio showcase of all 34+ 3D assets (press F6!)
│   ├── README_ASSETS.md         # Complete Godot asset directory guide
│   ├── blender_models/          # Drop-in Blender .glb/.gltf folder + README_BLENDER_IMPORT.md
│   ├── environment/             # 10 buildings, trees, fountain, lamp, bench & sampan prefabs
│   ├── materials/               # 8 shared PBR .tres materials
│   ├── npcs/                    # 7 editable villager NPC .tscn scenes
│   └── props/                   # 13 editable 3D task prop .tscn scenes
│
├── docs/                        # Documentation & visual media (.gdignore skips Godot import)
│   ├── .gdignore                # Keeps docs images/screenshots out of Godot's importer
│   ├── KAMPUNG_MAP_REFERENCE.md # All 10 Kampung maps, moods, outfits & story briefings
│   ├── TASK_LIST_REFERENCE.md   # All 31 tasks, 10 mini-games & balance values
│   ├── ONLINE_COOP_GUIDE.md     # Among Us-style 6-letter Room Code Online Co-op guide
│   ├── GAME_AGENCY_DESIGN.md    # 4 Pillars of Game Agency & epilogue matrix
│   ├── images/                  # Crisp GitHub SVG banner, HUD, mini-game & architecture visuals
│   └── screenshots/             # Ready-to-fill PNG gameplay screenshot gallery + README
│
├── relay_server/                # Optional free Node.js WebSocket relay for Internet Room Codes
│   ├── .gdignore                # Keeps relay_server out of Godot's importer
│   ├── server.js                # 6-letter Room Code matchmaking & binary frame relay
│   ├── package.json             # Node.js >=18 + ws dependency
│   └── DEPLOY_GUIDE.md          # 4-click free Render.com deploy guide
│
├── npcs/                        # Runtime NPC behavior & spawning (kampung_npc.gd, npc_manager.gd)
├── player/                      # Playable 2P rig (player.tscn, player.gd, player_builder.gd)
├── systems/                     # Core autoloads & level data (game_manager, level_data, network_manager, sfx_manager)
├── tasks/                       # Task logic, spawner & floating text (task_item.gd, task_spawner.gd, floating_text.gd)
├── ui/                          # Main menu, split-screen HUD, minimap, mini-games & theme/
└── worlds/                      # 10 editable level .tscn scenes, base_world.gd, foliage_patch.gd & shaders/
```

---

## Documentation Index

| Document | Purpose |
|---|---|
| **[docs/KAMPUNG_MAP_REFERENCE.md](docs/KAMPUNG_MAP_REFERENCE.md)** | Complete guide to all 10 Kampung maps, lighting moods, outfits, cameras & story briefings |
| **[docs/TASK_LIST_REFERENCE.md](docs/TASK_LIST_REFERENCE.md)** | All 31 *Amar Ma'ruf* & *Nahi Mungkar* tasks, 10 mini-games & scoring |
| **[docs/ONLINE_COOP_GUIDE.md](docs/ONLINE_COOP_GUIDE.md)** | Ready-made *Among Us*-style 6-letter Room Code Co-op (Cloud WSS + offline LAN) |
| **[relay_server/DEPLOY_GUIDE.md](relay_server/DEPLOY_GUIDE.md)** | Optional self-hostable private Render.com relay backup guide |
| **[docs/GAME_AGENCY_DESIGN.md](docs/GAME_AGENCY_DESIGN.md)** | 4 Pillars of Game Agency, 7 dynamic epilogues & code traceability matrix |
| **[docs/screenshots/README.md](docs/screenshots/README.md)** | Quick guide to capture & enable the 4 live Godot 4.8 gameplay screenshots |
| **[assets/README_ASSETS.md](assets/README_ASSETS.md)** | Complete directory of all 34+ standalone Godot 3D scenes & materials |
| **[assets/blender_models/README_BLENDER_IMPORT.md](assets/blender_models/README_BLENDER_IMPORT.md)** | Zero-code Blender 4.x `.glb` / `.gltf` export & swap checklist |
| **[CONTRIBUTING.md](CONTRIBUTING.md)** | Group collaboration guide, folder ownership map & GDScript conventions |

---

## Exporting the Game

### Windows Standalone PC App (`.exe`)
1. In Godot 4.8: **`Editor` → `Manage Export Templates…`** → **`Download and Install`**.
2. Open **`Project` → `Export…`** → **`Add…`** → **`Windows Desktop`**.
3. Enable **`Embed PCK`** under *Binary Format* to bundle everything into a single `.exe`.
4. Click **`Export Project…`** *(uncheck Export With Debug)* and save to a folder outside the project (e.g. `builds/`).

### Web (HTML5 / itch.io)
1. Switch renderer from **Forward+** to **Compatibility** in the top-right of Godot and test with **`F5`**.
2. Add a **Web** export preset, export to `index.html`, and ZIP the exported output files.
