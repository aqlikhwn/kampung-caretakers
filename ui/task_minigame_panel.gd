class_name TaskMinigamePanel
extends Control

@export_range(1, 2) var player_id: int = 1

var active_player: Node = null
var active_task: Node = null
var minigame_kind: String = ""

var _anim_time: float = 0.0
var _feedback_msg: String = ""
var _feedback_col: Color = Color("#4ade80")
var _feedback_timer: float = 0.0
var _shake_timer: float = 0.0
var _done_delay: float = 0.0
var _solved: bool = false
var _open_guard_frames: int = 0

# Shared step progress
var _step: int = 0
var _goal: int = 4

# 1. valve_shut
const VALVE_SEQ := ["up", "right", "down", "left"]
var _valve_angle: float = 0.0
var _valve_target_angle: float = 0.0

# 2. mat_align
var _mat_angles: Array[float] = []
var _mat_locked: Array[bool] = []
var _mat_idx: int = 0

# 3. litter_sort
const LITTER_ITEMS := [
	{"name": "Plastic Bottle", "bin": 0, "col": Color("#38bdf8")},
	{"name": "Banana Peel", "bin": 1, "col": Color("#facc15")},
	{"name": "Soda Can", "bin": 0, "col": Color("#f43f5e")},
	{"name": "Food Wrapper", "bin": 1, "col": Color("#fb923c")},
	{"name": "Glass Jar", "bin": 0, "col": Color("#a7f3d0")},
	{"name": "Leftover Scraps", "bin": 1, "col": Color("#a3e635")},
]
var _litter_queue: Array[Dictionary] = []

# 4. sweep_leaves
var _leaf_grid: Array[bool] = []
var _broom_pos: Vector2i = Vector2i(1, 1)

# 5. timing_meter
var _needle_pos: float = 0.0
var _needle_dir: float = 1.0
var _zone_center: float = 0.5
var _zone_half_w: float = 0.14

# 6. fire_douse
var _fires_alive: Array[bool] = []
var _nozzle_idx: int = 1
var _splash_timer: float = 0.0
var _splash_idx: int = 1

# 7. wire_connect
const WIRE_COLORS: Array[Color] = [Color("#facc15"), Color("#22c55e"), Color("#38bdf8"), Color("#f43f5e")]
const WIRE_NAMES: Array[String] = ["GOLD", "GREEN", "BLUE", "RED"]
var _wire_right_order: Array[int] = []
var _wire_connected: Array[bool] = []
var _wire_left_idx: int = 0
var _wire_cursor: int = 0

# 8. weigh_scale
const SCALE_PRODUCE: Array[String] = ["Mangoes", "Rice Bag", "Oranges", "Bananas", "Rambutan"]
var _scale_target: int = 5
var _scale_current: int = 2
var _scale_tilt: float = 0.0
var _scale_item_name: String = "Mangoes"

# 9. pack_sedekah
const SEDEKAH_ITEMS: Array[Dictionary] = [
	{"dir": "up", "name": "Rice", "col": Color("#f8fafc")},
	{"dir": "right", "name": "Dates", "col": Color("#d97706")},
	{"dir": "down", "name": "Oil", "col": Color("#facc15")},
	{"dir": "left", "name": "Tea", "col": Color("#22c55e")},
]
var _sedekah_order: Array[int] = []
var _sedekah_packed: Array[int] = []

# 10. scrub_graffiti
var _graffiti_hp: Array[int] = []
var _sponge_idx: int = 1
var _foam_timer: float = 0.0
var _foam_idx: int = 1

# 11. moral_choice (Narrative Agency)
const MORAL_SCENARIOS := {
	"advise_queue_cutter": {
		"speaker": "Impatient Villager",
		"quote": "\"Out of my way! I don't have time to wait in this queue!\"",
		"options": [
			{
				"style": "hikmah",
				"tag": "HIKMAH",
				"label": "Speak gently & remind of patience (adab)",
				"effect": "+16% Harm | +175 pts",
				"harm": 16.0,
				"score": 175,
				"col": Color("#4ade80"),
				"reply": "Astaghfirullah... thank you for reminding me kindly!",
				"banner": "HIKMAH WINS HEARTS!",
			},
			{
				"style": "example",
				"tag": "LEAD BY EXAMPLE",
				"label": "Offer your spot & carry their heavy bag",
				"effect": "+13% Harm | +230 pts",
				"harm": 13.0,
				"score": 230,
				"col": Color("#38bdf8"),
				"reply": "So generous! Let me wait my turn & help too!",
				"banner": "INSPIRED BY KINDNESS!",
			},
			{
				"style": "firm",
				"tag": "FIRM REMINDER",
				"label": "Firmly ask them to respect the queue",
				"effect": "+9% Harm | +195 pts",
				"harm": 9.0,
				"score": 195,
				"col": Color("#facc15"),
				"reply": "Alright, alright... I will line up properly.",
				"banner": "ORDER RESTORED!",
			},
		],
	},
	"counsel_wasteful_youth": {
		"speaker": "Wasteful Villager",
		"quote": "\"So much leftover food! I'll just dump it all in the bin.\"",
		"options": [
			{
				"style": "hikmah",
				"tag": "HIKMAH",
				"label": "Gently remind that food is a shared blessing",
				"effect": "+16% Harm | +175 pts",
				"harm": 16.0,
				"score": 175,
				"col": Color("#4ade80"),
				"reply": "Alhamdulillah, good reminder — I won't waste it!",
				"banner": "WISDOM TOUCHED HEART!",
			},
			{
				"style": "example",
				"tag": "LEAD BY EXAMPLE",
				"label": "Pack it together now to share with elders",
				"effect": "+13% Harm | +230 pts",
				"harm": 13.0,
				"score": 230,
				"col": Color("#38bdf8"),
				"reply": "Great idea! Let's deliver warm packs together!",
				"banner": "GOTONG-ROYONG SPIRIT!",
			},
			{
				"style": "firm",
				"tag": "FIRM REMINDER",
				"label": "Firmly stop the dumping & point to compost",
				"effect": "+9% Harm | +195 pts",
				"harm": 9.0,
				"score": 195,
				"col": Color("#facc15"),
				"reply": "Okay, okay — I'll separate it into compost.",
				"banner": "WASTE PREVENTED!",
			},
		],
	},
	"default": {
		"speaker": "Kampung Neighbour",
		"quote": "\"Why bother with rules? Nobody is watching right now!\"",
		"options": [
			{
				"style": "hikmah",
				"tag": "HIKMAH",
				"label": "Advise with warmth & mutual respect",
				"effect": "+16% Harm | +175 pts",
				"harm": 16.0,
				"score": 175,
				"col": Color("#4ade80"),
				"reply": "Thank you for caring about our kampung!",
				"banner": "HIKMAH PREVAILS!",
			},
			{
				"style": "example",
				"tag": "LEAD BY EXAMPLE",
				"label": "Pitch in and fix the problem side-by-side",
				"effect": "+13% Harm | +230 pts",
				"harm": 13.0,
				"score": 230,
				"col": Color("#38bdf8"),
				"reply": "Seeing you help inspired me too!",
				"banner": "SHARED EXAMPLE!",
			},
			{
				"style": "firm",
				"tag": "FIRM REMINDER",
				"label": "Give a clear, firm kampung reminder",
				"effect": "+9% Harm | +195 pts",
				"harm": 9.0,
				"score": 195,
				"col": Color("#facc15"),
				"reply": "Understood — I will do better.",
				"banner": "PEACE KEPT!",
			},
		],
	},
}
var _moral_idx: int = 0
var _moral_scenario: Dictionary = {}
var _moral_chosen: int = -1
var _pending_moral_result: Dictionary = {}
var _last_synced_step: int = -1

var _rng := RandomNumberGenerator.new()


func _is_online_client_p2() -> bool:
	return player_id == 2 and NetworkManager.is_client()


func _act_just_pressed(p: String, suffix: String) -> bool:
	if _is_online_client_p2():
		return Input.is_action_just_pressed("p1_" + suffix) or Input.is_action_just_pressed("p2_" + suffix)
	return Input.is_action_just_pressed(p + "_" + suffix)


func _act_strength(p: String, suffix: String) -> float:
	if _is_online_client_p2():
		return maxf(Input.get_action_strength("p1_" + suffix), Input.get_action_strength("p2_" + suffix))
	return Input.get_action_strength(p + "_" + suffix)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_rng.randomize()


func is_open() -> bool:
	return visible and active_task != null


func open_for(player: Node, task: Node) -> void:
	if player == null or task == null or not is_instance_valid(task):
		return
	active_player = player
	active_task = task
	minigame_kind = str(task.get("minigame_kind"))
	if minigame_kind.is_empty():
		minigame_kind = "timing_meter"

	_solved = false
	_done_delay = 0.0
	_open_guard_frames = 2
	_feedback_msg = ""
	_feedback_timer = 0.0
	_shake_timer = 0.0
	_step = 0
	_pending_moral_result.clear()
	_last_synced_step = -1

	match minigame_kind:
		"valve_shut":
			_goal = 6
			_valve_angle = 0.0
			_valve_target_angle = 0.0
		"mat_align":
			_goal = 3
			_mat_idx = 0
			_mat_angles = [
				_rng.randf_range(26.0, 44.0) * (1.0 if _rng.randf() < 0.5 else -1.0),
				_rng.randf_range(24.0, 42.0) * (1.0 if _rng.randf() < 0.5 else -1.0),
				_rng.randf_range(28.0, 46.0) * (1.0 if _rng.randf() < 0.5 else -1.0),
			]
			_mat_locked = [false, false, false]
		"litter_sort":
			_goal = 4
			_litter_queue.clear()
			var shuffled := LITTER_ITEMS.duplicate()
			shuffled.shuffle()
			for i in _goal:
				_litter_queue.append(shuffled[i % shuffled.size()])
		"sweep_leaves":
			_goal = 5
			_leaf_grid = [false, false, false, false, false, false, false, false, false]
			var slots := [0, 1, 2, 3, 4, 5, 6, 7, 8]
			slots.shuffle()
			for i in _goal:
				_leaf_grid[slots[i]] = true
			_broom_pos = Vector2i(1, 1)
		"fire_douse":
			_goal = 4
			_fires_alive = [true, true, true, true]
			_nozzle_idx = 1
			_splash_timer = 0.0
		"wire_connect":
			_goal = 4
			_wire_left_idx = 0
			_wire_cursor = 0
			_wire_connected = [false, false, false, false]
			_wire_right_order = [0, 1, 2, 3]
			_wire_right_order.shuffle()
			if _wire_right_order == [0, 1, 2, 3]:
				var tmp_w: int = _wire_right_order[0]
				_wire_right_order[0] = _wire_right_order[2]
				_wire_right_order[2] = tmp_w
		"weigh_scale":
			_goal = 3
			_roll_scale_round()
		"pack_sedekah":
			_goal = 4
			_sedekah_order = [0, 1, 2, 3]
			_sedekah_order.shuffle()
			_sedekah_packed.clear()
		"scrub_graffiti":
			_goal = 9
			_graffiti_hp = [3, 3, 3]
			_sponge_idx = 1
			_foam_timer = 0.0
			_foam_idx = 1
		"moral_choice":
			_goal = 1
			_moral_idx = 0
			_moral_chosen = -1
			var tid := str(active_task.get("task_id"))
			_moral_scenario = MORAL_SCENARIOS.get(tid, MORAL_SCENARIOS["default"])
		_:
			_goal = 3
			_needle_pos = 0.12
			_needle_dir = 1.0
			_zone_center = _rng.randf_range(0.32, 0.72)
			_zone_half_w = 0.14

	if active_player.has_method("set_minigame_lock"):
		active_player.call("set_minigame_lock", active_task)
	if active_task.has_method("set_minigame_user"):
		active_task.call("set_minigame_user", player_id)

	visible = true
	queue_redraw()


func close_panel() -> void:
	if active_player != null and is_instance_valid(active_player) and active_player.has_method("set_minigame_lock"):
		active_player.call("set_minigame_lock", null)
	if active_task != null and is_instance_valid(active_task) and active_task.has_method("clear_minigame_user"):
		active_task.call("clear_minigame_user", player_id)
	active_player = null
	active_task = null
	visible = false
	_solved = false
	_pending_moral_result.clear()
	_last_synced_step = -1
	queue_redraw()


func _process(delta: float) -> void:
	if not visible:
		return
	if get_tree().paused or GameManager.state != GameManager.State.PLAYING:
		return
	if active_task == null or not is_instance_valid(active_task) or active_task.is_queued_for_deletion() or bool(active_task.get("_completed")):
		if not _solved:
			close_panel()
			return

	_anim_time += delta
	if _feedback_timer > 0.0:
		_feedback_timer = maxf(0.0, _feedback_timer - delta)
	if _shake_timer > 0.0:
		_shake_timer = maxf(0.0, _shake_timer - delta)
	if _splash_timer > 0.0:
		_splash_timer = maxf(0.0, _splash_timer - delta)
	if _foam_timer > 0.0:
		_foam_timer = maxf(0.0, _foam_timer - delta)

	if _solved:
		if minigame_kind == "valve_shut":
			_valve_angle = lerpf(_valve_angle, _valve_target_angle, clampf(delta * 16.0, 0.0, 1.0))
		elif minigame_kind == "weigh_scale":
			_scale_tilt = lerpf(_scale_tilt, 0.0, clampf(delta * 12.0, 0.0, 1.0))
		_done_delay -= delta
		if _done_delay <= 0.0:
			var t_done := active_task
			var p_done := active_player
			var is_client_p2 := _is_online_client_p2()
			var done_net_id: int = int(t_done.get("net_id")) if (t_done != null and is_instance_valid(t_done)) else 0
			var moral_copy := _pending_moral_result.duplicate()
			close_panel()
			if is_client_p2:
				if done_net_id > 0:
					NetworkManager.send_client_minigame_complete(
						done_net_id,
						str(moral_copy.get("style", "")),
						float(moral_copy.get("harm", 14.0)),
						int(moral_copy.get("score", 185)),
						str(moral_copy.get("reply", ""))
					)
			elif t_done != null and is_instance_valid(t_done) and t_done.has_method("complete_minigame"):
				t_done.call("complete_minigame", player_id)
			if p_done != null and is_instance_valid(p_done) and p_done.has_method("trigger_hop"):
				p_done.call("trigger_hop")
		queue_redraw()
		return

	if _open_guard_frames > 0:
		_open_guard_frames -= 1
		queue_redraw()
		return

	var p := "p%d" % player_id
	# Cancel / exit mini-game anytime with Dash or Pass key
	if _act_just_pressed(p, "dash") or _act_just_pressed(p, "pass"):
		var cancel_net_id: int = int(active_task.get("net_id")) if (active_task != null and is_instance_valid(active_task)) else 0
		var is_client_p2_cancel := _is_online_client_p2()
		close_panel()
		if is_client_p2_cancel and cancel_net_id > 0:
			NetworkManager.send_client_minigame_cancel(cancel_net_id)
		return

	_update_minigame(delta, p)
	_sync_task_progress()
	queue_redraw()


func _update_minigame(delta: float, p: String) -> void:
	match minigame_kind:
		"valve_shut":
			_valve_angle = lerpf(_valve_angle, _valve_target_angle, clampf(delta * 16.0, 0.0, 1.0))
			var expected: String = VALVE_SEQ[_step % VALVE_SEQ.size()]
			var pressed_dir := _get_just_pressed_dir(p)
			if not pressed_dir.is_empty():
				if pressed_dir == expected:
					_step += 1
					_valve_target_angle += PI * 0.5
					SfxManager.play_step_hit()
					if _step >= _goal:
						_mark_solved("WATER SAVED! ALHAMDULILLAH!")
					else:
						_set_feedback("Turning valve... (%d/%d)" % [_step, _goal], Color("#38bdf8"))
				else:
					_trigger_wrong("Follow the glowing arrow!")

		"mat_align":
			var dir_x := _act_strength(p, "right") - _act_strength(p, "left")
			if absf(dir_x) > 0.05 and _mat_idx < _mat_angles.size():
				_mat_angles[_mat_idx] = clampf(_mat_angles[_mat_idx] + dir_x * delta * 88.0, -52.0, 52.0)
			if _act_just_pressed(p, "interact") or _act_just_pressed(p, "action"):
				if _mat_idx < _mat_angles.size() and absf(_mat_angles[_mat_idx]) <= 7.5:
					_mat_angles[_mat_idx] = 0.0
					_mat_locked[_mat_idx] = true
					_step += 1
					_mat_idx += 1
					SfxManager.play_step_hit()
					if _step >= _goal:
						_mark_solved("SAF STRAIGHTENED!")
					else:
						_set_feedback("Mat %d aligned!" % _step, Color("#4ade80"))
				else:
					_trigger_wrong("Center the mat to the gold Qiblah line!")

		"litter_sort":
			var choice := -1
			if _act_just_pressed(p, "left"):
				choice = 0
			elif _act_just_pressed(p, "right"):
				choice = 1
			if choice != -1 and _step < _litter_queue.size():
				var cur_item: Dictionary = _litter_queue[_step]
				if choice == int(cur_item["bin"]):
					_step += 1
					SfxManager.play_step_hit()
					if _step >= _goal:
						_mark_solved("KAMPUNG CLEAN & GREEN!")
					else:
						_set_feedback("Sorted neatly! (%d/%d)" % [_step, _goal], Color("#4ade80"))
				else:
					var correct_name := "RECYCLE (Left)" if int(cur_item["bin"]) == 0 else "COMPOST/TRASH (Right)"
					_trigger_wrong("Put in %s!" % correct_name)

		"sweep_leaves":
			if _act_just_pressed(p, "left"):
				_broom_pos.x = maxi(0, _broom_pos.x - 1)
			elif _act_just_pressed(p, "right"):
				_broom_pos.x = mini(2, _broom_pos.x + 1)
			elif _act_just_pressed(p, "up"):
				_broom_pos.y = maxi(0, _broom_pos.y - 1)
			elif _act_just_pressed(p, "down"):
				_broom_pos.y = mini(2, _broom_pos.y + 1)
			if _act_just_pressed(p, "interact") or _act_just_pressed(p, "action"):
				var idx := _broom_pos.y * 3 + _broom_pos.x
				if _leaf_grid[idx]:
					_leaf_grid[idx] = false
					_step += 1
					SfxManager.play_step_hit()
					if _step >= _goal:
						_mark_solved("COURTYARD SPOTLESS!")
					else:
						_set_feedback("Swept! (%d/%d)" % [_step, _goal], Color("#4ade80"))
				else:
					_trigger_wrong("Move broom onto a leaf pile!")

		"fire_douse":
			if _act_just_pressed(p, "left"):
				_nozzle_idx = maxi(0, _nozzle_idx - 1)
			elif _act_just_pressed(p, "right"):
				_nozzle_idx = mini(3, _nozzle_idx + 1)
			if _act_just_pressed(p, "interact") or _act_just_pressed(p, "action"):
				_splash_timer = 0.24
				_splash_idx = _nozzle_idx
				if _fires_alive[_nozzle_idx]:
					_fires_alive[_nozzle_idx] = false
					_step += 1
					SfxManager.play_step_hit()
					if _step >= _goal:
						_mark_solved("FIRE OUT! AIR CLEAN!")
					else:
						_set_feedback("Flame doused! (%d/%d)" % [_step, _goal], Color("#38bdf8"))
				else:
					_trigger_wrong("Aim under a burning flame!")

		"wire_connect":
			if _act_just_pressed(p, "up"):
				_wire_cursor = (_wire_cursor + 3) % 4
			elif _act_just_pressed(p, "down"):
				_wire_cursor = (_wire_cursor + 1) % 4
			if _act_just_pressed(p, "interact") or _act_just_pressed(p, "action"):
				if _wire_left_idx < 4 and _wire_right_order[_wire_cursor] == _wire_left_idx:
					_wire_connected[_wire_left_idx] = true
					_step += 1
					_wire_left_idx += 1
					SfxManager.play_step_hit()
					if _step >= _goal:
						_mark_solved("LAMP LIT! PATH SAFE!")
					else:
						_set_feedback("Wire linked! (%d/%d)" % [_step, _goal], Color("#4ade80"))
				else:
					_trigger_wrong("Match the %s wire!" % WIRE_NAMES[mini(_wire_left_idx, 3)])

		"weigh_scale":
			var target_tilt := clampf(float(_scale_current - _scale_target) * 5.2, -24.0, 24.0)
			_scale_tilt = lerpf(_scale_tilt, target_tilt, clampf(delta * 12.0, 0.0, 1.0))
			if _act_just_pressed(p, "left"):
				if _scale_current > 1:
					_scale_current -= 1
					SfxManager.play_step_hit()
			elif _act_just_pressed(p, "right"):
				if _scale_current < 9:
					_scale_current += 1
					SfxManager.play_step_hit()
			if _act_just_pressed(p, "interact") or _act_just_pressed(p, "action"):
				if _scale_current == _scale_target:
					_step += 1
					SfxManager.play_step_hit()
					if _step >= _goal:
						_mark_solved("HONEST TRADE RESTORED!")
					else:
						_roll_scale_round()
						_set_feedback("Fair weight! (%d/%d)" % [_step, _goal], Color("#4ade80"))
				else:
					_trigger_wrong("Too heavy! Remove weight!" if _scale_current > _scale_target else "Too light! Add weight!")

		"pack_sedekah":
			var pressed_s := _get_just_pressed_dir(p)
			if not pressed_s.is_empty() and _step < _sedekah_order.size():
				var exp_item: Dictionary = SEDEKAH_ITEMS[_sedekah_order[_step]]
				if pressed_s == str(exp_item["dir"]):
					_sedekah_packed.append(_sedekah_order[_step])
					_step += 1
					SfxManager.play_step_hit()
					if _step >= _goal:
						_mark_solved("SEDEKAH READY! BARAKAH!")
					else:
						_set_feedback("Packed %s! (%d/%d)" % [str(exp_item["name"]), _step, _goal], Color("#4ade80"))
				else:
					_trigger_wrong("Pack %s next!" % str(exp_item["name"]))

		"scrub_graffiti":
			if _act_just_pressed(p, "left"):
				_sponge_idx = maxi(0, _sponge_idx - 1)
			elif _act_just_pressed(p, "right"):
				_sponge_idx = mini(2, _sponge_idx + 1)
			if _act_just_pressed(p, "interact") or _act_just_pressed(p, "action"):
				_foam_timer = 0.22
				_foam_idx = _sponge_idx
				if _graffiti_hp[_sponge_idx] > 0:
					_graffiti_hp[_sponge_idx] -= 1
					_step += 1
					SfxManager.play_step_hit()
					if _step >= _goal:
						_mark_solved("WALL SPOTLESS! RESPECT!")
					elif _graffiti_hp[_sponge_idx] == 0:
						_set_feedback("Spot clean! Move sponge!", Color("#4ade80"))
					else:
						_set_feedback("Scrubbing... (%d/3)" % (3 - _graffiti_hp[_sponge_idx]), Color("#38bdf8"))
				else:
					_trigger_wrong("Move sponge to a painted spot!")

		"moral_choice":
			var opts: Array = _moral_scenario.get("options", [])
			if opts.is_empty():
				return
			if _act_just_pressed(p, "up"):
				_moral_idx = (_moral_idx + opts.size() - 1) % opts.size()
				SfxManager.play_step_hit()
			elif _act_just_pressed(p, "down"):
				_moral_idx = (_moral_idx + 1) % opts.size()
				SfxManager.play_step_hit()
			if _act_just_pressed(p, "interact") or _act_just_pressed(p, "action"):
				_moral_chosen = _moral_idx
				var chosen: Dictionary = opts[_moral_idx]
				_step = 1
				var chosen_style := str(chosen.get("style", "hikmah"))
				var chosen_harm := float(chosen.get("harm", 14.0))
				var chosen_score := int(chosen.get("score", 185))
				var chosen_reply := str(chosen.get("reply", "Terima kasih!"))
				if _is_online_client_p2():
					_pending_moral_result = {
						"style": chosen_style,
						"harm": chosen_harm,
						"score": chosen_score,
						"reply": chosen_reply,
					}
				else:
					GameManager.record_moral_choice(chosen_style)
					if active_task != null and is_instance_valid(active_task):
						active_task.set("harmony_reward", chosen_harm)
						active_task.set("score_reward", chosen_score)
						active_task.set("npc_happy_msg", chosen_reply)
				SfxManager.play_step_hit()
				_mark_solved("%s  \"%s\"" % [str(chosen.get("banner", "WELL SAID!")), chosen_reply], 1.05)

		_:
			# timing_meter (Water Garden / Guide Kids Safely)
			var spd := 0.92 + float(_step) * 0.16
			_needle_pos += _needle_dir * spd * delta
			if _needle_pos >= 1.0:
				_needle_pos = 1.0
				_needle_dir = -1.0
			elif _needle_pos <= 0.0:
				_needle_pos = 0.0
				_needle_dir = 1.0
			if _act_just_pressed(p, "interact") or _act_just_pressed(p, "action"):
				if absf(_needle_pos - _zone_center) <= _zone_half_w:
					_step += 1
					SfxManager.play_step_hit()
					if _step >= _goal:
						var done_msg := "KIDS SAFE!" if str(active_task.get("task_id")) == "warn_kids" else "GARDEN BLOOMING!"
						_mark_solved(done_msg)
					else:
						_zone_center = _rng.randf_range(0.24, 0.78)
						_set_feedback("Great timing! (%d/%d)" % [_step, _goal], Color("#4ade80"))
				else:
					_trigger_wrong("Tap when needle enters GREEN zone!")


func _roll_scale_round() -> void:
	_scale_target = _rng.randi_range(3, 8)
	_scale_current = _rng.randi_range(1, 9)
	if _scale_current == _scale_target:
		_scale_current = (_scale_target - 2) if _scale_target >= 4 else (_scale_target + 2)
	_scale_item_name = SCALE_PRODUCE[_rng.randi() % SCALE_PRODUCE.size()]
	_scale_tilt = clampf(float(_scale_current - _scale_target) * 5.2, -24.0, 24.0)


func _get_just_pressed_dir(p: String) -> String:
	if _act_just_pressed(p, "up"):
		return "up"
	if _act_just_pressed(p, "right"):
		return "right"
	if _act_just_pressed(p, "down"):
		return "down"
	if _act_just_pressed(p, "left"):
		return "left"
	return ""


func _mark_solved(msg: String, delay_sec: float = 0.42) -> void:
	_solved = true
	_done_delay = delay_sec
	_set_feedback(msg, Color("#4ade80"), maxf(1.2, delay_sec + 0.25))


func _set_feedback(msg: String, col: Color, duration_sec: float = 1.2) -> void:
	_feedback_msg = msg
	_feedback_col = col
	_feedback_timer = duration_sec


func _trigger_wrong(msg: String) -> void:
	_shake_timer = 0.22
	_set_feedback(msg, Color("#fb7185"))
	SfxManager.play_alert()


func _sync_task_progress() -> void:
	if active_task == null or not is_instance_valid(active_task):
		return
	var dur: float = maxf(1.0, float(active_task.get("duration")))
	var ratio := float(_step) / maxf(1.0, float(_goal))
	active_task.set("progress", dur * ratio)
	if _is_online_client_p2() and _step != _last_synced_step:
		_last_synced_step = _step
		var nid := int(active_task.get("net_id"))
		if nid > 0:
			NetworkManager.send_client_minigame_progress(nid, ratio)


func _draw() -> void:
	if not visible or active_task == null or not is_instance_valid(active_task):
		return

	var font := ThemeDB.fallback_font
	var vp := size
	if vp.x < 100.0 or vp.y < 100.0:
		vp = get_viewport_rect().size * Vector2(0.5, 1.0)
	var is_moral := (minigame_kind == "moral_choice")
	var card_w := clampf(vp.x - 48.0, 340.0, 440.0)
	var card_h := 346.0 if is_moral else 312.0
	var shake_x := sin(_anim_time * 55.0) * 6.0 if _shake_timer > 0.0 else 0.0
	var origin := Vector2((vp.x - card_w) * 0.5 + shake_x, maxf(122.0, (vp.y - card_h) * 0.5 + 14.0))
	var card_rect := Rect2(origin, Vector2(card_w, card_h))

	# Subtle dim on this player's viewport only
	draw_rect(Rect2(Vector2.ZERO, vp), Color(0.02, 0.05, 0.10, 0.42), true)

	# Card shadow & background
	draw_rect(Rect2(origin + Vector2(0.0, 6.0), Vector2(card_w, card_h)), Color(0.0, 0.0, 0.0, 0.45), true)
	draw_rect(card_rect, Color(0.055, 0.11, 0.175, 0.96), true)

	var is_maruf: bool = int(active_task.get("theme_type")) == 0
	var theme_col := Color("#22c55e") if is_maruf else Color("#ef4444")
	var accent_gold := Color("#facc15")
	draw_rect(card_rect, accent_gold if _solved else theme_col, false, 3.0)

	# Header bar
	draw_rect(Rect2(origin, Vector2(card_w, 42.0)), Color(theme_col.r, theme_col.g, theme_col.b, 0.22), true)
	var theme_tag := "AMAR MA'RUF TASK" if is_maruf else "NAHI MUNGKAR TASK"
	draw_string(font, origin + Vector2(14.0, 17.0), theme_tag, HORIZONTAL_ALIGNMENT_LEFT, card_w - 28.0, 11, theme_col.lightened(0.28))
	draw_string(font, origin + Vector2(14.0, 35.0), str(active_task.get("title")), HORIZONTAL_ALIGNMENT_LEFT, card_w - 110.0, 15, Color("#f8fafc"))

	var p_label := "P1" if player_id == 1 else "P2"
	var use_p1_labels := (player_id == 1) or _is_online_client_p2()
	var exit_key := "[Shift/Q] Exit" if use_p1_labels else "[./,] Exit"
	draw_string(font, origin + Vector2(card_w - 115.0, 17.0), "%s  %s" % [p_label, exit_key], HORIZONTAL_ALIGNMENT_RIGHT, 102.0, 10, Color("#94a3b8"))

	# Progress bar inside header
	var prog_rect := Rect2(origin + Vector2(14.0, 46.0), Vector2(card_w - 28.0, 7.0))
	draw_rect(prog_rect, Color(0.12, 0.18, 0.26, 1.0), true)
	var ratio := clampf(float(_step) / maxf(1.0, float(_goal)), 0.0, 1.0)
	draw_rect(Rect2(prog_rect.position, Vector2(prog_rect.size.x * ratio, prog_rect.size.y)), Color("#4ade80") if _solved else accent_gold, true)

	# Play area rect
	var area := Rect2(origin + Vector2(16.0, 62.0), Vector2(card_w - 32.0, 218.0 if is_moral else 186.0))
	draw_rect(area, Color(0.035, 0.075, 0.125, 0.92), true)
	draw_rect(area, Color(0.22, 0.34, 0.45, 0.55), false, 1.5)

	match minigame_kind:
		"valve_shut":
			_draw_valve_shut(area, font)
		"mat_align":
			_draw_mat_align(area, font)
		"litter_sort":
			_draw_litter_sort(area, font)
		"sweep_leaves":
			_draw_sweep_leaves(area, font)
		"fire_douse":
			_draw_fire_douse(area, font)
		"wire_connect":
			_draw_wire_connect(area, font)
		"weigh_scale":
			_draw_weigh_scale(area, font)
		"pack_sedekah":
			_draw_pack_sedekah(area, font)
		"scrub_graffiti":
			_draw_scrub_graffiti(area, font)
		"moral_choice":
			_draw_moral_choice(area, font)
		_:
			_draw_timing_meter(area, font)

	# Footer instruction / live feedback
	var footer_y := origin.y + card_h - 32.0
	if _feedback_timer > 0.0 and not _feedback_msg.is_empty():
		draw_string(font, Vector2(origin.x + 12.0, footer_y), _feedback_msg, HORIZONTAL_ALIGNMENT_CENTER, card_w - 24.0, 13, _feedback_col)
	draw_string(font, Vector2(origin.x + 12.0, origin.y + card_h - 11.0), _get_controls_hint(), HORIZONTAL_ALIGNMENT_CENTER, card_w - 24.0, 11, Color("#cbd5e1"))


func _get_controls_hint() -> String:
	var p1 := (player_id == 1) or _is_online_client_p2()
	match minigame_kind:
		"valve_shut":
			return "Spin Valve: Tap [W] -> [D] -> [S] -> [A]" if p1 else "Spin Valve: Tap [Up] -> [Right] -> [Down] -> [Left]"
		"mat_align":
			return "Rotate: [A/D]  |  Lock on Gold Line: [E]" if p1 else "Rotate: [Left/Right]  |  Lock on Gold Line: [Enter]"
		"litter_sort":
			return "[A] Recycle (Blue)   |   [D] Compost / Trash (Amber)" if p1 else "[Left] Recycle (Blue)   |   [Right] Compost / Trash (Amber)"
		"sweep_leaves":
			return "Move Broom: [WASD]   |   Sweep Leaves: [E] or [F]" if p1 else "Move Broom: [Arrows]   |   Sweep Leaves: [Enter] or [/]"
		"fire_douse":
			return "Aim Bucket: [A/D]   |   Splash Water: [E] or [F]" if p1 else "Aim Bucket: [Left/Right]   |   Splash Water: [Enter] or [/]"
		"wire_connect":
			return "Select Right Port: [W/S]   |   Connect Wire: [E] or [F]" if p1 else "Select Right Port: [Up/Down]   |   Connect Wire: [Enter] or [/]"
		"weigh_scale":
			return "Adjust Weight: [A/D]   |   Confirm Balance: [E] or [F]" if p1 else "Adjust Weight: [Left/Right]   |   Confirm Balance: [Enter] or [/]"
		"pack_sedekah":
			return "Pack Next Item: Tap [W] Rice / [D] Dates / [S] Oil / [A] Tea" if p1 else "Pack Next Item: Tap [Up] Rice / [Rt] Dates / [Dn] Oil / [Lt] Tea"
		"scrub_graffiti":
			return "Move Sponge: [A/D]   |   Scrub Wall (3x): [E] or [F]" if p1 else "Move Sponge: [Left/Right]   |   Scrub Wall (3x): [Enter] or [/]"
		"moral_choice":
			return "Choose Response: [W/S]   |   Confirm Advice: [E] or [F]" if p1 else "Choose Response: [Up/Down]   |   Confirm Advice: [Enter] or [/]"
		_:
			return "Tap [E] when the gold needle enters the GREEN zone!" if p1 else "Tap [Enter] when the gold needle enters the GREEN zone!"


func _draw_valve_shut(area: Rect2, font: Font) -> void:
	var flow := 1.0 - (float(_step) / maxf(1.0, float(_goal)))
	# Brass pipe & tap on left
	var pipe_y := area.position.y + 62.0
	draw_rect(Rect2(area.position.x + 18.0, pipe_y - 10.0, 108.0, 20.0), Color("#b45309"), true)
	draw_rect(Rect2(area.position.x + 110.0, pipe_y - 10.0, 22.0, 44.0), Color("#d97706"), true)

	# Animated dripping/gushing water stream
	if flow > 0.02:
		var stream_w := 4.0 + flow * 16.0
		var splash_y := area.end.y - 16.0
		var stream_h := splash_y - (pipe_y + 34.0)
		draw_rect(Rect2(area.position.x + 121.0 - stream_w * 0.5, pipe_y + 34.0, stream_w, stream_h), Color(0.22, 0.74, 0.98, 0.85), true)
		var r_wave := (10.0 + flow * 18.0) * (0.8 + 0.25 * sin(_anim_time * 12.0))
		draw_circle(Vector2(area.position.x + 121.0, splash_y), r_wave * 0.45, Color(0.72, 0.92, 1.0, 0.7))

	# Spinning Brass Valve Wheel on right
	var center := Vector2(area.position.x + area.size.x * 0.68, area.position.y + area.size.y * 0.52)
	var radius := 50.0
	draw_arc(center, radius, 0.0, TAU, 36, Color("#eab308"), 7.0)
	for i in 4:
		var a := _valve_angle + float(i) * PI * 0.5
		draw_line(center, center + Vector2(cos(a), sin(a)) * radius, Color("#facc15"), 5.0)
	draw_circle(center, 12.0, Color("#78350f"))

	# Next direction badge
	if not _solved:
		var expected: String = VALVE_SEQ[_step % VALVE_SEQ.size()]
		var dir_vec := Vector2.ZERO
		var key_lbl := ""
		var use_p1_lbl := (player_id == 1) or _is_online_client_p2()
		match expected:
			"up":
				dir_vec = Vector2(0.0, -1.0)
				key_lbl = "W" if use_p1_lbl else "UP"
			"right":
				dir_vec = Vector2(1.0, 0.0)
				key_lbl = "D" if use_p1_lbl else "RT"
			"down":
				dir_vec = Vector2(0.0, 1.0)
				key_lbl = "S" if use_p1_lbl else "DN"
			"left":
				dir_vec = Vector2(-1.0, 0.0)
				key_lbl = "A" if use_p1_lbl else "LT"
		var badge_pos := center + dir_vec * (radius + 20.0)
		var pulse := 1.0 + 0.14 * sin(_anim_time * 10.0)
		draw_circle(badge_pos, 16.0 * pulse, Color("#38bdf8"))
		draw_string(font, badge_pos + Vector2(-18.0, 5.0), key_lbl, HORIZONTAL_ALIGNMENT_CENTER, 36.0, 13, Color("#0f172a"))


func _draw_mat_align(area: Rect2, font: Font) -> void:
	# Glowing golden Qiblah horizontal target line
	var qiblah_y := area.position.y + 24.0
	draw_line(Vector2(area.position.x + 18.0, qiblah_y), Vector2(area.end.x - 18.0, qiblah_y), Color("#facc15"), 3.0)
	draw_string(font, Vector2(area.position.x + 18.0, qiblah_y - 5.0), "QIBLAH ALIGNMENT LINE", HORIZONTAL_ALIGNMENT_CENTER, area.size.x - 36.0, 11, Color("#fde047"))

	var spacing := area.size.x / 3.0
	for i in 3:
		var cx := area.position.x + spacing * (float(i) + 0.5)
		var cy := area.position.y + area.size.y * 0.58
		var ang_rad := deg_to_rad(_mat_angles[i])
		var locked := _mat_locked[i]
		var is_cur := (i == _mat_idx) and not _solved
		var aligned_now := absf(_mat_angles[i]) <= 7.5
		var mat_col := Color("#22c55e") if locked else (Color("#4ade80") if (is_cur and aligned_now) else (Color("#0d9488") if is_cur else Color("#334155")))
		var hw := 34.0
		var hh := 54.0
		var pts := PackedVector2Array()
		for corner in [Vector2(-hw, -hh), Vector2(hw, -hh), Vector2(hw, hh), Vector2(-hw, hh)]:
			pts.append(Vector2(cx, cy) + corner.rotated(ang_rad))
		draw_colored_polygon(pts, mat_col)
		var border_col := Color("#fde047") if (is_cur and aligned_now) else (Color("#38bdf8") if is_cur else Color("#64748b"))
		draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]), border_col, 3.0 if is_cur else 1.5)
		# Golden prayer arch triangle pointing toward Qiblah
		var arch_pts := PackedVector2Array([
			Vector2(cx, cy) + Vector2(0.0, -hh + 10.0).rotated(ang_rad),
			Vector2(cx, cy) + Vector2(-16.0, -hh + 34.0).rotated(ang_rad),
			Vector2(cx, cy) + Vector2(16.0, -hh + 34.0).rotated(ang_rad),
		])
		draw_colored_polygon(arch_pts, Color("#fef08a"))
		var lbl := "OK!" if locked else ("ALIGN!" if (is_cur and aligned_now) else ("MAT %d" % (i + 1)))
		draw_string(font, Vector2(cx - 38.0, area.end.y - 8.0), lbl, HORIZONTAL_ALIGNMENT_CENTER, 76.0, 11, Color("#4ade80") if (locked or (is_cur and aligned_now)) else Color("#94a3b8"))


func _draw_litter_sort(area: Rect2, font: Font) -> void:
	# Left Bin: Recycle (Blue)
	var left_bin := Rect2(area.position.x + 18.0, area.position.y + 42.0, 112.0, 116.0)
	draw_rect(left_bin, Color(0.08, 0.35, 0.62, 0.85), true)
	draw_rect(left_bin, Color("#38bdf8"), false, 2.5)
	var use_p1_bin := (player_id == 1) or _is_online_client_p2()
	var l_key := "[A]" if use_p1_bin else "[LEFT]"
	draw_string(font, left_bin.position + Vector2(4.0, 36.0), "RECYCLE", HORIZONTAL_ALIGNMENT_CENTER, 104.0, 14, Color("#e0f2fe"))
	draw_string(font, left_bin.position + Vector2(4.0, 58.0), "Plastic / Can / Glass", HORIZONTAL_ALIGNMENT_CENTER, 104.0, 10, Color("#bae6fd"))
	draw_string(font, left_bin.position + Vector2(4.0, 92.0), l_key, HORIZONTAL_ALIGNMENT_CENTER, 104.0, 15, Color("#fde047"))

	# Right Bin: Compost / Trash (Amber)
	var right_bin := Rect2(area.end.x - 130.0, area.position.y + 42.0, 112.0, 116.0)
	draw_rect(right_bin, Color(0.55, 0.28, 0.06, 0.85), true)
	draw_rect(right_bin, Color("#fb923c"), false, 2.5)
	var r_key := "[D]" if use_p1_bin else "[RIGHT]"
	draw_string(font, right_bin.position + Vector2(4.0, 36.0), "COMPOST", HORIZONTAL_ALIGNMENT_CENTER, 104.0, 14, Color("#ffedd5"))
	draw_string(font, right_bin.position + Vector2(4.0, 58.0), "Food / Wrappers", HORIZONTAL_ALIGNMENT_CENTER, 104.0, 10, Color("#fed7aa"))
	draw_string(font, right_bin.position + Vector2(4.0, 92.0), r_key, HORIZONTAL_ALIGNMENT_CENTER, 104.0, 15, Color("#fde047"))

	# Current item card in center
	if not _solved and _step < _litter_queue.size():
		var item: Dictionary = _litter_queue[_step]
		var bob := sin(_anim_time * 6.0) * 4.0
		var center := Vector2(area.position.x + area.size.x * 0.5, area.position.y + 92.0 + bob)
		draw_circle(center, 34.0, item["col"])
		draw_arc(center, 36.0, 0.0, TAU, 28, Color.WHITE, 2.5)
		draw_string(font, Vector2(center.x - 70.0, area.end.y - 16.0), str(item["name"]), HORIZONTAL_ALIGNMENT_CENTER, 140.0, 14, Color("#f8fafc"))


func _draw_sweep_leaves(area: Rect2, font: Font) -> void:
	var cell := 52.0
	var grid_w := cell * 3.0
	var gx := area.position.x + (area.size.x - grid_w) * 0.5
	var gy := area.position.y + (area.size.y - grid_w) * 0.5
	for row in 3:
		for col in 3:
			var r := Rect2(gx + float(col) * cell, gy + float(row) * cell, cell - 4.0, cell - 4.0)
			var is_cur := (_broom_pos.x == col and _broom_pos.y == row)
			draw_rect(r, Color(0.11, 0.24, 0.16, 0.92), true)
			draw_rect(r, Color("#facc15") if is_cur else Color(0.28, 0.44, 0.34, 0.7), false, 3.0 if is_cur else 1.5)
			if _leaf_grid[row * 3 + col]:
				var c := r.get_center()
				draw_circle(c + Vector2(-7.0, 4.0), 8.5, Color("#d97706"))
				draw_circle(c + Vector2(7.0, -3.0), 8.0, Color("#84cc16"))
				draw_circle(c + Vector2(1.0, 6.0), 7.0, Color("#eab308"))
			if is_cur:
				var c := r.get_center()
				draw_line(c + Vector2(-10.0, -14.0), c + Vector2(8.0, 12.0), Color("#fde68a"), 3.5)
				draw_string(font, r.position + Vector2(2.0, 13.0), "E" if (player_id == 1 or _is_online_client_p2()) else "ENT", HORIZONTAL_ALIGNMENT_LEFT, 40.0, 10, Color("#fef08a"))


func _draw_fire_douse(area: Rect2, font: Font) -> void:
	var slot_w := (area.size.x - 32.0) / 4.0
	for i in 4:
		var cx := area.position.x + 16.0 + slot_w * (float(i) + 0.5)
		var base_y := area.position.y + 104.0
		# Charred logs
		draw_rect(Rect2(cx - 24.0, base_y, 48.0, 12.0), Color("#78350f"), true)
		if _fires_alive[i]:
			var flick := sin(_anim_time * 16.0 + float(i) * 2.1) * 7.0
			var outer := PackedVector2Array([
				Vector2(cx - 22.0, base_y),
				Vector2(cx + 22.0, base_y),
				Vector2(cx + flick * 0.4, base_y - 54.0 - absf(flick)),
			])
			draw_colored_polygon(outer, Color("#f97316"))
			var inner := PackedVector2Array([
				Vector2(cx - 11.0, base_y),
				Vector2(cx + 11.0, base_y),
				Vector2(cx - flick * 0.3, base_y - 32.0),
			])
			draw_colored_polygon(inner, Color("#fde047"))
		else:
			draw_string(font, Vector2(cx - 24.0, base_y - 14.0), "SAFE", HORIZONTAL_ALIGNMENT_CENTER, 48.0, 12, Color("#4ade80"))

		if _splash_timer > 0.0 and _splash_idx == i:
			draw_circle(Vector2(cx, base_y - 20.0), 26.0, Color(0.22, 0.78, 1.0, 0.65))

	# Movable water bucket nozzle at bottom
	var nx := area.position.x + 16.0 + slot_w * (float(_nozzle_idx) + 0.5)
	var ny := area.end.y - 30.0
	draw_rect(Rect2(nx - 24.0, ny - 12.0, 48.0, 24.0), Color("#0284c7"), true)
	draw_rect(Rect2(nx - 24.0, ny - 12.0, 48.0, 24.0), Color("#bae6fd"), false, 2.0)
	draw_string(font, Vector2(nx - 24.0, ny + 5.0), "WATER", HORIZONTAL_ALIGNMENT_CENTER, 48.0, 10, Color.WHITE)


func _draw_timing_meter(area: Rect2, font: Font) -> void:
	var is_kids := str(active_task.get("task_id")) == "warn_kids"
	# 3 visual progress tokens (Flowers or Happy Kids)
	for i in 3:
		var tx := area.position.x + area.size.x * (0.25 + float(i) * 0.25)
		var ty := area.position.y + 48.0
		var lit := i < _step
		draw_circle(Vector2(tx, ty), 20.0, Color("#22c55e") if lit else Color("#1e293b"))
		draw_arc(Vector2(tx, ty), 20.0, 0.0, TAU, 24, Color("#fde047") if lit else Color("#475569"), 2.0)
		var icon_txt := "SAFE" if is_kids else "BLOOM"
		draw_string(font, Vector2(tx - 24.0, ty + 4.0), icon_txt if lit else str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 48.0, 10, Color.WHITE if lit else Color("#64748b"))

	# Horizontal timing gauge bar
	var bar := Rect2(area.position.x + 28.0, area.position.y + 112.0, area.size.x - 56.0, 32.0)
	draw_rect(bar, Color("#0f172a"), true)
	draw_rect(bar, Color("#475569"), false, 2.0)

	# Green target zone
	var zx := bar.position.x + clampf(_zone_center - _zone_half_w, 0.0, 1.0) * bar.size.x
	var zw := minf(bar.end.x - zx, _zone_half_w * 2.0 * bar.size.x)
	draw_rect(Rect2(zx, bar.position.y + 2.0, zw, bar.size.y - 4.0), Color(0.13, 0.77, 0.37, 0.85), true)

	# Moving golden needle
	var nx := bar.position.x + _needle_pos * bar.size.x
	draw_rect(Rect2(nx - 4.0, bar.position.y - 6.0, 8.0, bar.size.y + 12.0), Color("#fde047"), true)
	var prompt_lbl := "CALL KIDS TO SAFETY!" if is_kids else "POUR WATER IN GREEN ZONE!"
	draw_string(font, Vector2(bar.position.x, bar.end.y + 24.0), prompt_lbl, HORIZONTAL_ALIGNMENT_CENTER, bar.size.x, 12, Color("#e2e8f0"))


func _draw_moral_choice(area: Rect2, font: Font) -> void:
	var speaker := str(_moral_scenario.get("speaker", "Villager"))
	var quote := str(_moral_scenario.get("quote", ""))
	var bubble := Rect2(area.position.x + 10.0, area.position.y + 6.0, area.size.x - 20.0, 46.0)
	draw_rect(bubble, Color(0.11, 0.17, 0.27, 0.96), true)
	draw_rect(bubble, Color("#fb7185"), false, 1.5)
	draw_string(font, bubble.position + Vector2(10.0, 16.0), speaker.to_upper() + ":", HORIZONTAL_ALIGNMENT_LEFT, bubble.size.x - 20.0, 10, Color("#fca5a5"))
	draw_string(font, bubble.position + Vector2(10.0, 35.0), quote, HORIZONTAL_ALIGNMENT_LEFT, bubble.size.x - 20.0, 12, Color("#fef3c7"))

	var opts: Array = _moral_scenario.get("options", [])
	var top_y := area.position.y + 59.0
	var card_h := 46.0
	var gap := 5.0
	for i in opts.size():
		var opt: Dictionary = opts[i]
		var is_sel := (i == _moral_idx) and (_moral_chosen == -1)
		var is_picked := (_moral_chosen == i)
		var col: Color = opt.get("col", Color("#4ade80"))
		var r := Rect2(area.position.x + 10.0, top_y + float(i) * (card_h + gap), area.size.x - 20.0, card_h)
		var bg := Color(col.r, col.g, col.b, 0.22) if is_picked else (Color(0.14, 0.24, 0.34, 0.95) if is_sel else Color(0.07, 0.12, 0.19, 0.85))
		draw_rect(r, bg, true)
		var bcol := col if is_picked else (Color("#fde047") if is_sel else Color(0.28, 0.40, 0.52, 0.65))
		draw_rect(r, bcol, false, 2.5 if (is_sel or is_picked) else 1.2)
		var prefix := "> " if (is_sel or is_picked) else "  "
		draw_string(font, r.position + Vector2(8.0, 16.0), prefix + "[" + str(opt.get("tag", "")) + "]", HORIZONTAL_ALIGNMENT_LEFT, r.size.x * 0.55, 10, col)
		draw_string(font, r.position + Vector2(r.size.x * 0.45, 16.0), str(opt.get("effect", "")), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x * 0.55 - 10.0, 10, Color("#fde047"))
		draw_string(font, r.position + Vector2(18.0, 35.0), str(opt.get("label", "")), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 26.0, 12, Color("#f8fafc"))


func _draw_wire_connect(area: Rect2, font: Font) -> void:
	draw_string(font, area.position + Vector2(12.0, 16.0), "SURAU LAMP JUNCTION BOX", HORIZONTAL_ALIGNMENT_CENTER, area.size.x - 24.0, 10, Color("#94a3b8"))
	var left_x := area.position.x + 54.0
	var right_x := area.end.x - 54.0
	var top_y := area.position.y + 42.0
	var row_gap := 38.0

	# Connected wires drawn behind terminal plugs
	for i in 4:
		if _wire_connected[i]:
			var r_slot := _wire_right_order.find(i)
			if r_slot >= 0:
				var p_a := Vector2(left_x + 14.0, top_y + float(i) * row_gap)
				var p_b := Vector2(right_x - 14.0, top_y + float(r_slot) * row_gap)
				draw_line(p_a, p_b, WIRE_COLORS[i], 6.0)

	# Live preview wire from active left terminal to cursor on right
	if not _solved and _wire_left_idx < 4:
		var active_col := WIRE_COLORS[_wire_left_idx]
		var prev_a := Vector2(left_x + 14.0, top_y + float(_wire_left_idx) * row_gap)
		var prev_b := Vector2(right_x - 14.0, top_y + float(_wire_cursor) * row_gap)
		draw_line(prev_a, prev_b, Color(active_col.r, active_col.g, active_col.b, 0.55), 3.5)

	# Left & Right colored terminal ports
	var pulse := 1.0 + 0.14 * sin(_anim_time * 10.0)
	for i in 4:
		var ly := top_y + float(i) * row_gap
		var l_col := WIRE_COLORS[i]
		var is_cur_l := (i == _wire_left_idx) and not _solved
		draw_rect(Rect2(area.position.x + 10.0, ly - 12.0, 44.0, 24.0), Color("#1e293b"), true)
		draw_rect(Rect2(area.position.x + 10.0, ly - 12.0, 44.0, 24.0), Color("#fde047") if is_cur_l else l_col, false, 2.5 if is_cur_l else 1.5)
		draw_circle(Vector2(left_x, ly), 10.0 * (pulse if is_cur_l else 1.0), l_col)
		draw_string(font, Vector2(area.position.x + 12.0, ly + 4.0), WIRE_NAMES[i], HORIZONTAL_ALIGNMENT_CENTER, 34.0, 9, l_col.lightened(0.25))

		var color_idx := _wire_right_order[i]
		var r_col := WIRE_COLORS[color_idx]
		var is_cur_r := (i == _wire_cursor) and not _solved
		var ry := top_y + float(i) * row_gap
		draw_rect(Rect2(area.end.x - 54.0, ry - 12.0, 44.0, 24.0), Color("#334155") if is_cur_r else Color("#1e293b"), true)
		draw_rect(Rect2(area.end.x - 54.0, ry - 12.0, 44.0, 24.0), Color("#fde047") if is_cur_r else r_col, false, 2.5 if is_cur_r else 1.5)
		draw_circle(Vector2(right_x, ry), 10.0 * (pulse if is_cur_r else 1.0), r_col)
		draw_string(font, Vector2(area.end.x - 46.0, ry + 4.0), WIRE_NAMES[color_idx], HORIZONTAL_ALIGNMENT_CENTER, 34.0, 9, r_col.lightened(0.25))
		if is_cur_r:
			draw_string(font, Vector2(right_x - 28.0, ry + 4.0), "<", HORIZONTAL_ALIGNMENT_CENTER, 12.0, 12, Color("#fde047"))


func _draw_weigh_scale(area: Rect2, font: Font) -> void:
	var balanced := (_scale_current == _scale_target)
	draw_string(font, area.position + Vector2(10.0, 18.0), "ORDER %d/%d: %s (%d kg)" % [mini(_step + 1, _goal), _goal, _scale_item_name.to_upper(), _scale_target], HORIZONTAL_ALIGNMENT_CENTER, area.size.x - 20.0, 12, Color("#fde047"))

	var pivot := Vector2(area.position.x + area.size.x * 0.5, area.position.y + 92.0)
	# Base & upright fulcrum
	draw_rect(Rect2(pivot.x - 52.0, area.end.y - 24.0, 104.0, 12.0), Color("#475569"), true)
	draw_rect(Rect2(pivot.x - 6.0, pivot.y, 12.0, area.end.y - 24.0 - pivot.y), Color("#64748b"), true)

	# Tilting beam
	var tilt_rad := deg_to_rad(_scale_tilt)
	var half_len := 102.0
	var left_tip := pivot + Vector2(-half_len, 0.0).rotated(tilt_rad)
	var right_tip := pivot + Vector2(half_len, 0.0).rotated(tilt_rad)
	var beam_col := Color("#4ade80") if (balanced or _solved) else Color("#cbd5e1")
	draw_line(left_tip, right_tip, beam_col, 7.0)
	draw_circle(pivot, 10.0, Color("#facc15"))

	# Left hanging pan (produce target weight)
	var l_pan := left_tip + Vector2(0.0, 38.0)
	draw_line(left_tip, l_pan + Vector2(-24.0, 0.0), Color("#94a3b8"), 2.0)
	draw_line(left_tip, l_pan + Vector2(24.0, 0.0), Color("#94a3b8"), 2.0)
	draw_rect(Rect2(l_pan.x - 32.0, l_pan.y - 24.0, 64.0, 24.0), Color("#0284c7"), true)
	draw_rect(Rect2(l_pan.x - 32.0, l_pan.y - 24.0, 64.0, 24.0), Color("#bae6fd"), false, 2.0)
	draw_string(font, l_pan + Vector2(-32.0, -8.0), "%d kg" % _scale_target, HORIZONTAL_ALIGNMENT_CENTER, 64.0, 13, Color.WHITE)
	draw_rect(Rect2(l_pan.x - 38.0, l_pan.y, 76.0, 8.0), Color("#94a3b8"), true)
	draw_string(font, l_pan + Vector2(-42.0, 22.0), _scale_item_name, HORIZONTAL_ALIGNMENT_CENTER, 84.0, 10, Color("#cbd5e1"))

	# Right hanging pan (player-adjusted brass weight)
	var r_pan := right_tip + Vector2(0.0, 38.0)
	draw_line(right_tip, r_pan + Vector2(-24.0, 0.0), Color("#94a3b8"), 2.0)
	draw_line(right_tip, r_pan + Vector2(24.0, 0.0), Color("#94a3b8"), 2.0)
	var w_bg := Color("#16a34a") if (balanced or _solved) else Color("#b45309")
	draw_rect(Rect2(r_pan.x - 32.0, r_pan.y - 26.0, 64.0, 26.0), w_bg, true)
	draw_rect(Rect2(r_pan.x - 32.0, r_pan.y - 26.0, 64.0, 26.0), Color("#fde047"), false, 2.0)
	draw_string(font, r_pan + Vector2(-32.0, -8.0), "%d kg" % _scale_current, HORIZONTAL_ALIGNMENT_CENTER, 64.0, 13, Color.WHITE)
	draw_rect(Rect2(r_pan.x - 38.0, r_pan.y, 76.0, 8.0), Color("#94a3b8"), true)
	draw_string(font, r_pan + Vector2(-42.0, 22.0), "YOUR WEIGHT", HORIZONTAL_ALIGNMENT_CENTER, 84.0, 10, Color("#fde047"))

	if balanced or _solved:
		draw_string(font, Vector2(area.position.x + 12.0, area.end.y - 34.0), "BALANCED!", HORIZONTAL_ALIGNMENT_CENTER, area.size.x - 24.0, 11, Color("#4ade80"))


func _draw_pack_sedekah(area: Rect2, font: Font) -> void:
	# Top 4-step packing checklist
	var step_w := (area.size.x - 32.0) / 4.0
	for i in 4:
		var item_idx := _sedekah_order[i] if i < _sedekah_order.size() else i
		var item_d: Dictionary = SEDEKAH_ITEMS[item_idx]
		var packed := i < _step
		var is_cur := (i == _step) and not _solved
		var chip := Rect2(area.position.x + 16.0 + float(i) * step_w + 3.0, area.position.y + 8.0, step_w - 6.0, 22.0)
		draw_rect(chip, Color("#166534") if packed else (Color("#854d0e") if is_cur else Color("#1e293b")), true)
		draw_rect(chip, Color("#4ade80") if packed else (Color("#fde047") if is_cur else Color("#475569")), false, 2.0 if is_cur else 1.0)
		draw_string(font, chip.position + Vector2(2.0, 15.0), "%d.%s" % [i + 1, str(item_d["name"])], HORIZONTAL_ALIGNMENT_CENTER, chip.size.x - 4.0, 10, Color.WHITE)

	# Central charity box showing packed item blocks
	var box_center := Vector2(area.position.x + area.size.x * 0.5, area.position.y + 108.0)
	var box_rect := Rect2(box_center - Vector2(46.0, 30.0), Vector2(92.0, 60.0))
	draw_rect(box_rect, Color("#92400e"), true)
	draw_rect(box_rect, Color("#facc15"), false, 2.5)
	draw_string(font, box_rect.position + Vector2(0.0, 14.0), "SEDEKAH", HORIZONTAL_ALIGNMENT_CENTER, box_rect.size.x, 9, Color("#fef08a"))
	for p_i in _sedekah_packed.size():
		var p_item: Dictionary = SEDEKAH_ITEMS[_sedekah_packed[p_i]]
		var bx := box_rect.position.x + 12.0 + float(p_i % 2) * 38.0
		var by := box_rect.position.y + 22.0 + float(int(p_i / 2)) * 18.0
		draw_rect(Rect2(bx, by, 30.0, 13.0), p_item["col"], true)

	# 4 compass item buttons around the box
	var use_p1_k := (player_id == 1) or _is_online_client_p2()
	var offsets := [Vector2(0.0, -52.0), Vector2(106.0, 0.0), Vector2(0.0, 52.0), Vector2(-106.0, 0.0)]
	var keys_lbl := ["W", "D", "S", "A"] if use_p1_k else ["UP", "RT", "DN", "LT"]
	var next_item_idx := _sedekah_order[_step] if (not _solved and _step < _sedekah_order.size()) else -1
	var pulse := 0.5 + 0.5 * sin(_anim_time * 10.0)
	for i in 4:
		var it: Dictionary = SEDEKAH_ITEMS[i]
		var is_next := (i == next_item_idx)
		var already := _sedekah_packed.has(i)
		var btn_c: Vector2 = box_center + offsets[i]
		var btn_r := Rect2(btn_c - Vector2(44.0, 16.0), Vector2(88.0, 32.0))
		var bg := Color("#14532d") if already else (Color("#1e293b").lerp(Color("#0f766e"), pulse) if is_next else Color("#0f172a"))
		draw_rect(btn_r, bg, true)
		var col_b: Color = Color("#4ade80") if already else (Color("#fde047") if is_next else it["col"])
		draw_rect(btn_r, col_b, false, 2.5 if is_next else 1.5)
		draw_string(font, btn_r.position + Vector2(2.0, 20.0), "[%s] %s" % [keys_lbl[i], str(it["name"])], HORIZONTAL_ALIGNMENT_CENTER, btn_r.size.x - 4.0, 10, Color("#4ade80") if already else Color.WHITE)


func _draw_scrub_graffiti(area: Rect2, font: Font) -> void:
	# Cream village plaster wall
	var wall_rect := Rect2(area.position.x + 18.0, area.position.y + 18.0, area.size.x - 36.0, 108.0)
	draw_rect(wall_rect, Color("#e7e0cf"), true)
	draw_rect(wall_rect, Color("#a89f8c"), false, 2.5)
	draw_string(font, wall_rect.position + Vector2(8.0, 16.0), "KAMPUNG WALL — SCRUB EACH SPOT 3x", HORIZONTAL_ALIGNMENT_CENTER, wall_rect.size.x - 16.0, 10, Color("#475569"))

	var slot_w := wall_rect.size.x / 3.0
	var blotch_cols := [Color("#ec4899"), Color("#7c3aed"), Color("#ef4444")]
	for i in 3:
		var cx := wall_rect.position.x + slot_w * (float(i) + 0.5)
		var cy := wall_rect.position.y + 62.0
		var hp: int = _graffiti_hp[i]
		if hp > 0:
			var sc := 0.45 + float(hp) * 0.22
			draw_circle(Vector2(cx - 12.0 * sc, cy + 4.0), 18.0 * sc, blotch_cols[i])
			draw_circle(Vector2(cx + 12.0 * sc, cy - 6.0), 16.0 * sc, Color("#0f172a"))
			draw_circle(Vector2(cx + 2.0, cy + 10.0 * sc), 12.0 * sc, Color("#f59e0b"))
			draw_string(font, Vector2(cx - 32.0, wall_rect.end.y - 6.0), "%d left" % hp, HORIZONTAL_ALIGNMENT_CENTER, 64.0, 10, Color("#7f1d1d"))
		else:
			draw_string(font, Vector2(cx - 34.0, cy + 4.0), "CLEAN!", HORIZONTAL_ALIGNMENT_CENTER, 68.0, 13, Color("#15803d"))

		if _foam_timer > 0.0 and _foam_idx == i:
			draw_circle(Vector2(cx - 14.0, cy - 6.0), 13.0, Color(0.92, 0.98, 1.0, 0.85))
			draw_circle(Vector2(cx + 10.0, cy + 4.0), 15.0, Color(0.75, 0.95, 1.0, 0.82))
			draw_circle(Vector2(cx + 2.0, cy - 12.0), 10.0, Color(1.0, 1.0, 1.0, 0.9))

	# Movable yellow sponge bar underneath
	var sx := wall_rect.position.x + slot_w * (float(_sponge_idx) + 0.5)
	var sy := area.end.y - 30.0
	draw_rect(Rect2(sx - 30.0, sy - 13.0, 60.0, 26.0), Color("#facc15"), true)
	draw_rect(Rect2(sx - 30.0, sy - 13.0, 60.0, 26.0), Color("#38bdf8"), false, 2.5)
	draw_string(font, Vector2(sx - 30.0, sy + 5.0), "SPONGE", HORIZONTAL_ALIGNMENT_CENTER, 60.0, 10, Color("#1e293b"))
