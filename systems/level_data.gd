class_name LevelData
extends RefCounted

# All 10 levels use distinct Kampung maps. Raw scene coordinates are 45x31m and runtime-scaled by MAP_SCALE (1.4x -> 63x43.4m).
const BASE_WORLD_BOUNDS := Vector2(45.0, 31.0)
const MAP_SCALE: float = 1.4
const WORLD_BOUNDS := Vector2(45.0 * MAP_SCALE, 31.0 * MAP_SCALE)
static var _scaled_cache: Dictionary = {}

const LEVELS: Array[Dictionary] = [
	# LEVEL 1: Classic Village Square
	{
		"level": 1,
		"title": "Kampung Damai",
		"map_name": "Village Square",
		"scene_path": "res://worlds/level_01_kampung_damai.tscn",
		"outfit": "casual_kampung",
		"mood": "morning",
		"subtitle": "Warm up with village deeds & friendly relays",
		"duration": 115.0,
		"max_tasks": 3,
		"spawn_min": 7.5,
		"spawn_max": 10.0,
		"drain_mult": 0.65,
		"duration_mult": 0.90,
		"coop_ratio": 0.35,
		"urgency_scale": 0.0,
		"starter_tasks": ["advise_queue_cutter", "elder_groceries_relay"],
		"allowed_tasks": ["advise_queue_cutter", "counsel_wasteful_youth", "elder_groceries_relay", "tidy_mats", "sweep_courtyard", "return_wallet", "wudhu_tap", "stop_littering", "pack_sedekah_box", "clean_graffiti"],
		"p1_spawn": Vector3(-2.6, 0.0, 1.2),
		"p2_spawn": Vector3(2.6, 0.0, 1.2),
		"has_fountain": true,
		"fountain_pos": Vector3(0.0, 0.0, 0.0),
		"buildings": [
			{"name": "KEDAI RUNCIT", "subtitle": "Village Grocer", "pos": Vector3(-14.5, 0, -9.5), "size": Vector3(7.6, 3.6, 5.0), "style": "warung", "wall": Color("#fef3c7"), "roof": Color("#b45309"), "accent": Color("#f59e0b")},
			{"name": "SURAU", "subtitle": "Prayer & Wudhu", "pos": Vector3(14.5, 0, -9.5), "size": Vector3(7.8, 4.0, 5.2), "style": "surau", "wall": Color("#f0fdf4"), "roof": Color("#0f766e"), "accent": Color("#10b981")},
			{"name": "WARUNG KOPI", "subtitle": "Breakfast Stall", "pos": Vector3(-14.5, 0, 9.5), "size": Vector3(7.6, 3.4, 5.0), "style": "warung", "wall": Color("#ffedd5"), "roof": Color("#c2410c"), "accent": Color("#fb923c")},
			{"name": "RUMAH PAK CIK", "subtitle": "Stilt House", "pos": Vector3(14.5, 0, 9.5), "size": Vector3(7.4, 4.0, 5.0), "style": "rumah", "wall": Color("#fde68a"), "roof": Color("#7c2d12"), "accent": Color("#fbbf24")},
			{"name": "BALAI RAYA", "subtitle": "Community Hall", "pos": Vector3(0.0, 0, 12.6), "size": Vector3(8.2, 3.6, 2.8), "style": "balai", "wall": Color("#e2e8f0"), "roof": Color("#1d4ed8"), "accent": Color("#60a5fa")},
		],
		"walkways": [
			Rect2(-18, -1.3, 36, 2.6), Rect2(-1.3, -12, 2.6, 24),
			Rect2(-15, -5.5, 16, 1.8), Rect2(-1, -5.5, 16, 1.8),
			Rect2(-15, 3.7, 16, 1.8), Rect2(-1, 3.7, 16, 1.8),
		],
		"water_visuals": [],
		"water_colliders": [],
		"bridges": [],
		"paddy_zones": [],
		"sand_zones": [],
		"trees": [Vector3(-20.4, 0, -13), Vector3(20.4, 0, -13), Vector3(-20.4, 0, 13), Vector3(20.4, 0, 13), Vector3(-9.5, 0, 0), Vector3(9.5, 0, 0)],
		"palm_trees": [Vector3(-6.2, 0, -13.2), Vector3(6.2, 0, -13.2), Vector3(-9.5, 0, 13.2), Vector3(9.5, 0, 13.2)],
		"lamps": [Vector3(-5.8, 0, -3.2), Vector3(5.8, 0, -3.2), Vector3(-5.8, 0, 3.2), Vector3(5.8, 0, 3.2)],
		"spots": [
			{"name": "Kedai Front", "pos": Vector3(-13.5, 0, -4.5), "tags": ["market", "kitchen"]},
			{"name": "Kedai Lawn", "pos": Vector3(-7.8, 0, -9.2), "tags": ["garden", "market"]},
			{"name": "Surau Wudhu", "pos": Vector3(7.8, 0, -9.2), "tags": ["wudhu", "surau"]},
			{"name": "Surau Yard", "pos": Vector3(13.5, 0, -4.5), "tags": ["surau", "plaza"]},
			{"name": "Warung Porch", "pos": Vector3(-13.5, 0, 4.5), "tags": ["market", "kitchen"]},
			{"name": "Warung Side", "pos": Vector3(-7.8, 0, 9.2), "tags": ["garden", "market"]},
			{"name": "Pak Cik Porch", "pos": Vector3(13.5, 0, 4.5), "tags": ["house"]},
			{"name": "Balai Plaza", "pos": Vector3(0.0, 0, 8.6), "tags": ["hall", "plaza"]},
			{"name": "Quad West", "pos": Vector3(-4.4, 0, 0.0), "tags": ["plaza", "garden"]},
			{"name": "Quad East", "pos": Vector3(4.4, 0, 0.0), "tags": ["plaza", "garden"]},
		],
	},
	# LEVEL 2: River & Twin Bridges
	{
		"level": 2,
		"title": "Jambatan Sungai",
		"map_name": "Twin Bridges",
		"scene_path": "res://worlds/level_02_jambatan_sungai.tscn",
		"outfit": "river_safety",
		"mood": "morning",
		"subtitle": "Split by the river — cross bridges & pass items!",
		"duration": 125.0,
		"max_tasks": 4,
		"spawn_min": 7.0,
		"spawn_max": 9.2,
		"drain_mult": 0.72,
		"duration_mult": 0.94,
		"coop_ratio": 0.40,
		"urgency_scale": 0.0,
		"starter_tasks": ["wash_surau_tool", "calm_argument_2p"],
		"allowed_tasks": ["counsel_wasteful_youth", "wash_surau_tool", "calm_argument_2p", "fallen_tree_2p", "elder_groceries_relay", "tidy_mats", "return_wallet", "wudhu_tap", "stop_littering", "warn_kids", "fix_surau_lamp", "clean_graffiti"],
		"p1_spawn": Vector3(-5.0, 0.0, 0.0),
		"p2_spawn": Vector3(5.0, 0.0, 0.0),
		"has_fountain": false,
		"fountain_pos": Vector3.ZERO,
		"buildings": [
			{"name": "KEDAI TEPI SUNGAI", "subtitle": "River Grocer", "pos": Vector3(-15.5, 0, -9.5), "size": Vector3(7.2, 3.6, 4.8), "style": "warung", "wall": Color("#fef3c7"), "roof": Color("#b45309"), "accent": Color("#f59e0b")},
			{"name": "RUMAH TOKI", "subtitle": "Elder Home", "pos": Vector3(-15.5, 0, 9.5), "size": Vector3(7.2, 4.0, 4.8), "style": "rumah", "wall": Color("#fde68a"), "roof": Color("#7c2d12"), "accent": Color("#fbbf24")},
			{"name": "SURAU SUNGAI", "subtitle": "Riverside Surau", "pos": Vector3(15.5, 0, -9.5), "size": Vector3(7.4, 4.0, 5.0), "style": "surau", "wall": Color("#f0fdf4"), "roof": Color("#0f766e"), "accent": Color("#10b981")},
			{"name": "BALAI PENGHULU", "subtitle": "Village Office", "pos": Vector3(15.5, 0, 9.5), "size": Vector3(7.4, 3.8, 5.0), "style": "balai", "wall": Color("#e2e8f0"), "roof": Color("#1d4ed8"), "accent": Color("#60a5fa")},
		],
		"walkways": [
			Rect2(-19, -8.5, 38, 2.0), Rect2(-19, 6.5, 38, 2.0),
			Rect2(-13, -10, 2.2, 20), Rect2(10.8, -10, 2.2, 20),
		],
		"water_visuals": [Rect2(-2.1, -15.5, 4.2, 31.0)],
		"water_colliders": [
			Rect2(-2.1, -15.5, 4.2, 6.4),
			Rect2(-2.1, -5.9, 4.2, 11.8),
			Rect2(-2.1, 9.1, 4.2, 6.4),
		],
		"bridges": [
			Rect2(-2.6, -9.1, 5.2, 3.2),
			Rect2(-2.6, 5.9, 5.2, 3.2),
		],
		"paddy_zones": [],
		"sand_zones": [],
		"trees": [Vector3(-20.4, 0, 0), Vector3(20.4, 0, 0), Vector3(-7.5, 0, -13), Vector3(7.5, 0, -13), Vector3(-7.5, 0, 13), Vector3(7.5, 0, 13)],
		"palm_trees": [Vector3(-4.2, 0, -12.5), Vector3(4.2, 0, -12.5), Vector3(-4.2, 0, 12.5), Vector3(4.2, 0, 12.5)],
		"lamps": [Vector3(-4.0, 0, -5.0), Vector3(4.0, 0, -5.0), Vector3(-4.0, 0, 5.0), Vector3(4.0, 0, 5.0)],
		"spots": [
			{"name": "West Kedai", "pos": Vector3(-15.0, 0, -4.4), "tags": ["market", "kitchen"]},
			{"name": "West North Bank", "pos": Vector3(-6.8, 0, -7.5), "tags": ["water"]},
			{"name": "West Mid Lawn", "pos": Vector3(-9.5, 0, 0.0), "tags": ["garden", "plaza"]},
			{"name": "West South Bank", "pos": Vector3(-6.8, 0, 7.5), "tags": ["water"]},
			{"name": "West Toki Porch", "pos": Vector3(-15.0, 0, 4.4), "tags": ["house"]},
			{"name": "East Surau Yard", "pos": Vector3(15.0, 0, -4.4), "tags": ["surau", "wudhu"]},
			{"name": "East North Bank", "pos": Vector3(6.8, 0, -7.5), "tags": ["water"]},
			{"name": "East Mid Lawn", "pos": Vector3(9.5, 0, 0.0), "tags": ["garden", "plaza"]},
			{"name": "East South Bank", "pos": Vector3(6.8, 0, 7.5), "tags": ["water"]},
			{"name": "East Balai Porch", "pos": Vector3(15.0, 0, 4.4), "tags": ["hall", "plaza"]},
		],
	},
	# LEVEL 3: Terraced Paddy Fields
	{
		"level": 3,
		"title": "Sawah Padi Indah",
		"map_name": "Paddy Terraces",
		"scene_path": "res://worlds/level_03_sawah_padi.tscn",
		"outfit": "farmer_paddy",
		"mood": "midday",
		"subtitle": "Navigate golden paddy bunds & coordinate switches",
		"duration": 130.0,
		"max_tasks": 4,
		"spawn_min": 6.6,
		"spawn_max": 8.6,
		"drain_mult": 0.78,
		"duration_mult": 0.96,
		"coop_ratio": 0.42,
		"urgency_scale": 0.0,
		"starter_tasks": ["power_waste_switches", "wash_surau_tool"],
		"allowed_tasks": ["advise_queue_cutter", "power_waste_switches", "wash_surau_tool", "calm_argument_2p", "fallen_tree_2p", "elder_groceries_relay", "tidy_mats", "water_garden", "return_wallet", "wudhu_tap", "stop_littering", "pack_sedekah_box", "fix_cheat_scale"],
		"p1_spawn": Vector3(-2.4, 0.0, 0.0),
		"p2_spawn": Vector3(2.4, 0.0, 0.0),
		"has_fountain": false,
		"fountain_pos": Vector3.ZERO,
		"buildings": [
			{"name": "JELAPANG PADI", "subtitle": "Rice Barn", "pos": Vector3(-15.5, 0, -10.5), "size": Vector3(7.2, 4.0, 4.6), "style": "rumah", "wall": Color("#fef3c7"), "roof": Color("#92400e"), "accent": Color("#fbbf24")},
			{"name": "SURAU SAWAH", "subtitle": "Paddy Surau", "pos": Vector3(15.5, 0, -10.5), "size": Vector3(7.4, 4.0, 4.8), "style": "surau", "wall": Color("#f0fdf4"), "roof": Color("#0f766e"), "accent": Color("#10b981")},
			{"name": "KEDAI TANI", "subtitle": "Farm Co-op", "pos": Vector3(-15.5, 0, 10.5), "size": Vector3(7.2, 3.6, 4.6), "style": "warung", "wall": Color("#ffedd5"), "roof": Color("#b45309"), "accent": Color("#f59e0b")},
			{"name": "PONDOK SAWAH", "subtitle": "Rest Pavilion", "pos": Vector3(15.5, 0, 10.5), "size": Vector3(7.2, 3.4, 4.6), "style": "balai", "wall": Color("#ecfccb"), "roof": Color("#3f6212"), "accent": Color("#84cc16")},
		],
		"walkways": [
			Rect2(-19, -1.2, 38, 2.4), Rect2(-1.2, -13, 2.4, 26),
			Rect2(-19, -7.2, 16, 1.8), Rect2(3, -7.2, 16, 1.8),
			Rect2(-19, 5.4, 16, 1.8), Rect2(3, 5.4, 16, 1.8),
		],
		"water_visuals": [],
		"water_colliders": [],
		"bridges": [],
		"paddy_zones": [
			Rect2(-11.5, -13.0, 8.2, 4.8),
			Rect2(3.3, -13.0, 8.2, 4.8),
			Rect2(-11.5, 8.2, 8.2, 4.8),
			Rect2(3.3, 8.2, 8.2, 4.8),
		],
		"sand_zones": [],
		"trees": [Vector3(-20.4, 0, 0), Vector3(20.4, 0, 0), Vector3(-20.4, 0, -5.5), Vector3(20.4, 0, -5.5)],
		"palm_trees": [Vector3(0, 0, -13.5), Vector3(-20.4, 0, 5.5), Vector3(20.4, 0, 5.5)],
		"lamps": [Vector3(-4.5, 0, -3.2), Vector3(4.5, 0, -3.2), Vector3(-4.5, 0, 3.2), Vector3(4.5, 0, 3.2)],
		"spots": [
			{"name": "Jelapang Gate", "pos": Vector3(-15.5, 0, -5.6), "tags": ["house", "garden"]},
			{"name": "West Bund", "pos": Vector3(-9.5, 0, -3.8), "tags": ["garden"]},
			{"name": "Center North", "pos": Vector3(0.0, 0, -5.0), "tags": ["plaza", "garden"]},
			{"name": "Surau Path", "pos": Vector3(15.5, 0, -5.6), "tags": ["surau", "wudhu"]},
			{"name": "East Bund", "pos": Vector3(9.5, 0, -3.8), "tags": ["garden"]},
			{"name": "West Lane", "pos": Vector3(-14.5, 0, 0.0), "tags": ["garden", "plaza"]},
			{"name": "East Lane", "pos": Vector3(14.5, 0, 0.0), "tags": ["garden", "plaza"]},
			{"name": "Kedai Tani", "pos": Vector3(-15.5, 0, 5.6), "tags": ["market", "kitchen"]},
			{"name": "South Bund", "pos": Vector3(0.0, 0, 5.0), "tags": ["garden", "plaza"]},
			{"name": "Pondok Lawn", "pos": Vector3(15.5, 0, 5.6), "tags": ["hall", "garden"]},
		],
	},
	# LEVEL 4: Grand Masjid Courtyard (Introduces Urgent Crises!)
	{
		"level": 4,
		"title": "Hari Jumaat di Masjid",
		"map_name": "Masjid Courtyard",
		"scene_path": "res://worlds/level_04_masjid_jumaat.tscn",
		"outfit": "friday_masjid",
		"mood": "midday",
		"subtitle": "Urgent timed crises arrive! Act fast & keep order!",
		"duration": 135.0,
		"max_tasks": 4,
		"spawn_min": 6.2,
		"spawn_max": 8.2,
		"drain_mult": 0.84,
		"duration_mult": 0.98,
		"coop_ratio": 0.45,
		"urgency_scale": 1.35,
		"starter_tasks": ["mediate_counsel_2p", "extinguish_fire_tool"],
		"allowed_tasks": ["advise_queue_cutter", "counsel_wasteful_youth", "mediate_counsel_2p", "extinguish_fire_tool", "fallen_tree_2p", "calm_argument_2p", "stop_gossip_2p", "power_waste_switches", "share_bubur_relay", "wash_surau_tool", "tidy_mats", "wudhu_tap", "stop_burning", "warn_kids", "stop_littering", "fix_surau_lamp", "pack_sedekah_box", "clean_graffiti"],
		"p1_spawn": Vector3(-5.8, 0.0, 3.8),
		"p2_spawn": Vector3(5.8, 0.0, 3.8),
		"has_fountain": false,
		"fountain_pos": Vector3.ZERO,
		"buildings": [
			{"name": "MASJID KAMPUNG", "subtitle": "Grand Mosque", "pos": Vector3(0.0, 0, -2.0), "size": Vector3(8.8, 4.8, 6.2), "style": "masjid", "wall": Color("#f8fafc"), "roof": Color("#047857"), "accent": Color("#34d399")},
			{"name": "TEMPAT WUDHU", "subtitle": "Ablution Hall", "pos": Vector3(-15.5, 0, -8.5), "size": Vector3(6.8, 3.4, 4.6), "style": "surau", "wall": Color("#ecfdf5"), "roof": Color("#0d9488"), "accent": Color("#38bdf8")},
			{"name": "SEKOLAH AGAMA", "subtitle": "Religious School", "pos": Vector3(15.5, 0, -8.5), "size": Vector3(7.4, 3.8, 4.8), "style": "balai", "wall": Color("#e2e8f0"), "roof": Color("#1e40af"), "accent": Color("#60a5fa")},
			{"name": "KANTIN MASJID", "subtitle": "Fellowship Tea", "pos": Vector3(-15.5, 0, 9.5), "size": Vector3(7.0, 3.4, 4.8), "style": "warung", "wall": Color("#fef3c7"), "roof": Color("#b45309"), "accent": Color("#f59e0b")},
			{"name": "DEWAN KOMUNITI", "subtitle": "Youth & Aid", "pos": Vector3(15.5, 0, 9.5), "size": Vector3(7.4, 3.8, 4.8), "style": "balai", "wall": Color("#ffedd5"), "roof": Color("#9a3412"), "accent": Color("#fb923c")},
		],
		"walkways": [
			Rect2(-16, -3.5, 32, 2.2), Rect2(-16, 4.2, 32, 2.2),
			Rect2(-8.2, -10, 2.2, 20), Rect2(6.0, -10, 2.2, 20),
			Rect2(-1.4, 1.0, 2.8, 12.0),
		],
		"water_visuals": [],
		"water_colliders": [],
		"bridges": [],
		"paddy_zones": [],
		"sand_zones": [],
		"trees": [Vector3(-20.4, 0, 0), Vector3(20.4, 0, 0), Vector3(-20.4, 0, -13), Vector3(20.4, 0, -13)],
		"palm_trees": [Vector3(-6.2, 0, -12.5), Vector3(6.2, 0, -12.5), Vector3(-6.2, 0, 12.5), Vector3(6.2, 0, 12.5)],
		"lamps": [Vector3(-6.8, 0, -6.5), Vector3(6.8, 0, -6.5), Vector3(-6.8, 0, 6.5), Vector3(6.8, 0, 6.5)],
		"spots": [
			{"name": "Masjid Front", "pos": Vector3(0.0, 0, 4.8), "tags": ["surau", "plaza"]},
			{"name": "Masjid Back", "pos": Vector3(0.0, 0, -8.5), "tags": ["surau", "garden"]},
			{"name": "Wudhu Gate", "pos": Vector3(-14.5, 0, -3.8), "tags": ["wudhu", "surau"]},
			{"name": "West Lawn", "pos": Vector3(-8.0, 0, 0.0), "tags": ["garden", "plaza"]},
			{"name": "Sekolah Front", "pos": Vector3(14.5, 0, -3.8), "tags": ["hall", "plaza"]},
			{"name": "East Lawn", "pos": Vector3(8.0, 0, 0.0), "tags": ["garden", "plaza"]},
			{"name": "Kantin Porch", "pos": Vector3(-14.5, 0, 4.6), "tags": ["market", "kitchen"]},
			{"name": "Dewan Porch", "pos": Vector3(14.5, 0, 4.6), "tags": ["hall", "plaza"]},
			{"name": "South Courtyard", "pos": Vector3(0.0, 0, 10.8), "tags": ["plaza", "garden"]},
			{"name": "SW Walk", "pos": Vector3(-8.5, 0, 9.5), "tags": ["garden", "house"]},
		],
	},
	# LEVEL 5: Bustling Morning Market (Introduces Overcooked Prep->Pass->Deliver!)
	{
		"level": 5,
		"title": "Pasar Pagi Sibuk",
		"map_name": "Market Aisles",
		"scene_path": "res://worlds/level_05_pasar_pagi.tscn",
		"outfit": "market_apron",
		"mood": "afternoon",
		"subtitle": "Prep, Pass & Deliver through busy market aisles!",
		"duration": 140.0,
		"max_tasks": 5,
		"spawn_min": 5.8,
		"spawn_max": 7.6,
		"drain_mult": 0.88,
		"duration_mult": 1.0,
		"coop_ratio": 0.46,
		"urgency_scale": 1.25,
		"starter_tasks": ["iftar_cook_chain", "extinguish_fire_tool"],
		"allowed_tasks": ["advise_queue_cutter", "counsel_wasteful_youth", "iftar_cook_chain", "flood_aid_chain", "extinguish_fire_tool", "mediate_counsel_2p", "share_bubur_relay", "elder_groceries_relay", "calm_argument_2p", "stop_gossip_2p", "stop_littering", "stop_burning", "return_wallet", "fix_cheat_scale", "clean_graffiti"],
		"p1_spawn": Vector3(-3.0, 0.0, 0.0),
		"p2_spawn": Vector3(3.0, 0.0, 0.0),
		"has_fountain": false,
		"fountain_pos": Vector3.ZERO,
		"buildings": [
			{"name": "GERAI SAYUR", "subtitle": "Fresh Produce", "pos": Vector3(-11.0, 0, -8.5), "size": Vector3(6.8, 3.2, 3.4), "style": "stall", "wall": Color("#dcfce7"), "roof": Color("#15803d"), "accent": Color("#4ade80")},
			{"name": "GERAI KUIH", "subtitle": "Traditional Cakes", "pos": Vector3(11.0, 0, -8.5), "size": Vector3(6.8, 3.2, 3.4), "style": "stall", "wall": Color("#fef3c7"), "roof": Color("#d97706"), "accent": Color("#fde047")},
			{"name": "GERAI BUAH", "subtitle": "Orchard Stall", "pos": Vector3(-11.0, 0, 8.5), "size": Vector3(6.8, 3.2, 3.4), "style": "stall", "wall": Color("#ffedd5"), "roof": Color("#ea580c"), "accent": Color("#fb923c")},
			{"name": "GERAI LAUK", "subtitle": "Hot Kitchen", "pos": Vector3(11.0, 0, 8.5), "size": Vector3(6.8, 3.2, 3.4), "style": "stall", "wall": Color("#fee2e2"), "roof": Color("#dc2626"), "accent": Color("#f87171")},
			{"name": "SURAU PASAR", "subtitle": "Market Surau", "pos": Vector3(0.0, 0, -12.4), "size": Vector3(7.0, 3.6, 3.2), "style": "surau", "wall": Color("#f0fdf4"), "roof": Color("#0f766e"), "accent": Color("#10b981")},
			{"name": "PUSAT KUTIPAN", "subtitle": "Charity Counter", "pos": Vector3(0.0, 0, 12.4), "size": Vector3(7.0, 3.4, 3.2), "style": "balai", "wall": Color("#e0f2fe"), "roof": Color("#0284c7"), "accent": Color("#38bdf8")},
		],
		"walkways": [
			Rect2(-19, -1.5, 38, 3.0), Rect2(-1.6, -10, 3.2, 20),
			Rect2(-18, -5.2, 36, 1.8), Rect2(-18, 3.4, 36, 1.8),
		],
		"water_visuals": [],
		"water_colliders": [],
		"bridges": [],
		"paddy_zones": [],
		"sand_zones": [],
		"trees": [Vector3(-20.4, 0, -12), Vector3(20.4, 0, -12), Vector3(-20.4, 0, 12), Vector3(20.4, 0, 12)],
		"palm_trees": [Vector3(-20.4, 0, 0), Vector3(20.4, 0, 0)],
		"lamps": [Vector3(-4.5, 0, -4.5), Vector3(4.5, 0, -4.5), Vector3(-4.5, 0, 4.5), Vector3(4.5, 0, 4.5)],
		"spots": [
			{"name": "Sayur Aisle", "pos": Vector3(-11.0, 0, -4.4), "tags": ["market"]},
			{"name": "Kuih Aisle", "pos": Vector3(11.0, 0, -4.4), "tags": ["market", "kitchen"]},
			{"name": "Buah Aisle", "pos": Vector3(-11.0, 0, 4.4), "tags": ["market"]},
			{"name": "Lauk Aisle", "pos": Vector3(11.0, 0, 4.4), "tags": ["market", "kitchen"]},
			{"name": "Surau Front", "pos": Vector3(0.0, 0, -8.2), "tags": ["surau", "wudhu"]},
			{"name": "Charity Front", "pos": Vector3(0.0, 0, 8.2), "tags": ["hall", "plaza"]},
			{"name": "Market West", "pos": Vector3(-16.8, 0, 0.0), "tags": ["plaza", "market"]},
			{"name": "Market East", "pos": Vector3(16.8, 0, 0.0), "tags": ["plaza", "market"]},
			{"name": "Center Market", "pos": Vector3(0.0, 0, 0.0), "tags": ["plaza", "market"]},
			{"name": "North West Walk", "pos": Vector3(-17.0, 0, -8.5), "tags": ["garden", "house"]},
		],
	},
	# LEVEL 6: Orchard & Hills
	{
		"level": 6,
		"title": "Dusun Buah & Bukit",
		"map_name": "Fruit Orchard",
		"scene_path": "res://worlds/level_06_dusun_buah.tscn",
		"outfit": "orchard_explorer",
		"mood": "afternoon",
		"subtitle": "Clear fallen branches & share harvest baskets",
		"duration": 145.0,
		"max_tasks": 5,
		"spawn_min": 5.5,
		"spawn_max": 7.2,
		"drain_mult": 0.92,
		"duration_mult": 1.02,
		"coop_ratio": 0.48,
		"urgency_scale": 1.20,
		"starter_tasks": ["fix_cheat_scale", "stop_scam_combo_2p"],
		"allowed_tasks": ["counsel_wasteful_youth", "repair_bridge_2p", "stop_scam_combo_2p", "fallen_tree_2p", "power_waste_switches", "elder_groceries_relay", "zakat_aid_relay", "iftar_cook_chain", "water_garden", "extinguish_fire_tool", "tidy_mats", "wudhu_tap", "fix_surau_lamp", "fix_cheat_scale"],
		"p1_spawn": Vector3(-2.6, 0.0, 1.5),
		"p2_spawn": Vector3(2.6, 0.0, 1.5),
		"has_fountain": true,
		"fountain_pos": Vector3(0.0, 0.0, -1.5),
		"buildings": [
			{"name": "PONDOK DURIAN", "subtitle": "Orchard Shed", "pos": Vector3(-14.8, 0, -9.8), "size": Vector3(7.2, 3.6, 4.8), "style": "rumah", "wall": Color("#fef3c7"), "roof": Color("#65a30d"), "accent": Color("#a3e635")},
			{"name": "SURAU BUKIT", "subtitle": "Hillside Surau", "pos": Vector3(14.8, 0, -9.8), "size": Vector3(7.6, 4.0, 5.0), "style": "surau", "wall": Color("#f0fdf4"), "roof": Color("#0f766e"), "accent": Color("#10b981")},
			{"name": "KEDAI JUS BUAH", "subtitle": "Fresh Drinks", "pos": Vector3(-14.8, 0, 9.8), "size": Vector3(7.2, 3.4, 4.8), "style": "warung", "wall": Color("#ffedd5"), "roof": Color("#ea580c"), "accent": Color("#fb923c")},
			{"name": "RUMAH KEBUN", "subtitle": "Orchard House", "pos": Vector3(14.8, 0, 9.8), "size": Vector3(7.4, 4.0, 4.8), "style": "rumah", "wall": Color("#fde68a"), "roof": Color("#7c2d12"), "accent": Color("#fbbf24")},
			{"name": "WAKAF REHAT", "subtitle": "Rest Gazebo", "pos": Vector3(0.0, 0, 12.2), "size": Vector3(7.0, 3.2, 3.0), "style": "canopy", "wall": Color("#fef08a"), "roof": Color("#b45309"), "accent": Color("#fde047")},
		],
		"walkways": [
			Rect2(-17, -2.5, 34, 2.0), Rect2(-1.2, -12, 2.4, 22),
			Rect2(-15, -5.5, 8, 1.8), Rect2(7, -5.5, 8, 1.8),
			Rect2(-15, 4.5, 16, 1.8), Rect2(-1, 4.5, 16, 1.8),
		],
		"water_visuals": [],
		"water_colliders": [],
		"bridges": [],
		"paddy_zones": [],
		"sand_zones": [],
		"trees": [
			Vector3(-7.8, 0, -10.5), Vector3(7.8, 0, -10.5),
			Vector3(-7.8, 0, 0.5), Vector3(7.8, 0, 0.5),
			Vector3(-20.4, 0, -4.5), Vector3(20.4, 0, -4.5),
			Vector3(-20.4, 0, 4.5), Vector3(20.4, 0, 4.5),
			Vector3(-7.8, 0, 11.2), Vector3(7.8, 0, 11.2),
		],
		"palm_trees": [Vector3(0, 0, -13.2)],
		"lamps": [Vector3(-4.5, 0, -5.5), Vector3(4.5, 0, -5.5), Vector3(-4.5, 0, 4.5), Vector3(4.5, 0, 4.5)],
		"spots": [
			{"name": "Durian Front", "pos": Vector3(-14.5, 0, -4.6), "tags": ["market", "garden"]},
			{"name": "Surau Bukit Yard", "pos": Vector3(14.5, 0, -4.6), "tags": ["surau", "wudhu"]},
			{"name": "Orchard West", "pos": Vector3(-12.5, 0, 0.0), "tags": ["garden"]},
			{"name": "Orchard East", "pos": Vector3(12.5, 0, 0.0), "tags": ["garden"]},
			{"name": "Kedai Jus", "pos": Vector3(-14.5, 0, 4.6), "tags": ["market", "kitchen"]},
			{"name": "Rumah Kebun", "pos": Vector3(14.5, 0, 4.6), "tags": ["house", "garden"]},
			{"name": "Wakaf Plaza", "pos": Vector3(0.0, 0, 8.2), "tags": ["hall", "plaza"]},
			{"name": "Well North", "pos": Vector3(0.0, 0, -6.2), "tags": ["plaza", "garden"]},
			{"name": "Well West", "pos": Vector3(-4.2, 0, -1.5), "tags": ["plaza", "garden"]},
			{"name": "Well East", "pos": Vector3(4.2, 0, -1.5), "tags": ["plaza", "garden"]},
		],
	},
	# LEVEL 7: Coastal Beach & Jetty (Golden Sunset!)
	{
		"level": 7,
		"title": "Pesisir Pantai & Jeti",
		"map_name": "Coastal Jetty",
		"scene_path": "res://worlds/level_07_pesisir_pantai.tscn",
		"outfit": "coastal_breeze",
		"mood": "sunset",
		"subtitle": "Golden sunset coast — protect the beach & jetty!",
		"duration": 150.0,
		"max_tasks": 5,
		"spawn_min": 5.2,
		"spawn_max": 6.8,
		"drain_mult": 0.96,
		"duration_mult": 1.04,
		"coop_ratio": 0.50,
		"urgency_scale": 1.15,
		"starter_tasks": ["clean_graffiti", "river_dumping_2p"],
		"allowed_tasks": ["advise_queue_cutter", "river_dumping_2p", "setup_kenduri_combo_2p", "stop_scam_combo_2p", "repair_bridge_2p", "flood_gate_switches", "iftar_cook_chain", "zakat_aid_relay", "calm_argument_2p", "stop_littering", "warn_kids", "wudhu_tap", "extinguish_fire_tool", "fix_surau_lamp", "clean_graffiti"],
		"p1_spawn": Vector3(-3.0, 0.0, -2.5),
		"p2_spawn": Vector3(-3.0, 0.0, 2.5),
		"has_fountain": false,
		"fountain_pos": Vector3.ZERO,
		"buildings": [
			{"name": "RUMAH PANGGUNG", "subtitle": "Coastal Stilt Home", "pos": Vector3(-15.2, 0, -9.8), "size": Vector3(7.4, 4.2, 4.8), "style": "rumah", "wall": Color("#fef3c7"), "roof": Color("#0369a1"), "accent": Color("#38bdf8")},
			{"name": "SURAU PANTAI", "subtitle": "Seaside Surau", "pos": Vector3(2.0, 0, -10.8), "size": Vector3(7.4, 4.0, 4.6), "style": "surau", "wall": Color("#f0fdf4"), "roof": Color("#0f766e"), "accent": Color("#10b981")},
			{"name": "WARUNG IKAN BAKAR", "subtitle": "Grilled Fish Stall", "pos": Vector3(-15.2, 0, 9.8), "size": Vector3(7.6, 3.4, 4.8), "style": "warung", "wall": Color("#ffedd5"), "roof": Color("#c2410c"), "accent": Color("#fb923c")},
			{"name": "BALAI NELAYAN", "subtitle": "Fishermen Hall", "pos": Vector3(2.0, 0, 10.8), "size": Vector3(7.4, 3.6, 4.6), "style": "balai", "wall": Color("#e0f2fe"), "roof": Color("#1d4ed8"), "accent": Color("#60a5fa")},
		],
		"walkways": [
			Rect2(-19, -1.2, 26, 2.4), Rect2(-9.2, -11, 2.2, 22),
			Rect2(1.0, -8, 2.0, 16),
		],
		"water_visuals": [Rect2(12.2, -15.5, 10.3, 31.0)],
		"water_colliders": [
			Rect2(12.2, -15.5, 10.3, 13.8),
			Rect2(12.2, 1.7, 10.3, 13.8),
		],
		"bridges": [Rect2(11.8, -1.7, 7.5, 3.4)],
		"paddy_zones": [],
		"sand_zones": [Rect2(7.0, -15.5, 5.2, 31.0)],
		"trees": [Vector3(-20.4, 0, -3.5), Vector3(-20.4, 0, 3.5)],
		"palm_trees": [Vector3(9.4, 0, -12.5), Vector3(9.4, 0, -6.0), Vector3(9.4, 0, 6.0), Vector3(9.4, 0, 12.5), Vector3(-6.0, 0, -13.0), Vector3(-6.0, 0, 13.0)],
		"lamps": [Vector3(-5.0, 0, -4.5), Vector3(6.5, 0, -4.5), Vector3(-5.0, 0, 4.5), Vector3(6.5, 0, 4.5)],
		"spots": [
			{"name": "Panggung Porch", "pos": Vector3(-15.0, 0, -4.6), "tags": ["house"]},
			{"name": "Surau Pantai", "pos": Vector3(2.0, 0, -5.8), "tags": ["surau", "wudhu"]},
			{"name": "Ikan Bakar Stall", "pos": Vector3(-15.0, 0, 4.6), "tags": ["market", "kitchen"]},
			{"name": "Balai Nelayan", "pos": Vector3(2.0, 0, 5.8), "tags": ["hall", "plaza"]},
			{"name": "Beach North", "pos": Vector3(9.2, 0, -9.2), "tags": ["water", "garden"]},
			{"name": "Beach Mid", "pos": Vector3(9.2, 0, 0.0), "tags": ["water", "plaza"]},
			{"name": "Beach South", "pos": Vector3(9.2, 0, 9.2), "tags": ["water", "garden"]},
			{"name": "Jetty Tip", "pos": Vector3(17.2, 0, 0.0), "tags": ["water"]},
			{"name": "Village West", "pos": Vector3(-13.0, 0, 0.0), "tags": ["garden", "plaza"]},
			{"name": "Village Mid", "pos": Vector3(-4.5, 0, 0.0), "tags": ["plaza", "garden"]},
		],
	},
	# LEVEL 8: Cross-Canal Quadrants (Twilight!)
	{
		"level": 8,
		"title": "Gotong-Royong Parit",
		"map_name": "Four Quadrants",
		"scene_path": "res://worlds/level_08_gotong_royong_parit.tscn",
		"outfit": "flood_raincoat",
		"mood": "dusk",
		"subtitle": "Twin canals divide the village — link switches & relay!",
		"duration": 155.0,
		"max_tasks": 5,
		"spawn_min": 5.0,
		"spawn_max": 6.5,
		"drain_mult": 1.02,
		"duration_mult": 1.06,
		"coop_ratio": 0.50,
		"urgency_scale": 1.08,
		"starter_tasks": ["fix_surau_lamp", "flood_gate_switches"],
		"allowed_tasks": ["counsel_wasteful_youth", "flood_gate_switches", "mediate_counsel_2p", "repair_bridge_2p", "stop_scam_combo_2p", "power_waste_switches", "flood_aid_chain", "iftar_cook_chain", "river_dumping_2p", "stop_gossip_2p", "fallen_tree_2p", "extinguish_fire_tool", "stop_littering", "wudhu_tap", "fix_surau_lamp", "pack_sedekah_box"],
		"p1_spawn": Vector3(-7.0, 0.0, -5.2),
		"p2_spawn": Vector3(7.0, 0.0, 5.2),
		"has_fountain": false,
		"fountain_pos": Vector3.ZERO,
		"buildings": [
			{"name": "RUMAH UTARA BARAT", "subtitle": "NW Village House", "pos": Vector3(-15.2, 0, -10.2), "size": Vector3(7.2, 3.8, 4.6), "style": "rumah", "wall": Color("#fde68a"), "roof": Color("#7c2d12"), "accent": Color("#fbbf24")},
			{"name": "SURAU PARIT", "subtitle": "Canal Surau", "pos": Vector3(15.2, 0, -10.2), "size": Vector3(7.4, 4.0, 4.8), "style": "surau", "wall": Color("#f0fdf4"), "roof": Color("#0f766e"), "accent": Color("#10b981")},
			{"name": "GERAI SELATAN", "subtitle": "SW Corner Stall", "pos": Vector3(-15.2, 0, 10.2), "size": Vector3(7.2, 3.4, 4.6), "style": "warung", "wall": Color("#ffedd5"), "roof": Color("#b45309"), "accent": Color("#f59e0b")},
			{"name": "DEWAN BANTUAN", "subtitle": "Flood Relief Hub", "pos": Vector3(15.2, 0, 10.2), "size": Vector3(7.6, 3.8, 4.8), "style": "balai", "wall": Color("#e0f2fe"), "roof": Color("#1d4ed8"), "accent": Color("#60a5fa")},
		],
		"walkways": [
			Rect2(-16, -6.5, 32, 1.8), Rect2(-16, 4.7, 32, 1.8),
			Rect2(-9.5, -11, 1.8, 22), Rect2(7.7, -11, 1.8, 22),
		],
		"water_visuals": [
			Rect2(-1.8, -15.5, 3.6, 31.0),
			Rect2(-22.5, -1.7, 45.0, 3.4),
		],
		"water_colliders": [
			Rect2(-1.8, -15.5, 3.6, 8.2),
			Rect2(-1.8, -4.1, 3.6, 8.2),
			Rect2(-1.8, 7.3, 3.6, 8.2),
			Rect2(-22.5, -1.7, 11.4, 3.4),
			Rect2(-7.9, -1.7, 15.8, 3.4),
			Rect2(11.1, -1.7, 11.4, 3.4),
		],
		"bridges": [
			Rect2(-2.2, -7.3, 4.4, 3.2),
			Rect2(-2.2, 4.1, 4.4, 3.2),
			Rect2(-11.1, -2.1, 3.2, 4.2),
			Rect2(7.9, -2.1, 3.2, 4.2),
		],
		"paddy_zones": [],
		"sand_zones": [],
		"trees": [Vector3(-20.4, 0, -5), Vector3(20.4, 0, -5), Vector3(-20.4, 0, 5), Vector3(20.4, 0, 5)],
		"palm_trees": [Vector3(-5.5, 0, -13), Vector3(5.5, 0, -13), Vector3(-5.5, 0, 13), Vector3(5.5, 0, 13)],
		"lamps": [Vector3(-4.5, 0, -4.2), Vector3(4.5, 0, -4.2), Vector3(-4.5, 0, 4.2), Vector3(4.5, 0, 4.2), Vector3(-13.0, 0, -4.2), Vector3(13.0, 0, 4.2)],
		"spots": [
			{"name": "NW House", "pos": Vector3(-15.0, 0, -5.2), "tags": ["house"]},
			{"name": "NW Bridge", "pos": Vector3(-5.2, 0, -5.8), "tags": ["water"]},
			{"name": "NE Surau", "pos": Vector3(15.0, 0, -5.2), "tags": ["surau", "wudhu"]},
			{"name": "NE Bridge", "pos": Vector3(5.2, 0, -5.8), "tags": ["water"]},
			{"name": "SW Stall", "pos": Vector3(-15.0, 0, 5.2), "tags": ["market", "kitchen"]},
			{"name": "SW Bridge", "pos": Vector3(-5.2, 0, 5.8), "tags": ["water"]},
			{"name": "SE Dewan", "pos": Vector3(15.0, 0, 5.2), "tags": ["hall", "plaza"]},
			{"name": "SE Bridge", "pos": Vector3(5.2, 0, 5.8), "tags": ["water"]},
			{"name": "West Mid North", "pos": Vector3(-9.5, 0, -9.8), "tags": ["garden", "plaza"]},
			{"name": "East Mid South", "pos": Vector3(9.5, 0, 9.8), "tags": ["garden", "plaza"]},
		],
	},
	# LEVEL 9: Ramadan Night Bazaar (Lantern-lit Night!)
	{
		"level": 9,
		"title": "Bazar Ramadan",
		"map_name": "Night Bazaar",
		"scene_path": "res://worlds/level_09_bazar_ramadan.tscn",
		"outfit": "ramadan_bazaar",
		"mood": "night",
		"subtitle": "Lantern-lit night market — cook bubur, pass & share!",
		"duration": 165.0,
		"max_tasks": 6,
		"spawn_min": 4.8,
		"spawn_max": 6.2,
		"drain_mult": 1.08,
		"duration_mult": 1.08,
		"coop_ratio": 0.52,
		"urgency_scale": 1.02,
		"starter_tasks": ["pack_sedekah_box", "iftar_cook_chain"],
		"allowed_tasks": ["advise_queue_cutter", "counsel_wasteful_youth", "iftar_cook_chain", "stop_scam_combo_2p", "setup_kenduri_combo_2p", "mediate_counsel_2p", "share_bubur_relay", "zakat_aid_relay", "calm_argument_2p", "stop_gossip_2p", "power_waste_switches", "extinguish_fire_tool", "stop_littering", "wudhu_tap", "fix_cheat_scale", "pack_sedekah_box", "fix_surau_lamp"],
		"p1_spawn": Vector3(-3.0, 0.0, 1.8),
		"p2_spawn": Vector3(3.0, 0.0, 1.8),
		"has_fountain": false,
		"fountain_pos": Vector3.ZERO,
		"buildings": [
			{"name": "DAPUR BUBUR LAMBUK", "subtitle": "Community Kitchen", "pos": Vector3(-15.0, 0, -9.8), "size": Vector3(7.6, 3.6, 4.6), "style": "warung", "wall": Color("#fef3c7"), "roof": Color("#b45309"), "accent": Color("#fde047")},
			{"name": "MASJID TARAWIH", "subtitle": "Night Prayer Hall", "pos": Vector3(15.0, 0, -9.8), "size": Vector3(7.8, 4.4, 5.0), "style": "masjid", "wall": Color("#f0fdf4"), "roof": Color("#047857"), "accent": Color("#34d399")},
			{"name": "KHEMAH IFTAR", "subtitle": "Breaking Fast Tent", "pos": Vector3(0.0, 0, -2.5), "size": Vector3(7.2, 3.4, 3.8), "style": "canopy", "wall": Color("#fef08a"), "roof": Color("#7c3aed"), "accent": Color("#c084fc")},
			{"name": "GERAI KUIH", "subtitle": "Bazaar Desserts", "pos": Vector3(-14.5, 0, 9.8), "size": Vector3(7.4, 3.2, 4.2), "style": "stall", "wall": Color("#ffedd5"), "roof": Color("#ea580c"), "accent": Color("#fb923c")},
			{"name": "KAUNTER ZAKAT", "subtitle": "Charity Counter", "pos": Vector3(14.5, 0, 9.8), "size": Vector3(7.4, 3.6, 4.4), "style": "balai", "wall": Color("#e0f2fe"), "roof": Color("#0284c7"), "accent": Color("#38bdf8")},
			{"name": "GERAI KURMA", "subtitle": "Dates & Drinks", "pos": Vector3(0.0, 0, 11.8), "size": Vector3(6.8, 3.2, 3.2), "style": "stall", "wall": Color("#fde68a"), "roof": Color("#9a3412"), "accent": Color("#fbbf24")},
		],
		"walkways": [
			Rect2(-19, 1.2, 38, 2.4), Rect2(-19, -5.8, 38, 2.0),
			Rect2(-8.0, -10, 2.2, 20), Rect2(5.8, -10, 2.2, 20),
		],
		"water_visuals": [],
		"water_colliders": [],
		"bridges": [],
		"paddy_zones": [],
		"sand_zones": [],
		"trees": [Vector3(-20.4, 0, 0), Vector3(20.4, 0, 0), Vector3(-20.4, 0, -13), Vector3(20.4, 0, -13)],
		"palm_trees": [Vector3(-7.0, 0, -13), Vector3(7.0, 0, -13), Vector3(-7.0, 0, 13), Vector3(7.0, 0, 13)],
		"lamps": [
			Vector3(-6.2, 0, -5.2), Vector3(6.2, 0, -5.2),
			Vector3(-6.2, 0, 3.6), Vector3(6.2, 0, 3.6),
			Vector3(-12.5, 0, 3.6), Vector3(12.5, 0, 3.6),
			Vector3(0.0, 0, 7.6), Vector3(0.0, 0, -9.8),
		],
		"spots": [
			{"name": "Dapur Kitchen", "pos": Vector3(-14.5, 0, -4.8), "tags": ["kitchen", "market"]},
			{"name": "Masjid Front", "pos": Vector3(14.5, 0, -4.8), "tags": ["surau", "wudhu"]},
			{"name": "Khemah West", "pos": Vector3(-6.8, 0, -2.5), "tags": ["hall", "plaza"]},
			{"name": "Khemah East", "pos": Vector3(6.8, 0, -2.5), "tags": ["hall", "plaza"]},
			{"name": "Bazaar Center", "pos": Vector3(0.0, 0, 3.6), "tags": ["plaza", "market"]},
			{"name": "Kuih Stall", "pos": Vector3(-14.5, 0, 5.2), "tags": ["market", "kitchen"]},
			{"name": "Zakat Counter", "pos": Vector3(14.5, 0, 5.2), "tags": ["hall", "house"]},
			{"name": "Kurma Stand", "pos": Vector3(0.0, 0, 8.2), "tags": ["market"]},
			{"name": "North Plaza", "pos": Vector3(0.0, 0, -9.2), "tags": ["plaza", "garden"]},
			{"name": "West Bazaar", "pos": Vector3(-14.5, 0, 0.0), "tags": ["market", "garden"]},
		],
	},
	# LEVEL 10: Grand Convocation / Kenduri Finale!
	{
		"level": 10,
		"title": "Kenduri Agung Kampung",
		"map_name": "Grand Kenduri",
		"scene_path": "res://worlds/level_10_kenduri_agung.tscn",
		"outfit": "kenduri_festive",
		"mood": "festive",
		"subtitle": "Ultimate 2P challenge! Canals, chains & urgent crises!",
		"duration": 175.0,
		"max_tasks": 6,
		"spawn_min": 4.5,
		"spawn_max": 5.8,
		"drain_mult": 1.15,
		"duration_mult": 1.10,
		"coop_ratio": 0.52,
		"urgency_scale": 0.95,
		"starter_tasks": ["fix_cheat_scale", "setup_kenduri_combo_2p", "flood_gate_switches"],
		"allowed_tasks": [],
		"p1_spawn": Vector3(-4.8, 0.0, 3.2),
		"p2_spawn": Vector3(4.8, 0.0, 3.2),
		"has_fountain": false,
		"fountain_pos": Vector3.ZERO,
		"buildings": [
			{"name": "MASJID UTAMA", "subtitle": "Grand Mosque", "pos": Vector3(-14.8, 0, -10.5), "size": Vector3(8.0, 4.6, 5.0), "style": "masjid", "wall": Color("#f8fafc"), "roof": Color("#047857"), "accent": Color("#34d399")},
			{"name": "DAPUR REWANG", "subtitle": "Feast Kitchen", "pos": Vector3(14.8, 0, -10.5), "size": Vector3(8.0, 3.8, 5.0), "style": "warung", "wall": Color("#fef3c7"), "roof": Color("#b45309"), "accent": Color("#fde047")},
			{"name": "KHEMAH KENDURI", "subtitle": "Banquet Canopy", "pos": Vector3(0.0, 0, 1.8), "size": Vector3(7.6, 3.6, 4.4), "style": "canopy", "wall": Color("#fde047"), "roof": Color("#be185d"), "accent": Color("#f472b6")},
			{"name": "RUMAH PENGANTIN", "subtitle": "Festival House", "pos": Vector3(-15.0, 0, 10.2), "size": Vector3(7.6, 4.2, 4.8), "style": "rumah", "wall": Color("#fde68a"), "roof": Color("#7c2d12"), "accent": Color("#fbbf24")},
			{"name": "PENTAS BUDAYA", "subtitle": "Community Stage", "pos": Vector3(15.0, 0, 10.2), "size": Vector3(7.8, 3.8, 4.8), "style": "balai", "wall": Color("#e0e7ff"), "roof": Color("#4338ca"), "accent": Color("#818cf8")},
		],
		"walkways": [
			Rect2(-19, 4.8, 38, 2.2), Rect2(-19, -2.4, 38, 2.0),
			Rect2(-10.5, -11, 2.2, 22), Rect2(8.3, -11, 2.2, 22),
		],
		"water_visuals": [Rect2(-22.5, -6.2, 45.0, 2.6)],
		"water_colliders": [
			Rect2(-22.5, -6.2, 10.5, 2.6),
			Rect2(-8.4, -6.2, 16.8, 2.6),
			Rect2(12.0, -6.2, 10.5, 2.6),
		],
		"bridges": [
			Rect2(-12.0, -6.6, 3.6, 3.4),
			Rect2(8.4, -6.6, 3.6, 3.4),
		],
		"paddy_zones": [],
		"sand_zones": [],
		"trees": [Vector3(-20.4, 0, 0), Vector3(20.4, 0, 0), Vector3(-20.4, 0, -13), Vector3(20.4, 0, -13)],
		"palm_trees": [Vector3(-5.0, 0, -12.8), Vector3(5.0, 0, -12.8), Vector3(-5.0, 0, 12.8), Vector3(5.0, 0, 12.8)],
		"lamps": [
			Vector3(-6.2, 0, -2.5), Vector3(6.2, 0, -2.5),
			Vector3(-6.2, 0, 6.2), Vector3(6.2, 0, 6.2),
			Vector3(-13.0, 0, 6.2), Vector3(13.0, 0, 6.2),
		],
		"spots": [
			{"name": "Masjid Bridge", "pos": Vector3(-14.5, 0, -2.2), "tags": ["surau", "wudhu", "water"]},
			{"name": "Dapur Bridge", "pos": Vector3(14.5, 0, -2.2), "tags": ["kitchen", "market", "water"]},
			{"name": "North Canal Island", "pos": Vector3(0.0, 0, -10.5), "tags": ["water", "garden"]},
			{"name": "Kenduri West", "pos": Vector3(-6.8, 0, 1.8), "tags": ["hall", "plaza"]},
			{"name": "Kenduri East", "pos": Vector3(6.8, 0, 1.8), "tags": ["hall", "plaza"]},
			{"name": "Kenduri South", "pos": Vector3(0.0, 0, 6.6), "tags": ["hall", "plaza"]},
			{"name": "Kenduri North", "pos": Vector3(0.0, 0, -2.2), "tags": ["water", "plaza"]},
			{"name": "Pengantin Lawn", "pos": Vector3(-14.5, 0, 5.2), "tags": ["house", "garden"]},
			{"name": "Pentas Plaza", "pos": Vector3(14.5, 0, 5.2), "tags": ["hall", "plaza"]},
			{"name": "South Archway", "pos": Vector3(0.0, 0, 11.2), "tags": ["plaza", "garden"]},
		],
	},
]


static func get_count() -> int:
	return LEVELS.size()


static func get_raw_level(level_num: int) -> Dictionary:
	var idx := clampi(level_num - 1, 0, LEVELS.size() - 1)
	return LEVELS[idx]


static func get_level(level_num: int) -> Dictionary:
	var lv := clampi(level_num, 1, LEVELS.size())
	if is_equal_approx(MAP_SCALE, 1.0):
		return LEVELS[lv - 1]
	if _scaled_cache.has(lv):
		return _scaled_cache[lv]
	var raw := LEVELS[lv - 1].duplicate(true)
	var s := MAP_SCALE
	raw["p1_spawn"] = _scale_vec3_xz(raw.get("p1_spawn", Vector3.ZERO), s)
	raw["p2_spawn"] = _scale_vec3_xz(raw.get("p2_spawn", Vector3.ZERO), s)
	raw["fountain_pos"] = _scale_vec3_xz(raw.get("fountain_pos", Vector3.ZERO), s)

	var b_list: Array = raw.get("buildings", [])
	for i in b_list.size():
		var b: Dictionary = b_list[i]
		b["pos"] = _scale_vec3_xz(b["pos"], s)
		b_list[i] = b

	for rect_key in ["walkways", "water_visuals", "water_colliders", "bridges", "paddy_zones", "sand_zones"]:
		var r_list: Array = raw.get(rect_key, [])
		for i in r_list.size():
			var r: Rect2 = r_list[i]
			r_list[i] = Rect2(r.position * s, r.size * s)

	for vec_key in ["trees", "palm_trees", "lamps"]:
		var v_list: Array = raw.get(vec_key, [])
		for i in v_list.size():
			v_list[i] = _scale_vec3_xz(v_list[i], s)

	var spots_list: Array = raw.get("spots", [])
	for i in spots_list.size():
		var sp: Dictionary = spots_list[i]
		sp["pos"] = _scale_vec3_xz(sp["pos"], s)
		spots_list[i] = sp

	_scaled_cache[lv] = raw
	return raw


static func _scale_vec3_xz(v: Vector3, s: float) -> Vector3:
	return Vector3(v.x * s, v.y, v.z * s)


static func get_level_scene_path(level_num: int) -> String:
	return str(get_level(level_num).get("scene_path", "res://worlds/level_01_kampung_damai.tscn"))


static func get_story_briefing(level_num: int) -> String:
	match level_num:
		1:
			return "Chapter 1 — Morning settles over Kampung Damai: help elders and guide a hurried neighbour with hikmah."
		2:
			return "Chapter 2 — Sunlight sparkles on Jambatan Sungai: work across twin bridges so no villager is left behind."
		3:
			return "Chapter 3 — Harvest season in Sawah Padi Indah: balance water, energy, and kindness along the paddy bunds."
		4:
			return "Chapter 4 — Jumaat prayers draw near at Masjid Kampung: keep ablution orderly and calm rising tensions."
		5:
			return "Chapter 5 — Pasar Pagi Sibuk hums with traders: stop food waste and relay warm parcels through busy aisles."
		6:
			return "Chapter 6 — Storms brushed Dusun Buah & Bukit: clear fallen branches and share the orchard's blessings."
		7:
			return "Chapter 7 — Golden sunset hits Pesisir Pantai: guard the clean sea breeze and keep children safe by the jetty."
		8:
			return "Chapter 8 — Dusk rains swell Gotong-Royong Parit: link canal gates together to shield all four quadrants."
		9:
			return "Chapter 9 — Lanterns glow across Bazar Ramadan: cook bubur lambuk, curb waste, and uplift neighbours before iftar."
		10:
			return "Finale — Kenduri Agung Kampung celebrates unity: unite both caretakers to preserve harmony across the whole village!"
		_:
			return "Serve the kampung together with Amar Ma'ruf Nahi Mungkar!"


static func get_outfit_label(outfit_id: String) -> String:
	match outfit_id:
		"casual_kampung": return "Casual Kampung"
		"river_safety": return "River Safety Vest"
		"farmer_paddy": return "Paddy Farmer & Terendak"
		"friday_masjid": return "Friday Jubah & Kopiah"
		"market_apron": return "Market Apron"
		"orchard_explorer": return "Orchard Explorer"
		"coastal_breeze": return "Coastal Batik"
		"flood_raincoat": return "Flood Rescue Raincoat"
		"ramadan_bazaar": return "Ramadan Festive"
		"kenduri_festive": return "Kenduri Songket"
		_: return "Casual Kampung"


static func get_mood_palette(mood: String) -> Dictionary:
	match mood:
		"morning":
			return {
				"label": "Morning",
				"sky_top": Color("#2a93d5"),
				"sky_horizon": Color("#b8e2f8"),
				"ground_horizon": Color("#7ec99a"),
				"sun_color": Color("#ffefc4"),
				"sun_energy": 0.72,
				"sun_rot": Vector3(-38.0, -35.0, 0.0),
				"fill_color": Color("#a8d6fa"),
				"fill_energy": 0.16,
				"ambient": 0.26,
				"fog_color": Color("#bde3f5"),
				"fog_density": 0.0028,
				"exposure": 0.86,
				"lamp_energy": 0.0,
			}
		"midday":
			return {
				"label": "Midday",
				"sky_top": Color("#1c7ed6"),
				"sky_horizon": Color("#a2dbf5"),
				"ground_horizon": Color("#72c78f"),
				"sun_color": Color("#fff5df"),
				"sun_energy": 0.76,
				"sun_rot": Vector3(-56.0, -22.0, 0.0),
				"fill_color": Color("#b0dff8"),
				"fill_energy": 0.17,
				"ambient": 0.28,
				"fog_color": Color("#b2ddf2"),
				"fog_density": 0.0025,
				"exposure": 0.85,
				"lamp_energy": 0.0,
			}
		"afternoon":
			return {
				"label": "Afternoon",
				"sky_top": Color("#2f68c4"),
				"sky_horizon": Color("#ebca86"),
				"ground_horizon": Color("#9ec46a"),
				"sun_color": Color("#ffd98e"),
				"sun_energy": 0.74,
				"sun_rot": Vector3(-32.0, 34.0, 0.0),
				"fill_color": Color("#9abce8"),
				"fill_energy": 0.16,
				"ambient": 0.26,
				"fog_color": Color("#e3c898"),
				"fog_density": 0.0032,
				"exposure": 0.87,
				"lamp_energy": 0.30,
			}
		"sunset":
			return {
				"label": "Golden Sunset",
				"sky_top": Color("#4c2b8f"),
				"sky_horizon": Color("#f08c4b"),
				"ground_horizon": Color("#d99362"),
				"sun_color": Color("#ffaa66"),
				"sun_energy": 0.80,
				"sun_rot": Vector3(-20.0, 52.0, 0.0),
				"fill_color": Color("#9f86e0"),
				"fill_energy": 0.24,
				"ambient": 0.28,
				"fog_color": Color("#e59d6d"),
				"fog_density": 0.0042,
				"exposure": 0.94,
				"lamp_energy": 1.15,
			}
		"dusk":
			return {
				"label": "Twilight",
				"sky_top": Color("#1d1e54"),
				"sky_horizon": Color("#c46397"),
				"ground_horizon": Color("#4f57a8"),
				"sun_color": Color("#e89ec6"),
				"sun_energy": 0.54,
				"sun_rot": Vector3(-18.0, 66.0, 0.0),
				"fill_color": Color("#7c8ce0"),
				"fill_energy": 0.24,
				"ambient": 0.25,
				"fog_color": Color("#8b6199"),
				"fog_density": 0.0046,
				"exposure": 0.95,
				"lamp_energy": 1.65,
			}
		"night":
			return {
				"label": "Night Lanterns",
				"sky_top": Color("#0b132b"),
				"sky_horizon": Color("#1d356b"),
				"ground_horizon": Color("#152036"),
				"sun_color": Color("#8ab6f2"),
				"sun_energy": 0.34,
				"sun_rot": Vector3(-46.0, 25.0, 0.0),
				"fill_color": Color("#4666a8"),
				"fill_energy": 0.22,
				"ambient": 0.24,
				"fog_color": Color("#182c57"),
				"fog_density": 0.0052,
				"exposure": 0.98,
				"lamp_energy": 2.15,
			}
		"festive":
			return {
				"label": "Festive Finale",
				"sky_top": Color("#2a268c"),
				"sky_horizon": Color("#f0c954"),
				"ground_horizon": Color("#79cc8f"),
				"sun_color": Color("#ffe58a"),
				"sun_energy": 0.84,
				"sun_rot": Vector3(-30.0, -45.0, 0.0),
				"fill_color": Color("#a89ef5"),
				"fill_energy": 0.24,
				"ambient": 0.32,
				"fog_color": Color("#e3c87d"),
				"fog_density": 0.0036,
				"exposure": 0.95,
				"lamp_energy": 1.55,
			}
		_:
			return get_mood_palette("morning")
