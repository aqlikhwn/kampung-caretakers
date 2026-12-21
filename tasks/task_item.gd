class_name CampusTask
extends Node3D

enum ThemeType { AMAR_MARUF, NAHI_MUNGKAR }
enum Mode { HOLD, DELIVERY, COOP_DUAL_HOLD, COOP_RELAY, COOP_DUAL_SWITCH, COOP_OVERCOOKED_CHAIN, MULTI_TOOL_CRISIS, COOP_DUAL_ROLE, COOP_KEY_SEQUENCE, MINIGAME }

const KEY_SEQUENCE := ["interact", "action", "interact", "action", "interact"]
const KAMPUNG_NPC_SCRIPT := preload("res://npcs/kampung_npc.gd")
const PROP_SCENES := {
	"tap": "res://assets/props/prop_wudhu_tap.tscn",
	"mats": "res://assets/props/prop_prayer_mats.tscn",
	"leaves": "res://assets/props/prop_leaves.tscn",
	"water_can": "res://assets/props/prop_water_can.tscn",
	"wallet": "res://assets/props/prop_wallet.tscn",
	"trash": "res://assets/props/prop_trash_bin.tscn",
	"fire": "res://assets/props/prop_fire.tscn",
	"tree_log": "res://assets/props/prop_fallen_log.tscn",
	"bubur": "res://assets/props/prop_bubur_pot.tscn",
	"grocery": "res://assets/props/prop_groceries.tscn",
	"aid_kit": "res://assets/props/prop_aid_kit.tscn",
	"kids": "res://assets/props/prop_kids_ball.tscn",
	"switch": "res://assets/props/prop_switch.tscn",
	"flood_gate": "res://assets/props/prop_switch.tscn",
}

var net_id: int = 0
var task_id: String = ""
var title: String = "Kampung Task"
var theme_type: ThemeType = ThemeType.AMAR_MARUF
var mode: Mode = Mode.HOLD
var duration: float = 2.5
var harmony_reward: float = 8.0
var score_reward: int = 100
var drain_rate: float = 0.0
var urgency_time: float = 0.0
var urgency_left: float = 0.0
var interact_radius: float = 2.35
var icon_kind: String = "mats"
var dropoff_pos: Vector3 = Vector3.ZERO
var dropoff_label: String = "Drop-off"
var secondary_pos: Vector3 = Vector3.ZERO
var spot_index: int = -1
var secondary_spot_index: int = -1
var location_name: String = "Kampung"
var secondary_location_name: String = ""
var minigame_kind: String = ""
var minigame_user_id: int = 0
var npc_role: String = ""
var npc_speech: String = ""
var npc_happy_msg: String = ""

var progress: float = 0.0
var phase: int = 0
var seq_index: int = 0
var is_prepped: bool = false
var is_carried: bool = false
var carrier_id: int = 0
var original_picker_id: int = 0
var has_been_passed: bool = false

var _completed: bool = false
var _pulse_time: float = 0.0
var _helper_timers: Dictionary = {}
var _action_timers: Dictionary = {}
var _station_a_timers: Dictionary = {}
var _station_b_timers: Dictionary = {}
var _prep_player: Node = null
var _prep_timer: float = 0.0
var _carrier_ref: Node = null
var _active_helper_count: int = 0
var _coop_locked_sfx_played: bool = false
var _coop_engaged_now: bool = false
var _spawn_pos: Vector3 = Vector3.ZERO
var _net_station_a_on: bool = false
var _net_station_b_on: bool = false
var _net_has_interact: bool = false
var _net_has_action: bool = false

var _ring_a_mat: StandardMaterial3D
var _ring_b_mat: StandardMaterial3D
var _cable_mat: StandardMaterial3D
var _prop_root: Node3D
var _npc_root: Node3D
var _station_b_node: Node3D
var _animated_part: Node3D
var _badge_label: Label3D
var _title_label: Label3D
var _prompt_label: Label3D
var _prompt_b_label: Label3D
var _bar_root: Node3D
var _bar_fill: MeshInstance3D
var _bar_fill_mat: StandardMaterial3D


func configure(data: Dictionary) -> void:
	net_id = int(data.get("net_id", net_id))
	task_id = str(data.get("task_id", "task"))
	title = str(data.get("title", "Kampung Task"))
	theme_type = data.get("theme_type", ThemeType.AMAR_MARUF)
	mode = data.get("mode", Mode.HOLD)
	duration = float(data.get("duration", 2.5))
	harmony_reward = float(data.get("harmony_reward", 8.0))
	score_reward = int(data.get("score_reward", 100))
	drain_rate = float(data.get("drain_rate", 0.0))
	urgency_time = float(data.get("urgency_time", 0.0))
	urgency_left = urgency_time
	interact_radius = float(data.get("interact_radius", 2.35))
	icon_kind = str(data.get("icon_kind", "mats"))
	dropoff_pos = data.get("dropoff_pos", Vector3.ZERO)
	dropoff_label = str(data.get("dropoff_label", "Drop-off"))
	secondary_pos = data.get("secondary_pos", Vector3.ZERO)
	spot_index = int(data.get("spot_index", -1))
	secondary_spot_index = int(data.get("secondary_spot_index", -1))
	location_name = str(data.get("location_name", "Kampung"))
	secondary_location_name = str(data.get("secondary_location_name", ""))
	minigame_kind = str(data.get("minigame_kind", ""))
	npc_role = str(data.get("npc_role", ""))
	npc_speech = str(data.get("npc_speech", ""))
	npc_happy_msg = str(data.get("npc_happy_msg", ""))


func _is_client() -> bool:
	var net := get_node_or_null("/root/NetworkManager")
	return net != null and net.is_client()


func _ready() -> void:
	_spawn_pos = position
	GameManager.register_task(self)
	_build_visuals()
	_refresh_visual_state()


func _exit_tree() -> void:
	GameManager.unregister_task(self)


func to_net_spawn_dict() -> Dictionary:
	return {
		"net_id": net_id,
		"task_id": task_id,
		"title": title,
		"theme_type": int(theme_type),
		"mode": int(mode),
		"duration": duration,
		"harmony_reward": harmony_reward,
		"score_reward": score_reward,
		"drain_rate": drain_rate,
		"urgency_time": urgency_time,
		"interact_radius": interact_radius,
		"icon_kind": icon_kind,
		"dropoff_pos": dropoff_pos,
		"dropoff_label": dropoff_label,
		"secondary_pos": secondary_pos,
		"spot_index": spot_index,
		"secondary_spot_index": secondary_spot_index,
		"location_name": location_name,
		"secondary_location_name": secondary_location_name,
		"minigame_kind": minigame_kind,
		"npc_role": npc_role,
		"npc_speech": npc_speech,
		"npc_happy_msg": npc_happy_msg,
		"spawn_pos": _spawn_pos,
	}


func to_net_state_dict() -> Dictionary:
	return {
		"id": net_id,
		"pos": global_position,
		"pr": progress,
		"ph": phase,
		"sq": seq_index,
		"ip": is_prepped,
		"cr": is_carried,
		"cid": carrier_id,
		"hbp": has_been_passed,
		"ul": urgency_left,
		"mgu": minigame_user_id,
		"ahc": _active_helper_count,
		"ce": _coop_engaged_now,
		"ao": not _station_a_timers.is_empty(),
		"bo": not _station_b_timers.is_empty(),
		"hi": not _helper_timers.is_empty(),
		"ha": not _action_timers.is_empty(),
	}


func apply_net_state(d: Dictionary) -> void:
	if d.is_empty():
		return
	global_position = d.get("pos", global_position)
	progress = float(d.get("pr", progress))
	phase = int(d.get("ph", phase))
	seq_index = int(d.get("sq", seq_index))
	is_prepped = bool(d.get("ip", is_prepped))
	is_carried = bool(d.get("cr", is_carried))
	carrier_id = int(d.get("cid", carrier_id))
	has_been_passed = bool(d.get("hbp", has_been_passed))
	urgency_left = float(d.get("ul", urgency_left))
	minigame_user_id = int(d.get("mgu", minigame_user_id))
	_active_helper_count = int(d.get("ahc", _active_helper_count))
	_coop_engaged_now = bool(d.get("ce", _coop_engaged_now))
	_net_station_a_on = bool(d.get("ao", _net_station_a_on))
	_net_station_b_on = bool(d.get("bo", _net_station_b_on))
	_net_has_interact = bool(d.get("hi", _net_has_interact))
	_net_has_action = bool(d.get("ha", _net_has_action))
	_refresh_visual_state()


func _physics_process(delta: float) -> void:
	if _completed:
		return

	_pulse_time += delta
	if _is_client():
		_animate_visuals()
		_refresh_visual_state()
		return
	_coop_engaged_now = false

	# Urgent countdown timer (pauses while solving mini-game, slows while actively working/carrying)
	if urgency_time > 0.0:
		var urg_rate := 1.0
		if minigame_user_id > 0:
			urg_rate = 0.0
		elif is_actively_worked():
			urg_rate = 0.35
		urgency_left -= delta * urg_rate
		if urgency_left <= 0.0:
			_completed = true
			if _carrier_ref != null and is_instance_valid(_carrier_ref) and _carrier_ref.carried_task == self:
				_carrier_ref.carried_task = null
			GameManager.fail_urgent_task(self)
			queue_free()
			return

	if mode == Mode.HOLD or mode == Mode.COOP_DUAL_HOLD:
		_active_helper_count = _helper_timers.size()
		if mode == Mode.HOLD:
			if _active_helper_count > 0:
				var speed_mult := 2.2 if _active_helper_count >= 2 else 1.0
				_coop_engaged_now = _active_helper_count >= 2
				if _coop_engaged_now and not _coop_locked_sfx_played:
					_coop_locked_sfx_played = true
					SfxManager.play_coop_lock()
				elif not _coop_engaged_now:
					_coop_locked_sfx_played = false
				progress += delta * speed_mult
				if progress >= duration:
					_completed = true
					_spawn_happy_npc_farewell()
					GameManager.complete_task(self, _active_helper_count >= 2)
					queue_free()
					return
		else:
			if _active_helper_count >= 2:
				_coop_engaged_now = true
				if not _coop_locked_sfx_played:
					_coop_locked_sfx_played = true
					SfxManager.play_coop_lock()
				progress += delta
				if progress >= duration:
					_completed = true
					_spawn_happy_npc_farewell()
					GameManager.complete_task(self, true)
					queue_free()
					return
			else:
				_coop_locked_sfx_played = false

		_expire_timer_dict(_helper_timers, delta)

	elif mode == Mode.COOP_DUAL_SWITCH:
		var a_ids := _station_a_timers.keys()
		var b_ids := _station_b_timers.keys()
		var dual_ok := false
		for aid in a_ids:
			for bid in b_ids:
				if aid != bid:
					dual_ok = true
					break
			if dual_ok:
				break

		if dual_ok:
			_coop_engaged_now = true
			if not _coop_locked_sfx_played:
				_coop_locked_sfx_played = true
				SfxManager.play_coop_lock()
			progress += delta
			if progress >= duration:
				_completed = true
				GameManager.complete_task(self, true)
				queue_free()
				return
		else:
			_coop_locked_sfx_played = false

		_expire_timer_dict(_station_a_timers, delta)
		_expire_timer_dict(_station_b_timers, delta)

	elif mode == Mode.MULTI_TOOL_CRISIS:
		var count := _action_timers.size() if phase == 0 else _helper_timers.size()
		if count > 0:
			_coop_engaged_now = count >= 2
			var spd := 2.0 if count >= 2 else 1.0
			progress += delta * spd
			if phase == 0 and progress >= duration * 0.5:
				phase = 1
				SfxManager.play_step_hit()
				GameManager.request_feedback(global_position + Vector3(0.0, 2.3, 0.0), "Phase 2: Hold INTERACT!", Color("#fde047"))
			elif phase == 1 and progress >= duration:
				_completed = true
				_spawn_happy_npc_farewell()
				GameManager.complete_task(self, count >= 2)
				queue_free()
				return
		_expire_timer_dict(_action_timers, delta)
		_expire_timer_dict(_helper_timers, delta)

	elif mode == Mode.COOP_DUAL_ROLE:
		var role_ok := false
		for iid in _helper_timers.keys():
			for aid in _action_timers.keys():
				if iid != aid:
					role_ok = true
					break
			if role_ok:
				break
		if role_ok:
			_coop_engaged_now = true
			if not _coop_locked_sfx_played:
				_coop_locked_sfx_played = true
				SfxManager.play_coop_lock()
			progress += delta
			if progress >= duration:
				_completed = true
				_spawn_happy_npc_farewell()
				GameManager.complete_task(self, true)
				queue_free()
				return
		else:
			_coop_locked_sfx_played = false
		_expire_timer_dict(_helper_timers, delta)
		_expire_timer_dict(_action_timers, delta)

	elif mode == Mode.COOP_OVERCOOKED_CHAIN and not is_prepped and not is_carried:
		if _prep_timer > 0.0 and _prep_player != null and is_instance_valid(_prep_player):
			progress += delta
			if progress >= duration:
				is_prepped = true
				progress = 0.0
				_prep_timer = 0.0
				try_pickup(_prep_player)
				return
		_prep_timer = maxf(0.0, _prep_timer - delta)
		if _prep_timer <= 0.0:
			_prep_player = null

	_animate_visuals()
	_refresh_visual_state()


func _expire_timer_dict(dict: Dictionary, delta: float) -> void:
	var expired: Array = []
	for pid in dict.keys():
		dict[pid] -= delta
		if dict[pid] <= 0.0:
			expired.append(pid)
	for pid in expired:
		dict.erase(pid)


func register_helper(player_id: int) -> void:
	if _completed:
		return
	if mode != Mode.HOLD and mode != Mode.COOP_DUAL_HOLD and mode != Mode.MULTI_TOOL_CRISIS and mode != Mode.COOP_DUAL_ROLE:
		return
	_helper_timers[player_id] = 0.12


func register_action_helper(player_id: int) -> void:
	if _completed:
		return
	if mode != Mode.MULTI_TOOL_CRISIS and mode != Mode.COOP_DUAL_ROLE:
		return
	_action_timers[player_id] = 0.12


func submit_sequence_key(_player_id: int, key_kind: String, partner_in_range: bool) -> bool:
	if _completed or mode != Mode.COOP_KEY_SEQUENCE:
		return false
	if not partner_in_range:
		SfxManager.play_alert()
		GameManager.request_feedback(global_position + Vector3(0.0, 2.3, 0.0), "Partner must stand inside ring!", Color("#fb7185"))
		return false
	var expected: String = KEY_SEQUENCE[seq_index]
	if key_kind == expected:
		seq_index += 1
		duration = float(KEY_SEQUENCE.size())
		progress = float(seq_index)
		SfxManager.play_step_hit()
		if seq_index >= KEY_SEQUENCE.size():
			_completed = true
			_spawn_happy_npc_farewell()
			GameManager.complete_task(self, true)
			queue_free()
			return true
		_refresh_visual_state()
		return true
	SfxManager.play_alert()
	var key_txt := "INTERACT [E/Ent]" if expected == "interact" else "TOOL [F//]"
	GameManager.request_feedback(global_position + Vector3(0.0, 2.3, 0.0), "Press %s!" % key_txt, Color("#f87171"))
	return false


func register_prep_helper(player: Node) -> void:
	if _completed or mode != Mode.COOP_OVERCOOKED_CHAIN or is_prepped or is_carried:
		return
	_prep_player = player
	_prep_timer = 0.12


func register_switch_helper(player_id: int, station_idx: int) -> void:
	if _completed or mode != Mode.COOP_DUAL_SWITCH:
		return
	if station_idx == 0:
		_station_a_timers[player_id] = 0.12
	else:
		_station_b_timers[player_id] = 0.12


func try_pickup(player: Node) -> bool:
	if _completed or is_carried:
		return false
	if mode != Mode.DELIVERY and mode != Mode.COOP_RELAY and not (mode == Mode.COOP_OVERCOOKED_CHAIN and is_prepped):
		return false

	is_carried = true
	carrier_id = player.player_id
	original_picker_id = player.player_id
	has_been_passed = false
	_carrier_ref = player
	player.carried_task = self
	global_position = dropoff_pos
	SfxManager.play_pickup()
	if mode == Mode.COOP_OVERCOOKED_CHAIN:
		GameManager.request_feedback(player.global_position + Vector3(0.0, 2.2, 0.0), "Prepped! Pass to partner!", Color("#fde047"))
	elif mode == Mode.COOP_RELAY:
		GameManager.request_feedback(player.global_position + Vector3(0.0, 2.2, 0.0), "Pass to partner!", Color("#fde047"))
	else:
		GameManager.request_feedback(player.global_position + Vector3(0.0, 2.2, 0.0), "Picked up: %s" % title, Color("#fde047"))
	_refresh_visual_state()
	return true


func pass_to_partner(from_player: Node, to_player: Node) -> bool:
	if _completed or not is_carried:
		return false
	if mode != Mode.DELIVERY and mode != Mode.COOP_RELAY and mode != Mode.COOP_OVERCOOKED_CHAIN:
		return false
	if carrier_id != from_player.player_id:
		return false
	if to_player == null or to_player.carried_task != null:
		return false

	from_player.carried_task = null
	to_player.carried_task = self
	carrier_id = to_player.player_id
	_carrier_ref = to_player
	has_been_passed = true
	SfxManager.play_pass()
	GameManager.notify_parcel_tossed(from_player.global_position + Vector3(0.0, 1.0, 0.0), to_player.global_position + Vector3(0.0, 1.0, 0.0), get_accent_color())
	GameManager.request_feedback(to_player.global_position + Vector3(0.0, 2.3, 0.0), "Tossed to %s!" % GameManager.get_player_name(carrier_id), Color("#38bdf8"))
	_refresh_visual_state()
	return true


func complete_delivery(player: Node) -> bool:
	if _completed or not is_carried:
		return false
	if mode != Mode.DELIVERY and mode != Mode.COOP_RELAY and mode != Mode.COOP_OVERCOOKED_CHAIN:
		return false
	if carrier_id != player.player_id:
		return false
	if (mode == Mode.COOP_RELAY or mode == Mode.COOP_OVERCOOKED_CHAIN) and not has_been_passed:
		SfxManager.play_alert()
		GameManager.request_feedback(player.global_position + Vector3(0.0, 2.3, 0.0), "Pass to partner first!", Color("#f87171"))
		return false

	_completed = true
	_carrier_ref = null
	player.carried_task = null
	_spawn_happy_npc_farewell()
	var coop := (mode == Mode.COOP_RELAY or mode == Mode.COOP_OVERCOOKED_CHAIN) or (carrier_id != original_picker_id)
	GameManager.complete_task(self, coop)
	queue_free()
	return true


func can_start_minigame(pid: int) -> bool:
	if _completed or mode != Mode.MINIGAME:
		return false
	return minigame_user_id == 0 or minigame_user_id == pid


func set_minigame_user(pid: int) -> void:
	minigame_user_id = pid
	_refresh_visual_state()


func clear_minigame_user(pid: int) -> void:
	if minigame_user_id == pid:
		minigame_user_id = 0
		_refresh_visual_state()


func complete_minigame(_pid: int) -> void:
	if _completed:
		return
	_completed = true
	minigame_user_id = 0
	progress = duration
	_spawn_happy_npc_farewell()
	GameManager.complete_task(self, false)
	queue_free()


func _spawn_happy_npc_farewell() -> void:
	if npc_role.is_empty():
		return
	var msg := npc_happy_msg if not npc_happy_msg.is_empty() else "Alhamdulillah! Terima kasih!"
	match npc_role:
		"arguers":
			GameManager.request_npc_celebration(global_position + Vector3(-0.52, 0.0, 0.0), "arguer_a", msg, 0.2)
			GameManager.request_npc_celebration(global_position + Vector3(0.52, 0.0, 0.0), "arguer_b", "Maaf ya! :)", -0.2)
		"kids":
			GameManager.request_npc_celebration(global_position + Vector3(-0.45, 0.0, 0.0), "kid", msg, 0.1)
			GameManager.request_npc_celebration(global_position + Vector3(0.45, 0.0, 0.0), "kid", "Yay!", -0.1)
		"offender":
			GameManager.request_npc_celebration(global_position + Vector3(0.65, 0.0, 0.0), "offender", msg, 0.0)
		"elder_wait":
			var arch := "mak_cik" if (task_id == "share_bubur_relay" or task_id == "iftar_cook_chain") else "pak_cik"
			GameManager.request_npc_celebration(global_position + Vector3(0.55, 0.0, 0.0), arch, msg, 0.0)


func is_coop_required() -> bool:
	return (
		mode == Mode.COOP_DUAL_HOLD
		or mode == Mode.COOP_RELAY
		or mode == Mode.COOP_DUAL_SWITCH
		or mode == Mode.COOP_OVERCOOKED_CHAIN
		or mode == Mode.COOP_DUAL_ROLE
		or mode == Mode.COOP_KEY_SEQUENCE
	)


func is_coop_engaged() -> bool:
	return _coop_engaged_now


func get_active_station_positions() -> Array[Vector3]:
	var pts: Array[Vector3] = [global_position]
	if mode == Mode.COOP_DUAL_SWITCH:
		pts.append(secondary_pos)
	return pts


func is_actively_worked() -> bool:
	return (
		minigame_user_id > 0
		or is_carried
		or _coop_engaged_now
		or not _helper_timers.is_empty()
		or not _action_timers.is_empty()
		or not _station_a_timers.is_empty()
		or not _station_b_timers.is_empty()
		or _prep_timer > 0.0
	)


func get_current_drain() -> float:
	if _completed or is_actively_worked():
		return 0.0
	if theme_type == ThemeType.NAHI_MUNGKAR:
		return drain_rate
	return 0.0


func get_accent_color() -> Color:
	if (mode == Mode.DELIVERY or mode == Mode.COOP_RELAY or mode == Mode.COOP_OVERCOOKED_CHAIN) and is_carried:
		if (mode == Mode.COOP_RELAY or mode == Mode.COOP_OVERCOOKED_CHAIN) and not has_been_passed:
			return Color("#38bdf8")
		return Color("#facc15")
	if is_coop_required():
		return Color("#a855f7") if theme_type == ThemeType.AMAR_MARUF else Color("#f97316")
	if theme_type == ThemeType.AMAR_MARUF:
		return Color("#22c55e")
	return Color("#ef4444")


func get_mode_badge() -> String:
	match mode:
		Mode.HOLD:
			return "HOLD"
		Mode.DELIVERY:
			return "DELIVER"
		Mode.COOP_DUAL_HOLD:
			return "2P HOLD"
		Mode.COOP_RELAY:
			return "TOSS RELAY"
		Mode.COOP_DUAL_SWITCH:
			return "2P SWITCH"
		Mode.COOP_OVERCOOKED_CHAIN:
			return "CHAIN"
		Mode.MULTI_TOOL_CRISIS:
			return "TOOL+USE"
		Mode.COOP_DUAL_ROLE:
			return "2P ROLES"
		Mode.COOP_KEY_SEQUENCE:
			return "KEY COMBO"
		Mode.MINIGAME:
			return "MORAL CHOICE" if minigame_kind == "moral_choice" else "MINI-GAME"
	return "TASK"


func get_hud_status_line() -> String:
	var loc := location_name
	match mode:
		Mode.HOLD:
			if _active_helper_count >= 2:
				return "@ %s | 2x Co-op Speed!" % loc
			return "@ %s | Hold [E/Ent]" % loc
		Mode.DELIVERY:
			if is_carried:
				return "P%d carrying -> %s ([E/Ent])" % [carrier_id, dropoff_label]
			return "@ %s | Pick [E/Ent] -> %s" % [loc, dropoff_label]
		Mode.COOP_DUAL_HOLD:
			if _active_helper_count >= 2:
				return "@ %s | Teamwork (2/2)!" % loc
			return "@ %s | Both Hold [E/Ent] (%d/2)" % [loc, _active_helper_count]
		Mode.COOP_RELAY:
			if not is_carried:
				return "@ %s | Pick [E/Ent] -> Toss [Q/.]" % loc
			if not has_been_passed:
				return "P%d carrying -> Toss [Q/.] to partner!" % carrier_id
			return "P%d carrying -> %s ([E/Ent])" % [carrier_id, dropoff_label]
		Mode.COOP_DUAL_SWITCH:
			var pair_loc := ("%s + %s" % [loc, secondary_location_name]) if not secondary_location_name.is_empty() else loc
			if _coop_engaged_now:
				return "@ %s | Both Switches Locked!" % pair_loc
			return "@ %s | Both Hold A+B [E/Ent]" % pair_loc
		Mode.COOP_OVERCOOKED_CHAIN:
			if not is_prepped:
				return "@ %s | 1. Hold [E/Ent] Prep" % loc
			if not has_been_passed:
				return "Prepped! 2. Toss [Q/.] to partner"
			return "Passed! 3. %s ([E/Ent])" % dropoff_label
		Mode.MULTI_TOOL_CRISIS:
			if phase == 0:
				return "@ %s | Step 1: Hold Tool [F//]" % loc
			return "@ %s | Step 2: Hold Use [E/Ent]" % loc
		Mode.COOP_DUAL_ROLE:
			if _coop_engaged_now:
				return "@ %s | Both Roles Locked!" % loc
			return "@ %s | 1P Hold [E/Ent] + 1P Tool [F//]" % loc
		Mode.COOP_KEY_SEQUENCE:
			var next_k := "Use [E/Ent]" if KEY_SEQUENCE[mini(seq_index, KEY_SEQUENCE.size() - 1)] == "interact" else "Tool [F//]"
			return "@ %s | Both in ring: Tap %s (%d/5)" % [loc, next_k, seq_index]
		Mode.MINIGAME:
			if minigame_kind == "moral_choice":
				if minigame_user_id > 0:
					return "@ %s | %s advising..." % [loc, GameManager.get_player_name(minigame_user_id)]
				return "@ %s | Tap [E/Ent] Choose Advice!" % loc
			if minigame_user_id > 0:
				return "@ %s | %s solving..." % [loc, GameManager.get_player_name(minigame_user_id)]
			return "@ %s | Tap [E/Ent] Mini-Game!" % loc
	return "@ %s" % loc


func get_progress_ratio() -> float:
	match mode:
		Mode.DELIVERY:
			return 1.0 if _completed else (0.5 if is_carried else 0.0)
		Mode.COOP_RELAY:
			if _completed:
				return 1.0
			if has_been_passed:
				return 0.68
			return 0.35 if is_carried else 0.0
		Mode.COOP_OVERCOOKED_CHAIN:
			if _completed:
				return 1.0
			if has_been_passed:
				return 0.8
			if is_prepped:
				return 0.55
			return clampf(progress / maxf(0.01, duration), 0.0, 1.0) * 0.45
		_:
			return clampf(progress / maxf(0.01, duration), 0.0, 1.0)


func _build_visuals() -> void:
	var accent := get_accent_color()

	_ring_a_mat = _make_unshaded_mat(accent, 0.88)
	var ring_a := _make_ring(1.35, 0.12, _ring_a_mat)
	ring_a.position = Vector3(0.0, 0.05, 0.0)
	add_child(ring_a)

	var pad := MeshInstance3D.new()
	var pad_mesh := CylinderMesh.new()
	pad_mesh.top_radius = 1.2
	pad_mesh.bottom_radius = 1.2
	pad_mesh.height = 0.03
	pad.mesh = pad_mesh
	pad.position = Vector3(0.0, 0.02, 0.0)
	pad.material_override = _make_unshaded_mat(Color(accent.r, accent.g, accent.b, 0.22), 0.25)
	add_child(pad)

	_prop_root = Node3D.new()
	add_child(_prop_root)
	_build_3d_prop(icon_kind)
	_build_task_npcs()

	_badge_label = _make_label3d(26, accent)
	_badge_label.position = Vector3(0.0, 3.55, 0.0)
	add_child(_badge_label)

	_title_label = _make_label3d(34, Color.WHITE)
	_title_label.position = Vector3(0.0, 2.85, 0.0)
	add_child(_title_label)

	_prompt_label = _make_label3d(24, Color("#e2e8f0"))
	_prompt_label.position = Vector3(0.0, 2.15, 0.0)
	add_child(_prompt_label)

	_bar_root = Node3D.new()
	_bar_root.position = Vector3(0.0, 1.82, 0.0)
	_bar_root.rotation_degrees = Vector3(-36.0, 0.0, 0.0)
	_bar_root.visible = false
	add_child(_bar_root)

	var track := MeshInstance3D.new()
	var track_mesh := BoxMesh.new()
	track_mesh.size = Vector3(1.9, 0.22, 0.08)
	track.mesh = track_mesh
	track.material_override = _make_unshaded_mat(Color("#0f172a"), 0.95)
	_bar_root.add_child(track)

	_bar_fill = MeshInstance3D.new()
	var fill_mesh := BoxMesh.new()
	fill_mesh.size = Vector3(1.8, 0.14, 0.10)
	_bar_fill.mesh = fill_mesh
	_bar_fill_mat = _make_unshaded_mat(accent, 1.0)
	_bar_fill.material_override = _bar_fill_mat
	_bar_root.add_child(_bar_fill)

	if mode == Mode.COOP_DUAL_SWITCH:
		var rel_b := secondary_pos - position
		_station_b_node = Node3D.new()
		_station_b_node.position = rel_b
		add_child(_station_b_node)

		_ring_b_mat = _make_unshaded_mat(accent, 0.88)
		var ring_b := _make_ring(1.35, 0.12, _ring_b_mat)
		ring_b.position = Vector3(0.0, 0.05, 0.0)
		_station_b_node.add_child(ring_b)

		var sw_b_path: String = str(PROP_SCENES.get("switch", ""))
		if ResourceLoader.exists(sw_b_path):
			var sw_packed := load(sw_b_path) as PackedScene
			if sw_packed != null:
				_station_b_node.add_child(sw_packed.instantiate())
		else:
			var ped_b := _make_box(Vector3(0.55, 0.95, 0.55), Color("#334155"))
			ped_b.position = Vector3(0.0, 0.48, 0.0)
			_station_b_node.add_child(ped_b)
			var cap_b := _make_box(Vector3(0.42, 0.18, 0.42), Color("#f97316"), true)
			cap_b.position = Vector3(0.0, 1.02, 0.0)
			_station_b_node.add_child(cap_b)

		_prompt_b_label = _make_label3d(28, Color("#fed7aa"))
		_prompt_b_label.text = "SWITCH B (HOLD!)"
		_prompt_b_label.position = Vector3(0.0, 1.9, 0.0)
		_station_b_node.add_child(_prompt_b_label)

		var dist := rel_b.length()
		if dist > 0.1:
			var cable := MeshInstance3D.new()
			var cable_mesh := BoxMesh.new()
			cable_mesh.size = Vector3(0.16, 0.06, dist)
			cable.mesh = cable_mesh
			_cable_mat = _make_unshaded_mat(Color("#f97316"), 0.85)
			cable.material_override = _cable_mat
			cable.position = rel_b * 0.5 + Vector3(0.0, 0.04, 0.0)
			var flat_dir := Vector3(rel_b.x, 0.0, rel_b.z).normalized()
			if flat_dir.length_squared() > 0.01:
				cable.basis = Basis.looking_at(flat_dir, Vector3.UP)
			add_child(cable)


func _build_3d_prop(kind: String) -> void:
	if PROP_SCENES.has(kind):
		var path: String = str(PROP_SCENES[kind])
		if ResourceLoader.exists(path):
			var packed := load(path) as PackedScene
			if packed != null:
				var inst := packed.instantiate() as Node3D
				if inst != null:
					_prop_root.add_child(inst)
					_animated_part = inst.get_node_or_null("AnimatedPart") as Node3D
					return

	match kind:
		"argument":
			var spark := _make_box(Vector3(0.30, 0.30, 0.30), Color("#ef4444"), true)
			spark.position = Vector3(0.0, 1.85, 0.0)
			_prop_root.add_child(spark)
			_animated_part = spark
		_:
			var fallback := _make_box(Vector3(0.65, 0.65, 0.65), get_accent_color())
			fallback.position = Vector3(0.0, 0.42, 0.0)
			_prop_root.add_child(fallback)


func _build_task_npcs() -> void:
	if npc_role.is_empty():
		return
	_npc_root = Node3D.new()
	_npc_root.name = "TaskNPCs"
	add_child(_npc_root)

	match npc_role:
		"arguers":
			var a: Node3D = KAMPUNG_NPC_SCRIPT.instantiate_archetype("arguer_a")
			a.position = Vector3(-0.56, 0.0, 0.0)
			_npc_root.add_child(a)
			a.setup("arguer_a", "", "arguing", npc_speech if not npc_speech.is_empty() else "Hey!! Not fair!")
			if a._visual != null:
				a._visual.rotation.y = PI * 0.5

			var b: Node3D = KAMPUNG_NPC_SCRIPT.instantiate_archetype("arguer_b")
			b.position = Vector3(0.56, 0.0, 0.0)
			_npc_root.add_child(b)
			b.setup("arguer_b", "", "arguing", "No, you!")
			if b._visual != null:
				b._visual.rotation.y = -PI * 0.5

		"kids":
			var k1: Node3D = KAMPUNG_NPC_SCRIPT.instantiate_archetype("kid")
			k1.position = Vector3(-0.58, 0.0, 0.15)
			_npc_root.add_child(k1)
			k1.setup("kid", "", "naughty", npc_speech if not npc_speech.is_empty() else "Wheee!!")
			if k1._visual != null:
				k1._visual.rotation.y = 0.6

			var k2: Node3D = KAMPUNG_NPC_SCRIPT.instantiate_archetype("kid")
			k2.position = Vector3(0.58, 0.0, -0.15)
			_npc_root.add_child(k2)
			k2.setup("kid", "", "naughty")
			if k2._visual != null:
				k2._visual.rotation.y = -0.6

		"offender":
			var off_npc: Node3D = KAMPUNG_NPC_SCRIPT.instantiate_archetype("offender")
			off_npc.position = Vector3(0.78, 0.0, -0.15)
			_npc_root.add_child(off_npc)
			off_npc.setup("offender", "", "naughty", npc_speech if not npc_speech.is_empty() else "Hehe...")
			if off_npc._visual != null:
				off_npc._visual.rotation.y = -0.5

		"elder_wait":
			var arch := "mak_cik" if (task_id == "share_bubur_relay" or task_id == "iftar_cook_chain") else "pak_cik"
			var elder: Node3D = KAMPUNG_NPC_SCRIPT.instantiate_archetype(arch)
			elder.position = Vector3(0.75, 0.0, -0.1)
			_npc_root.add_child(elder)
			elder.setup(arch, "Mak Cik" if arch == "mak_cik" else "Pak Cik", "waiting", npc_speech if not npc_speech.is_empty() else "Over here!")
			_npc_root.visible = false


func _animate_visuals() -> void:
	if _prop_root != null and not is_carried:
		_prop_root.rotation.y = sin(_pulse_time * 1.4) * 0.25
	if _animated_part != null:
		match icon_kind:
			"tap":
				_animated_part.position.y = 0.72 - fmod(_pulse_time * 1.1, 0.55)
			"fire":
				_animated_part.scale = Vector3(1.0 + sin(_pulse_time * 12.0) * 0.15, 1.0 + cos(_pulse_time * 14.0) * 0.2, 1.0)
			"argument":
				_animated_part.rotation.y = _pulse_time * 4.5
				_animated_part.position.y = 1.32 + sin(_pulse_time * 8.0) * 0.12
			"kids":
				_animated_part.position.y = 0.42 + absf(sin(_pulse_time * 5.0)) * 0.35
				_animated_part.rotation.y = _pulse_time * 2.4
			"wallet":
				_animated_part.position.y = 0.52 + sin(_pulse_time * 3.5) * 0.08
				_animated_part.rotation.y = sin(_pulse_time * 2.0) * 0.25
			"bubur":
				_animated_part.position.y = 0.65 + sin(_pulse_time * 3.8) * 0.025
			"switch", "flood_gate":
				var ps := 1.0 + sin(_pulse_time * 7.5) * 0.12
				_animated_part.scale = Vector3(ps, 1.0, ps)


func _refresh_visual_state() -> void:
	var accent := get_accent_color()
	var pulse := 0.75 + 0.25 * sin(_pulse_time * 5.0)

	if _ring_a_mat != null:
		var ring_alpha := 0.35 if ((mode == Mode.COOP_RELAY or mode == Mode.COOP_OVERCOOKED_CHAIN) and is_carried and not has_been_passed) else (0.95 * pulse)
		_ring_a_mat.albedo_color = Color(accent.r, accent.g, accent.b, ring_alpha)
	if _ring_b_mat != null:
		_ring_b_mat.albedo_color = Color(accent.r, accent.g, accent.b, 0.95 * pulse)
	if _cable_mat != null:
		_cable_mat.albedo_color = Color("#facc15") if _coop_engaged_now else Color("#f97316")

	if _prop_root != null:
		_prop_root.visible = not is_carried
	if _npc_root != null and npc_role == "elder_wait":
		_npc_root.visible = is_carried

	var theme_str := "AMAR MA'RUF" if theme_type == ThemeType.AMAR_MARUF else "NAHI MUNGKAR"
	var p_tag := GameManager.get_player_name(carrier_id) if carrier_id > 0 else "P1"
	match mode:
		Mode.COOP_DUAL_HOLD:
			_badge_label.text = "%s  [2P CO-OP]" % theme_str
		Mode.COOP_RELAY:
			_badge_label.text = ("%s CARRYING  [2P RELAY]" % p_tag) if is_carried else ("%s  [2P RELAY]" % theme_str)
		Mode.COOP_OVERCOOKED_CHAIN:
			if not is_prepped:
				_badge_label.text = "%s  [2P PREP->TOSS]" % theme_str
			else:
				_badge_label.text = "%s CARRYING  [2P CHAIN]" % p_tag
		Mode.COOP_DUAL_SWITCH:
			_badge_label.text = "%s  [2P SYNC SWITCH]" % theme_str
		Mode.MULTI_TOOL_CRISIS:
			_badge_label.text = "%s  [TOOL -> INTERACT]" % theme_str
		Mode.COOP_DUAL_ROLE:
			_badge_label.text = "%s  [2P: USE + TOOL]" % theme_str
		Mode.COOP_KEY_SEQUENCE:
			_badge_label.text = "%s  [2P KEY COMBO %d/5]" % [theme_str, seq_index]
		Mode.DELIVERY:
			_badge_label.text = ("%s DROP-OFF" % p_tag) if is_carried else theme_str
		Mode.MINIGAME:
			_badge_label.text = "%s  [MORAL CHOICE]" % theme_str if minigame_kind == "moral_choice" else "%s  [MINI-GAME]" % theme_str
		_:
			_badge_label.text = theme_str

	if urgency_time > 0.0:
		var sec_left := int(ceil(maxf(0.0, urgency_left)))
		_badge_label.text += "  [%ds!]" % sec_left
		if urgency_left <= 8.0 and int(floor(_pulse_time * 6.0)) % 2 == 0:
			_badge_label.modulate = Color("#fef08a")
		else:
			_badge_label.modulate = accent
	else:
		_badge_label.modulate = accent

	if (mode == Mode.DELIVERY or mode == Mode.COOP_RELAY or mode == Mode.COOP_OVERCOOKED_CHAIN) and is_carried:
		_title_label.text = dropoff_label
	else:
		_title_label.text = title

	match mode:
		Mode.HOLD:
			if _active_helper_count >= 2:
				_prompt_label.text = "2x CO-OP SPEED!"
				_prompt_label.modulate = Color("#facc15")
			else:
				_prompt_label.text = "HOLD [E] / [Enter]  (2P = 2x!)"
				_prompt_label.modulate = Color("#e2e8f0")
		Mode.COOP_DUAL_HOLD:
			if _active_helper_count >= 2:
				_prompt_label.text = "TEAMWORK! (2/2)"
				_prompt_label.modulate = Color("#facc15")
			elif _active_helper_count == 1:
				_prompt_label.text = "NEED PARTNER! (1/2)"
				_prompt_label.modulate = Color("#fb7185")
			else:
				_prompt_label.text = "BOTH HOLD TOGETHER! (0/2)"
				_prompt_label.modulate = Color("#e9d5ff")
		Mode.COOP_DUAL_SWITCH:
			var a_on := _net_station_a_on if _is_client() else not _station_a_timers.is_empty()
			var b_on := _net_station_b_on if _is_client() else not _station_b_timers.is_empty()
			if _coop_engaged_now:
				_prompt_label.text = "BOTH SWITCHES LOCKED!"
				_prompt_label.modulate = Color("#facc15")
				if _prompt_b_label != null:
					_prompt_b_label.text = "LOCKED!"
					_prompt_b_label.modulate = Color("#facc15")
			elif a_on or b_on:
				_prompt_label.text = "HOLDING 1/2 - PARTNER HOLD OTHER!"
				_prompt_label.modulate = Color("#fb7185")
				if _prompt_b_label != null:
					_prompt_b_label.text = "HOLDING!" if b_on else "NEED PARTNER HERE!"
					_prompt_b_label.modulate = Color("#fde047") if b_on else Color("#fb7185")
			else:
				_prompt_label.text = "SWITCH A  (HOLD BOTH A+B)"
				_prompt_label.modulate = Color("#fed7aa")
				if _prompt_b_label != null:
					_prompt_b_label.text = "SWITCH B  (HOLD BOTH A+B)"
					_prompt_b_label.modulate = Color("#fed7aa")
		Mode.DELIVERY:
			if is_carried:
				_prompt_label.text = "%s TAP [E/Ent] TO DELIVER" % p_tag
				_prompt_label.modulate = Color("#fde047")
			else:
				_prompt_label.text = "TAP [E/Ent] TO PICK UP"
				_prompt_label.modulate = Color("#e2e8f0")
		Mode.COOP_RELAY:
			if not is_carried:
				_prompt_label.text = "TAP [E/Ent] PICK UP  (TOSS [Q/.])"
				_prompt_label.modulate = Color("#e9d5ff")
			elif not has_been_passed:
				_prompt_label.text = "TOSS [Q/.] TO PARTNER FIRST!"
				_prompt_label.modulate = Color("#38bdf8")
			else:
				_prompt_label.text = "%s DELIVER HERE [E/Ent]!" % p_tag
				_prompt_label.modulate = Color("#4ade80")
		Mode.COOP_OVERCOOKED_CHAIN:
			if not is_prepped:
				_prompt_label.text = "1. HOLD [E/Ent] PREP -> 2. TOSS [Q/.] -> 3. DELIVER"
				_prompt_label.modulate = Color("#fde047")
			elif not has_been_passed:
				_prompt_label.text = "TOSS [Q/.] TO PARTNER FIRST!"
				_prompt_label.modulate = Color("#38bdf8")
			else:
				_prompt_label.text = "%s DELIVER HERE [E/Ent]!" % p_tag
				_prompt_label.modulate = Color("#4ade80")
		Mode.MULTI_TOOL_CRISIS:
			if phase == 0:
				_prompt_label.text = "STEP 1: HOLD TOOL [F] / [/]"
				_prompt_label.modulate = Color("#fde047")
			else:
				_prompt_label.text = "STEP 2: HOLD INTERACT [E] / [Enter]"
				_prompt_label.modulate = Color("#4ade80")
		Mode.COOP_DUAL_ROLE:
			var has_i := _net_has_interact if _is_client() else not _helper_timers.is_empty()
			var has_a := _net_has_action if _is_client() else not _action_timers.is_empty()
			if _coop_engaged_now:
				_prompt_label.text = "BOTH ROLES LOCKED!"
				_prompt_label.modulate = Color("#facc15")
			elif has_i and not has_a:
				_prompt_label.text = "INTERACT OK -> PARTNER HOLD TOOL [F//]!"
				_prompt_label.modulate = Color("#fb7185")
			elif has_a and not has_i:
				_prompt_label.text = "TOOL OK -> PARTNER HOLD INTERACT [E/Ent]!"
				_prompt_label.modulate = Color("#fb7185")
			else:
				_prompt_label.text = "1P HOLD [E/Ent]  +  1P HOLD TOOL [F//]"
				_prompt_label.modulate = Color("#e9d5ff")
		Mode.COOP_KEY_SEQUENCE:
			var next_k := "INTERACT [E/Ent]" if KEY_SEQUENCE[mini(seq_index, KEY_SEQUENCE.size() - 1)] == "interact" else "TOOL [F//]"
			_prompt_label.text = "BOTH IN RING -> TAP %s  (%d/5)" % [next_k, seq_index]
			_prompt_label.modulate = Color("#fde047")
		Mode.MINIGAME:
			if minigame_kind == "moral_choice":
				if minigame_user_id > 0:
					_prompt_label.text = "%s ADVISING VILLAGER..." % GameManager.get_player_name(minigame_user_id)
					_prompt_label.modulate = Color("#38bdf8")
				else:
					_prompt_label.text = "TAP [E] / [Enter] TO ADVISE!"
					_prompt_label.modulate = Color("#fde047")
			elif minigame_user_id > 0:
				_prompt_label.text = "%s SOLVING MINI-GAME..." % GameManager.get_player_name(minigame_user_id)
				_prompt_label.modulate = Color("#38bdf8")
			else:
				_prompt_label.text = "TAP [E] / [Enter] TO PLAY TASK!"
				_prompt_label.modulate = Color("#fde047")

	var show_bar := (
		(mode == Mode.HOLD or mode == Mode.MINIGAME or mode == Mode.COOP_DUAL_HOLD or mode == Mode.COOP_DUAL_SWITCH or mode == Mode.MULTI_TOOL_CRISIS or mode == Mode.COOP_DUAL_ROLE or mode == Mode.COOP_KEY_SEQUENCE)
		or (mode == Mode.COOP_OVERCOOKED_CHAIN and not is_prepped)
	) and progress > 0.01
	_bar_root.visible = show_bar
	if show_bar:
		var ratio := clampf(progress / maxf(0.01, duration), 0.0, 1.0)
		_bar_fill.scale.x = maxf(0.02, ratio)
		_bar_fill.position.x = -0.9 * (1.0 - ratio)
		_bar_fill_mat.albedo_color = Color("#facc15") if _coop_engaged_now else accent


func _make_unshaded_mat(color: Color, alpha: float = 1.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(color.r, color.g, color.b, alpha)
	if alpha < 0.99:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat


func _make_std_mat(color: Color, emissive: bool = false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.55
	if emissive:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = 0.85
	return mat


func _make_box(sz: Vector3, color: Color, emissive: bool = false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = _make_std_mat(color, emissive)
	return mi


func _make_capsule(radius: float, height: float, color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = radius
	cm.height = height
	mi.mesh = cm
	mi.material_override = _make_std_mat(color)
	return mi


func _make_cylinder(top_r: float, bot_r: float, h: float, color: Color, emissive: bool = false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = top_r
	cm.bottom_radius = bot_r
	cm.height = h
	mi.mesh = cm
	mi.material_override = _make_std_mat(color, emissive)
	return mi


func _make_ring(outer_r: float, thickness: float, mat: StandardMaterial3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.outer_radius = outer_r
	tm.inner_radius = outer_r - thickness
	tm.rings = 28
	tm.ring_segments = 8
	mi.mesh = tm
	mi.material_override = mat
	return mi


func _make_label3d(font_sz: int, color: Color) -> Label3D:
	var lbl := Label3D.new()
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = true
	lbl.font_size = font_sz
	lbl.outline_size = 8
	lbl.pixel_size = 0.0095
	lbl.modulate = color
	lbl.outline_modulate = Color(0.04, 0.06, 0.12, 0.95)
	return lbl
