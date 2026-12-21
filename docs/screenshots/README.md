# Gameplay Screenshots Gallery (`docs/screenshots/`)

Drop **4 fresh screenshots** captured from the current **Godot 4.8** build into this folder using these exact filenames, then uncomment the gallery block inside the root [`README.md`](../../README.md) so they render automatically on GitHub!

> `docs/.gdignore` is already in place, so Godot 4.8 will **never** import these PNGs as game textures.

---

## Target Screenshot Filenames

| Filename | What to Capture | Recommended Moment |
|---|---|---|
| `01_title_screen.png` | Full-screen Golden-Hour **Main Menu** | Press `F5` and capture **`KAMPUNG CARETAKERS`** showing `▶ PLAY LOCAL` and `ONLINE CO-OP (2P)` |
| `02_split_screen_gameplay.png` | Live **2-Player Split-Screen Gameplay** | Start Level 1 (`Kampung Damai`) in **TPP Cam**, showing both P1 & P2, HUD, minimap & villagers |
| `03_minigame_moral_choice.png` | **Mini-Game or Moral Advice Choice** | Interact (`[E]` / `[Enter]`) with `Turn Off Wudhu Tap` or `Advise Impatient Villager` |
| `04_online_coop_lobby.png` | **Online Co-op Lobby or Live 2-Instance Session** | Click `ONLINE CO-OP (2P)` showing Host LAN IP + Join panel *(or side-by-side 2-instance test)* |

---

## Fast 30-Second Capture Steps (Windows)

1. Open `kampung-caretakers` in **Godot 4.8** and press **`F5`**.
2. Press **`Win + Shift + S`** (Snipping Tool) or **`Alt + PrtScn`** on each of the 4 moments above.
3. Save them directly into:
   ```text
   kampung-caretakers\docs\screenshots\
   ```
   as `01_title_screen.png`, `02_split_screen_gameplay.png`, `03_minigame_moral_choice.png`, and `04_online_coop_lobby.png`.
4. Open [`README.md`](../../README.md), locate the `<!-- Uncomment once 4 PNGs are placed ... -->` block under **Gameplay Screenshots**, and remove `<!--` and `-->`.
5. Commit & push all 4 PNGs + updated `README.md` in **GitHub Desktop**.

---

## Optional Cleanup Note

If an old unused `relay-server/` folder is still sitting inside your project root from an earlier networking experiment, you can safely delete it in PowerShell (from inside `kampung-caretakers`):

```powershell
Remove-Item -Recurse -Force ".\relay-server" -ErrorAction SilentlyContinue
```
