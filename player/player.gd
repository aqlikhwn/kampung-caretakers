@tool
class_name CaretakerPlayer
extends CharacterBody3D

@export_range(1, 2) var player_id: int = 1:
	set(value):
		player_id = clampi(value, 1, 2)
		if is_inside_tree():
			_sync_outfit_and_tag()

@export_enum(
	"casual_kampung",
	"river_safety",
	"farmer_paddy",
	"friday_masjid",
	"market_apron",
	"orchard_explorer",
	"coastal_breeze",
	"flood_raincoat",
	"ramadan_bazaar",
	"kenduri_festive"
) var current_outfit: String = "casual_kampung":
	set(value):
		current_outfit = value
		if is_inside_tree():
			_sync_outfit_and_tag()

@export var move_speed: float = 10.2
@export var turn_speed: float = 2.85

const TOSS_RANGE: float = 10.2

const EMOTES: Array[Dictionary] = [
	{"msg": "Assalamualaikum!", "col": Color("#4ade80")},
	{"msg": "Alhamdulillah!", "col": Color("#fde047")},
	{"msg": "Over here, partner!", "col": Color("#38bdf8")},
	{"msg": "Great teamwork!", "col": Color("#c084fc")},
	{"msg": "Jom gotong-royong!", "col": Color("#fb923c")},
]

var tpp_control_mode: bool = true
var carried_task: CampusTask = null
var active_minigame_task: CampusTask = null
var partner: CaretakerPlayer = null
var _idle_phase: float = 0.0
var _walk_phase: float = 0.0
var _work_phase: float = 0.0
var _target_yaw: float = 0.0
var _is_working: bool = false
var _is_tool_working: bool = false
var _hop_timer: float = 0.0
var _dash_timer: float = 0.0
var _dash_cooldown: float = 0.0
var _turn_lean: float = 0.0
var _blink_timer: float = 2.8
var _blink_close_timer: float = 0.0
var _emote_idx: int = 0
var _emote_cooldown: float = 0.0
var _wave_timer: float = 0.0
var _net_target_pos: Vector3 = Vector3.ZERO
var _net_has_state: bool = false

var _visual_root: Node3D
var _head_group: Node3D
var _eye_l: Node3D
var _eye_r: Node3D
var _arm_l: Node3D
var _arm_r: Node3D
var _foot_l: Node3D
var _foot_r: Node3D
var _dust_puff: MeshInstance3D
var _dash_ring: MeshInstance3D
var _tool_prop: Node3D
var _carried_visual: Node3D
var _carried_parcel: MeshInstance3D
var _tag_label: Label3D
var _hint_label: Label3D


func _gm() -> Node:
	return get_node_or_null("/root/GameManager")


func _sfx() -> Node:
	return get_node_or_null("/root/SfxManager")


func _net() -> Node:
	return get_node_or_null("/root/NetworkManager")


func _ready() -> void:
	_blink_timer = 2.2 + float(player_id) * 1.1
	_cache_nodes()
	_sync_outfit_and_tag()
	if not Engine.is_editor_hint():
		var gm := _gm()
		if gm != null and not gm.names_changed.is_connected(refresh_name_tag):
			gm.names_changed.connect(refresh_name_tag)


func _cache_nodes() -> void:
	_visual_root = get_node_or_null("VisualRoot") as Node3D
	_head_group = get_node_or_null("VisualRoot/HeadGroup") as Node3D
	_eye_l = get_node_or_null("VisualRoot/HeadGroup/Face/EyeL") as Node3D
	_eye_r = get_node_or_null("VisualRoot/HeadGroup/Face/EyeR") as Node3D
	_arm_l = get_node_or_null("VisualRoot/ArmL") as Node3D
	_arm_r = get_node_or_null("VisualRoot/ArmR") as Node3D
	_foot_l = get_node_or_null("VisualRoot/Feet/FootL") as Node3D
	_foot_r = get_node_or_null("VisualRoot/Feet/FootR") as Node3D
	_dust_puff = get_node_or_null("VisualRoot/DustPuff") as MeshInstance3D
	_dash_ring = get_node_or_null("DashRing") as MeshInstance3D
	_tool_prop = get_node_or_null("VisualRoot/ArmR/ToolProp") as Node3D
	_carried_visual = get_node_or_null("VisualRoot/CarriedVisual") as Node3D
	_carried_parcel = get_node_or_null("VisualRoot/CarriedVisual/Parcel") as MeshInstance3D
	_tag_label = get_node_or_null("NameTag") as Label3D
	_hint_label = get_node_or_null("HintTag") as Label3D


func _sync_outfit_and_tag() -> void:
	if _visual_root == null:
		_cache_nodes()
	if _visual_root != null:
		PlayerBuilder.apply_outfit_to_rig(self, player_id, current_outfit)
	refresh_name_tag()


func apply_outfit(outfit_id: String) -> void:
	current_outfit = outfit_id
	if is_inside_tree():
		_sync_outfit_and_tag()


func refresh_name_tag() -> void:
	if _tag_label == null:
		_tag_label = get_node_or_null("NameTag") as Label3D
	if _tag_label == null:
		return
	var gm := _gm()
	if gm != null and not Engine.is_editor_hint():
		_tag_label.text = "P%d: %s" % [player_id, gm.get_player_name(player_id)]
	else:
		_tag_label.text = "P%d: %s" % [player_id, "Aiman" if player_id == 1 else "Nadia"]


func to_net_state_dict() -> Dictionary:
	return {
		"pos": global_position,
		"vel": velocity,
		"yaw": _target_yaw,
		"wk": _is_working,
		"twk": _is_tool_working,
		"dt": _dash_timer,
		"ht": _hop_timer,
		"wt": _wave_timer,
		"cid": carried_task.net_id if (carried_task != null and is_instance_valid(carried_task)) else 0,
	}


func apply_network_state(d: Dictionary, resolved_carried: CampusTask) -> void:
	if d.is_empty():
		return
	_net_target_pos = d.get("pos", global_position)
	if not _net_has_state or global_position.distance_to(_net_target_pos) > 4.0:
		global_position = _net_target_pos
		_net_has_state = true
	velocity = d.get("vel", Vector3.ZERO)
	_target_yaw = float(d.get("yaw", _target_yaw))
	_is_working = bool(d.get("wk", false))
	_is_tool_working = bool(d.get("twk", false))
	_dash_timer = float(d.get("dt", 0.0))
	_hop_timer = maxf(_hop_timer, float(d.get("ht", 0.0)))
	_wave_timer = maxf(_wave_timer, float(d.get("wt", 0.0)))
	carried_task = resolved_carried


func _empty_control_frame() -> Dictionary:
	return {
		"up": 0.0,
		"down": 0.0,
		"left": 0.0,
		"right": 0.0,
		"interact_held": false,
		"action_held": false,
		"interact_just": false,
		"action_just": false,
		"pass_just": false,
		"dash_just": false,
		"emote_just": false,
	}


func _read_control_frame() -> Dictionary:
	var net := _net()
	if net != null and net.is_host_connected() and player_id == 2:
		var remote_inp: Dictionary = net.consume_remote_p2_input()
		tpp_control_mode = bool(remote_inp.get("tpp_mode", tpp_control_mode))
		return remote_inp
	if net != null and bool(net.get("local_input_blocked")):
		return _empty_control_frame()
	var p := "p%d" % player_id
	return {
		"up": Input.get_action_strength(p + "_up"),
		"down": Input.get_action_strength(p + "_down"),
		"left": Input.get_action_strength(p + "_left"),
		"right": Input.get_action_strength(p + "_right"),
		"interact_held": Input.is_action_pressed(p + "_interact"),
		"action_held": Input.is_action_pressed(p + "_action"),
		"interact_just": Input.is_action_just_pressed(p + "_interact"),
		"action_just": Input.is_action_just_pressed(p + "_action"),
		"pass_just": Input.is_action_just_pressed(p + "_pass"),
		"dash_just": Input.is_action_just_pressed(p + "_dash"),
		"emote_just": Input.is_action_just_pressed(p + "_emote"),
	}


func _capture_and_send_client_p2_input(delta: float, net: Node) -> void:
	if not net.is_client_connected():
		return
	if active_minigame_task != null or bool(net.get("local_input_blocked")):
		net.send_client_input_state(delta, 0.0, 0.0, 0.0, 0.0, false, false, tpp_control_mode)
		return
	var up := maxf(Input.get_action_strength("p1_up"), Input.get_action_strength("p2_up"))
	var down := maxf(Input.get_action_strength("p1_down"), Input.get_action_strength("p2_down"))
	var left := maxf(Input.get_action_strength("p1_left"), Input.get_action_strength("p2_left"))
	var right := maxf(Input.get_action_strength("p1_right"), Input.get_action_strength("p2_right"))
	var interact_held := Input.is_action_pressed("p1_interact") or Input.is_action_pressed("p2_interact")
	var action_held := Input.is_action_pressed("p1_action") or Input.is_action_pressed("p2_action")
	net.send_client_input_state(delta, up, down, left, right, interact_held, action_held, tpp_control_mode)
	for act in ["interact", "action", "pass", "dash", "emote"]:
		if Input.is_action_just_pressed("p1_" + act) or Input.is_action_just_pressed("p2_" + act):
			net.send_client_input_tap(act)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_idle_phase += delta * 2.8
	var gm := _gm()
	if gm == null or gm.state != gm.State.PLAYING:
		velocity = Vector3.ZERO
		_animate_character(delta)
		return

	var net := _net()
	if net != null and net.is_client():
		if active_minigame_task != null and (not is_instance_valid(active_minigame_task) or active_minigame_task.is_queued_for_deletion()):
			active_minigame_task = null
		if player_id == 2:
			_capture_and_send_client_p2_input(delta, net)
		if _net_has_state:
			global_position = global_position.lerp(_net_target_pos, clampf(delta * 20.0, 0.0, 1.0))
			global_position.y = 0.0
		if _hop_timer > 0.0:
			_hop_timer = maxf(0.0, _hop_timer - delta)
		if _dash_timer > 0.0:
			_dash_timer = maxf(0.0, _dash_timer - delta)
		if _wave_timer > 0.0:
			_wave_timer = maxf(0.0, _wave_timer - delta)
		var client_moving := velocity.length_squared() > 0.1
		if client_moving:
			_walk_phase += delta * (20.0 if _dash_timer > 0.0 else 14.0)
		else:
			_walk_phase = 0.0
		if _is_working:
			_work_phase += delta * 16.0
		else:
			_work_phase = 0.0
		var client_bank := 0.0
		if _visual_root != null:
			if client_moving:
				client_bank = clampf(angle_difference(_visual_root.rotation.y, _target_yaw) * 0.16, -0.14, 0.14)
			_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, _target_yaw, clampf(delta * 16.0, 0.0, 1.0))
		_turn_lean = lerpf(_turn_lean, client_bank, clampf(delta * 10.0, 0.0, 1.0))
		_animate_character(delta)
		_update_prompts()
		return

	# While solving an Among Us-style mini-game on this player's split-screen side:
	if active_minigame_task != null:
		if not is_instance_valid(active_minigame_task) or active_minigame_task.is_queued_for_deletion():
			active_minigame_task = null
		else:
			velocity = Vector3.ZERO
			_walk_phase = 0.0
			_is_working = true
			_is_tool_working = false
			_work_phase += delta * 14.0
			_animate_character(delta)
			_update_prompts()
			return

	var inp := _read_control_frame()

	if _dash_cooldown > 0.0:
		_dash_cooldown = maxf(0.0, _dash_cooldown - delta)
	if _dash_timer > 0.0:
		_dash_timer = maxf(0.0, _dash_timer - delta)
	if _emote_cooldown > 0.0:
		_emote_cooldown = maxf(0.0, _emote_cooldown - delta)
	if _wave_timer > 0.0:
		_wave_timer = maxf(0.0, _wave_timer - delta)

	if bool(inp["emote_just"]) and _emote_cooldown <= 0.0:
		_perform_emote()

	if bool(inp["dash_just"]) and _dash_cooldown <= 0.0:
		_dash_timer = 0.22
		_dash_cooldown = 1.35
		var sfx := _sfx()
		if sfx != null:
			sfx.play_dash()

	var speed := move_speed * (0.88 if carried_task != null else 1.0)
	if _dash_timer > 0.0:
		speed *= 2.15

	var target_bank := 0.0
	if tpp_control_mode:
		var turn_input := float(inp["left"]) - float(inp["right"])
		var move_input := float(inp["up"]) - float(inp["down"])
		if absf(turn_input) > 0.01:
			_target_yaw = wrapf(_target_yaw + turn_input * turn_speed * delta, -PI, PI)
			target_bank = clampf(turn_input * 0.14, -0.14, 0.14)
		var forward := Vector3(sin(_target_yaw), 0.0, cos(_target_yaw))
		if _dash_timer > 0.0 and absf(move_input) < 0.05:
			move_input = 1.0
		var move_scale := 0.72 if move_input < 0.0 else 1.0
		velocity = forward * (move_input * speed * move_scale)
		move_and_slide()
		global_position.y = 0.0
		if absf(move_input) > 0.05:
			_walk_phase += delta * (20.0 if _dash_timer > 0.0 else 14.0)
		elif absf(turn_input) > 0.05:
			_walk_phase += delta * 8.0
		else:
			_walk_phase = 0.0
	else:
		var input_vec := Vector2(
			float(inp["right"]) - float(inp["left"]),
			float(inp["down"]) - float(inp["up"])
		)
		if input_vec.length() > 1.0:
			input_vec = input_vec.normalized()
		if _dash_timer > 0.0 and input_vec.length_squared() < 0.01:
			input_vec = Vector2(sin(_target_yaw), cos(_target_yaw))
		velocity = Vector3(input_vec.x * speed, 0.0, input_vec.y * speed)
		move_and_slide()
		global_position.y = 0.0
		if input_vec.length_squared() > 0.01:
			_target_yaw = atan2(input_vec.x, input_vec.y)
			if _visual_root != null:
				target_bank = clampf(angle_difference(_visual_root.rotation.y, _target_yaw) * 0.16, -0.14, 0.14)
			_walk_phase += delta * (20.0 if _dash_timer > 0.0 else 14.0)
		else:
			_walk_phase = 0.0
	_turn_lean = lerpf(_turn_lean, target_bank, clampf(delta * 10.0, 0.0, 1.0))

	if _hop_timer > 0.0:
		_hop_timer = maxf(0.0, _hop_timer - delta)

	_is_working = false
	_is_tool_working = false
	_handle_interactions(inp)

	if _is_working:
		_work_phase += delta * 16.0
	else:
		_work_phase = 0.0

	if _visual_root != null:
		_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, _target_yaw, clampf(delta * 16.0, 0.0, 1.0))

	_animate_character(delta)
	_update_prompts()


func set_tpp_mode(enabled: bool) -> void:
	tpp_control_mode = enabled
	var px_sz := 0.0098 if enabled else 0.011
	if _tag_label != null:
		_tag_label.pixel_size = px_sz
	if _hint_label != null:
		_hint_label.pixel_size = px_sz


func get_facing_yaw() -> float:
	return _target_yaw


func get_forward_dir() -> Vector3:
	return Vector3(sin(_target_yaw), 0.0, cos(_target_yaw))


func reset_state(spawn_pos: Vector3) -> void:
	global_position = spawn_pos
	_net_target_pos = spawn_pos
	_net_has_state = false
	velocity = Vector3.ZERO
	carried_task = null
	active_minigame_task = null
	_walk_phase = 0.0
	_work_phase = 0.0
	_target_yaw = PI
	_is_working = false
	_is_tool_working = false
	_hop_timer = 0.0
	_dash_timer = 0.0
	_dash_cooldown = 0.0
	_turn_lean = 0.0
	_emote_cooldown = 0.0
	_wave_timer = 0.0
	if _visual_root != null:
		_visual_root.rotation = Vector3(0.0, PI, 0.0)
		_visual_root.scale = Vector3.ONE
	refresh_name_tag()
	_animate_character(0.016)
	_update_prompts()


func trigger_hop() -> void:
	_hop_timer = 0.22


func _perform_emote() -> void:
	var item: Dictionary = EMOTES[_emote_idx % EMOTES.size()]
	_emote_idx += 1
	_emote_cooldown = 0.9
	_wave_timer = 0.72
	trigger_hop()
	var sfx := _sfx()
	if sfx != null:
		sfx.play_step_hit()
	var gm := _gm()
	if gm != null:
		var msg := str(item["msg"])
		var col: Color = item["col"]
		gm.request_feedback(global_position + Vector3(0.0, 2.55, 0.0), "%s: %s" % [gm.get_player_name(player_id), msg], col)
		gm.notify_player_emote(global_position, player_id, msg)


func set_minigame_lock(task: CampusTask) -> void:
	active_minigame_task = task


func _handle_interactions(inp: Dictionary) -> void:
	if bool(inp["pass_just"]):
		if carried_task != null and is_instance_valid(carried_task):
			if partner != null and is_instance_valid(partner) and partner.carried_task == null:
				if _flat_dist(global_position, partner.global_position) <= TOSS_RANGE:
					if carried_task.pass_to_partner(self, partner):
						trigger_hop()
						partner.trigger_hop()
						return
		elif carried_task == null and partner != null and is_instance_valid(partner):
			if partner.carried_task != null and is_instance_valid(partner.carried_task):
				if _flat_dist(global_position, partner.global_position) <= TOSS_RANGE:
					if partner.carried_task.pass_to_partner(partner, self):
						trigger_hop()
						partner.trigger_hop()
						return

	if bool(inp["interact_just"]):
		var seq_task := _find_nearest_sequence()
		if seq_task != null:
			var p_in := partner != null and is_instance_valid(partner) and _flat_dist(partner.global_position, seq_task.global_position) <= seq_task.interact_radius + 0.8
			seq_task.submit_sequence_key(player_id, "interact", p_in)
			trigger_hop()
			return

		if carried_task != null and is_instance_valid(carried_task):
			if partner != null and is_instance_valid(partner) and partner.carried_task == null:
				if _flat_dist(global_position, partner.global_position) <= 3.0:
					if carried_task.pass_to_partner(self, partner):
						trigger_hop()
						partner.trigger_hop()
						return

		if carried_task == null and partner != null and is_instance_valid(partner):
			if partner.carried_task != null and is_instance_valid(partner.carried_task):
				if _flat_dist(global_position, partner.global_position) <= 3.0:
					if partner.carried_task.pass_to_partner(partner, self):
						trigger_hop()
						partner.trigger_hop()
						return

		if carried_task != null and is_instance_valid(carried_task):
			if _flat_dist(global_position, carried_task.global_position) <= carried_task.interact_radius:
				if carried_task.complete_delivery(self):
					trigger_hop()
				return

		if carried_task == null:
			var mg := _find_nearest_minigame()
			if mg != null:
				var gm := _gm()
				if gm != null and mg.can_start_minigame(player_id):
					gm.request_minigame(self, mg)
					return

			var pickup := _find_nearest_pickup()
			if pickup != null:
				if pickup.try_pickup(self):
					trigger_hop()
				return

	if bool(inp["action_just"]):
		var seq_task_a := _find_nearest_sequence()
		if seq_task_a != null:
			var p_in_a := partner != null and is_instance_valid(partner) and _flat_dist(partner.global_position, seq_task_a.global_position) <= seq_task_a.interact_radius + 0.8
			seq_task_a.submit_sequence_key(player_id, "action", p_in_a)
			trigger_hop()
			return

	if bool(inp["action_held"]) and carried_task == null:
		var tool_task := _find_nearest_action_hold()
		if tool_task != null:
			tool_task.register_action_helper(player_id)
			_is_working = true
			_is_tool_working = true
			return

	if bool(inp["interact_held"]) and carried_task == null:
		var best_hold := _find_nearest_hold()
		if best_hold != null:
			best_hold.register_helper(player_id)
			_is_working = true
			return

		var best_prep := _find_nearest_prep()
		if best_prep != null:
			best_prep.register_prep_helper(self)
			_is_working = true
			return

		var switch_hit := _find_nearest_switch()
		if not switch_hit.is_empty():
			var sw_task: CampusTask = switch_hit["task"]
			var st_idx: int = switch_hit["station"]
			sw_task.register_switch_helper(player_id, st_idx)
			_is_working = true


func _find_nearest_minigame() -> CampusTask:
	var gm := _gm()
	if gm == null:
		return null
	var best: CampusTask = null
	var best_d := INF
	for item in gm.active_tasks:
		if not is_instance_valid(item):
			continue
		var t := item as CampusTask
		if t == null or t.mode != CampusTask.Mode.MINIGAME:
			continue
		if not t.can_start_minigame(player_id):
			continue
		var d := _flat_dist(global_position, t.global_position)
		if d <= t.interact_radius and d < best_d:
			best_d = d
			best = t
	return best


func _find_nearest_pickup() -> CampusTask:
	var gm := _gm()
	if gm == null:
		return null
	var best: CampusTask = null
	var best_d := INF
	for item in gm.active_tasks:
		if not is_instance_valid(item):
			continue
		var t := item as CampusTask
		if t == null or t.is_carried:
			continue
		if t.mode != CampusTask.Mode.DELIVERY and t.mode != CampusTask.Mode.COOP_RELAY and not (t.mode == CampusTask.Mode.COOP_OVERCOOKED_CHAIN and t.is_prepped):
			continue
		var d := _flat_dist(global_position, t.global_position)
		if d <= t.interact_radius and d < best_d:
			best_d = d
			best = t
	return best


func _find_nearest_hold() -> CampusTask:
	var gm := _gm()
	if gm == null:
		return null
	var best: CampusTask = null
	var best_d := INF
	for item in gm.active_tasks:
		if not is_instance_valid(item):
			continue
		var t := item as CampusTask
		if t == null:
			continue
		if t.mode != CampusTask.Mode.HOLD and t.mode != CampusTask.Mode.COOP_DUAL_HOLD and t.mode != CampusTask.Mode.MULTI_TOOL_CRISIS and t.mode != CampusTask.Mode.COOP_DUAL_ROLE:
			continue
		var d := _flat_dist(global_position, t.global_position)
		if d <= t.interact_radius and d < best_d:
			best_d = d
			best = t
	return best


func _find_nearest_action_hold() -> CampusTask:
	var gm := _gm()
	if gm == null:
		return null
	var best: CampusTask = null
	var best_d := INF
	for item in gm.active_tasks:
		if not is_instance_valid(item):
			continue
		var t := item as CampusTask
		if t == null:
			continue
		if t.mode != CampusTask.Mode.MULTI_TOOL_CRISIS and t.mode != CampusTask.Mode.COOP_DUAL_ROLE:
			continue
		var d := _flat_dist(global_position, t.global_position)
		if d <= t.interact_radius and d < best_d:
			best_d = d
			best = t
	return best


func _find_nearest_sequence() -> CampusTask:
	var gm := _gm()
	if gm == null:
		return null
	var best: CampusTask = null
	var best_d := INF
	for item in gm.active_tasks:
		if not is_instance_valid(item):
			continue
		var t := item as CampusTask
		if t == null or t.mode != CampusTask.Mode.COOP_KEY_SEQUENCE:
			continue
		var d := _flat_dist(global_position, t.global_position)
		if d <= t.interact_radius and d < best_d:
			best_d = d
			best = t
	return best


func _find_nearest_prep() -> CampusTask:
	var gm := _gm()
	if gm == null:
		return null
	var best: CampusTask = null
	var best_d := INF
	for item in gm.active_tasks:
		if not is_instance_valid(item):
			continue
		var t := item as CampusTask
		if t == null or t.mode != CampusTask.Mode.COOP_OVERCOOKED_CHAIN or t.is_prepped or t.is_carried:
			continue
		var d := _flat_dist(global_position, t.global_position)
		if d <= t.interact_radius and d < best_d:
			best_d = d
			best = t
	return best


func _find_nearest_switch() -> Dictionary:
	var gm := _gm()
	if gm == null:
		return {}
	var best_task: CampusTask = null
	var best_station := 0
	var best_d := INF
	for item in gm.active_tasks:
		if not is_instance_valid(item):
			continue
		var t := item as CampusTask
		if t == null or t.mode != CampusTask.Mode.COOP_DUAL_SWITCH:
			continue
		var d_a := _flat_dist(global_position, t.global_position)
		if d_a <= t.interact_radius and d_a < best_d:
			best_d = d_a
			best_task = t
			best_station = 0
		var d_b := _flat_dist(global_position, t.secondary_pos)
		if d_b <= t.interact_radius and d_b < best_d:
			best_d = d_b
			best_task = t
			best_station = 1
	if best_task != null:
		return {"task": best_task, "station": best_station}
	return {}


func _flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _animate_character(delta: float) -> void:
	if _visual_root == null:
		return
	var moving := velocity.length_squared() > 0.1
	var hop_ratio := sin((_hop_timer / 0.22) * PI) if _hop_timer > 0.0 else 0.0
	var hop_offset := hop_ratio * 0.30
	var breath := sin(_idle_phase + float(player_id) * 1.4) * 0.018
	_visual_root.position.y = (absf(sin(_walk_phase)) * 0.085 if moving else breath) + hop_offset

	# Gentle forward lean while running/dashing + turning bank lean + squash-stretch on hop
	var target_lean := (0.20 if _dash_timer > 0.0 else 0.10) if moving else 0.0
	_visual_root.rotation.x = lerpf(_visual_root.rotation.x, target_lean, clampf(delta * 12.0, 0.0, 1.0))
	_visual_root.rotation.z = _turn_lean
	var stretch := 1.0 + hop_ratio * 0.12
	var squash := 1.0 / sqrt(stretch)
	_visual_root.scale = Vector3(squash, stretch, squash)

	# Natural periodic eye blink
	if _blink_close_timer > 0.0:
		_blink_close_timer = maxf(0.0, _blink_close_timer - delta)
	else:
		_blink_timer -= delta
		if _blink_timer <= 0.0:
			_blink_close_timer = 0.13
			_blink_timer = 2.6 + fmod(absf(_idle_phase * 1.37 + float(player_id) * 0.9), 2.4)
	var target_eye_y := 0.14 if _blink_close_timer > 0.0 else 1.0
	if _eye_l != null:
		_eye_l.scale.y = lerpf(_eye_l.scale.y, target_eye_y, clampf(delta * 32.0, 0.0, 1.0))
	if _eye_r != null:
		_eye_r.scale.y = lerpf(_eye_r.scale.y, target_eye_y, clampf(delta * 32.0, 0.0, 1.0))

	if _head_group != null:
		_head_group.rotation.z = sin(_idle_phase * 0.7) * 0.04 if not moving else sin(_walk_phase) * 0.05

	var stride := sin(_walk_phase) * 0.19 if moving else 0.0
	if _foot_l != null:
		_foot_l.position.z = stride
		_foot_l.position.y = 0.16 + maxf(0.0, cos(_walk_phase) * 0.06 if moving else 0.0)
	if _foot_r != null:
		_foot_r.position.z = -stride
		_foot_r.position.y = 0.16 + maxf(0.0, -cos(_walk_phase) * 0.06 if moving else 0.0)

	if _dust_puff != null:
		_dust_puff.visible = moving
		if moving:
			var s := 0.72 + 0.45 * absf(sin(_walk_phase * 2.0))
			_dust_puff.scale = Vector3(s, s, s)

	if _dash_ring != null:
		_dash_ring.visible = _dash_timer > 0.0

	if _tool_prop != null:
		_tool_prop.visible = _is_tool_working

	if _arm_l == null or _arm_r == null:
		return

	if carried_task != null and is_instance_valid(carried_task):
		_arm_l.rotation_degrees.x = -78.0
		_arm_r.rotation_degrees.x = -78.0
		_arm_r.rotation_degrees.z = 0.0
		if _carried_visual != null:
			_carried_visual.visible = true
		if _carried_parcel != null:
			PlayerBuilder._set_mesh_color(_carried_parcel, carried_task.get_accent_color(), true)
	elif _is_working:
		if _carried_visual != null:
			_carried_visual.visible = false
		_arm_l.rotation_degrees.x = -55.0 + sin(_work_phase) * 24.0
		_arm_r.rotation_degrees.x = -55.0 - sin(_work_phase) * 24.0
		_arm_r.rotation_degrees.z = 0.0
	else:
		if _carried_visual != null:
			_carried_visual.visible = false
		var swing := sin(_walk_phase) * 36.0 if moving else sin(_idle_phase) * 3.0
		_arm_l.rotation_degrees.x = swing
		if _wave_timer > 0.0:
			_arm_r.rotation_degrees.x = -148.0
			_arm_r.rotation_degrees.z = sin(_idle_phase * 9.0) * 24.0
		else:
			_arm_r.rotation_degrees.x = -swing
			_arm_r.rotation_degrees.z = 0.0


func _update_prompts() -> void:
	if _hint_label == null:
		return
	_hint_label.visible = false
	if partner == null or not is_instance_valid(partner):
		return
	var dist := _flat_dist(global_position, partner.global_position)
	if dist > TOSS_RANGE:
		return

	var gm := _gm()
	if gm == null:
		return
	var net := _net()
	var toss_key := "[Q]" if player_id == 1 else ("[Q/.]" if (net != null and net.is_client()) else "[.]")
	var p_name: String = gm.get_player_name(partner.player_id)
	if carried_task != null and is_instance_valid(carried_task) and partner.carried_task == null:
		_hint_label.text = "TOSS TO %s %s" % [p_name, toss_key]
		_hint_label.visible = true
	elif carried_task == null and partner.carried_task != null and is_instance_valid(partner.carried_task):
		_hint_label.text = "CATCH %s" % toss_key
		_hint_label.visible = true
