# Kampung Caretakers — 10-Level Kampung Map Reference

Complete spatial, lighting, outfit, and gameplay reference for all **10 unique Malaysian kampung levels** in **Kampung Caretakers**, extracted directly from [level_data.gd](../systems/level_data.gd). Every map uses runtime **`MAP_SCALE = 1.4`** (`45 × 31 m` editor scenes → **`63 × 43.4 m`** live play arena, nearly **2× floor area**; `X: -31.5 .. 31.5`, `Z: -21.7 .. 21.7`) with buildings and props kept crisp and unstretched.

---

## Master Level Overview

| Lv | Title | Map Name | Scene File (`res://`) | Lighting Mood | Situational Outfit | Shift | Max Tasks | Co-op Ratio | Drain Mult |
|---:|---|---|---|---|---|---:|---:|---:|---:|
| 1 | **Kampung Damai** | Village Square | `worlds/level_01_kampung_damai.tscn` | Morning | Casual Kampung | 115 s | 3 | 35% | 0.65× |
| 2 | **Jambatan Sungai** | Twin Bridges | `worlds/level_02_jambatan_sungai.tscn` | Morning | River Safety Vest | 125 s | 4 | 40% | 0.72× |
| 3 | **Sawah Padi Indah** | Paddy Terraces | `worlds/level_03_sawah_padi.tscn` | Midday | Paddy Farmer & Terendak | 130 s | 4 | 42% | 0.78× |
| 4 | **Hari Jumaat di Masjid** | Masjid Courtyard | `worlds/level_04_masjid_jumaat.tscn` | Midday | Friday Jubah & Kopiah | 135 s | 4 | 45% | 0.84× |
| 5 | **Pasar Pagi Sibuk** | Market Aisles | `worlds/level_05_pasar_pagi.tscn` | Afternoon | Market Apron | 140 s | 5 | 46% | 0.88× |
| 6 | **Dusun Buah & Bukit** | Fruit Orchard | `worlds/level_06_dusun_buah.tscn` | Afternoon | Orchard Explorer | 145 s | 5 | 48% | 0.92× |
| 7 | **Pesisir Pantai & Jeti** | Coastal Jetty | `worlds/level_07_pesisir_pantai.tscn` | Golden Sunset | Coastal Batik | 150 s | 5 | 50% | 0.96× |
| 8 | **Gotong-Royong Parit** | Four Quadrants | `worlds/level_08_gotong_royong_parit.tscn` | Twilight | Flood Rescue Raincoat | 155 s | 5 | 50% | 1.02× |
| 9 | **Bazar Ramadan** | Night Bazaar | `worlds/level_09_bazar_ramadan.tscn` | Night Lanterns | Ramadan Festive | 165 s | 6 | 52% | 1.08× |
| 10 | **Kenduri Agung Kampung** | Grand Kenduri | `worlds/level_10_kenduri_agung.tscn` | Festive Finale | Kenduri Songket | 175 s | 6 | 52% | 1.15× |

---

## Camera Modes & Spatial Navigation

Press **`[V]`** during gameplay (or right-stick click on gamepad) to cycle through 3 camera angles per player viewport:

| Mode | Type | Distance / Height | FOV | Best Used For |
|---|---|---|---|---|
| **TPP Cam** *(default)* | Third-person follow | `9.2 m` back, `5.4 m` high, `4.2 m` look-ahead | `64°` | Immersive kampung view & seeing approaching NPCs |
| **High Cam** | Elevated angled view | Offset `(0, 17.5, 7.0)` | `46°` | Wide situational awareness across walkways |
| **Top Cam** | Near top-down tactical | Offset `(0, 20.5, 2.8)` | `46°` | Fast bridge routing & dual-switch coordination |

- **Live Minimap (bottom-center):** Tracks buildings, walkways, water/bridges, P1 & P2 positions, and pulsing task beacons.
- **Full Map (`[M]`):** Expands the full labeled kampung layout with building names and live task positions.
- **Off-Screen Viewport Indicators:** Directional arrows at the edges of each player's half-screen point toward active *Amar Ma'ruf* (green), *Nahi Mungkar* (red), and *2P Co-op* (purple) tasks.

---

## Detailed Level-by-Level Breakdown

### Level 1 — Kampung Damai (*Village Square*)
- **Scene:** `res://worlds/level_01_kampung_damai.tscn`
- **Briefing:** *"Chapter 1 — Morning settles over Kampung Damai: help elders and guide a hurried neighbour with hikmah."*
- **Mood / Outfit:** Morning · Casual Kampung
- **Balance:** `115 s` shift · max `3` tasks · spawn every `7.5–10.0 s` · drain `0.65×` · duration `0.90×` · co-op `35%` · urgency `0.0` (no expiry timers)
- **Buildings:** `KEDAI RUNCIT` (Village Grocer), `SURAU` (Prayer & Wudhu), `WARUNG KOPI` (Breakfast Stall), `RUMAH PAK CIK` (Stilt House), `BALAI RAYA` (Community Hall)
- **Terrain Features:** Central fountain plaza, cross-shaped village walkways, 6 shade trees, 4 coconut palms, 4 street lamps
- **Starter Tasks:** `advise_queue_cutter`, `elder_groceries_relay`
- **Allowed Task Pool (10):** `advise_queue_cutter`, `counsel_wasteful_youth`, `elder_groceries_relay`, `tidy_mats`, `sweep_courtyard`, `return_wallet`, `wudhu_tap`, `stop_littering`, `pack_sedekah_box`, `clean_graffiti`

### Level 2 — Jambatan Sungai (*Twin Bridges*)
- **Scene:** `res://worlds/level_02_jambatan_sungai.tscn`
- **Briefing:** *"Chapter 2 — Sunlight sparkles on Jambatan Sungai: work across twin bridges so no villager is left behind."*
- **Mood / Outfit:** Morning · River Safety Vest
- **Balance:** `125 s` shift · max `4` tasks · spawn every `7.0–9.2 s` · drain `0.72×` · duration `0.94×` · co-op `40%` · urgency `0.0`
- **Buildings:** `KEDAI TEPI SUNGAI` (River Grocer), `RUMAH TOKI` (Elder Home), `SURAU SUNGAI` (Riverside Surau), `BALAI PENGHULU` (Village Office)
- **Terrain Features:** North-south river (`4.2 m` wide) splitting west & east banks, **2 wooden bridges** (north & south crossings), 6 shade trees, 4 coconut palms
- **Starter Tasks:** `wash_surau_tool`, `calm_argument_2p`
- **Allowed Task Pool (12):** `counsel_wasteful_youth`, `wash_surau_tool`, `calm_argument_2p`, `fallen_tree_2p`, `elder_groceries_relay`, `tidy_mats`, `return_wallet`, `wudhu_tap`, `stop_littering`, `warn_kids`, `fix_surau_lamp`, `clean_graffiti`

### Level 3 — Sawah Padi Indah (*Paddy Terraces*)
- **Scene:** `res://worlds/level_03_sawah_padi.tscn`
- **Briefing:** *"Chapter 3 — Harvest season in Sawah Padi Indah: balance water, energy, and kindness along the paddy bunds."*
- **Mood / Outfit:** Midday · Paddy Farmer & Terendak
- **Balance:** `130 s` shift · max `4` tasks · spawn every `6.6–8.6 s` · drain `0.78×` · duration `0.96×` · co-op `42%` · urgency `0.0`
- **Buildings:** `JELAPANG PADI` (Rice Barn), `SURAU SAWAH` (Paddy Surau), `KEDAI TANI` (Farm Co-op), `PONDOK SAWAH` (Rest Pavilion)
- **Terrain Features:** **4 terraced golden paddy zones** separated by narrow raised bund walkways; introduces **2P Dual Sync Switches**
- **Starter Tasks:** `power_waste_switches`, `wash_surau_tool`
- **Allowed Task Pool (13):** `advise_queue_cutter`, `power_waste_switches`, `wash_surau_tool`, `calm_argument_2p`, `fallen_tree_2p`, `elder_groceries_relay`, `tidy_mats`, `water_garden`, `return_wallet`, `wudhu_tap`, `stop_littering`, `pack_sedekah_box`, `fix_cheat_scale`

### Level 4 — Hari Jumaat di Masjid (*Masjid Courtyard*)
- **Scene:** `res://worlds/level_04_masjid_jumaat.tscn`
- **Briefing:** *"Chapter 4 — Jumaat prayers draw near at Masjid Kampung: keep ablution orderly and calm rising tensions."*
- **Mood / Outfit:** Midday · Friday Jubah & Kopiah
- **Balance:** `135 s` shift · max `4` tasks · spawn every `6.2–8.2 s` · drain `0.84×` · duration `0.98×` · co-op `45%` · urgency scale `1.35×` *(introduces urgent timed crises!)*
- **Buildings:** `MASJID KAMPUNG` (Grand Mosque, centered), `TEMPAT WUDHU` (Ablution Hall), `SEKOLAH AGAMA` (Religious School), `KANTIN MASJID` (Fellowship Tea), `DEWAN KOMUNITI` (Youth & Aid)
- **Terrain Features:** Grand central mosque courtyard with looping ring walkways; introduces **2P Asymmetric Dual Role** tasks
- **Starter Tasks:** `mediate_counsel_2p`, `extinguish_fire_tool`
- **Allowed Task Pool (18):** `advise_queue_cutter`, `counsel_wasteful_youth`, `mediate_counsel_2p`, `extinguish_fire_tool`, `fallen_tree_2p`, `calm_argument_2p`, `stop_gossip_2p`, `power_waste_switches`, `share_bubur_relay`, `wash_surau_tool`, `tidy_mats`, `wudhu_tap`, `stop_burning`, `warn_kids`, `stop_littering`, `fix_surau_lamp`, `pack_sedekah_box`, `clean_graffiti`

### Level 5 — Pasar Pagi Sibuk (*Market Aisles*)
- **Scene:** `res://worlds/level_05_pasar_pagi.tscn`
- **Briefing:** *"Chapter 5 — Pasar Pagi Sibuk hums with traders: stop food waste and relay warm parcels through busy aisles."*
- **Mood / Outfit:** Afternoon · Market Apron
- **Balance:** `140 s` shift · max `5` tasks · spawn every `5.8–7.6 s` · drain `0.88×` · duration `1.00×` · co-op `46%` · urgency scale `1.25×`
- **Buildings:** `GERAI SAYUR` (Fresh Produce), `GERAI KUIH` (Traditional Cakes), `GERAI BUAH` (Orchard Stall), `GERAI LAUK` (Hot Kitchen), `SURAU PASAR` (Market Surau), `PUSAT KUTIPAN` (Charity Counter)
- **Terrain Features:** Dense 6-building market aisle grid; introduces **Overcooked-style Prep → Pass → Deliver chains**
- **Starter Tasks:** `iftar_cook_chain`, `extinguish_fire_tool`
- **Allowed Task Pool (15):** `advise_queue_cutter`, `counsel_wasteful_youth`, `iftar_cook_chain`, `flood_aid_chain`, `extinguish_fire_tool`, `mediate_counsel_2p`, `share_bubur_relay`, `elder_groceries_relay`, `calm_argument_2p`, `stop_gossip_2p`, `stop_littering`, `stop_burning`, `return_wallet`, `fix_cheat_scale`, `clean_graffiti`

### Level 6 — Dusun Buah & Bukit (*Fruit Orchard*)
- **Scene:** `res://worlds/level_06_dusun_buah.tscn`
- **Briefing:** *"Chapter 6 — Storms brushed Dusun Buah & Bukit: clear fallen branches and share the orchard's blessings."*
- **Mood / Outfit:** Afternoon · Orchard Explorer
- **Balance:** `145 s` shift · max `5` tasks · spawn every `5.5–7.2 s` · drain `0.92×` · duration `1.02×` · co-op `48%` · urgency scale `1.20×`
- **Buildings:** `PONDOK DURIAN` (Orchard Shed), `SURAU BUKIT` (Hillside Surau), `KEDAI JUS BUAH` (Fresh Drinks), `RUMAH KEBUN` (Orchard House), `WAKAF REHAT` (Rest Gazebo)
- **Terrain Features:** Lush orchard grove with **10 shade trees**, central well fountain; introduces **2P Key Sequence Combos**
- **Starter Tasks:** `fix_cheat_scale`, `stop_scam_combo_2p`
- **Allowed Task Pool (14):** `counsel_wasteful_youth`, `repair_bridge_2p`, `stop_scam_combo_2p`, `fallen_tree_2p`, `power_waste_switches`, `elder_groceries_relay`, `zakat_aid_relay`, `iftar_cook_chain`, `water_garden`, `extinguish_fire_tool`, `tidy_mats`, `wudhu_tap`, `fix_surau_lamp`, `fix_cheat_scale`

### Level 7 — Pesisir Pantai & Jeti (*Coastal Jetty*)
- **Scene:** `res://worlds/level_07_pesisir_pantai.tscn`
- **Briefing:** *"Chapter 7 — Golden sunset hits Pesisir Pantai: guard the clean sea breeze and keep children safe by the jetty."*
- **Mood / Outfit:** Golden Sunset · Coastal Batik
- **Balance:** `150 s` shift · max `5` tasks · spawn every `5.2–6.8 s` · drain `0.96×` · duration `1.04×` · co-op `50%` · urgency scale `1.15×`
- **Buildings:** `RUMAH PANGGUNG` (Coastal Stilt Home), `SURAU PANTAI` (Seaside Surau), `WARUNG IKAN BAKAR` (Grilled Fish Stall), `BALAI NELAYAN` (Fishermen Hall)
- **Terrain Features:** **Sandy beach strip** (`5.2 m` base → `7.3 m` scaled), open coastal sea (`10.3 m` base → `14.4 m` scaled) on east edge, **wooden jetty pier** stretching out over the water, 6 coastal coconut palms, warm sunset street lamps
- **Starter Tasks:** `clean_graffiti`, `river_dumping_2p`
- **Allowed Task Pool (15):** `advise_queue_cutter`, `river_dumping_2p`, `setup_kenduri_combo_2p`, `stop_scam_combo_2p`, `repair_bridge_2p`, `flood_gate_switches`, `iftar_cook_chain`, `zakat_aid_relay`, `calm_argument_2p`, `stop_littering`, `warn_kids`, `wudhu_tap`, `extinguish_fire_tool`, `fix_surau_lamp`, `clean_graffiti`

### Level 8 — Gotong-Royong Parit (*Four Quadrants*)
- **Scene:** `res://worlds/level_08_gotong_royong_parit.tscn`
- **Briefing:** *"Chapter 8 — Dusk rains swell Gotong-Royong Parit: link canal gates together to shield all four quadrants."*
- **Mood / Outfit:** Twilight · Flood Rescue Raincoat
- **Balance:** `155 s` shift · max `5` tasks · spawn every `5.0–6.5 s` · drain `1.02×` · duration `1.06×` · co-op `50%` · urgency scale `1.08×`
- **Buildings:** `RUMAH UTARA BARAT` (NW Village House), `SURAU PARIT` (Canal Surau), `GERAI SELATAN` (SW Corner Stall), `DEWAN BANTUAN` (Flood Relief Hub)
- **Terrain Features:** **Intersecting cross-canals** creating 4 isolated quadrants connected by **4 narrow wooden bridges**; glowing twilight street lamps (`6` total)
- **Starter Tasks:** `fix_surau_lamp`, `flood_gate_switches`
- **Allowed Task Pool (16):** `counsel_wasteful_youth`, `flood_gate_switches`, `mediate_counsel_2p`, `repair_bridge_2p`, `stop_scam_combo_2p`, `power_waste_switches`, `flood_aid_chain`, `iftar_cook_chain`, `river_dumping_2p`, `stop_gossip_2p`, `fallen_tree_2p`, `extinguish_fire_tool`, `stop_littering`, `wudhu_tap`, `fix_surau_lamp`, `pack_sedekah_box`

### Level 9 — Bazar Ramadan (*Night Bazaar*)
- **Scene:** `res://worlds/level_09_bazar_ramadan.tscn`
- **Briefing:** *"Chapter 9 — Lanterns glow across Bazar Ramadan: cook bubur lambuk, curb waste, and uplift neighbours before iftar."*
- **Mood / Outfit:** Night Lanterns · Ramadan Festive
- **Balance:** `165 s` shift · max `6` tasks · spawn every `4.8–6.2 s` · drain `1.08×` · duration `1.08×` · co-op `52%` · urgency scale `1.02×`
- **Buildings:** `DAPUR BUBUR LAMBUK` (Community Kitchen), `MASJID TARAWIH` (Night Prayer Hall), `KHEMAH IFTAR` (Breaking Fast Tent), `GERAI KUIH` (Bazaar Desserts), `KAUNTER ZAKAT` (Charity Counter), `GERAI KURMA` (Dates & Drinks)
- **Terrain Features:** Atmospheric lantern-lit night market with **8 glowing lamps** around the central `KHEMAH IFTAR` tent and bustling 6-building layout
- **Starter Tasks:** `pack_sedekah_box`, `iftar_cook_chain`
- **Allowed Task Pool (17):** `advise_queue_cutter`, `counsel_wasteful_youth`, `iftar_cook_chain`, `stop_scam_combo_2p`, `setup_kenduri_combo_2p`, `mediate_counsel_2p`, `share_bubur_relay`, `zakat_aid_relay`, `calm_argument_2p`, `stop_gossip_2p`, `power_waste_switches`, `extinguish_fire_tool`, `stop_littering`, `wudhu_tap`, `fix_cheat_scale`, `pack_sedekah_box`, `fix_surau_lamp`

### Level 10 — Kenduri Agung Kampung (*Grand Kenduri*)
- **Scene:** `res://worlds/level_10_kenduri_agung.tscn`
- **Briefing:** *"Finale — Kenduri Agung Kampung celebrates unity: unite both caretakers to preserve harmony across the whole village!"*
- **Mood / Outfit:** Festive Finale · Kenduri Songket
- **Balance:** `175 s` shift · max `6` tasks · spawn every `4.5–5.8 s` · drain `1.15×` · duration `1.10×` · co-op `52%` · urgency scale `0.95×` *(fastest timers!)*
- **Buildings:** `MASJID UTAMA` (Grand Mosque), `DAPUR REWANG` (Feast Kitchen), `KHEMAH KENDURI` (Banquet Canopy), `RUMAH PENGANTIN` (Festival House), `PENTAS BUDAYA` (Community Stage)
- **Terrain Features:** East-west canal separating the northern Mosque/Kitchen bank from the festive banquet grounds, **2 canal bridges**, 6 glowing lamps, **all 31 tasks unlocked** (`allowed_tasks: []`)
- **Starter Tasks:** `fix_cheat_scale`, `setup_kenduri_combo_2p`, `flood_gate_switches`
- **Allowed Task Pool:** **All 31 tasks** from [TASK_LIST_REFERENCE.md](TASK_LIST_REFERENCE.md)

---

*Related Docs:* [README](../README.md) · [Task List Reference](TASK_LIST_REFERENCE.md) · [Game Agency Design](GAME_AGENCY_DESIGN.md)
