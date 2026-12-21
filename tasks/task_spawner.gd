class_name TaskSpawner
extends Node

var tasks_container: Node3D
var _spawn_timer: float = 4.0
var _spawn_count: int = 0
var _next_net_id: int = 1
var _rng := RandomNumberGenerator.new()

var _spots: Array = []
var _max_active_tasks: int = 5
var _spawn_min: float = 3.6
var _spawn_max: float = 5.2
var _duration_mult: float = 1.0
var _coop_ratio: float = 0.5
var _urgency_scale: float = 0.0
var _starter_ids: Array = ["elder_groceries_relay", "wudhu_tap"]
var _allowed_ids: Array = []

const TASK_TEMPLATES: Array[Dictionary] = [
	# AMAR MA'RUF AMONG US-STYLE MINI-GAMES & DELIVERY
	{
		"task_id": "tidy_mats",
		"title": "Tidy Surau Prayer Mats",
		"theme_type": CampusTask.ThemeType.AMAR_MARUF,
		"mode": CampusTask.Mode.MINIGAME,
		"minigame_kind": "mat_align",
		"duration": 3.0,
		"harmony_reward": 12.0,
		"score_reward": 145,
		"drain_rate": 0.0,
		"icon_kind": "mats",
		"valid_tags": ["surau"],
	},
	{
		"task_id": "sweep_courtyard",
		"title": "Sweep Kampung Leaves",
		"theme_type": CampusTask.ThemeType.AMAR_MARUF,
		"mode": CampusTask.Mode.MINIGAME,
		"minigame_kind": "sweep_leaves",
		"duration": 5.0,
		"harmony_reward": 12.0,
		"score_reward": 145,
		"drain_rate": 0.0,
		"icon_kind": "leaves",
		"valid_tags": ["garden", "plaza"],
	},
	{
		"task_id": "water_garden",
		"title": "Water Village Garden",
		"theme_type": CampusTask.ThemeType.AMAR_MARUF,
		"mode": CampusTask.Mode.MINIGAME,
		"minigame_kind": "timing_meter",
		"duration": 3.0,
		"harmony_reward": 12.0,
		"score_reward": 140,
		"drain_rate": 0.0,
		"icon_kind": "water_can",
		"valid_tags": ["garden"],
	},
	{
		"task_id": "fix_surau_lamp",
		"title": "Fix Surau Lamp Wires",
		"theme_type": CampusTask.ThemeType.AMAR_MARUF,
		"mode": CampusTask.Mode.MINIGAME,
		"minigame_kind": "wire_connect",
		"duration": 4.0,
		"harmony_reward": 13.0,
		"score_reward": 165,
		"drain_rate": 0.0,
		"icon_kind": "switch",
		"valid_tags": ["surau", "hall", "plaza"],
	},
	{
		"task_id": "pack_sedekah_box",
		"title": "Pack Sedekah Box",
		"theme_type": CampusTask.ThemeType.AMAR_MARUF,
		"mode": CampusTask.Mode.MINIGAME,
		"minigame_kind": "pack_sedekah",
		"duration": 4.0,
		"harmony_reward": 13.0,
		"score_reward": 165,
		"drain_rate": 0.0,
		"icon_kind": "aid_kit",
		"valid_tags": ["hall", "surau", "house"],
	},
	{
		"task_id": "return_wallet",
		"title": "Lost Neighbour Wallet",
		"theme_type": CampusTask.ThemeType.AMAR_MARUF,
		"mode": CampusTask.Mode.DELIVERY,
		"duration": 0.0,
		"harmony_reward": 14.0,
		"score_reward": 175,
		"drain_rate": 0.0,
		"icon_kind": "wallet",
		"dropoff_prefix": "Return Wallet @ ",
		"valid_tags": ["plaza", "market", "garden"],
		"dropoff_tags": ["house", "hall", "surau"],
		"npc_role": "elder_wait",
		"npc_speech": "My wallet! Over here!",
		"npc_happy_msg": "Alhamdulillah! Thank you!",
	},
	# NAHI MUNGKAR AMONG US-STYLE MINI-GAMES
	{
		"task_id": "wudhu_tap",
		"title": "Turn Off Wudhu Tap",
		"theme_type": CampusTask.ThemeType.NAHI_MUNGKAR,
		"mode": CampusTask.Mode.MINIGAME,
		"minigame_kind": "valve_shut",
		"duration": 6.0,
		"harmony_reward": 12.0,
		"score_reward": 150,
		"drain_rate": 0.45,
		"icon_kind": "tap",
		"valid_tags": ["wudhu", "surau"],
	},
	{
		"task_id": "stop_littering",
		"title": "Stop Kampung Littering",
		"theme_type": CampusTask.ThemeType.NAHI_MUNGKAR,
		"mode": CampusTask.Mode.MINIGAME,
		"minigame_kind": "litter_sort",
		"duration": 4.0,
		"harmony_reward": 12.5,
		"score_reward": 160,
		"drain_rate": 0.48,
		"icon_kind": "trash",
		"valid_tags": ["plaza", "market", "garden"],
		"npc_role": "offender",
		"npc_speech": "Just toss it here!",
		"npc_happy_msg": "Maaf! I'll recycle!",
	},
	{
		"task_id": "warn_kids",
		"title": "Guide Kids From Hazard",
		"theme_type": CampusTask.ThemeType.NAHI_MUNGKAR,
		"mode": CampusTask.Mode.MINIGAME,
		"minigame_kind": "timing_meter",
		"duration": 3.0,
		"harmony_reward": 12.5,
		"score_reward": 155,
		"drain_rate": 0.52,
		"icon_kind": "kids",
		"valid_tags": ["water", "plaza", "garden"],
		"npc_role": "kids",
		"npc_speech": "Wheee!! Look at us!",
		"npc_happy_msg": "Okay, we'll play safely!",
	},
	{
		"task_id": "stop_burning",
		"title": "Stop Open Burning!",
		"theme_type": CampusTask.ThemeType.NAHI_MUNGKAR,
		"mode": CampusTask.Mode.MINIGAME,
		"minigame_kind": "fire_douse",
		"duration": 4.0,
		"harmony_reward": 14.0,
		"score_reward": 195,
		"drain_rate": 0.65,
		"base_urgency": 46.0,
		"icon_kind": "fire",
		"valid_tags": ["garden", "plaza"],
		"npc_role": "offender",
		"npc_speech": "Burn the rubbish!",
		"npc_happy_msg": "Sorry! No more smoke!",
	},
	{
		"task_id": "fix_cheat_scale",
		"title": "Fix Cheating Scale",
		"theme_type": CampusTask.ThemeType.NAHI_MUNGKAR,
		"mode": CampusTask.Mode.MINIGAME,
		"minigame_kind": "weigh_scale",
		"duration": 3.0,
		"harmony_reward": 13.5,
		"score_reward": 175,
		"drain_rate": 0.50,
		"icon_kind": "grocery",
		"valid_tags": ["market", "kitchen"],
		"npc_role": "offender",
		"npc_speech": "Hehe, extra weight!",
		"npc_happy_msg": "Maaf! Honest measure!",
	},
	{
		"task_id": "clean_graffiti",
		"title": "Clean Wall Vandalism",
		"theme_type": CampusTask.ThemeType.NAHI_MUNGKAR,
		"mode": CampusTask.Mode.MINIGAME,
		"minigame_kind": "scrub_graffiti",
		"duration": 4.0,
		"harmony_reward": 13.5,
		"score_reward": 175,
		"drain_rate": 0.50,
		"icon_kind": "trash",
		"valid_tags": ["hall", "plaza", "house"],
		"npc_role": "offender",
		"npc_speech": "Hehe, cool graffiti!",
		"npc_happy_msg": "Sorry! I'll respect walls!",
	},
	{
		"task_id": "advise_queue_cutter",
		"title": "Advise Impatient Villager",
		"theme_type": CampusTask.ThemeType.NAHI_MUNGKAR,
		"mode": CampusTask.Mode.MINIGAME,
		"minigame_kind": "moral_choice",
		"duration": 1.0,
		"harmony_reward": 14.0,
		"score_reward": 185,
		"drain_rate": 0.42,
		"icon_kind": "argument",
		"valid_tags": ["market", "plaza", "hall"],
		"npc_role": "offender",
		"npc_speech": "Out of my way! I'm first!",
		"npc_happy_msg": "Astaghfirullah, maaf!",
	},
	{
		"task_id": "counsel_wasteful_youth",
		"title": "Counsel Wasteful Villager",
		"theme_type": CampusTask.ThemeType.NAHI_MUNGKAR,
		"mode": CampusTask.Mode.MINIGAME,
		"minigame_kind": "moral_choice",
		"duration": 1.0,
		"harmony_reward": 14.0,
		"score_reward": 185,
		"drain_rate": 0.44,
		"icon_kind": "trash",
		"valid_tags": ["kitchen", "market", "plaza"],
		"npc_role": "offender",
		"npc_speech": "Just throw the extra food!",
		"npc_happy_msg": "Thank you, I'll share it!",
	},
	# REQUIRED 2-PLAYER DUAL HOLD (WITH TASK NPCs)
	{
		"task_id": "calm_argument_2p",
		"title": "Calm Neighbour Argument",
		"theme_type": CampusTask.ThemeType.NAHI_MUNGKAR,
		"mode": CampusTask.Mode.COOP_DUAL_HOLD,
		"duration": 2.0,
		"harmony_reward": 16.0,
		"score_reward": 240,
		"drain_rate": 0.68,
		"icon_kind": "argument",
		"valid_tags": ["plaza", "market", "house"],
		"npc_role": "arguers",
		"npc_speech": "Hey!! That's mine!",
		"npc_happy_msg": "Maaf, neighbour! Peace!",
	},
	{
		"task_id": "fallen_tree_2p",
		"title": "Lift Fallen Branch",
		"theme_type": CampusTask.ThemeType.AMAR_MARUF,
		"mode": CampusTask.Mode.COOP_DUAL_HOLD,
		"duration": 2.0,
		"harmony_reward": 16.0,
		"score_reward": 235,
		"drain_rate": 0.0,
		"icon_kind": "tree_log",
		"valid_tags": ["garden", "water"],
	},
	{
		"task_id": "stop_gossip_2p",
		"title": "Stop Toxic Gossip!",
		"theme_type": CampusTask.ThemeType.NAHI_MUNGKAR,
		"mode": CampusTask.Mode.COOP_DUAL_HOLD,
		"duration": 2.1,
		"harmony_reward": 17.0,
		"score_reward": 265,
		"drain_rate": 0.72,
		"base_urgency": 46.0,
		"icon_kind": "argument",
		"valid_tags": ["market", "plaza", "hall"],
		"npc_role": "arguers",
		"npc_speech": "Did you hear?!",
		"npc_happy_msg": "Astaghfirullah, sorry!",
	},
	{
		"task_id": "river_dumping_2p",
		"title": "Stop River Dumping!",
		"theme_type": CampusTask.ThemeType.NAHI_MUNGKAR,
		"mode": CampusTask.Mode.COOP_DUAL_HOLD,
		"duration": 2.1,
		"harmony_reward": 17.0,
		"score_reward": 270,
		"drain_rate": 0.75,
		"base_urgency": 45.0,
		"icon_kind": "trash",
		"valid_tags": ["water"],
		"npc_role": "offender",
		"npc_speech": "Dump in the river!",
		"npc_happy_msg": "Maaf! I'll keep it clean!",
	},
	# REQUIRED 2-PLAYER RELAY (Pick Up -> Pass to Partner -> Deliver to Waiting Elder NPC)
	{
		"task_id": "elder_groceries_relay",
		"title": "Elder Groceries Relay",
		"theme_type": CampusTask.ThemeType.AMAR_MARUF,
		"mode": CampusTask.Mode.COOP_RELAY,
		"duration": 0.0,
		"harmony_reward": 16.5,
		"score_reward": 240,
		"drain_rate": 0.0,
		"icon_kind": "grocery",
		"dropoff_prefix": "Deliver @ ",
		"valid_tags": ["market", "kitchen"],
		"dropoff_tags": ["house", "hall"],
		"npc_role": "elder_wait",
		"npc_speech": "Groceries here please!",
		"npc_happy_msg": "Terima kasih, anak!",
	},
	{
		"task_id": "share_bubur_relay",
		"title": "Bubur Lambuk Relay",
		"theme_type": CampusTask.ThemeType.AMAR_MARUF,
		"mode": CampusTask.Mode.COOP_RELAY,
		"duration": 0.0,
		"harmony_reward": 17.0,
		"score_reward": 255,
		"drain_rate": 0.0,
		"icon_kind": "bubur",
		"dropoff_prefix": "Share @ ",
		"valid_tags": ["kitchen", "market", "surau"],
		"dropoff_tags": ["house", "hall", "plaza"],
		"npc_role": "elder_wait",
		"npc_speech": "Warm bubur! Over here!",
		"npc_happy_msg": "Alhamdulillah, sedap!",
	},
	{
		"task_id": "zakat_aid_relay",
		"title": "Kampung Aid Box Relay",
		"theme_type": CampusTask.ThemeType.AMAR_MARUF,
		"mode": CampusTask.Mode.COOP_RELAY,
		"duration": 0.0,
		"harmony_reward": 17.5,
		"score_reward": 270,
		"drain_rate": 0.0,
		"base_urgency": 52.0,
		"icon_kind": "aid_kit",
		"dropoff_prefix": "Deliver Aid @ ",
		"valid_tags": ["hall", "surau"],
		"dropoff_tags": ["house", "plaza"],
		"npc_role": "elder_wait",
		"npc_speech": "Aid box here please!",
		"npc_happy_msg": "JazakAllah khair!",
	},
	# REQUIRED 2-PLAYER SYNC SWITCHES
	{
		"task_id": "power_waste_switches",
		"title": "Off Wasted Hall Lights",
		"theme_type": CampusTask.ThemeType.NAHI_MUNGKAR,
		"mode": CampusTask.Mode.COOP_DUAL_SWITCH,
		"duration": 1.9,
		"harmony_reward": 17.0,
		"score_reward": 260,
		"drain_rate": 0.68,
		"icon_kind": "switch",
		"valid_tags": ["hall", "plaza"],
		"secondary_tags": ["hall", "plaza", "market"],
	},
	{
		"task_id": "flood_gate_switches",
		"title": "Close Canal Flood Gates!",
		"theme_type": CampusTask.ThemeType.NAHI_MUNGKAR,
		"mode": CampusTask.Mode.COOP_DUAL_SWITCH,
		"duration": 2.0,
		"harmony_reward": 18.0,
		"score_reward": 290,
		"drain_rate": 0.78,
		"base_urgency": 48.0,
		"icon_kind": "flood_gate",
		"valid_tags": ["water"],
		"secondary_tags": ["water"],
	},
	# REQUIRED 2-PLAYER OVERCOOKED CHAIN (Prep Hold -> Auto-Pickup -> Pass -> Deliver)
	{
		"task_id": "iftar_cook_chain",
		"title": "Cook & Serve Iftar Meal",
		"theme_type": CampusTask.ThemeType.AMAR_MARUF,
		"mode": CampusTask.Mode.COOP_OVERCOOKED_CHAIN,
		"duration": 1.7,
		"harmony_reward": 19.0,
		"score_reward": 310,
		"drain_rate": 0.0,
		"icon_kind": "bubur",
		"dropoff_prefix": "Serve Feast @ ",
		"valid_tags": ["kitchen", "market"],
		"dropoff_tags": ["hall", "surau", "house"],
		"npc_role": "elder_wait",
		"npc_speech": "Iftar table is ready!",
		"npc_happy_msg": "Alhamdulillah, selamat berbuka!",
	},
	{
		"task_id": "flood_aid_chain",
		"title": "Pack & Deliver Relief Kit!",
		"theme_type": CampusTask.ThemeType.AMAR_MARUF,
		"mode": CampusTask.Mode.COOP_OVERCOOKED_CHAIN,
		"duration": 1.8,
		"harmony_reward": 20.0,
		"score_reward": 340,
		"drain_rate": 0.0,
		"base_urgency": 54.0,
		"icon_kind": "aid_kit",
		"dropoff_prefix": "Deliver Kit @ ",
		"valid_tags": ["hall", "surau"],
		"dropoff_tags": ["house", "water", "plaza"],
		"npc_role": "elder_wait",
		"npc_speech": "Relief kit over here!",
		"npc_happy_msg": "Syukur! Thank you!",
	},
	# MULTI-KEY TOOL -> INTERACT CRISES
	{
		"task_id": "extinguish_fire_tool",
		"title": "Extinguish & Clear Fire!",
		"theme_type": CampusTask.ThemeType.NAHI_MUNGKAR,
		"mode": CampusTask.Mode.MULTI_TOOL_CRISIS,
		"duration": 2.4,
		"harmony_reward": 14.5,
		"score_reward": 230,
		"drain_rate": 0.68,
		"base_urgency": 46.0,
		"icon_kind": "fire",
		"valid_tags": ["garden", "plaza"],
		"npc_role": "offender",
		"npc_speech": "Oops, fire spread!",
		"npc_happy_msg": "Thank you! Never again!",
	},
	{
		"task_id": "wash_surau_tool",
		"title": "Scrub & Tidy Surau Porch",
		"theme_type": CampusTask.ThemeType.AMAR_MARUF,
		"mode": CampusTask.Mode.MULTI_TOOL_CRISIS,
		"duration": 2.2,
		"harmony_reward": 14.0,
		"score_reward": 210,
		"drain_rate": 0.0,
		"icon_kind": "mats",
		"valid_tags": ["surau", "wudhu"],
	},
	# REQUIRED 2P ASYMMETRIC ROLE (1P INTERACT + 1P TOOL)
	{
		"task_id": "mediate_counsel_2p",
		"title": "Mediate & Counsel Fight!",
		"theme_type": CampusTask.ThemeType.NAHI_MUNGKAR,
		"mode": CampusTask.Mode.COOP_DUAL_ROLE,
		"duration": 2.1,
		"harmony_reward": 18.0,
		"score_reward": 295,
		"drain_rate": 0.75,
		"base_urgency": 48.0,
		"icon_kind": "argument",
		"valid_tags": ["plaza", "market", "house"],
		"npc_role": "arguers",
		"npc_speech": "Back off!!",
		"npc_happy_msg": "Okay, we forgive each other!",
	},
	{
		"task_id": "repair_bridge_2p",
		"title": "Repair Village Timber!",
		"theme_type": CampusTask.ThemeType.AMAR_MARUF,
		"mode": CampusTask.Mode.COOP_DUAL_ROLE,
		"duration": 2.1,
		"harmony_reward": 18.0,
		"score_reward": 290,
		"drain_rate": 0.0,
		"base_urgency": 50.0,
		"icon_kind": "tree_log",
		"valid_tags": ["water", "garden", "house"],
	},
	# REQUIRED 2P KEY SEQUENCE COMBO
	{
		"task_id": "stop_scam_combo_2p",
		"title": "Stop Market Scam Ring!",
		"theme_type": CampusTask.ThemeType.NAHI_MUNGKAR,
		"mode": CampusTask.Mode.COOP_KEY_SEQUENCE,
		"duration": 5.0,
		"harmony_reward": 19.5,
		"score_reward": 330,
		"drain_rate": 0.78,
		"base_urgency": 48.0,
		"icon_kind": "switch",
		"valid_tags": ["market", "plaza"],
		"npc_role": "offender",
		"npc_speech": "Fake price hehe!",
		"npc_happy_msg": "Maaf! I'll trade honestly!",
	},
	{
		"task_id": "setup_kenduri_combo_2p",
		"title": "Setup Kenduri Canopy!",
		"theme_type": CampusTask.ThemeType.AMAR_MARUF,
		"mode": CampusTask.Mode.COOP_KEY_SEQUENCE,
		"duration": 5.0,
		"harmony_reward": 19.0,
		"score_reward": 320,
		"drain_rate": 0.0,
		"icon_kind": "bubur",
		"valid_tags": ["hall", "plaza"],
	},
]


func _ready() -> void:
	_rng.randomize()


func configure_for_level(level_cfg: Dictionary) -> void:
	_spots = level_cfg.get("spots", [])
	_max_active_tasks = int(level_cfg.get("max_tasks", 5))
	_spawn_min = float(level_cfg.get("spawn_min", 3.6))
	_spawn_max = float(level_cfg.get("spawn_max", 5.2))
	_duration_mult = float(level_cfg.get("duration_mult", 1.0))
	_coop_ratio = float(level_cfg.get("coop_ratio", 0.5))
	_urgency_scale = float(level_cfg.get("urgency_scale", 0.0))
	_starter_ids = level_cfg.get("starter_tasks", ["elder_groceries_relay", "wudhu_tap"])
	_allowed_ids = level_cfg.get("allowed_tasks", [])


func _net() -> Node:
	return get_node_or_null("/root/NetworkManager")


func reset_and_start() -> void:
	if tasks_container == null:
		return
	for child in tasks_container.get_children():
		child.queue_free()
	GameManager.active_tasks.clear()
	_spawn_count = 0
	_next_net_id = 1

	var net := _net()
	if net != null and net.is_client():
		return

	var spawned := 0
	for tid in _starter_ids:
		var tpl := _find_template_by_id(str(tid))
		if not tpl.is_empty() and _spawn_from_template(tpl):
			spawned += 1

	if spawned == 0 and TASK_TEMPLATES.size() > 4:
		var fb_a := _find_template_by_id("elder_groceries_relay")
		var fb_b := _find_template_by_id("wudhu_tap")
		if not fb_a.is_empty():
			_spawn_from_template(fb_a)
		if not fb_b.is_empty():
			_spawn_from_template(fb_b)

	_spawn_timer = _spawn_max * 1.15


func _process(delta: float) -> void:
	if GameManager.state != GameManager.State.PLAYING:
		return
	if tasks_container == null:
		return
	var net := _net()
	if net != null and net.is_client():
		return

	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		var elapsed_ratio := 1.0 - (GameManager.time_left / maxf(1.0, GameManager.shift_duration))
		_spawn_timer = lerpf(_spawn_max, _spawn_min, clampf(elapsed_ratio, 0.0, 1.0))
		if GameManager.active_tasks.size() < _max_active_tasks:
			_spawn_balanced_task()


func _find_template_by_id(tid: String) -> Dictionary:
	for tpl in TASK_TEMPLATES:
		if str(tpl.get("task_id", "")) == tid:
			return tpl
	return {}


func _get_allowed_templates() -> Array[Dictionary]:
	if _allowed_ids.is_empty():
		return TASK_TEMPLATES.duplicate()
	var pool: Array[Dictionary] = []
	for tpl in TASK_TEMPLATES:
		if _allowed_ids.has(tpl.get("task_id", "")):
			pool.append(tpl)
	return pool if not pool.is_empty() else TASK_TEMPLATES.duplicate()


func _spot_matches_tags(spot: Dictionary, required_tags: Array) -> bool:
	if required_tags.is_empty():
		return true
	var s_tags: Array = spot.get("tags", [])
	if s_tags.is_empty():
		return true
	for rt in required_tags:
		if s_tags.has(rt):
			return true
	return false


func _spawn_balanced_task() -> void:
	_spawn_count += 1
	var maruf_count := 0
	var mungkar_count := 0
	var coop_req_count := 0
	var solo_count := 0
	for t in GameManager.active_tasks:
		if not is_instance_valid(t):
			continue
		if t.theme_type == CampusTask.ThemeType.AMAR_MARUF:
			maruf_count += 1
		else:
			mungkar_count += 1
		if t.has_method("is_coop_required") and t.is_coop_required():
			coop_req_count += 1
		else:
			solo_count += 1

	var want_theme := CampusTask.ThemeType.NAHI_MUNGKAR if maruf_count > mungkar_count else CampusTask.ThemeType.AMAR_MARUF
	if maruf_count == mungkar_count:
		want_theme = CampusTask.ThemeType.AMAR_MARUF if _rng.randf() < 0.5 else CampusTask.ThemeType.NAHI_MUNGKAR

	var prefer_coop := false
	if solo_count == 0 and coop_req_count > 0:
		prefer_coop = false
	elif coop_req_count == 0 and solo_count > 0:
		prefer_coop = true
	else:
		prefer_coop = (_rng.randf() < _coop_ratio)
	var pool := _get_allowed_templates()

	var candidates: Array[Dictionary] = []
	for tpl in pool:
		if tpl.get("theme_type") != want_theme:
			continue
		var m: CampusTask.Mode = tpl.get("mode")
		var is_coop := (m == CampusTask.Mode.COOP_DUAL_HOLD or m == CampusTask.Mode.COOP_RELAY or m == CampusTask.Mode.COOP_DUAL_SWITCH or m == CampusTask.Mode.COOP_OVERCOOKED_CHAIN or m == CampusTask.Mode.COOP_DUAL_ROLE or m == CampusTask.Mode.COOP_KEY_SEQUENCE)
		if is_coop == prefer_coop:
			candidates.append(tpl)

	if candidates.is_empty():
		for tpl in pool:
			if tpl.get("theme_type") == want_theme:
				candidates.append(tpl)

	candidates.shuffle()
	for tpl in candidates:
		if _spawn_from_template(tpl):
			if want_theme == CampusTask.ThemeType.NAHI_MUNGKAR:
				SfxManager.play_alert()
			return

	# Fallback across all allowed tasks (still respecting valid_tags!)
	var fallback := pool.duplicate()
	fallback.shuffle()
	for tpl in fallback:
		if _spawn_from_template(tpl):
			if tpl.get("theme_type") == CampusTask.ThemeType.NAHI_MUNGKAR:
				SfxManager.play_alert()
			return


func _spawn_from_template(tpl: Dictionary) -> bool:
	if _spots.is_empty():
		return false

	var tpl_id := str(tpl.get("task_id", ""))
	var occupied_spots: Array[int] = []
	for t in GameManager.active_tasks:
		if is_instance_valid(t):
			# Never spawn two identical tasks at the same time
			if str(t.task_id) == tpl_id:
				return false
			occupied_spots.append(t.spot_index)
			if t.secondary_spot_index >= 0:
				occupied_spots.append(t.secondary_spot_index)

	var free_indices: Array[int] = []
	for i in _spots.size():
		if not occupied_spots.has(i):
			free_indices.append(i)

	if free_indices.is_empty():
		return false

	# Strictly match logical kampung locations via valid_tags!
	var valid_tags: Array = tpl.get("valid_tags", [])
	var matched_indices: Array[int] = []
	for i in free_indices:
		if _spot_matches_tags(_spots[i], valid_tags):
			matched_indices.append(i)

	if matched_indices.is_empty():
		return false

	matched_indices.shuffle()
	var chosen_spot := matched_indices[0]
	var data := tpl.duplicate(true)
	data["spot_index"] = chosen_spot
	data["secondary_spot_index"] = -1
	data["location_name"] = str(_spots[chosen_spot]["name"])

	var mode_val: CampusTask.Mode = data.get("mode", CampusTask.Mode.HOLD)
	if float(data.get("duration", 0.0)) > 0.0 and mode_val != CampusTask.Mode.COOP_KEY_SEQUENCE and mode_val != CampusTask.Mode.MINIGAME:
		data["duration"] = float(data["duration"]) * _duration_mult

	var base_urg := float(data.get("base_urgency", 0.0))
	if base_urg > 0.0 and _urgency_scale > 0.0:
		data["urgency_time"] = base_urg * _urgency_scale
	else:
		data["urgency_time"] = 0.0

	var start_pos: Vector3 = _spots[chosen_spot]["pos"]

	if mode_val == CampusTask.Mode.COOP_DUAL_SWITCH:
		var sec_tags: Array = tpl.get("secondary_tags", valid_tags)
		var sec_candidates: Array[int] = []
		for cand in free_indices:
			if cand != chosen_spot and _spot_matches_tags(_spots[cand], sec_tags):
				sec_candidates.append(cand)
		if sec_candidates.is_empty():
			return false
		var best_sec := sec_candidates[0]
		for cand in sec_candidates:
			var d := start_pos.distance_to(_spots[cand]["pos"])
			if d >= 7.0 and d <= 24.0:
				best_sec = cand
				break
		data["secondary_spot_index"] = best_sec
		data["secondary_pos"] = _spots[best_sec]["pos"]
		data["secondary_location_name"] = str(_spots[best_sec]["name"])

	if mode_val == CampusTask.Mode.DELIVERY or mode_val == CampusTask.Mode.COOP_RELAY or mode_val == CampusTask.Mode.COOP_OVERCOOKED_CHAIN:
		var drop_tags: Array = tpl.get("dropoff_tags", [])
		var drop_candidates: Array[int] = []
		for i in _spots.size():
			if i != chosen_spot and _spot_matches_tags(_spots[i], drop_tags):
				drop_candidates.append(i)
		if drop_candidates.is_empty():
			for i in _spots.size():
				if i != chosen_spot:
					drop_candidates.append(i)
		var best_drop := drop_candidates[0]
		var best_dist := -1.0
		for i in drop_candidates:
			var d := start_pos.distance_to(_spots[i]["pos"])
			if d > best_dist:
				best_dist = d
				best_drop = i
		data["dropoff_pos"] = _spots[best_drop]["pos"]
		var prefix := str(data.get("dropoff_prefix", "Deliver @ "))
		data["dropoff_label"] = prefix + str(_spots[best_drop]["name"])

	data["net_id"] = _next_net_id
	_next_net_id += 1
	var task := CampusTask.new()
	task.configure(data)
	task.position = start_pos
	tasks_container.add_child(task)
	var net := _net()
	if net != null and net.is_host_connected():
		net.send_task_spawn(task.to_net_spawn_dict())
	return true


static func get_task_reference_text() -> String:
	var maruf_lines: Array[String] = []
	var mungkar_lines: Array[String] = []

	for tpl in TASK_TEMPLATES:
		var m: CampusTask.Mode = tpl.get("mode", CampusTask.Mode.HOLD)
		var mode_tag := "MORAL CHOICE" if str(tpl.get("minigame_kind", "")) == "moral_choice" else _mode_label(m)
		var urg := float(tpl.get("base_urgency", 0.0))
		var urg_tag := " | URGENT %.0fs" % urg if urg > 0.0 else ""
		var drain := float(tpl.get("drain_rate", 0.0))
		var drain_tag := " | Drain -%.2f/s" % drain if drain > 0.0 else ""
		var loc_tags: Array = tpl.get("valid_tags", [])
		var loc_hint := " @ " + "/".join(PackedStringArray(loc_tags)).capitalize() if not loc_tags.is_empty() else ""
		var line := "• %s  [%s]%s  (+%d%% Harm, +%d pts%s%s)" % [
			str(tpl.get("title", "Task")),
			mode_tag,
			loc_hint,
			int(round(float(tpl.get("harmony_reward", 8.0)))),
			int(tpl.get("score_reward", 100)),
			urg_tag,
			drain_tag,
		]
		if tpl.get("theme_type") == CampusTask.ThemeType.AMAR_MARUF:
			maruf_lines.append(line)
		else:
			mungkar_lines.append(line)

	return (
		"=== AMAR MA'RUF (ENJOINING GOOD — %d TASKS) ===\n%s\n\n"
		+ "=== NAHI MUNGKAR (FORBIDDING WRONG — %d TASKS) ===\n%s\n\n"
		+ "CONTROL KEYS BY MODE:\n"
		+ "• MINI-GAME (10 Among Us-Style): Tap [E/Space] (P1) or [Enter] (P2) to open on your side! Cancel with Dash/Toss.\n"
		+ "• MORAL CHOICE (Narrative): Tap [E/Enter] to choose Hikmah, Lead by Example, or Firm Reminder for custom NPC endings!\n"
		+ "• TOOL -> INTERACT: Hold Tool [F]/[/] first, then Hold Interact [E]/[Enter]\n"
		+ "• 2P DUAL HOLD / 2P SYNC SWITCH: Both players hold Interact together (or on twin switches)\n"
		+ "• 2P USE + TOOL: 1 player holds Interact [E]/[Enter] + 1 player holds Tool [F]/[/]\n"
		+ "• 2P KEY COMBO: Both players stand inside ring & tap prompted [E/Enter] or [F//] sequence\n"
		+ "• 2P RELAY & PREP->TOSS: Pick up / Prep [E/Enter] -> Toss [Q]/[.] to partner -> Deliver [E/Enter]"
	) % [
		maruf_lines.size(),
		"\n".join(maruf_lines),
		mungkar_lines.size(),
		"\n".join(mungkar_lines),
	]


static func _mode_label(m: CampusTask.Mode) -> String:
	match m:
		CampusTask.Mode.MINIGAME: return "MINI-GAME"
		CampusTask.Mode.HOLD: return "HOLD (2P=2x)"
		CampusTask.Mode.DELIVERY: return "DELIVERY"
		CampusTask.Mode.COOP_DUAL_HOLD: return "2P DUAL HOLD"
		CampusTask.Mode.COOP_RELAY: return "2P RELAY"
		CampusTask.Mode.COOP_DUAL_SWITCH: return "2P SYNC SWITCH"
		CampusTask.Mode.COOP_OVERCOOKED_CHAIN: return "2P PREP->TOSS"
		CampusTask.Mode.MULTI_TOOL_CRISIS: return "TOOL -> INTERACT"
		CampusTask.Mode.COOP_DUAL_ROLE: return "2P USE + TOOL"
		CampusTask.Mode.COOP_KEY_SEQUENCE: return "2P KEY COMBO"
		_: return "TASK"
