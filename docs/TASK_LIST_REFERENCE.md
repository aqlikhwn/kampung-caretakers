# Kampung Caretakers — Complete Task & Mechanics Reference

Up-to-date reference for all **31 tasks** (15 *Amar Ma'ruf* + 16 *Nahi Mungkar*), **10 control mechanics**, **10 interactive mini-games**, and **2 branching moral advice choices** in **Kampung Caretakers**, extracted verbatim from [task_spawner.gd](../tasks/task_spawner.gd), [task_minigame_panel.gd](../ui/task_minigame_panel.gd), and [game_manager.gd](../systems/game_manager.gd).

> In-game, press **`[T]`** at any time to open the live Task Reference overlay.

---

## 1. All 10 Task Control Mechanics

| # | Mechanic Mode | Players | How to Complete |
|---:|---|:---:|---|
| 1 | **`MINIGAME`** *(10 types)* | 1P *(solo)* | Tap `[E]` / `[Enter]` to open the *Among Us*-style popup mini-game (`valve_shut` 6 steps, `mat_align` 3 mats, `litter_sort` 4 items, `sweep_leaves` 5 leaves, `timing_meter` 3 hits, `fire_douse` 4 flames, `wire_connect` 4 wires, `weigh_scale` 3 orders, `pack_sedekah` 4 items, `scrub_graffiti` 3 spots × 3 scrubs). Press `[Q]` / `[.]` to cancel. |
| 2 | **`MINIGAME (moral_choice)`** | 1P *(solo)* | Tap `[E]` / `[Enter]` to advise a villager using one of 3 ethical approaches: **HIKMAH** (`+16% Harm / +175 pts`), **LEAD BY EXAMPLE** (`+13% Harm / +230 pts`), or **FIRM REMINDER** (`+9% Harm / +195 pts`). Shapes the shift-end epilogue! |
| 3 | **`DELIVERY`** | 1P *(solo)* | Pick up item with `[E]` / `[Enter]`, carry it to the highlighted waiting NPC, and press `[E]` / `[Enter]` to return it. |
| 4 | **`MULTI_TOOL_CRISIS`** | 1P–2P | First apply your **Tool** (`[F]` / `[/]`), then finish by holding **Interact** (`[E]` / `[Enter]`). |
| 5 | **`COOP_DUAL_HOLD`** | **2P Req** | Both Player 1 and Player 2 stand at the crisis ring and hold **Interact** (`[E]` + `[Enter]`) together. |
| 6 | **`COOP_RELAY`** | **2P Req** | One player picks up the parcel (`[E]`/`[Enter]`), **tosses/passes** it (`[Q]`/`[.]`) to their partner, and the partner delivers it to the waiting elder NPC. |
| 7 | **`COOP_DUAL_SWITCH`** | **2P Req** | Both players stand at two separate linked switch stations and hold **Interact** simultaneously. |
| 8 | **`COOP_OVERCOOKED_CHAIN`** | **2P Req** | Prep hold at the source station → auto-pickup → toss/pass (`[Q]`/`[.]`) to partner → serve/deliver at the destination NPC. |
| 9 | **`COOP_DUAL_ROLE`** | **2P Req** | Asymmetric co-op: one player holds **Interact** (`[E]`/`[Enter]`) while their partner simultaneously uses **Tool** (`[F]`/`[/]`). |
| 10 | **`COOP_KEY_SEQUENCE`** | **2P Req** | Both players execute a synchronized 2-player directional/action key combo sequence. |

---

## 2. Amar Ma'ruf — Enjoining Good (15 Tasks)

*All Amar Ma'ruf tasks have `0.0%/s` Harmony drain.*

| Task ID | Title | Mode / Mini-Game | Harmony | Score | Urgency | Location Tags | NPC Role |
|---|---|---|---:|---:|---:|---|---|
| `tidy_mats` | Tidy Surau Prayer Mats | `MINIGAME` (`mat_align`, 3 mats) | +12.0% | 145 | — | `surau` | — |
| `sweep_courtyard` | Sweep Kampung Leaves | `MINIGAME` (`sweep_leaves`, 5 leaves) | +12.0% | 145 | — | `garden`, `plaza` | — |
| `water_garden` | Water Village Garden | `MINIGAME` (`timing_meter`, 3 hits) | +12.0% | 140 | — | `garden` | — |
| `fix_surau_lamp` | Fix Surau Lamp Wires | `MINIGAME` (`wire_connect`, 4 wires) | +13.0% | 165 | — | `surau`, `hall`, `plaza` | — |
| `pack_sedekah_box` | Pack Sedekah Box | `MINIGAME` (`pack_sedekah`, 4 items) | +13.0% | 165 | — | `hall`, `surau`, `house` | — |
| `return_wallet` | Lost Neighbour Wallet | `DELIVERY` | +14.0% | 175 | — | `plaza`, `market`, `garden` → `house`, `hall`, `surau` | `elder_wait` |
| `wash_surau_tool` | Scrub & Tidy Surau Porch | `MULTI_TOOL_CRISIS` (2.2 s) | +14.0% | 210 | — | `surau`, `wudhu` | — |
| `fallen_tree_2p` | Lift Fallen Branch | `COOP_DUAL_HOLD` (2.0 s) | +16.0% | 235 | — | `garden`, `water` | — |
| `elder_groceries_relay` | Elder Groceries Relay | `COOP_RELAY` | +16.5% | 240 | — | `market`, `kitchen` → `house`, `hall` | `elder_wait` |
| `share_bubur_relay` | Bubur Lambuk Relay | `COOP_RELAY` | +17.0% | 255 | — | `kitchen`, `market`, `surau` → `house`, `hall`, `plaza` | `elder_wait` |
| `zakat_aid_relay` | Kampung Aid Box Relay | `COOP_RELAY` | +17.5% | 270 | 52 s | `hall`, `surau` → `house`, `plaza` | `elder_wait` |
| `iftar_cook_chain` | Cook & Serve Iftar Meal | `COOP_OVERCOOKED_CHAIN` (1.7 s) | +19.0% | 310 | — | `kitchen`, `market` → `hall`, `surau`, `house` | `elder_wait` |
| `flood_aid_chain` | Pack & Deliver Relief Kit! | `COOP_OVERCOOKED_CHAIN` (1.8 s) | +20.0% | 340 | 54 s | `hall`, `surau` → `house`, `water`, `plaza` | `elder_wait` |
| `repair_bridge_2p` | Repair Village Timber! | `COOP_DUAL_ROLE` (2.1 s) | +18.0% | 290 | 50 s | `water`, `garden`, `house` | — |
| `setup_kenduri_combo_2p` | Setup Kenduri Canopy! | `COOP_KEY_SEQUENCE` (5.0 s) | +19.0% | 320 | — | `hall`, `plaza` | — |

---

## 3. Nahi Mungkar — Forbidding Wrong (16 Tasks)

*Urgent timers activate starting in **Level 4 (`Hari Jumaat di Masjid`)** and scale by each level's `urgency_scale`.*

| Task ID | Title | Mode / Mini-Game | Drain/s | Harmony | Score | Urgency | Location Tags | NPC Role |
|---|---|---|---:|---:|---:|---:|---|---|
| `wudhu_tap` | Turn Off Wudhu Tap | `MINIGAME` (`valve_shut`, 6 steps) | -0.45% | +12.0% | 150 | — | `wudhu`, `surau` | — |
| `stop_littering` | Stop Kampung Littering | `MINIGAME` (`litter_sort`, 4 items) | -0.48% | +12.5% | 160 | — | `plaza`, `market`, `garden` | `offender` |
| `warn_kids` | Guide Kids From Hazard | `MINIGAME` (`timing_meter`, 3 hits) | -0.52% | +12.5% | 155 | — | `water`, `plaza`, `garden` | `kids` |
| `stop_burning` | Stop Open Burning! | `MINIGAME` (`fire_douse`, 4 flames) | -0.65% | +14.0% | 195 | 46 s | `garden`, `plaza` | `offender` |
| `fix_cheat_scale` | Fix Cheating Scale | `MINIGAME` (`weigh_scale`, 3 orders) | -0.50% | +13.5% | 175 | — | `market`, `kitchen` | `offender` |
| `clean_graffiti` | Clean Wall Vandalism | `MINIGAME` (`scrub_graffiti`, 3 spots) | -0.50% | +13.5% | 175 | — | `hall`, `plaza`, `house` | `offender` |
| `advise_queue_cutter` | Advise Impatient Villager | `MINIGAME` (`moral_choice`) | -0.42% | +14.0%* | 185* | — | `market`, `plaza`, `hall` | `offender` |
| `counsel_wasteful_youth` | Counsel Wasteful Villager | `MINIGAME` (`moral_choice`) | -0.44% | +14.0%* | 185* | — | `kitchen`, `market`, `plaza` | `offender` |
| `extinguish_fire_tool` | Extinguish & Clear Fire! | `MULTI_TOOL_CRISIS` (2.4 s) | -0.68% | +14.5% | 230 | 46 s | `garden`, `plaza` | `offender` |
| `calm_argument_2p` | Calm Neighbour Argument | `COOP_DUAL_HOLD` (2.0 s) | -0.68% | +16.0% | 240 | — | `plaza`, `market`, `house` | `arguers` |
| `stop_gossip_2p` | Stop Toxic Gossip! | `COOP_DUAL_HOLD` (2.1 s) | -0.72% | +17.0% | 265 | 46 s | `market`, `plaza`, `hall` | `arguers` |
| `river_dumping_2p` | Stop River Dumping! | `COOP_DUAL_HOLD` (2.1 s) | -0.75% | +17.0% | 270 | 45 s | `water` | `offender` |
| `power_waste_switches` | Off Wasted Hall Lights | `COOP_DUAL_SWITCH` (1.9 s) | -0.68% | +17.0% | 260 | — | `hall`, `plaza` → `hall`, `plaza`, `market` | — |
| `flood_gate_switches` | Close Canal Flood Gates! | `COOP_DUAL_SWITCH` (2.0 s) | -0.78% | +18.0% | 290 | 48 s | `water` → `water` | — |
| `mediate_counsel_2p` | Mediate & Counsel Fight! | `COOP_DUAL_ROLE` (2.1 s) | -0.75% | +18.0% | 295 | 48 s | `plaza`, `market`, `house` | `arguers` |
| `stop_scam_combo_2p` | Stop Market Scam Ring! | `COOP_KEY_SEQUENCE` (5.0 s) | -0.78% | +19.5% | 330 | 48 s | `market`, `plaza` | `offender` |

*\*Actual reward for `moral_choice` tasks depends on the player's selected advice option: **Hikmah** (`+16% Harm / +175 pts`), **Lead by Example** (`+13% Harm / +230 pts`), or **Firm Reminder** (`+9% Harm / +195 pts`).*

---

## 4. Scoring, Harmony & Star Thresholds

- **Starting Harmony:** `85%` at the start of every shift (`0%` ends the shift in defeat).
- **Total Drain Cap:** Combined active drain (scaled by level `drain_mult`) is capped at **`2.4% / s`** so shifts stay fair and exciting.
- **Combo Multipliers:** Completing tasks back-to-back multiplies score (`2+` = **`×1.2`**, `4+` = **`×1.5`**, `6+` = **`×2.0`**).
- **Voluntary 2P Bonus:** Helping on non-required co-op tasks together grants **`+4.0% Harmony`** and **`1.5× score`**.
- **Urgency Expiry Penalty:** Missing an urgent timer resets combo to `0` and deducts **`-6% Harmony`** (*Nahi Mungkar*) or **`-3% Harmony`** (*Amar Ma'ruf*).
- **End-of-Shift Stars:**
  - **★** — Survive until timer reaches `00:00`
  - **★★** — Finish with **`≥ 55%` Harmony**
  - **★★★** — Finish with **`≥ 80%` Harmony**

---

*Related Docs:* [README](../README.md) · [Map Reference](KAMPUNG_MAP_REFERENCE.md) · [Game Agency Design](GAME_AGENCY_DESIGN.md)
