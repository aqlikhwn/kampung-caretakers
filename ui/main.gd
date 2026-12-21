extends Control

const CAMERA_MODES := [
	{"name": "TPP Cam", "is_tpp": true, "dist": 9.2, "height": 5.4, "look_ahead": 4.2, "offset": Vector3(0.0, 5.4, 9.2), "fov": 64.0},
	{"name": "High Cam", "is_tpp": false, "offset": Vector3(0.0, 17.5, 7.0), "fov": 46.0},
	{"name": "Top Cam", "is_tpp": false, "offset": Vector3(0.0, 20.5, 2.8), "fov": 46.0},
]

@onready var split_screen: HBoxContainer = $SplitScreen
@onready var p1_viewport: SubViewport = $SplitScreen/P1ViewportContainer/P1Viewport
@onready var p2_viewport: SubViewport = $SplitScreen/P2ViewportContainer/P2Viewport
@onready var campus_world: Node3D = $SplitScreen/P1ViewportContainer/P1Viewport/KampungWorld
@onready var p1_camera: Camera3D = $SplitScreen/P1ViewportContainer/P1Viewport/P1Camera
@onready var p2_camera: Camera3D = $SplitScreen/P2ViewportContainer/P2Viewport/P2Camera
@onready var p1_indicators: Control = $HUD/P1Indicators
@onready var p2_indicators: Control = $HUD/P2Indicators
@onready var p1_minigame: Control = $HUD/P1MinigamePanel
@onready var p2_minigame: Control = $HUD/P2MinigamePanel

@onready var hud_root: Control = $HUD
@onready var level_badge_label: Label = $HUD/TopBar/Margin/VBox/HeaderRow/LevelBadgeLabel
@onready var pause_hint_label: Label = $HUD/TopBar/Margin/VBox/HeaderRow/PauseHintLabel
@onready var harmony_bar: ProgressBar = $HUD/TopBar/Margin/VBox/HarmonyRow/HarmonyBar
@onready var harmony_label: Label = $HUD/TopBar/Margin/VBox/HarmonyRow/HarmonyValue
@onready var timer_label: Label = $HUD/TopBar/Margin/VBox/StatsRow/TimerLabel
@onready var score_label: Label = $HUD/TopBar/Margin/VBox/StatsRow/ScoreLabel
@onready var combo_label: Label = $HUD/TopBar/Margin/VBox/StatsRow/ComboLabel
@onready var counts_label: Label = $HUD/TopBar/Margin/VBox/StatsRow/CountsLabel

@onready var p1_status_label: Label = $HUD/P1Badge/Margin/P1StatusLabel
@onready var p2_status_label: Label = $HUD/P2Badge/Margin/P2StatusLabel
@onready var minimap: Control = $HUD/MinimapPanel/Margin/CampusMinimap
@onready var active_tasks_hud: Control = $HUD/ActiveTasksHUD
@onready var story_toast: PanelContainer = $HUD/StoryToast
@onready var story_toast_label: Label = $HUD/StoryToast/Margin/StoryToastLabel

@onready var map_overlay: ColorRect = $Menus/MapOverlay
@onready var map_level_label: Label = $Menus/MapOverlay/Center/Card/Margin/VBox/Header/MapLevelLabel
@onready var full_map: Control = $Menus/MapOverlay/Center/Card/Margin/VBox/Body/FullCampusMap
@onready var close_map_button: Button = $Menus/MapOverlay/Center/Card/Margin/VBox/CloseMapButton

@onready var tasks_overlay: ColorRect = $Menus/TasksOverlay
@onready var tasks_ref_label: Label = $Menus/TasksOverlay/Center/Card/Margin/VBox/Scroll/TasksRefLabel
@onready var close_tasks_button: Button = $Menus/TasksOverlay/Center/Card/Margin/VBox/CloseTasksButton

@onready var main_menu_overlay: ColorRect = $Menus/MainMenuOverlay
@onready var total_stars_label: Label = $Menus/MainMenuOverlay/StarsPill/Margin/TotalStarsLabel
@onready var logo_float: VBoxContainer = $Menus/MainMenuOverlay/MenuColumn/LogoWrap/LogoFloat
@onready var p1_name_input: LineEdit = $Menus/MainMenuOverlay/PlayersBar/Margin/HBox/P1NameInput
@onready var p2_name_input: LineEdit = $Menus/MainMenuOverlay/PlayersBar/Margin/HBox/P2NameInput
@onready var play_button: Button = $Menus/MainMenuOverlay/MenuColumn/Buttons/PlayButton
@onready var online_coop_button: Button = $Menus/MainMenuOverlay/MenuColumn/Buttons/OnlineCoopButton
@onready var level_select_button: Button = $Menus/MainMenuOverlay/MenuColumn/Buttons/LevelSelectButton
@onready var task_ref_button: Button = $Menus/MainMenuOverlay/MenuColumn/Buttons/TaskRefButton
@onready var how_to_play_button: Button = $Menus/MainMenuOverlay/MenuColumn/Buttons/HowToPlayButton
@onready var credits_button: Button = $Menus/MainMenuOverlay/MenuColumn/Buttons/BottomRow/CreditsButton
@onready var quit_button: Button = $Menus/MainMenuOverlay/MenuColumn/Buttons/BottomRow/QuitButton

@onready var level_select_overlay: ColorRect = $Menus/LevelSelectOverlay
@onready var level_grid: GridContainer = $Menus/LevelSelectOverlay/Center/Card/Margin/VBox/LevelGrid
@onready var level_stars_summary: Label = $Menus/LevelSelectOverlay/Center/Card/Margin/VBox/Header/StarsSummaryLabel
@onready var unlock_all_button: Button = $Menus/LevelSelectOverlay/Center/Card/Margin/VBox/Footer/UnlockAllButton
@onready var level_back_button: Button = $Menus/LevelSelectOverlay/Center/Card/Margin/VBox/Footer/BackButton

@onready var how_to_overlay: ColorRect = $Menus/HowToPlayOverlay
@onready var how_to_back_button: Button = $Menus/HowToPlayOverlay/Center/Card/Margin/VBox/BackButton

@onready var credits_overlay: ColorRect = $Menus/CreditsOverlay
@onready var credits_back_button: Button = $Menus/CreditsOverlay/Center/Card/Margin/VBox/BackButton

@onready var online_overlay: ColorRect = $Menus/OnlineOverlay
@onready var host_name_input: LineEdit = $Menus/OnlineOverlay/Center/Card/Margin/VBox/Columns/HostPanel/Margin/VBox/HostNameRow/HostNameInput
@onready var host_net_option: OptionButton = $Menus/OnlineOverlay/Center/Card/Margin/VBox/Columns/HostPanel/Margin/VBox/HostNetRow/HostNetOption
@onready var host_button: Button = $Menus/OnlineOverlay/Center/Card/Margin/VBox/Columns/HostPanel/Margin/VBox/HostButton
@onready var host_code_label: Label = $Menus/OnlineOverlay/Center/Card/Margin/VBox/Columns/HostPanel/Margin/VBox/HostCodeRow/HostCodeLabel
@onready var copy_code_button: Button = $Menus/OnlineOverlay/Center/Card/Margin/VBox/Columns/HostPanel/Margin/VBox/HostCodeRow/CopyCodeButton
@onready var online_level_option: OptionButton = $Menus/OnlineOverlay/Center/Card/Margin/VBox/Columns/HostPanel/Margin/VBox/LevelRow/OnlineLevelOption
@onready var start_online_button: Button = $Menus/OnlineOverlay/Center/Card/Margin/VBox/Columns/HostPanel/Margin/VBox/StartOnlineButton
@onready var join_name_input: LineEdit = $Menus/OnlineOverlay/Center/Card/Margin/VBox/Columns/JoinPanel/Margin/VBox/JoinNameRow/JoinNameInput
@onready var join_code_input: LineEdit = $Menus/OnlineOverlay/Center/Card/Margin/VBox/Columns/JoinPanel/Margin/VBox/JoinCodeRow/JoinCodeInput
@onready var join_button: Button = $Menus/OnlineOverlay/Center/Card/Margin/VBox/Columns/JoinPanel/Margin/VBox/JoinButton
@onready var online_status_label: Label = $Menus/OnlineOverlay/Center/Card/Margin/VBox/StatusPanel/Margin/VBox/OnlineStatusLabel
@onready var lobby_players_label: Label = $Menus/OnlineOverlay/Center/Card/Margin/VBox/StatusPanel/Margin/VBox/LobbyPlayersLabel
@onready var disconnect_button: Button = $Menus/OnlineOverlay/Center/Card/Margin/VBox/Footer/DisconnectButton
@onready var online_back_button: Button = $Menus/OnlineOverlay/Center/Card/Margin/VBox/Footer/OnlineBackButton

var _host_net_choices: Array[Dictionary] = []

@onready var pause_overlay: ColorRect = $Menus/PauseOverlay
@onready var resume_button: Button = $Menus/PauseOverlay/Center/Card/Margin/VBox/Buttons/ResumeButton
@onready var pause_restart_button: Button = $Menus/PauseOverlay/Center/Card/Margin/VBox/Buttons/RestartButton
@onready var pause_levels_button: Button = $Menus/PauseOverlay/Center/Card/Margin/VBox/Buttons/LevelsButton
@onready var pause_menu_button: Button = $Menus/PauseOverlay/Center/Card/Margin/VBox/Buttons/MainMenuButton

@onready var results_overlay: ColorRect = $Menus/ResultsOverlay
@onready var results_level_label: Label = $Menus/ResultsOverlay/Center/Card/Margin/VBox/LevelLabel
@onready var results_title: Label = $Menus/ResultsOverlay/Center/Card/Margin/VBox/TitleLabel
@onready var stars_label: Label = $Menus/ResultsOverlay/Center/Card/Margin/VBox/StarsLabel
@onready var ending_title_label: Label = $Menus/ResultsOverlay/Center/Card/Margin/VBox/EndingTitleLabel
@onready var epilogue_label: Label = $Menus/ResultsOverlay/Center/Card/Margin/VBox/EpilogueLabel
@onready var results_summary: Label = $Menus/ResultsOverlay/Center/Card/Margin/VBox/SummaryLabel
@onready var next_level_button: Button = $Menus/ResultsOverlay/Center/Card/Margin/VBox/Buttons/NextLevelButton
@onready var replay_button: Button = $Menus/ResultsOverlay/Center/Card/Margin/VBox/Buttons/ReplayButton
@onready var results_levels_button: Button = $Menus/ResultsOverlay/Center/Card/Margin/VBox/Buttons/LevelsButton
@onready var results_menu_button: Button = $Menus/ResultsOverlay/Center/Card/Margin/VBox/Buttons/MainMenuButton

var _p1: CaretakerPlayer
var _p2: CaretakerPlayer
var _level_buttons: Array[Button] = []
var _cam_mode_idx: int = 0
var _p1_cam_yaw: float = PI
var _p2_cam_yaw: float = PI
var _harmony_fill_style: StyleBoxFlat
var _story_toast_timer: float = 0.0
var _menu_anim_time: float = 0.0
var _net_snap_accum: float = 0.0
var _pending_client_minigame_net_id: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	campus_world.process_mode = Node.PROCESS_MODE_PAUSABLE

	# Share P1Viewport's owned 3D world with P2Viewport using find_world_3d()
	p1_viewport.own_world_3d = true
	p2_viewport.world_3d = p1_viewport.find_world_3d()

	_harmony_fill_style = StyleBoxFlat.new()
	_harmony_fill_style.bg_color = Color("#22c55e")
	_harmony_fill_style.set_corner_radius_all(7)
	harmony_bar.add_theme_stylebox_override("fill", _harmony_fill_style)

	_bind_world_references()

	close_map_button.pressed.connect(_close_map_overlay)
	close_tasks_button.pressed.connect(_close_tasks_overlay)
	tasks_ref_label.text = TaskSpawner.get_task_reference_text()

	GameManager.harmony_changed.connect(_on_harmony_changed)
	GameManager.time_changed.connect(_on_time_changed)
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.stats_changed.connect(_on_stats_changed)
	GameManager.game_started.connect(_on_game_started)
	GameManager.game_ended.connect(_on_game_ended)
	GameManager.minigame_requested.connect(_on_minigame_requested)

	p1_name_input.text = GameManager.player1_name
	p2_name_input.text = GameManager.player2_name
	p1_name_input.text_changed.connect(_on_player_names_edited)
	p2_name_input.text_changed.connect(_on_player_names_edited)

	play_button.pressed.connect(_on_play_pressed)
	online_coop_button.pressed.connect(_show_online_overlay)
	level_select_button.pressed.connect(_show_level_select)
	task_ref_button.pressed.connect(_show_tasks_from_menu)
	how_to_play_button.pressed.connect(_show_how_to_play)
	credits_button.pressed.connect(_show_credits)
	quit_button.pressed.connect(_on_quit_pressed)

	host_name_input.text = GameManager.player1_name
	join_name_input.text = GameManager.player2_name
	host_name_input.text_changed.connect(_on_host_name_edited)
	join_name_input.text_changed.connect(_on_join_name_edited)
	host_net_option.item_selected.connect(_on_host_network_selected)
	host_button.pressed.connect(_on_host_room_pressed)
	copy_code_button.pressed.connect(_on_copy_code_pressed)
	start_online_button.pressed.connect(_on_start_online_shift_pressed)
	join_button.pressed.connect(_on_join_room_pressed)
	disconnect_button.pressed.connect(_on_disconnect_pressed)
	online_back_button.pressed.connect(_on_online_back_pressed)
	online_level_option.item_selected.connect(_on_online_level_selected)

	_populate_online_levels()
	_populate_host_network_options()

	NetworkManager.connection_state_changed.connect(_on_net_connection_state_changed)
	NetworkManager.lobby_updated.connect(_on_net_lobby_updated)
	NetworkManager.partner_disconnected.connect(_on_net_partner_disconnected)
	NetworkManager.start_level_received.connect(_on_net_start_level_received)
	NetworkManager.client_level_ready_received.connect(_on_net_client_level_ready)
	NetworkManager.snapshot_received.connect(_on_net_snapshot_received)
	NetworkManager.task_spawn_received.connect(_on_net_task_spawn_received)
	NetworkManager.task_spawn_requested.connect(_on_net_task_spawn_requested)
	NetworkManager.minigame_open_received.connect(_on_net_minigame_open_received)
	NetworkManager.minigame_progress_received.connect(_on_net_minigame_progress_received)
	NetworkManager.minigame_cancel_received.connect(_on_net_minigame_cancel_received)
	NetworkManager.minigame_complete_received.connect(_on_net_minigame_complete_received)
	NetworkManager.pause_state_received.connect(_on_net_pause_state_received)
	NetworkManager.game_ended_received.connect(_on_net_game_ended_received)

	unlock_all_button.pressed.connect(_on_unlock_all_pressed)
	level_back_button.pressed.connect(_show_main_menu)
	how_to_back_button.pressed.connect(_show_main_menu)
	credits_back_button.pressed.connect(_show_main_menu)

	resume_button.pressed.connect(_resume_game)
	pause_restart_button.pressed.connect(_restart_current_level)
	pause_levels_button.pressed.connect(_show_level_select)
	pause_menu_button.pressed.connect(_show_main_menu)

	next_level_button.pressed.connect(_on_next_level_pressed)
	replay_button.pressed.connect(_restart_current_level)
	results_levels_button.pressed.connect(_show_level_select)
	results_menu_button.pressed.connect(_show_main_menu)

	for btn in [play_button, online_coop_button, level_select_button, how_to_play_button, task_ref_button, credits_button, quit_button]:
		if btn != null:
			btn.mouse_entered.connect(_on_menu_btn_hover.bind(btn, true))
			btn.mouse_exited.connect(_on_menu_btn_hover.bind(btn, false))

	_build_level_grid()
	_show_main_menu()


func _on_menu_btn_hover(btn: Button, hovered: bool) -> void:
	if btn == null or not is_instance_valid(btn):
		return
	btn.pivot_offset = btn.size * 0.5
	var target_s := Vector2(1.03, 1.03) if hovered else Vector2.ONE
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(btn, "scale", target_s, 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _physics_process(delta: float) -> void:
	NetworkManager.local_input_blocked = (
		map_overlay.visible
		or tasks_overlay.visible
		or pause_overlay.visible
		or results_overlay.visible
		or online_overlay.visible
		or main_menu_overlay.visible
	)
	if NetworkManager.is_host_connected() and GameManager.state == GameManager.State.PLAYING and not get_tree().paused:
		_net_snap_accum += delta
		if _net_snap_accum >= 0.05:
			_net_snap_accum = 0.0
			if campus_world != null and is_instance_valid(campus_world):
				NetworkManager.broadcast_snapshot(campus_world.build_net_snapshot())


func _process(delta: float) -> void:
	if GameManager.state == GameManager.State.MENU:
		_menu_anim_time += delta
		if logo_float != null:
			logo_float.position.y = sin(_menu_anim_time * 2.1) * 4.5
		return

	if get_tree().paused:
		return

	if _story_toast_timer > 0.0 and story_toast != null:
		_story_toast_timer = maxf(0.0, _story_toast_timer - delta)
		if _story_toast_timer <= 0.0:
			story_toast.visible = false
		elif _story_toast_timer < 0.8:
			story_toast.modulate.a = clampf(_story_toast_timer / 0.8, 0.0, 1.0)
		else:
			story_toast.modulate.a = 1.0

	var is_tpp := _is_tpp_mode()
	var is_host := NetworkManager.is_host()
	var is_client := NetworkManager.is_client()
	if is_instance_valid(_p1):
		if is_tpp:
			_p1_cam_yaw = _update_tpp_camera(p1_camera, _p1, _p1_cam_yaw, delta)
		else:
			_update_camera(p1_camera, _p1.global_position, delta)
		var p1_prefix := ""
		if is_client:
			p1_prefix = "ONLINE HOST • %s" % GameManager.player1_name
		elif is_host:
			if is_tpp:
				p1_prefix = "YOU (HOST) • %s | [W/S]Move [A/D]Turn [E]Use [F]Tool [Q]Toss [R]Emote" % GameManager.player1_name
			else:
				p1_prefix = "YOU (HOST) • %s | [WASD]Move [E]Use [F]Tool [Q]Toss [R]Emote" % GameManager.player1_name
		else:
			if is_tpp:
				p1_prefix = "%s | [W/S]Move [A/D]Turn [E]Use [F]Tool [Q]Toss [R]Emote" % GameManager.player1_name
			else:
				p1_prefix = "%s | [WASD]Move [E]Use [F]Tool [Q]Toss [R]Emote" % GameManager.player1_name
		p1_status_label.text = _format_player_status(p1_prefix, _p1)
	if is_instance_valid(_p2):
		if is_tpp:
			_p2_cam_yaw = _update_tpp_camera(p2_camera, _p2, _p2_cam_yaw, delta)
		else:
			_update_camera(p2_camera, _p2.global_position, delta)
		var p2_prefix := ""
		if is_host:
			p2_prefix = "ONLINE PARTNER • %s" % GameManager.player2_name
		elif is_client:
			p2_prefix = "YOU (CLIENT) • %s | [WASD/Arrows] [E/Ent]Use [F//]Tool [Q/.]Toss [R/']Emote" % GameManager.player2_name
		else:
			if is_tpp:
				p2_prefix = "%s | [Up/Dn]Move [L/R]Turn [Ent]Use [/]Tool [.]Toss [']Emote" % GameManager.player2_name
			else:
				p2_prefix = "%s | [Arrows]Move [Ent]Use [/]Tool [.]Toss [']Emote" % GameManager.player2_name
		p2_status_label.text = _format_player_status(p2_prefix, _p2)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		var mode := DisplayServer.window_get_mode()
		var next_mode := DisplayServer.WINDOW_MODE_WINDOWED if mode == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(next_mode)
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("toggle_camera") and GameManager.state == GameManager.State.PLAYING and not pause_overlay.visible and not map_overlay.visible and not tasks_overlay.visible:
		_toggle_camera_angle()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("toggle_map"):
		if GameManager.state == GameManager.State.PLAYING and not pause_overlay.visible and not tasks_overlay.visible:
			_toggle_map_overlay()
			get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("toggle_tasks"):
		if GameManager.state == GameManager.State.PLAYING and not pause_overlay.visible and not map_overlay.visible:
			_toggle_tasks_overlay()
			get_viewport().set_input_as_handled()
		elif tasks_overlay.visible:
			_close_tasks_overlay()
			get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("ui_cancel"):
		if map_overlay.visible:
			_close_map_overlay()
			get_viewport().set_input_as_handled()
		elif tasks_overlay.visible:
			_close_tasks_overlay()
			get_viewport().set_input_as_handled()
		elif GameManager.state == GameManager.State.PLAYING:
			if pause_overlay.visible:
				_resume_game()
			else:
				_pause_game()
			get_viewport().set_input_as_handled()
		elif level_select_overlay.visible or how_to_overlay.visible or credits_overlay.visible:
			_show_main_menu()
			get_viewport().set_input_as_handled()
		elif online_overlay.visible:
			_on_online_back_pressed()
			get_viewport().set_input_as_handled()


func _is_tpp_mode() -> bool:
	return bool(CAMERA_MODES[_cam_mode_idx].get("is_tpp", false))


func _get_cam_offset() -> Vector3:
	return CAMERA_MODES[_cam_mode_idx]["offset"]


func _apply_camera_mode() -> void:
	var mode: Dictionary = CAMERA_MODES[_cam_mode_idx]
	var is_tpp := bool(mode.get("is_tpp", false))
	var target_fov: float = float(mode["fov"])
	p1_camera.fov = target_fov
	p2_camera.fov = target_fov
	var role_prefix := ""
	if NetworkManager.is_host():
		role_prefix = "ONLINE HOST | "
	elif NetworkManager.is_client():
		role_prefix = "ONLINE CLIENT | "
	pause_hint_label.text = "%s[M] Map | [T] Tasks | [V] %s | [ESC] Pause" % [role_prefix, str(mode["name"])]
	if NetworkManager.is_host():
		if is_instance_valid(_p1) and _p1.has_method("set_tpp_mode"):
			_p1.set_tpp_mode(is_tpp)
	elif NetworkManager.is_client():
		if is_instance_valid(_p2) and _p2.has_method("set_tpp_mode"):
			_p2.set_tpp_mode(is_tpp)
	else:
		if is_instance_valid(_p1) and _p1.has_method("set_tpp_mode"):
			_p1.set_tpp_mode(is_tpp)
		if is_instance_valid(_p2) and _p2.has_method("set_tpp_mode"):
			_p2.set_tpp_mode(is_tpp)
	if campus_world != null and is_instance_valid(campus_world):
		if campus_world.has_method("set_camera_offset"):
			campus_world.call("set_camera_offset", mode["offset"])
		if campus_world.has_method("set_occluder_fade_enabled"):
			campus_world.call("set_occluder_fade_enabled", not is_tpp)


func _toggle_camera_angle() -> void:
	_cam_mode_idx = (_cam_mode_idx + 1) % CAMERA_MODES.size()
	_apply_camera_mode()
	_snap_cameras()


func _bind_world_references() -> void:
	campus_world.process_mode = Node.PROCESS_MODE_PAUSABLE
	p2_viewport.world_3d = p1_viewport.find_world_3d()
	_p1 = campus_world.get_player(1)
	_p2 = campus_world.get_player(2)

	p1_camera.current = true
	p2_camera.current = true
	_apply_camera_mode()
	_snap_cameras()

	p1_indicators.camera = p1_camera
	p1_indicators.player = _p1
	p2_indicators.camera = p2_camera
	p2_indicators.player = _p2

	minimap.campus_world = campus_world
	minimap.player_1 = _p1
	minimap.player_2 = _p2
	full_map.campus_world = campus_world
	full_map.player_1 = _p1
	full_map.player_2 = _p2


func _load_level_world(level_num: int) -> void:
	if campus_world != null and is_instance_valid(campus_world) and campus_world.level_number == level_num:
		return
	var scene_path := LevelData.get_level_scene_path(level_num)
	var packed: PackedScene = load(scene_path)
	if packed == null:
		return
	if campus_world != null and is_instance_valid(campus_world):
		p1_viewport.remove_child(campus_world)
		campus_world.queue_free()
	var next_world := packed.instantiate()
	next_world.name = "KampungWorld"
	next_world.process_mode = Node.PROCESS_MODE_PAUSABLE
	p1_viewport.add_child(next_world)
	p1_viewport.move_child(next_world, 0)
	campus_world = next_world
	_bind_world_references()


func _set_camera_focus(cam: Camera3D, focus: Vector3) -> void:
	cam.global_position = focus + _get_cam_offset()
	cam.look_at(focus, Vector3.UP)


func _snap_cameras() -> void:
	if _is_tpp_mode():
		if is_instance_valid(_p1):
			_p1_cam_yaw = _p1.get_facing_yaw()
			_snap_tpp_camera(p1_camera, _p1, _p1_cam_yaw)
		if is_instance_valid(_p2):
			_p2_cam_yaw = _p2.get_facing_yaw()
			_snap_tpp_camera(p2_camera, _p2, _p2_cam_yaw)
	else:
		if is_instance_valid(_p1):
			_set_camera_focus(p1_camera, _clamp_focus(_p1.global_position))
		if is_instance_valid(_p2):
			_set_camera_focus(p2_camera, _clamp_focus(_p2.global_position))


func _snap_tpp_camera(cam: Camera3D, player: CaretakerPlayer, cam_yaw: float) -> void:
	var mode: Dictionary = CAMERA_MODES[_cam_mode_idx]
	var forward := Vector3(sin(cam_yaw), 0.0, cos(cam_yaw))
	var pivot := player.global_position + Vector3(0.0, 1.55, 0.0)
	var ideal := player.global_position - forward * float(mode["dist"]) + Vector3(0.0, float(mode["height"]), 0.0)
	var desired := _clip_tpp_camera(pivot, ideal)
	var look_target := player.global_position + Vector3(0.0, 1.35, 0.0) + forward * float(mode["look_ahead"])
	cam.global_position = desired
	cam.look_at(look_target, Vector3.UP)


func _update_tpp_camera(cam: Camera3D, player: CaretakerPlayer, cam_yaw: float, delta: float) -> float:
	var mode: Dictionary = CAMERA_MODES[_cam_mode_idx]
	var next_yaw := lerp_angle(cam_yaw, player.get_facing_yaw(), clampf(delta * 9.0, 0.0, 1.0))
	var forward := Vector3(sin(next_yaw), 0.0, cos(next_yaw))
	var pivot := player.global_position + Vector3(0.0, 1.55, 0.0)
	var ideal := player.global_position - forward * float(mode["dist"]) + Vector3(0.0, float(mode["height"]), 0.0)
	var desired := _clip_tpp_camera(pivot, ideal)
	var look_target := player.global_position + Vector3(0.0, 1.35, 0.0) + forward * float(mode["look_ahead"])
	cam.global_position = cam.global_position.lerp(desired, clampf(delta * 12.0, 0.0, 1.0))
	cam.look_at(look_target, Vector3.UP)
	return next_yaw


func _clip_tpp_camera(pivot: Vector3, ideal: Vector3) -> Vector3:
	var dir := ideal - pivot
	var min_t := 1.0

	var half_b: Vector2 = LevelData.WORLD_BOUNDS * 0.5 + Vector2(3.5, 3.0)
	if absf(dir.x) > 0.001:
		for bx in [-half_b.x, half_b.x]:
			var tx: float = (bx - pivot.x) / dir.x
			if tx > 0.05 and tx < min_t:
				min_t = tx
	if absf(dir.z) > 0.001:
		for bz in [-half_b.y, half_b.y]:
			var tz: float = (bz - pivot.z) / dir.z
			if tz > 0.05 and tz < min_t:
				min_t = tz

	if campus_world != null and is_instance_valid(campus_world):
		var cfg: Dictionary = campus_world.current_map_cfg
		for b in cfg.get("buildings", []):
			var bpos: Vector3 = b["pos"]
			var sz: Vector3 = b["size"]
			var bmin := Vector3(bpos.x - sz.x * 0.5 - 0.55, -0.5, bpos.z - sz.z * 0.5 - 0.55)
			var bmax := Vector3(bpos.x + sz.x * 0.5 + 0.55, sz.y + 2.4, bpos.z + sz.z * 0.5 + 0.55)
			var t_hit := _ray_aabb_hit(pivot, dir, bmin, bmax)
			if t_hit > 0.05 and t_hit < min_t:
				min_t = t_hit

	if min_t < 1.0:
		var safe_t := clampf(min_t - 0.06, 0.32, 1.0)
		var clipped := pivot + dir * safe_t
		clipped.y += (1.0 - safe_t) * 1.45
		return clipped
	return ideal


func _ray_aabb_hit(origin: Vector3, dir: Vector3, bmin: Vector3, bmax: Vector3) -> float:
	var tmin := 0.0
	var tmax := 1.0
	for axis in 3:
		var o: float = origin[axis]
		var d: float = dir[axis]
		var mn: float = bmin[axis]
		var mx: float = bmax[axis]
		if absf(d) < 0.0001:
			if o < mn or o > mx:
				return 2.0
		else:
			var t1 := (mn - o) / d
			var t2 := (mx - o) / d
			if t1 > t2:
				var tmp := t1
				t1 = t2
				t2 = tmp
			tmin = maxf(tmin, t1)
			tmax = minf(tmax, t2)
			if tmin > tmax:
				return 2.0
	return tmin if tmin > 0.0 else 2.0


func _update_camera(cam: Camera3D, player_pos: Vector3, delta: float) -> void:
	var offset := _get_cam_offset()
	var focus := _clamp_focus(player_pos)
	var desired := focus + offset
	cam.global_position = cam.global_position.lerp(desired, clampf(delta * 8.5, 0.0, 1.0))
	cam.look_at(cam.global_position - offset, Vector3.UP)


func _on_player_names_edited(_new_text: String) -> void:
	GameManager.set_player_names(p1_name_input.text, p2_name_input.text)


func _clamp_focus(pos: Vector3) -> Vector3:
	return Vector3(clampf(pos.x, -26.0, 26.0), 0.0, clampf(pos.z, -16.5, 17.0))


func _format_player_status(controls: String, player: CaretakerPlayer) -> String:
	if player.carried_task != null and is_instance_valid(player.carried_task):
		var t := player.carried_task
		if (t.mode == CampusTask.Mode.COOP_RELAY or t.mode == CampusTask.Mode.COOP_OVERCOOKED_CHAIN) and not t.has_been_passed:
			return "%s  |  Pass: %s" % [controls, t.title]
		return "%s  |  Carrying: %s" % [controls, t.title]
	return controls


func _close_minigames() -> void:
	if p1_minigame != null:
		p1_minigame.close_panel()
	if p2_minigame != null:
		p2_minigame.close_panel()


func _on_minigame_requested(player: Node, task: Node) -> void:
	if player == null or task == null:
		return
	var pid: int = int(player.get("player_id"))
	if pid == 2 and NetworkManager.is_host_connected():
		if is_instance_valid(_p2) and _p2.has_method("set_minigame_lock"):
			_p2.set_minigame_lock(task)
		if task.has_method("set_minigame_user"):
			task.set_minigame_user(2)
		var nid: int = int(task.get("net_id"))
		if nid > 0:
			NetworkManager.send_open_client_minigame(nid)
		return
	if pid == 1 and p1_minigame != null:
		p1_minigame.open_for(player, task)
	elif pid == 2 and p2_minigame != null:
		p2_minigame.open_for(player, task)


func _hide_all_overlays() -> void:
	main_menu_overlay.visible = false
	online_overlay.visible = false
	level_select_overlay.visible = false
	how_to_overlay.visible = false
	credits_overlay.visible = false
	pause_overlay.visible = false
	results_overlay.visible = false
	map_overlay.visible = false
	tasks_overlay.visible = false
	if story_toast != null:
		story_toast.visible = false
		_story_toast_timer = 0.0


func _show_overlay_animated(overlay: ColorRect) -> void:
	overlay.visible = true
	overlay.modulate = Color(1.0, 1.0, 1.0, 0.0)
	var card := overlay.get_node_or_null("Center/Card") as Control
	if card != null:
		card.pivot_offset = card.size * 0.5
		card.scale = Vector2(0.94, 0.94)
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_parallel(true)
	tw.tween_property(overlay, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if card != null:
		tw.tween_property(card, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _set_game_world_active(active: bool) -> void:
	if split_screen != null:
		split_screen.visible = active
	var mode := SubViewport.UPDATE_ALWAYS if active else SubViewport.UPDATE_DISABLED
	if p1_viewport != null:
		p1_viewport.render_target_update_mode = mode
	if p2_viewport != null:
		p2_viewport.render_target_update_mode = mode


func _show_main_menu() -> void:
	_close_minigames()
	if NetworkManager.is_online():
		NetworkManager.disconnect_game(false)
	GameManager.state = GameManager.State.MENU
	get_tree().paused = true
	_set_game_world_active(false)
	_hide_all_overlays()
	hud_root.visible = false
	_apply_role_button_states()
	p1_name_input.text = GameManager.player1_name
	p2_name_input.text = GameManager.player2_name
	_show_overlay_animated(main_menu_overlay)

	play_button.text = "▶   PLAY LOCAL"
	total_stars_label.text = "★ %d / %d  •  LV %d / %d" % [
		GameManager.get_total_stars(),
		LevelData.get_count() * 3,
		GameManager.unlocked_level,
		LevelData.get_count(),
	]


func _show_level_select() -> void:
	_close_minigames()
	GameManager.state = GameManager.State.MENU
	get_tree().paused = true
	_set_game_world_active(false)
	_hide_all_overlays()
	hud_root.visible = false
	_refresh_level_grid()
	_show_overlay_animated(level_select_overlay)


func _show_how_to_play() -> void:
	_hide_all_overlays()
	_show_overlay_animated(how_to_overlay)


func _show_credits() -> void:
	_hide_all_overlays()
	_show_overlay_animated(credits_overlay)


func _pause_game() -> void:
	if NetworkManager.is_online():
		NetworkManager.request_pause_state(true)
		return
	_apply_role_button_states()
	get_tree().paused = true
	_show_overlay_animated(pause_overlay)


func _resume_game() -> void:
	if NetworkManager.is_online():
		NetworkManager.request_pause_state(false)
		return
	pause_overlay.visible = false
	get_tree().paused = false


func _toggle_map_overlay() -> void:
	if map_overlay.visible:
		_close_map_overlay()
	else:
		var cfg := LevelData.get_level(GameManager.current_level)
		var mood_pal := LevelData.get_mood_palette(str(cfg["mood"]))
		var outfit_lbl := LevelData.get_outfit_label(str(cfg.get("outfit", "casual_kampung")))
		map_level_label.text = "LV %d: %s (%s • %s)" % [GameManager.current_level, cfg["title"], mood_pal["label"], outfit_lbl]
		if not NetworkManager.is_online():
			get_tree().paused = true
		_show_overlay_animated(map_overlay)


func _close_map_overlay() -> void:
	map_overlay.visible = false
	if not NetworkManager.is_online() and GameManager.state == GameManager.State.PLAYING and not pause_overlay.visible and not tasks_overlay.visible:
		get_tree().paused = false


func _show_tasks_from_menu() -> void:
	_hide_all_overlays()
	_show_overlay_animated(tasks_overlay)


func _toggle_tasks_overlay() -> void:
	if tasks_overlay.visible:
		_close_tasks_overlay()
	else:
		if not NetworkManager.is_online():
			get_tree().paused = true
		_show_overlay_animated(tasks_overlay)


func _close_tasks_overlay() -> void:
	tasks_overlay.visible = false
	if GameManager.state == GameManager.State.MENU:
		_show_main_menu()
	elif not NetworkManager.is_online() and GameManager.state == GameManager.State.PLAYING and not pause_overlay.visible and not map_overlay.visible:
		get_tree().paused = false


func _on_play_pressed() -> void:
	if NetworkManager.is_online():
		NetworkManager.disconnect_game(false)
	_start_level(1)


func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_unlock_all_pressed() -> void:
	GameManager.unlock_all_levels()
	_refresh_level_grid()


func _restart_current_level() -> void:
	_start_level(GameManager.current_level)


func _on_next_level_pressed() -> void:
	var nxt := mini(LevelData.get_count(), GameManager.current_level + 1)
	_start_level(nxt)


func _start_level(level_num: int) -> void:
	_close_minigames()
	_pending_client_minigame_net_id = 0
	_net_snap_accum = 0.0
	get_viewport().gui_release_focus()
	var cfg := LevelData.get_level(level_num)
	if NetworkManager.is_host_connected():
		NetworkManager.broadcast_start_level(level_num)
	_hide_all_overlays()
	_set_game_world_active(true)
	hud_root.visible = true
	get_tree().paused = false
	_load_level_world(level_num)
	GameManager.start_level(level_num)
	campus_world.reset_world(cfg)
	if NetworkManager.is_client_connected():
		NetworkManager.send_client_level_ready(level_num)
	active_tasks_hud.sync_cards()
	level_badge_label.text = "LV %d: %s (%s)" % [level_num, cfg["title"], LevelData.get_outfit_label(str(cfg.get("outfit", "casual_kampung")))]
	if story_toast != null and story_toast_label != null:
		story_toast_label.text = LevelData.get_story_briefing(level_num)
		story_toast.modulate.a = 1.0
		story_toast.visible = true
		_story_toast_timer = 5.5
	_apply_role_button_states()
	_apply_camera_mode()
	_snap_cameras()


func _start_game() -> void:
	_start_level(GameManager.current_level)


func _build_level_grid() -> void:
	for child in level_grid.get_children():
		child.queue_free()
	_level_buttons.clear()

	for i in range(1, LevelData.get_count() + 1):
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(170, 110)
		btn.clip_text = false
		btn.add_theme_font_size_override("font_size", 13)
		btn.pressed.connect(_on_level_card_pressed.bind(i))
		level_grid.add_child(btn)
		_level_buttons.append(btn)

	_refresh_level_grid()


func _refresh_level_grid() -> void:
	level_stars_summary.text = "Total Stars: ★ %d / %d" % [
		GameManager.get_total_stars(),
		LevelData.get_count() * 3,
	]
	for i in _level_buttons.size():
		var lv := i + 1
		var cfg := LevelData.get_level(lv)
		var unlocked := GameManager.is_level_unlocked(lv)
		var stars := GameManager.get_level_stars(lv)
		var mood_pal := LevelData.get_mood_palette(str(cfg["mood"]))
		var btn := _level_buttons[i]
		btn.disabled = not unlocked

		var star_str := ""
		if unlocked:
			for s in 3:
				star_str += "★ " if s < stars else "☆ "
			star_str = star_str.strip_edges()
			var card_st := StyleBoxFlat.new()
			var accent: Color = mood_pal["sky_horizon"]
			card_st.bg_color = Color(0.075, 0.155, 0.225, 0.96)
			card_st.border_color = Color(accent.r, accent.g, accent.b, 0.72)
			card_st.set_border_width_all(2)
			card_st.border_width_top = 4
			card_st.set_corner_radius_all(12)
			card_st.content_margin_left = 10
			card_st.content_margin_right = 10
			card_st.content_margin_top = 8
			card_st.content_margin_bottom = 8
			btn.add_theme_stylebox_override("normal", card_st)
		else:
			star_str = "LOCKED"
			btn.remove_theme_stylebox_override("normal")

		btn.text = "LV %d: %s\n%s\n%s  •  %s" % [
			lv,
			cfg["title"],
			cfg.get("map_name", "Kampung"),
			mood_pal["label"],
			star_str,
		]


func _on_level_card_pressed(level_num: int) -> void:
	if GameManager.is_level_unlocked(level_num):
		_start_level(level_num)


func _on_game_started() -> void:
	_snap_cameras()


func _on_harmony_changed(value: float) -> void:
	harmony_bar.value = value
	harmony_label.text = "%d%%" % int(round(value))
	if _harmony_fill_style != null:
		if value >= 65.0:
			_harmony_fill_style.bg_color = Color("#22c55e")
		elif value >= 35.0:
			_harmony_fill_style.bg_color = Color("#facc15")
		else:
			_harmony_fill_style.bg_color = Color("#ef4444")


func _on_time_changed(seconds: float) -> void:
	var total := int(ceil(seconds))
	var mins := int(floor(float(total) / 60.0))
	var secs := total % 60
	timer_label.text = "Shift: %02d:%02d" % [mins, secs]


func _on_score_changed(new_score: int) -> void:
	score_label.text = "Score: %d" % new_score


func _on_stats_changed() -> void:
	var mult := GameManager.get_combo_multiplier()
	if GameManager.combo_count >= 2:
		combo_label.text = "Combo x%.1f!" % mult
		combo_label.visible = true
	else:
		combo_label.visible = false
	counts_label.text = "Ma'ruf: %d | Mungkar: %d | 2P Co-op: %d" % [
		GameManager.maruf_completed,
		GameManager.mungkar_stopped,
		GameManager.coop_completed,
	]


func _on_game_ended(won: bool, stars: int) -> void:
	_close_minigames()
	get_tree().paused = true
	_apply_role_button_states()
	_show_overlay_animated(results_overlay)
	var cfg := LevelData.get_level(GameManager.current_level)
	results_level_label.text = "Level %d — %s (%s)" % [GameManager.current_level, cfg["title"], cfg.get("map_name", "")]

	if won:
		results_title.text = "Shift Complete! Kampung Harmony Preserved!"
		results_title.add_theme_color_override("font_color", Color("#4ade80"))
		var filled := ""
		for i in 3:
			filled += "★ " if i < stars else "☆ "
		stars_label.text = filled.strip_edges()
	else:
		results_title.text = "Kampung Harmony Depleted!"
		results_title.add_theme_color_override("font_color", Color("#f87171"))
		stars_label.text = "☆ ☆ ☆"

	next_level_button.visible = won and GameManager.current_level < LevelData.get_count()

	var ending := GameManager.get_narrative_ending(won)
	if ending_title_label != null:
		ending_title_label.text = str(ending.get("title", "Kampung Caretakers"))
		ending_title_label.add_theme_color_override("font_color", ending.get("color", Color("#4ade80")))
	if epilogue_label != null:
		epilogue_label.text = str(ending.get("epilogue", ""))

	results_summary.text = (
		"Caretakers: %s & %s  |  Final Harmony: %d%%\n"
		+ "Amar Ma'ruf: %d  |  Nahi Mungkar: %d  |  2P Co-op: %d\n"
		+ "Moral Choices (Hikmah / Example / Firm): %d / %d / %d  |  Emotes: %d\n"
		+ "Total Score: %d"
	) % [
		GameManager.player1_name,
		GameManager.player2_name,
		int(round(GameManager.harmony)),
		GameManager.maruf_completed,
		GameManager.mungkar_stopped,
		GameManager.coop_completed,
		GameManager.hikmah_choices,
		GameManager.example_choices,
		GameManager.firm_choices,
		GameManager.emotes_used,
		GameManager.score,
	]


# --- Online Split-Screen Co-op UI & Callbacks ---

func _populate_online_levels() -> void:
	online_level_option.clear()
	for i in range(1, LevelData.get_count() + 1):
		var cfg := LevelData.get_level(i)
		online_level_option.add_item("LV %d: %s" % [i, str(cfg.get("title", "Kampung"))], i)
	online_level_option.select(0)


func _apply_role_button_states() -> void:
	var is_client := NetworkManager.is_client()
	var is_online := NetworkManager.is_online()
	pause_restart_button.disabled = is_client
	pause_levels_button.disabled = is_client
	next_level_button.disabled = is_client
	replay_button.disabled = is_client
	results_levels_button.disabled = is_client
	var menu_txt := "Disconnect & Main Menu" if is_online else "Main Menu"
	pause_menu_button.text = menu_txt
	results_menu_button.text = menu_txt


func _populate_host_network_options() -> void:
	_host_net_choices = NetworkManager.get_host_network_choices()
	host_net_option.clear()
	for i in _host_net_choices.size():
		host_net_option.add_item(str(_host_net_choices[i]["label"]), i)
	if _host_net_choices.size() > 0:
		host_net_option.select(0)
		_update_host_code_preview()


func _get_selected_host_choice() -> Dictionary:
	if _host_net_choices.is_empty():
		var fallback_ip := NetworkManager.get_local_ipv4()
		return {"label": "Wi-Fi / LAN", "ip": fallback_ip, "code": NetworkManager.encode_room_code(fallback_ip)}
	var idx := clampi(host_net_option.selected, 0, _host_net_choices.size() - 1)
	return _host_net_choices[idx]


func _update_host_code_preview() -> void:
	var code_str := NetworkManager.active_room_code
	if code_str.is_empty():
		code_str = str(_get_selected_host_choice().get("code", "LOCAL"))
	host_code_label.text = "Room Code:  %s" % code_str


func _on_host_network_selected(_index: int) -> void:
	_update_host_code_preview()


func _show_online_overlay() -> void:
	_close_minigames()
	GameManager.state = GameManager.State.MENU
	get_tree().paused = true
	_set_game_world_active(false)
	_hide_all_overlays()
	hud_root.visible = false
	host_name_input.text = GameManager.player1_name
	join_name_input.text = GameManager.player2_name
	_populate_host_network_options()
	_refresh_online_controls()
	_show_overlay_animated(online_overlay)


func _refresh_online_controls() -> void:
	var is_online := NetworkManager.is_online()
	var is_host := NetworkManager.is_host()
	var is_host_ready := NetworkManager.is_host_connected()
	host_button.disabled = is_online
	join_button.disabled = is_online
	host_net_option.disabled = is_online
	join_code_input.editable = not is_online
	online_level_option.disabled = NetworkManager.is_client()
	start_online_button.disabled = not (is_host and is_host_ready)
	disconnect_button.visible = is_online
	_update_host_code_preview()


func _on_host_name_edited(new_text: String) -> void:
	GameManager.set_player_names(new_text, GameManager.player2_name)
	p1_name_input.text = GameManager.player1_name
	if NetworkManager.is_host_connected():
		NetworkManager.broadcast_lobby_info()
	elif NetworkManager.is_host():
		_on_net_lobby_updated(GameManager.player1_name, "Waiting...", NetworkManager.selected_online_level, false)


func _on_join_name_edited(new_text: String) -> void:
	GameManager.set_player_names(GameManager.player1_name, new_text)
	p2_name_input.text = GameManager.player2_name
	if NetworkManager.is_client_connected():
		NetworkManager.send_client_name(GameManager.player2_name)


func _on_host_room_pressed() -> void:
	GameManager.set_player_names(host_name_input.text, GameManager.player2_name)
	var choice := _get_selected_host_choice()
	var idx := maxi(0, online_level_option.selected)
	NetworkManager.selected_online_level = online_level_option.get_item_id(idx)
	NetworkManager.host_room(str(choice.get("ip", "")), NetworkManager.DEFAULT_PORT)
	_refresh_online_controls()


func _on_copy_code_pressed() -> void:
	var code_str := NetworkManager.active_room_code
	if code_str.is_empty():
		code_str = str(_get_selected_host_choice().get("code", "LOCAL"))
	DisplayServer.clipboard_set(code_str)
	online_status_label.text = "Copied Room Code (%s) to clipboard!" % code_str
	online_status_label.add_theme_color_override("font_color", Color("#4ade80"))


func _on_online_level_selected(index: int) -> void:
	var lv := online_level_option.get_item_id(index)
	NetworkManager.set_host_selected_level(lv)


func _on_start_online_shift_pressed() -> void:
	if not NetworkManager.is_host_connected():
		return
	var idx := maxi(0, online_level_option.selected)
	var lv := online_level_option.get_item_id(idx)
	_start_level(lv)


func _on_join_room_pressed() -> void:
	GameManager.set_player_names(GameManager.player1_name, join_name_input.text)
	NetworkManager.join_by_room_code(join_code_input.text)
	_refresh_online_controls()


func _on_disconnect_pressed() -> void:
	NetworkManager.disconnect_game(true)
	_refresh_online_controls()


func _on_online_back_pressed() -> void:
	if NetworkManager.is_online():
		NetworkManager.disconnect_game(false)
	_show_main_menu()


func _on_net_connection_state_changed(status_text: String, status_kind: String) -> void:
	online_status_label.text = status_text
	match status_kind:
		"connected":
			online_status_label.add_theme_color_override("font_color", Color("#4ade80"))
		"error":
			online_status_label.add_theme_color_override("font_color", Color("#fb7185"))
		"waiting":
			online_status_label.add_theme_color_override("font_color", Color("#facc15"))
		_:
			online_status_label.add_theme_color_override("font_color", Color("#cbd5e1"))
	_refresh_online_controls()


func _on_net_lobby_updated(p1_name: String, p2_name: String, level_num: int, partner_connected: bool) -> void:
	var status_p2 := p2_name if partner_connected else "Waiting..."
	lobby_players_label.text = "P1 (Host): %s   •   P2 (Client): %s   •   LV %d" % [p1_name, status_p2, level_num]
	for i in online_level_option.item_count:
		if online_level_option.get_item_id(i) == level_num:
			online_level_option.select(i)
			break
	_refresh_online_controls()


func _on_net_partner_disconnected(reason: String) -> void:
	if GameManager.state != GameManager.State.MENU:
		_close_minigames()
		GameManager.state = GameManager.State.MENU
		get_tree().paused = true
		_set_game_world_active(false)
		_hide_all_overlays()
		hud_root.visible = false
		_show_overlay_animated(online_overlay)
	online_status_label.text = reason
	online_status_label.add_theme_color_override("font_color", Color("#fb7185"))
	_refresh_online_controls()


func _on_net_start_level_received(level_num: int, p1_name: String, p2_name: String) -> void:
	GameManager.set_player_names(p1_name, p2_name)
	_start_level(level_num)


func _on_net_client_level_ready(level_num: int) -> void:
	if not NetworkManager.is_host_connected() or level_num != GameManager.current_level:
		return
	if campus_world == null or not is_instance_valid(campus_world):
		return
	var spawns: Array[Dictionary] = campus_world.get_all_task_spawn_dicts()
	for sd in spawns:
		NetworkManager.send_task_spawn(sd)
	NetworkManager.broadcast_snapshot(campus_world.build_net_snapshot())


func _on_net_snapshot_received(snap: Dictionary) -> void:
	if not NetworkManager.is_client() or GameManager.state != GameManager.State.PLAYING:
		return
	if campus_world != null and is_instance_valid(campus_world):
		campus_world.apply_net_snapshot(snap)


func _on_net_task_spawn_received(spawn_dict: Dictionary) -> void:
	if not NetworkManager.is_client():
		return
	if campus_world == null or not is_instance_valid(campus_world):
		return
	var t: CampusTask = campus_world.spawn_network_task(spawn_dict)
	if t != null and _pending_client_minigame_net_id > 0 and t.net_id == _pending_client_minigame_net_id:
		_pending_client_minigame_net_id = 0
		if p2_minigame != null and is_instance_valid(_p2):
			p2_minigame.open_for(_p2, t)


func _on_net_task_spawn_requested(net_id: int) -> void:
	if not NetworkManager.is_host_connected():
		return
	if campus_world == null or not is_instance_valid(campus_world):
		return
	var sd: Dictionary = campus_world.get_task_spawn_dict(net_id)
	if not sd.is_empty():
		NetworkManager.send_task_spawn(sd)


func _on_net_minigame_open_received(task_net_id: int) -> void:
	if not NetworkManager.is_client() or campus_world == null or not is_instance_valid(campus_world):
		return
	var t: CampusTask = campus_world.find_task_by_net_id(task_net_id)
	if t != null and p2_minigame != null and is_instance_valid(_p2):
		p2_minigame.open_for(_p2, t)
	else:
		_pending_client_minigame_net_id = task_net_id
		NetworkManager.request_task_spawn(task_net_id)


func _on_net_minigame_progress_received(task_net_id: int, ratio: float) -> void:
	if not NetworkManager.is_host() or campus_world == null or not is_instance_valid(campus_world):
		return
	var t: CampusTask = campus_world.find_task_by_net_id(task_net_id)
	if t != null and not bool(t.get("_completed")):
		t.progress = maxf(1.0, t.duration) * clampf(ratio, 0.0, 1.0)


func _on_net_minigame_cancel_received(task_net_id: int) -> void:
	if not NetworkManager.is_host() or campus_world == null or not is_instance_valid(campus_world):
		return
	var t: CampusTask = campus_world.find_task_by_net_id(task_net_id)
	if t != null:
		t.clear_minigame_user(2)
	if is_instance_valid(_p2):
		_p2.set_minigame_lock(null)


func _on_net_minigame_complete_received(task_net_id: int, moral_style: String, harm: float, score_val: int, reply: String) -> void:
	if not NetworkManager.is_host() or campus_world == null or not is_instance_valid(campus_world):
		return
	var t: CampusTask = campus_world.find_task_by_net_id(task_net_id)
	if is_instance_valid(_p2):
		_p2.set_minigame_lock(null)
	if t == null or bool(t.get("_completed")):
		return
	if not moral_style.is_empty():
		GameManager.record_moral_choice(moral_style)
		t.harmony_reward = harm
		t.score_reward = score_val
		if not reply.is_empty():
			t.npc_happy_msg = reply
	t.complete_minigame(2)
	if is_instance_valid(_p2):
		_p2.trigger_hop()


func _on_net_pause_state_received(is_paused: bool, _actor_label: String) -> void:
	if GameManager.state != GameManager.State.PLAYING:
		return
	if is_paused:
		_apply_role_button_states()
		get_tree().paused = true
		_show_overlay_animated(pause_overlay)
	else:
		pause_overlay.visible = false
		get_tree().paused = false


func _on_net_game_ended_received(won: bool, stars: int, summary: Dictionary) -> void:
	if not NetworkManager.is_client():
		return
	GameManager.apply_client_game_ended(won, stars, summary)
