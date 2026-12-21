# Kampung Caretakers 3D — Task List Reference

All **25 tasks** are defined in `tasks/task_spawner.gd` and can also be viewed in-game at any time by pressing **`T`** or clicking **Task List Reference [T]** on the Main Menu.

---

## Control Modes Legend

| Mode | Required Keys / Cooperation |
|---|---|
| **`HOLD (2P=2x)`** | Hold **Interact** (`E`/`Space` for P1, `Enter` for P2). Both players holding together works at `2.2x` speed. |
| **`DELIVERY`** | Tap **Interact** to pick up, carry (or **Toss** `[Q]`/`[.]`), and tap **Interact** at the Drop-off ring. |
| **`TOOL -> INTERACT`** | **Phase 1:** Hold **Tool** (`F` for P1, `/` or `R-Shift` for P2). **Phase 2:** Hold **Interact** (`E` or `Enter`). |
| **`2P DUAL HOLD`** | **Required 2P:** Both players must hold **Interact** together inside the ring simultaneously. |
| **`2P RELAY`** | **Required 2P:** Pick up → **Toss** (`Q`/`.`) or close-pass to your partner → partner delivers. |
| **`2P SYNC SWITCH`** | **Required 2P:** Player 1 holds Switch A and Player 2 holds Switch B simultaneously. |
| **`2P PREP->TOSS`** | **Required 2P:** Hold **Interact** to cook/pack → auto-carry → **Toss** to partner → partner delivers. |
| **`2P USE + TOOL`** | **Required 2P:** One player holds **Interact** while the other simultaneously holds **Tool**. |
| **`2P KEY COMBO`** | **Required 2P:** Both players stand inside the ring and tap the prompted 5-step `Interact` / `Tool` sequence. |

---

## Amar Ma'ruf Tasks (Enjoining Good — +Harmony & Score)

| Task ID | Title | Mode | Base Harmony | Base Score | Base Urgency |
|---|---|---|---|---|---|
| `tidy_mats` | Tidy Surau Prayer Mats | `HOLD (2P=2x)` | +8.5% | 120 | — |
| `sweep_courtyard` | Sweep Kampung Leaves | `HOLD (2P=2x)` | +8.5% | 120 | — |
| `water_garden` | Water Village Garden | `HOLD (2P=2x)` | +8.5% | 120 | — |
| `return_wallet` | Lost Neighbour Wallet | `DELIVERY` | +11% | 170 | — |
| `wash_surau_tool` | Scrub & Tidy Surau Porch | `TOOL -> INTERACT` | +11% | 210 | — |
| `fallen_tree_2p` | Lift Fallen Branch | `2P DUAL HOLD` | +13% | 235 | — |
| `elder_groceries_relay` | Elder Groceries Relay | `2P RELAY` | +13.5% | 240 | — |
| `share_bubur_relay` | Bubur Lambuk Relay | `2P RELAY` | +14% | 255 | — |
| `zakat_aid_relay` | Kampung Aid Box Relay | `2P RELAY` | +14.5% | 270 | 30s × scale |
| `iftar_cook_chain` | Cook & Serve Iftar Meal | `2P PREP->TOSS` | +16% | 310 | — |
| `flood_aid_chain` | Pack & Deliver Relief Kit! | `2P PREP->TOSS` | +17% | 340 | 32s × scale |
| `repair_bridge_2p` | Repair Village Timber! | `2P USE + TOOL` | +15% | 290 | 30s × scale |
| `setup_kenduri_combo_2p` | Setup Kenduri Canopy! | `2P KEY COMBO` | +16% | 320 | — |

---

## Nahi Mungkar Tasks (Forbidding Wrong — Stops Harmony Drain)

| Task ID | Title | Mode | Harmony Drain | Reward | Base Score | Base Urgency |
|---|---|---|---|---|---|---|
| `wudhu_tap` | Turn Off Wudhu Tap | `HOLD (2P=2x)` | -1.25%/s | +7.5% | 130 | — |
| `stop_littering` | Stop Kampung Littering | `HOLD (2P=2x)` | -1.30%/s | +7.5% | 135 | — |
| `warn_kids` | Guide Kids From Hazard | `HOLD (2P=2x)` | -1.35%/s | +8% | 140 | — |
| `stop_burning` | Stop Open Burning! | `HOLD (2P=2x)` | -1.65%/s | +9.5% | 180 | 24s × scale |
| `extinguish_fire_tool` | Extinguish & Clear Fire! | `TOOL -> INTERACT` | -1.65%/s | +11.5% | 230 | 26s × scale |
| `calm_argument_2p` | Calm Neighbour Argument | `2P DUAL HOLD` | -1.65%/s | +13% | 240 | — |
| `stop_gossip_2p` | Stop Toxic Gossip! | `2P DUAL HOLD` | -1.75%/s | +14% | 265 | 26s × scale |
| `river_dumping_2p` | Stop River Dumping! | `2P DUAL HOLD` | -1.80%/s | +14% | 270 | 25s × scale |
| `power_waste_switches` | Off Wasted Hall Lights | `2P SYNC SWITCH` | -1.65%/s | +14% | 260 | — |
| `flood_gate_switches` | Close Canal Flood Gates! | `2P SYNC SWITCH` | -1.85%/s | +15% | 290 | 27s × scale |
| `mediate_counsel_2p` | Mediate & Counsel Fight! | `2P USE + TOOL` | -1.80%/s | +15% | 295 | 27s × scale |
| `stop_scam_combo_2p` | Stop Market Scam Ring! | `2P KEY COMBO` | -1.85%/s | +16.5% | 330 | 26s × scale |
