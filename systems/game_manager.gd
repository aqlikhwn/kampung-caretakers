extends Node

enum State { MENU, PLAYING, ENDED }

const SAVE_PATH := "user://kampung_caretakers_save.json"

signal harmony_changed(value: float)
signal time_changed(seconds: float)
signal score_changed(new_score: int)
signal stats_changed()
signal names_changed()
signal player_emoted(world_pos: Vector3, player_id: int, emote_text: String)
signal game_started()
signal game_ended(won: bool, stars: int)
signal feedback_requested(world_pos: Vector3, text: String, color: Color)
signal parcel_tossed(from_pos: Vector3, to_pos: Vector3, color: Color)
signal minigame_requested(player: Node, task: Node)
signal npc_celebration_requested(world_pos: Vector3, archetype: String, message: String, yaw: float)

@export var shift_duration: float = 120.0

var state: State = State.MENU
var current_level: int = 1
var unlocked_level: int = 1
var level_stars: Dictionary = {}
var player1_name: String = "Aiman"
var player2_name: String = "Nadia"
var drain_multiplier: float = 1.0
var duration_multiplier: float = 1.0
var urgency_scale: float = 0.0

var harmony: float = 75.0
var time_left: float = 120.0
var score: int = 0
var combo_count: int = 0
var maruf_completed: int = 0
var mungkar_stopped: int = 0
var coop_completed: int = 0
var hikmah_choices: int = 0
var example_choices: int = 0
var firm_choices: int = 0
var emotes_used: int = 0
var active_tasks: Array = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_register_input_actions()
	_load_progress()


func _net() -> Node:
	return get_node_or_null("/root/NetworkManager")


func _process(delta: float) -> void:
	if state != State.PLAYING or get_tree().paused:
		return
	var net := _net()
	if net != null and net.is_client():
		return

	time_left = maxf(0.0, time_left - delta)
	time_changed.emit(time_left)

	var total_drain := 0.0
	for task in active_tasks:
		if is_instance_valid(task) and task.has_method("get_current_drain"):
			total_drain += task.get_current_drain()

	if total_drain > 0.0:
		var scaled_drain := minf(total_drain * drain_multiplier, 2.4)
		harmony = clampf(harmony - scaled_drain * delta, 0.0, 100.0)
		harmony_changed.emit(harmony)

	if harmony <= 0.0:
		end_game(false)
	elif time_left <= 0.0:
		end_game(true)


func set_player_names(p1: String, p2: String) -> void:
	var n1 := p1.strip_edges().substr(0, 14)
	var n2 := p2.strip_edges().substr(0, 14)
	player1_name = "Aiman" if n1.is_empty() else n1
	player2_name = "Nadia" if n2.is_empty() else n2
	_save_progress()
	names_changed.emit()


func get_player_name(id: int) -> String:
	return player1_name if id == 1 else player2_name


func record_moral_choice(style: String) -> void:
	match style:
		"hikmah":
			hikmah_choices += 1
		"example":
			example_choices += 1
		"firm":
			firm_choices += 1


func notify_player_emote(world_pos: Vector3, pid: int, emote_text: String) -> void:
	emotes_used += 1
	player_emoted.emit(world_pos, pid, emote_text)
	var net := _net()
	if net != null and net.is_host_connected():
		net.broadcast_player_emote(world_pos, pid, emote_text)


func get_narrative_ending(won: bool) -> Dictionary:
	var names := "%s & %s" % [player1_name, player2_name]
	if not won:
		return {
			"title": "Lesson in Perseverance",
			"epilogue": "Though Kampung Harmony dipped low today, the villagers saw %s's sincere effort. Regroup, communicate through challenges, and try again together!" % names,
			"color": Color("#fb7185"),
		}
	if hikmah_choices >= example_choices and hikmah_choices >= firm_choices and hikmah_choices > 0:
		return {
			"title": "Path of Gentle Hikmah (Wisdom & Kindness)",
			"epilogue": "With soft words and respectful adab, %s touched hearts across the kampung — turning even stubborn neighbours into helpful allies." % names,
			"color": Color("#4ade80"),
		}
	if example_choices > hikmah_choices and example_choices >= firm_choices and example_choices > 0:
		return {
			"title": "Path of Living Example (Gotong-Royong)",
			"epilogue": "Instead of merely lecturing, %s rolled up their sleeves and worked side-by-side with villagers, inspiring the whole community to pitch in." % names,
			"color": Color("#38bdf8"),
		}
	if firm_choices > hikmah_choices and firm_choices > example_choices and firm_choices > 0:
		return {
			"title": "Guardians of Kampung Discipline",
			"epilogue": "Clear, resolute, and unwavering — %s drew firm boundaries against harmful habits and safeguarded peace across the village." % names,
			"color": Color("#facc15"),
		}
	if maruf_completed > mungkar_stopped + 1:
		return {
			"title": "Pillars of Compassion (Amar Ma'ruf)",
			"epilogue": "From warm meals to kind errands, %s filled every corner of the kampung with generosity, neighbourly care, and barakah." % names,
			"color": Color("#4ade80"),
		}
	if mungkar_stopped > maruf_completed + 1:
		return {
			"title": "Shields of the Kampung (Nahi Mungkar)",
			"epilogue": "Quick to intervene whenever waste or harm appeared, %s protected the village environment and restored harmony before crisis spread." % names,
			"color": Color("#38bdf8"),
		}
	return {
		"title": "Balanced Caretakers of Harmony",
		"epilogue": "%s balanced good deeds with courageous prevention — embodying the true spirit of Amar Ma'ruf Nahi Mungkar together." % names,
		"color": Color("#fde047"),
	}


func notify_parcel_tossed(from_pos: Vector3, to_pos: Vector3, color: Color) -> void:
	parcel_tossed.emit(from_pos, to_pos, color)
	var net := _net()
	if net != null and net.is_host_connected():
		net.broadcast_parcel_tossed(from_pos, to_pos, color)


func request_minigame(player: Node, task: Node) -> void:
	minigame_requested.emit(player, task)


func request_npc_celebration(world_pos: Vector3, archetype: String, message: String, yaw: float = 0.0) -> void:
	npc_celebration_requested.emit(world_pos, archetype, message, yaw)
	var net := _net()
	if net != null and net.is_host_connected():
		net.broadcast_npc_celebration(world_pos, archetype, message, yaw)


func start_level(level_num: int) -> void:
	var cfg := LevelData.get_level(level_num)
	current_level = int(cfg.get("level", level_num))
	shift_duration = float(cfg.get("duration", 120.0))
	drain_multiplier = float(cfg.get("drain_mult", 1.0))
	duration_multiplier = float(cfg.get("duration_mult", 1.0))
	urgency_scale = float(cfg.get("urgency_scale", 0.0))

	harmony = 85.0
	time_left = shift_duration
	score = 0
	combo_count = 0
	maruf_completed = 0
	mungkar_stopped = 0
	coop_completed = 0
	hikmah_choices = 0
	example_choices = 0
	firm_choices = 0
	emotes_used = 0
	state = State.PLAYING

	harmony_changed.emit(harmony)
	time_changed.emit(time_left)
	score_changed.emit(score)
	stats_changed.emit()
	game_started.emit()


func start_shift() -> void:
	start_level(current_level)


func end_game(won: bool) -> void:
	if state == State.ENDED:
		return
	state = State.ENDED
	var stars := 0
	if won:
		if harmony >= 80.0:
			stars = 3
		elif harmony >= 55.0:
			stars = 2
		else:
			stars = 1

		var key := str(current_level)
		var prev_stars := int(level_stars.get(key, 0))
		if stars > prev_stars:
			level_stars[key] = stars
		if current_level < LevelData.get_count():
			unlocked_level = maxi(unlocked_level, current_level + 1)
		_save_progress()
		SfxManager.play_win()
	else:
		SfxManager.play_lose()
	game_ended.emit(won, stars)
	var net := _net()
	if net != null and net.is_host_connected():
		net.broadcast_game_ended(won, stars, get_end_summary_dict())


func get_end_summary_dict() -> Dictionary:
	return {
		"level": current_level,
		"harmony": harmony,
		"score": score,
		"combo_count": combo_count,
		"maruf": maruf_completed,
		"mungkar": mungkar_stopped,
		"coop": coop_completed,
		"hikmah": hikmah_choices,
		"example": example_choices,
		"firm": firm_choices,
		"emotes": emotes_used,
		"p1_name": player1_name,
		"p2_name": player2_name,
	}


func apply_client_hud_snapshot(hud: Dictionary) -> void:
	if hud.is_empty():
		return
	harmony = float(hud.get("h", harmony))
	time_left = float(hud.get("t", time_left))
	score = int(hud.get("sc", score))
	combo_count = int(hud.get("cb", combo_count))
	maruf_completed = int(hud.get("ma", maruf_completed))
	mungkar_stopped = int(hud.get("mu", mungkar_stopped))
	coop_completed = int(hud.get("co", coop_completed))
	hikmah_choices = int(hud.get("hi", hikmah_choices))
	example_choices = int(hud.get("ex", example_choices))
	firm_choices = int(hud.get("fi", firm_choices))
	emotes_used = int(hud.get("em", emotes_used))
	harmony_changed.emit(harmony)
	time_changed.emit(time_left)
	score_changed.emit(score)
	stats_changed.emit()


func apply_client_game_ended(won: bool, stars: int, summary: Dictionary) -> void:
	if state == State.ENDED:
		return
	if not summary.is_empty():
		current_level = int(summary.get("level", current_level))
		harmony = float(summary.get("harmony", harmony))
		score = int(summary.get("score", score))
		combo_count = int(summary.get("combo_count", combo_count))
		maruf_completed = int(summary.get("maruf", maruf_completed))
		mungkar_stopped = int(summary.get("mungkar", mungkar_stopped))
		coop_completed = int(summary.get("coop", coop_completed))
		hikmah_choices = int(summary.get("hikmah", hikmah_choices))
		example_choices = int(summary.get("example", example_choices))
		firm_choices = int(summary.get("firm", firm_choices))
		emotes_used = int(summary.get("emotes", emotes_used))
		var p1n := str(summary.get("p1_name", player1_name)).strip_edges()
		var p2n := str(summary.get("p2_name", player2_name)).strip_edges()
		if not p1n.is_empty():
			player1_name = p1n
		if not p2n.is_empty():
			player2_name = p2n
	state = State.ENDED
	if won:
		var key := str(current_level)
		var prev_stars := int(level_stars.get(key, 0))
		if stars > prev_stars:
			level_stars[key] = stars
		if current_level < LevelData.get_count():
			unlocked_level = maxi(unlocked_level, current_level + 1)
		_save_progress()
		SfxManager.play_by_name("win")
	else:
		SfxManager.play_by_name("lose")
	harmony_changed.emit(harmony)
	score_changed.emit(score)
	stats_changed.emit()
	game_ended.emit(won, stars)


func get_combo_multiplier() -> float:
	if combo_count >= 6:
		return 2.0
	if combo_count >= 4:
		return 1.5
	if combo_count >= 2:
		return 1.2
	return 1.0


func get_level_stars(level_num: int) -> int:
	return int(level_stars.get(str(level_num), 0))


func get_total_stars() -> int:
	var total := 0
	for i in range(1, LevelData.get_count() + 1):
		total += get_level_stars(i)
	return total


func is_level_unlocked(level_num: int) -> bool:
	return level_num <= unlocked_level


func unlock_all_levels() -> void:
	unlocked_level = LevelData.get_count()
	_save_progress()


func register_task(task: Node) -> void:
	if not active_tasks.has(task):
		active_tasks.append(task)


func unregister_task(task: Node) -> void:
	active_tasks.erase(task)


func add_harmony(amount: float) -> void:
	harmony = clampf(harmony + amount, 0.0, 100.0)
	harmony_changed.emit(harmony)


func complete_task(task: Node, coop_bonus: bool = false) -> void:
	unregister_task(task)
	var is_required_coop := false
	if task.has_method("is_coop_required"):
		is_required_coop = task.is_coop_required()

	combo_count += 1
	var combo_mult := get_combo_multiplier()

	var h_gain: float = task.harmony_reward
	var pts: int = int(round(float(task.score_reward) * combo_mult))
	if coop_bonus and not is_required_coop:
		h_gain += 4.0
		pts = int(round(float(pts) * 1.5))

	add_harmony(h_gain)
	score += pts

	if coop_bonus or is_required_coop:
		coop_completed += 1

	var popup_color := Color("#2ecc71")
	var label_prefix := "+%d pts" % pts
	if task.theme_type == task.ThemeType.AMAR_MARUF:
		maruf_completed += 1
		SfxManager.play_maruf_complete()
		popup_color = Color("#2ecc71")
		label_prefix = "Amar Ma'ruf! +%d" % pts
	else:
		mungkar_stopped += 1
		SfxManager.play_mungkar_stopped()
		popup_color = Color("#38bdf8")
		label_prefix = "Nahi Mungkar! +%d" % pts

	if is_required_coop:
		label_prefix += " (2P Co-op!)"
	elif coop_bonus:
		label_prefix += " (2x Co-op!)"

	if combo_mult > 1.0:
		label_prefix += " [x%.1f]" % combo_mult

	score_changed.emit(score)
	stats_changed.emit()
	request_feedback(task.global_position + Vector3(0.0, 2.5, 0.0), label_prefix, popup_color)


func fail_urgent_task(task: Node) -> void:
	unregister_task(task)
	combo_count = 0
	var penalty := -6.0 if task.theme_type == task.ThemeType.NAHI_MUNGKAR else -3.0
	add_harmony(penalty)
	SfxManager.play_alert()
	stats_changed.emit()
	request_feedback(task.global_position + Vector3(0.0, 2.5, 0.0), "EXPIRED! %d%% Harmony" % int(penalty), Color("#f87171"))


func request_feedback(world_pos: Vector3, text: String, color: Color) -> void:
	feedback_requested.emit(world_pos, text, color)
	var net := _net()
	if net != null and net.is_host_connected():
		net.broadcast_feedback(world_pos, text, color)


func _save_progress() -> void:
	var payload := {
		"unlocked_level": unlocked_level,
		"level_stars": level_stars,
		"player1_name": player1_name,
		"player2_name": player2_name,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(payload))


func _load_progress() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		unlocked_level = clampi(int(parsed.get("unlocked_level", 1)), 1, LevelData.get_count())
		var saved_stars: Variant = parsed.get("level_stars", {})
		if saved_stars is Dictionary:
			level_stars = saved_stars.duplicate()
		var n1 := str(parsed.get("player1_name", "Aiman")).strip_edges().substr(0, 14)
		var n2 := str(parsed.get("player2_name", "Nadia")).strip_edges().substr(0, 14)
		player1_name = "Aiman" if n1.is_empty() else n1
		player2_name = "Nadia" if n2.is_empty() else n2


func _register_input_actions() -> void:
	_ensure_key("p1_up", KEY_W)
	_ensure_key("p1_down", KEY_S)
	_ensure_key("p1_left", KEY_A)
	_ensure_key("p1_right", KEY_D)
	_ensure_key("p1_interact", KEY_E)
	_ensure_key("p1_interact", KEY_SPACE)
	_ensure_key("p1_action", KEY_F)
	_ensure_key("p1_pass", KEY_Q)
	_ensure_key("p1_dash", KEY_SHIFT, KEY_LOCATION_LEFT)
	_ensure_key("p1_dash", KEY_C)
	_ensure_key("p1_emote", KEY_R)

	_ensure_key("p2_up", KEY_UP)
	_ensure_key("p2_down", KEY_DOWN)
	_ensure_key("p2_left", KEY_LEFT)
	_ensure_key("p2_right", KEY_RIGHT)
	_ensure_key("p2_interact", KEY_ENTER)
	_ensure_key("p2_interact", KEY_KP_ENTER)
	_ensure_key("p2_action", KEY_SLASH)
	_ensure_key("p2_action", KEY_SHIFT, KEY_LOCATION_RIGHT)
	_ensure_key("p2_pass", KEY_PERIOD)
	_ensure_key("p2_pass", KEY_SEMICOLON)
	_ensure_key("p2_dash", KEY_COMMA)
	_ensure_key("p2_dash", KEY_CTRL, KEY_LOCATION_RIGHT)
	_ensure_key("p2_dash", KEY_KP_0)
	_ensure_key("p2_emote", KEY_APOSTROPHE)
	_ensure_key("p2_emote", KEY_BACKSPACE)
	_ensure_key("p2_emote", KEY_KP_1)

	_ensure_key("toggle_map", KEY_M)
	_ensure_key("toggle_tasks", KEY_T)
	_ensure_key("toggle_camera", KEY_V)
	_ensure_joy_button("toggle_map", 0, JOY_BUTTON_BACK)
	_ensure_joy_button("toggle_map", 1, JOY_BUTTON_BACK)
	_ensure_joy_button("toggle_camera", 0, JOY_BUTTON_RIGHT_STICK)
	_ensure_joy_button("toggle_camera", 1, JOY_BUTTON_RIGHT_STICK)

	_ensure_joy_bindings("p1", 0)
	_ensure_joy_bindings("p2", 1)


func _ensure_key(action_name: String, keycode: Key, loc: KeyLocation = KEY_LOCATION_UNSPECIFIED) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for existing in InputMap.action_get_events(action_name):
		if existing is InputEventKey and existing.physical_keycode == keycode and existing.location == loc:
			return
	var ev := InputEventKey.new()
	ev.physical_keycode = keycode
	if loc != KEY_LOCATION_UNSPECIFIED:
		ev.location = loc
	InputMap.action_add_event(action_name, ev)


func _ensure_joy_bindings(prefix: String, device_id: int) -> void:
	_ensure_joy_axis(prefix + "_left", device_id, JOY_AXIS_LEFT_X, -1.0)
	_ensure_joy_axis(prefix + "_right", device_id, JOY_AXIS_LEFT_X, 1.0)
	_ensure_joy_axis(prefix + "_up", device_id, JOY_AXIS_LEFT_Y, -1.0)
	_ensure_joy_axis(prefix + "_down", device_id, JOY_AXIS_LEFT_Y, 1.0)
	_ensure_joy_button(prefix + "_up", device_id, JOY_BUTTON_DPAD_UP)
	_ensure_joy_button(prefix + "_down", device_id, JOY_BUTTON_DPAD_DOWN)
	_ensure_joy_button(prefix + "_left", device_id, JOY_BUTTON_DPAD_LEFT)
	_ensure_joy_button(prefix + "_right", device_id, JOY_BUTTON_DPAD_RIGHT)
	_ensure_joy_button(prefix + "_interact", device_id, JOY_BUTTON_A)
	_ensure_joy_button(prefix + "_action", device_id, JOY_BUTTON_X)
	_ensure_joy_button(prefix + "_pass", device_id, JOY_BUTTON_Y)
	_ensure_joy_button(prefix + "_dash", device_id, JOY_BUTTON_B)
	_ensure_joy_button(prefix + "_emote", device_id, JOY_BUTTON_LEFT_SHOULDER)


func _ensure_joy_axis(action_name: String, device_id: int, axis: JoyAxis, axis_value: float) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for existing in InputMap.action_get_events(action_name):
		if existing is InputEventJoypadMotion and existing.device == device_id and existing.axis == axis and is_equal_approx(existing.axis_value, axis_value):
			return
	var ev := InputEventJoypadMotion.new()
	ev.device = device_id
	ev.axis = axis
	ev.axis_value = axis_value
	InputMap.action_add_event(action_name, ev)


func _ensure_joy_button(action_name: String, device_id: int, button_index: JoyButton) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for existing in InputMap.action_get_events(action_name):
		if existing is InputEventJoypadButton and existing.device == device_id and existing.button_index == button_index:
			return
	var ev := InputEventJoypadButton.new()
	ev.device = device_id
	ev.button_index = button_index
	InputMap.action_add_event(action_name, ev)
