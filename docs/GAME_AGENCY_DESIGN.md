# Kampung Caretakers — 4 Pillars of Game Agency Design

This design document explains how **Kampung Caretakers** implements all **4 Pillars of Game Agency** (*Mechanical*, *Spatial*, *Narrative*, and *Expressive*) while authentically embedding the theme ***Amar Ma'ruf Nahi Mungkar*** (enjoining good and forbidding wrong).

![Mini-Games and Moral Advice Choices](images/preview_minigames_agency.svg)

---

## 1. Mechanical Agency *(How Players Act & Solve Problems)*

Players actively choose **how** to divide work, manage risk vs. reward, and execute tasks across **10 distinct mechanics** and **31 tasks**:

- **Voluntary vs. Required Co-op:** Solo-friendly mini-games can still earn a **voluntary 2P bonus** (`+4% Harmony`, `1.5× score`), while co-op crises (`COOP_DUAL_HOLD`, `COOP_RELAY`, `COOP_DUAL_SWITCH`, `COOP_OVERCOOKED_CHAIN`, `COOP_DUAL_ROLE`, `COOP_KEY_SEQUENCE`) reward tight coordination and tossing parcels across rivers or aisles.
- **Tactile *Among Us*-Style Mini-Games (10 Types):** `valve_shut`, `mat_align`, `litter_sort`, `sweep_leaves`, `timing_meter`, `fire_douse`, `wire_connect`, `weigh_scale`, `pack_sedekah`, and `scrub_graffiti` turn abstract chores into hands-on skill challenges.
- **Risk-Reward Harmony Economy:** Urgent tasks apply escalating Harmony drain (`capped at 2.4%/s` scaled by level) and expiry penalties (`-6%` Nahi Mungkar, `-3%` Amar Ma'ruf, resetting combo). Chaining fast completions builds combo multipliers (`x1.2`, `x1.5`, `x2.0`).
- **Movement & Tool Depth:** Players balance dashing (`[Shift]`/`[,]`), parcel tossing (`[Q]`/`[.]`), and asymmetric tool usage (`[F]`/`[/]`).

---

## 2. Spatial Agency *(How Players Navigate & Control Perspective)*

Every one of the **10 kampung maps** (`63 × 43.4 m`) offers meaningful routing and perspective choices:

- **Landmarks & Physical Barriers:** Rivers and cross-canals (Levels 2, 7, 8, 10) force players to choose between walking around bridges or passing/tossing parcels directly across water banks. Paddy bunds (Level 3) and market aisles (Levels 5 & 9) reward lane splitting.
- **3 Switchable Camera Angles (`[V]`):** Players independently toggle between **TPP Cam** (immersive over-the-shoulder view), **High Cam** (elevated awareness), and **Top Cam** (tactical map view).
- **Clear Spatial Signposting:** Live bottom-center **Minimap**, expandable labeled **Full Map (`[M]`)**, glowing 3D task rings, contextual NPC speech tags, and edge-of-screen directional indicators prevent players from feeling lost.

---

## 3. Narrative Agency *(How Choices Shape Meaning & Endings)*

Rather than lecturing players with static text, **Kampung Caretakers** lets players *enact* moral choices and observe villager reactions:

- **10 Chapter Story Briefings:** Each level opens with a concise chapter toast introducing that kampung setting and moral focus (from morning kindness in *Kampung Damai* to unity at *Kenduri Agung Kampung*).
- **Branching Moral Advice Choices (`moral_choice`):** Scenarios like `advise_queue_cutter` and `counsel_wasteful_youth` let players choose **how** to forbid wrong — each yielding distinct NPC dialogue, floating banners, and Harmony vs. Score trade-offs:
  - **HIKMAH (Wisdom & Kindness):** `+16% Harmony` · `+175 pts` — Soft words touch hearts deeply.
  - **LEAD BY EXAMPLE (Gotong-Royong):** `+13% Harmony` · `+230 pts` — Inspire action by pitching in side-by-side.
  - **FIRM REMINDER (Clear Boundaries):** `+9% Harmony` · `+195 pts` — Restore order quickly with resolve.
- **7 Dynamic Shift-End Epilogues** (computed in `GameManager.get_narrative_ending()`):

| Epilogue Title | Trigger Condition | Theme |
|---|---|---|
| **Lesson in Perseverance** | Shift lost (`Harmony <= 0%`) | Encourages reflection & trying again together |
| **Path of Gentle Hikmah (Wisdom & Kindness)** | Win with `hikmah` choices highest (and > 0) | Gentle adab turns stubborn neighbours into allies |
| **Path of Living Example (Gotong-Royong)** | Win with `example` choices highest (and > 0) | Leading through action inspires the village |
| **Guardians of Kampung Discipline** | Win with `firm` choices highest (and > 0) | Clear, resolute boundaries safeguard peace |
| **Pillars of Compassion (Amar Ma'ruf)** | Win with `maruf_completed > mungkar_stopped + 1` | Generosity, warm meals & neighbourly care |
| **Shields of the Kampung (Nahi Mungkar)** | Win with `mungkar_stopped > maruf_completed + 1` | Swiftly stopping waste, harm & crises |
| **Balanced Caretakers of Harmony** | Win with balanced good deeds & prevention | True equilibrium of *Amar Ma'ruf Nahi Mungkar* |

---

## 4. Expressive Agency *(How Players Express Identity & Personality)*

- **Custom Caretaker Names:** P1 and P2 enter custom names (up to 14 characters, persisted in `user://kampung_caretakers_save.json`), reflected immediately on 3D floating name tags, HUD control badges, and shift-end epilogues.
- **10 Automatic Situational Outfits:** Players automatically dress for the environment of each chapter — *Casual Kampung*, *River Safety Vest*, *Paddy Farmer & Terendak*, *Friday Jubah & Kopiah*, *Market Apron*, *Orchard Explorer*, *Coastal Batik*, *Flood Rescue Raincoat*, *Ramadan Festive*, and *Kenduri Songket*. *(Note: The standalone Character Customizer was intentionally removed so outfits stay authentic to each level.)*
- **Live Expressive Emotes (`[R]` / `[']`):** Players wave and send 5 contextual greetings (`"Assalamualaikum!"`, `"Alhamdulillah!"`, `"Over here, partner!"`, `"Great teamwork!"`, `"Jom gotong-royong!"`) mirrored across online co-op and triggering villager reactions.

---

## Codebase Traceability Matrix (For Evaluation)

| Pillar | Primary Scripts & Scenes |
|---|---|
| **Mechanical Agency** | `tasks/task_spawner.gd`, `tasks/task_item.gd`, `ui/task_minigame_panel.gd`, `systems/game_manager.gd` |
| **Spatial Agency** | `systems/level_data.gd`, `worlds/base_world.gd`, `worlds/level_01_*.tscn` .. `level_10_*.tscn`, `ui/campus_minimap.gd`, `ui/viewport_indicators.gd`, `ui/main.gd` |
| **Narrative Agency** | `systems/game_manager.gd` (`record_moral_choice`, `get_narrative_ending`), `systems/level_data.gd` (`get_story_briefing`), `ui/task_minigame_panel.gd` (`MORAL_SCENARIOS`), `npcs/npc_manager.gd` |
| **Expressive Agency** | `player/player.gd` (`EMOTES`, `refresh_name_tag`), `player/player_builder.gd` (10 outfits), `systems/game_manager.gd` (`set_player_names`, save file) |

---

*Related Docs:* [README](../README.md) · [Task List Reference](TASK_LIST_REFERENCE.md) · [Map Reference](KAMPUNG_MAP_REFERENCE.md) · [Online Co-op Guide](ONLINE_COOP_GUIDE.md)
