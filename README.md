# Kampung Caretakers

A **2-Player Split-Screen 3D** cooperative game built in **Godot 4.8** (with drop-in **Blender `.glb`** support) centered on the theme ***Amar Ma'ruf Nahi Mungkar*** (enjoining good and forbidding wrong) in a lively Malaysian kampung setting.

---

## Quick Start

1. Install **Godot Engine 4.8** (every groupmate should use the exact same version).
2. Open Godot → **Import** → select **`project.godot`** inside this folder.
3. Press **`F5`** to launch the game from the full-screen Title Screen (`res://ui/main.tscn`).
4. To inspect all **34+ organized 3D assets** (buildings, player rigs, 7 villager NPCs, 13 task props, trees, and village props) in one studio scene, open **`res://assets/asset_gallery.tscn`** and press **`F6`**.

---

## Core Features & 4 Pillars of Game Agency

- **Mechanical Agency:** 10 distinct task mechanics (2× co-op Hold, Delivery, Toss Relay, Prep→Toss→Deliver Chain, Dual Sync Switches, Tool+Use Crises, 2P Dual Roles, 2P Key Combos, and 6 interactive *Among Us*-style mini-games).
- **Spatial Agency:** 10 unique kampung maps (`Kampung Damai` through `Kenduri Agung`) with rivers, bridges, rice paddies, coastal jetties, 3 switchable camera angles (`[V]`: TPP / High / Top), live minimap, full map (`[M]`), and off-screen indicators.
- **Narrative Agency:** Level story briefings, branching **Moral Advice Choices** (*Hikmah*, *Lead by Example*, *Firm Reminder*) with unique villager reactions, and dynamic shift-end epilogues based on how players guided the village.
- **Expressive Agency:** Custom P1/P2 names displayed on 3D tags and HUD, 10 situational kampung outfits automatically matching each level, and live 2P waving emotes with villager replies!

---

## Controls

| Action | Player 1 (Left) | Player 2 (Right) |
|---|---|---|
| Move | `W` / `S` *(or `WASD` in High/Top cam)* | `Up` / `Down` *(or `Arrows` in High/Top cam)* |
| Turn (TPP Cam) | `A` / `D` | `Left` / `Right` |
| Interact / Play Task | `E` or `Space` | `Enter` |
| Tool Action | `F` | `/` or `Right Shift` |
| Toss Parcel / Cancel Mini-Game | `Q` | `.` or `;` |
| Dash | `Left Shift` or `C` | `,` or `Right Ctrl` or `Numpad 0` |
| Emote (Wave & Greet) | `R` | `'` or `Backspace` or `Numpad 1` |

**Shared Shortcuts:** `[M]` Full Map · `[T]` Task Reference · `[V]` Switch Camera · `[ESC]` Pause · `[F11]` Toggle Fullscreen

*(Gamepad controllers are also auto-bound for P1 & P2.)*

---

## Online Split-Screen Co-op (2 Players on 2 PCs)

Play **together online** using Godot's built-in `ENetMultiplayerPeer` while **both Host and Client keep the 2-Player Split-Screen view** (Left = P1, Right = P2):

1. Open **Main Menu → `ONLINE CO-OP  (2P)`**.
2. **Player 1 (Host):** Enter your name, keep UDP Port **`7777`**, click **`Create Online Room`**, and share your **LAN IP** (use **`Copy IP`**). Once Player 2 connects, pick a level (1–10) and click **`▶  START ONLINE SHIFT`**.
3. **Player 2 (Client):** Enter your name, type the Host's IP and UDP Port **`7777`**, and click **`Join Online Room`**.
   - **Comfortable Client Controls:** On the Client's own PC, **both** `WASD / E / F / Q / Shift / R` **and** `Arrow Keys / Enter / / / . / , / '` control Player 2 (including mini-games & moral choices)!

**Ways to Connect:**
- **Test on 1 PC (Localhost):** In Godot 4.8 go to **`Debug` → `Customize Run Instances…`** → enable **2 instances** → press **`F5`**. Host in window 1, join **`127.0.0.1`** in window 2.
- **Same Wi-Fi / LAN:** Join using the Host's LAN IP shown in the lobby (allow Godot through Windows Firewall if prompted).
- **Over the Internet (Different Houses/Campuses):** Use **[Tailscale](https://tailscale.com/)** or **ZeroTier** and join using the Host's virtual LAN IP, *or* forward **UDP port `7777`** on the Host's router.

---

## Team Collaboration Workflow (GitHub Desktop)

1. Always **Pull** latest changes before opening Godot.
2. **Avoid editing the same `.tscn` scene at the same time** — divide work by folder:
   - **Props & Blender Models:** `assets/blender_models/`, `assets/props/`
   - **Villager NPCs & Materials:** `assets/npcs/`, `assets/materials/`
   - **Levels & Environment:** `worlds/level_01..10.tscn`, `assets/environment/`
   - **Gameplay, Tasks & UI:** `ui/`, `tasks/`, `systems/`, `player/`
3. **Commit & Push** once you save and test your changes. *(Do not put the live project inside Google Drive / OneDrive auto-sync — it can corrupt `.godot/` caches.)*
4. **Alternative Remote 2P:** You can also share one screen using **[Parsec](https://parsec.app/)** if needed.

---

## Asset & Blender Guide

- Full Godot asset directory: **[assets/README_ASSETS.md](assets/README_ASSETS.md)**
- Zero-code Blender `.glb` swap guide: **[assets/blender_models/README_BLENDER_IMPORT.md](assets/blender_models/README_BLENDER_IMPORT.md)**

---

## Exporting the Game

- **Windows Standalone `.exe` (Recommended):**
  1. `Editor` → `Manage Export Templates…` → `Download and Install`.
  2. `Project` → `Export…` → `Add…` → **Windows Desktop**.
  3. Enable **`Embed PCK`** under *Binary Format* to bundle everything into one `.exe`.
  4. Click `Export Project…` (uncheck *Export With Debug*) to a folder outside the project.
- **Web (HTML5 / itch.io):**
  1. Switch renderer from **Forward+** to **Compatibility** in the top-right of Godot and test with `F5`.
  2. Add a **Web** export preset, disable *Thread Support* if needed, export to `index.html`, and ZIP the exported files.
