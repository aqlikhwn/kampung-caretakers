extends Node

enum NetMode { OFFLINE, HOST, CLIENT }

const DEFAULT_PORT := 7777

signal connection_state_changed(status_text: String, status_kind: String)
signal lobby_updated(p1_name: String, p2_name: String, level_num: int, partner_connected: bool)
signal partner_disconnected(reason: String)
signal start_level_received(level_num: int, p1_name: String, p2_name: String)
signal client_level_ready_received(level_num: int)
signal snapshot_received(snap: Dictionary)
signal task_spawn_received(spawn_dict: Dictionary)
signal task_spawn_requested(net_id: int)
signal minigame_open_received(task_net_id: int)
signal minigame_progress_received(task_net_id: int, ratio: float)
signal minigame_cancel_received(task_net_id: int)
signal minigame_complete_received(task_net_id: int, moral_style: String, harm: float, score: int, reply: String)
signal pause_state_received(is_paused: bool, actor_label: String)
signal game_ended_received(won: bool, stars: int, summary: Dictionary)

var mode: NetMode = NetMode.OFFLINE
var remote_peer_id: int = 0
var is_connected_to_partner: bool = false
var selected_online_level: int = 1
var local_input_blocked: bool = false

var _remote_p2_state: Dictionary = {
	"up": 0.0,
	"down": 0.0,
	"left": 0.0,
	"right": 0.0,
	"interact_held": false,
	"action_held": false,
	"tpp_mode": true,
}
var _remote_p2_taps: Dictionary = {
	"interact": false,
	"action": false,
	"pass": false,
	"dash": false,
	"emote": false,
}

var _client_input_accum: float = 0.0
var _last_sent_held: int = -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)


func _reset_remote_input_buffers() -> void:
	_remote_p2_state = {
		"up": 0.0,
		"down": 0.0,
		"left": 0.0,
		"right": 0.0,
		"interact_held": false,
		"action_held": false,
		"tpp_mode": true,
	}
	_remote_p2_taps = {
		"interact": false,
		"action": false,
		"pass": false,
		"dash": false,
		"emote": false,
	}
	_client_input_accum = 0.0
	_last_sent_held = -1


func is_online() -> bool:
	return mode != NetMode.OFFLINE


func is_host() -> bool:
	return mode == NetMode.HOST


func is_host_connected() -> bool:
	return mode == NetMode.HOST and is_connected_to_partner and remote_peer_id > 0


func is_client() -> bool:
	return mode == NetMode.CLIENT


func is_client_connected() -> bool:
	return mode == NetMode.CLIENT and is_connected_to_partner


func is_authority() -> bool:
	return mode != NetMode.CLIENT


func get_local_ipv4() -> String:
	var fallback := "127.0.0.1"
	for addr in IP.get_local_addresses():
		var s := str(addr).strip_edges()
		if s.contains(":") or s.begins_with("127.") or s.is_empty():
			continue
		if s.begins_with("192.168.") or s.begins_with("10."):
			return s
		if s.begins_with("172."):
			var parts := s.split(".")
			if parts.size() == 4:
				var second := int(parts[1])
				if second >= 16 and second <= 31:
					return s
		if fallback == "127.0.0.1":
			fallback = s
	return fallback


func host_game(port: int = DEFAULT_PORT) -> Error:
	disconnect_game(false)
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(port, 1)
	if err != OK:
		connection_state_changed.emit("Failed to host on port %d (code %d)." % [port, err], "error")
		return err
	multiplayer.multiplayer_peer = peer
	mode = NetMode.HOST
	is_connected_to_partner = false
	remote_peer_id = 0
	_reset_remote_input_buffers()
	connection_state_changed.emit("Hosting on %s:%d — Waiting for Player 2..." % [get_local_ipv4(), port], "waiting")
	lobby_updated.emit(GameManager.player1_name, "Waiting...", selected_online_level, false)
	return OK


func join_game(ip: String, port: int = DEFAULT_PORT) -> Error:
	disconnect_game(false)
	var clean_ip := ip.strip_edges()
	if clean_ip.is_empty():
		clean_ip = "127.0.0.1"
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_client(clean_ip, port)
	if err != OK:
		connection_state_changed.emit("Could not start connection to %s:%d (code %d)." % [clean_ip, port, err], "error")
		return err
	multiplayer.multiplayer_peer = peer
	mode = NetMode.CLIENT
	is_connected_to_partner = false
	remote_peer_id = 1
	_reset_remote_input_buffers()
	connection_state_changed.emit("Connecting to %s:%d..." % [clean_ip, port], "waiting")
	return OK


func disconnect_game(emit_idle: bool = true) -> void:
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
	mode = NetMode.OFFLINE
	remote_peer_id = 0
	is_connected_to_partner = false
	local_input_blocked = false
	_reset_remote_input_buffers()
	if emit_idle:
		connection_state_changed.emit("Offline — Host a room or join with your partner's IP.", "idle")
		lobby_updated.emit(GameManager.player1_name, GameManager.player2_name, selected_online_level, false)


func _on_peer_connected(id: int) -> void:
	if mode == NetMode.HOST:
		remote_peer_id = id
		is_connected_to_partner = true
		_reset_remote_input_buffers()
		connection_state_changed.emit("Player 2 connected! Ready to start.", "connected")
		lobby_updated.emit(GameManager.player1_name, GameManager.player2_name, selected_online_level, true)
		broadcast_lobby_info()


func _on_peer_disconnected(id: int) -> void:
	if mode == NetMode.HOST and id == remote_peer_id:
		remote_peer_id = 0
		is_connected_to_partner = false
		_reset_remote_input_buffers()
		connection_state_changed.emit("Player 2 disconnected. Waiting for a partner to rejoin...", "waiting")
		lobby_updated.emit(GameManager.player1_name, "Waiting...", selected_online_level, false)
		partner_disconnected.emit("Player 2 disconnected from the room.")


func _on_connected_to_server() -> void:
	if mode == NetMode.CLIENT:
		is_connected_to_partner = true
		remote_peer_id = 1
		connection_state_changed.emit("Connected to Host! Waiting for Host to start shift...", "connected")
		_rpc_client_hello.rpc_id(1, GameManager.player2_name)


func _on_connection_failed() -> void:
	disconnect_game(false)
	connection_state_changed.emit("Connection failed! Check Host IP, Port (UDP), and Firewall.", "error")


func _on_server_disconnected() -> void:
	disconnect_game(false)
	connection_state_changed.emit("Disconnected: Host closed the room.", "error")
	partner_disconnected.emit("Host closed the room.")


# --- Lobby & Names ---

func set_host_selected_level(lv: int) -> void:
	selected_online_level = clampi(lv, 1, LevelData.get_count())
	if is_host_connected():
		broadcast_lobby_info()
	elif is_host():
		lobby_updated.emit(GameManager.player1_name, "Waiting...", selected_online_level, false)


func broadcast_lobby_info() -> void:
	if is_host_connected():
		_rpc_lobby_info.rpc_id(remote_peer_id, GameManager.player1_name, GameManager.player2_name, selected_online_level)


func send_client_name(cname: String) -> void:
	if is_client_connected():
		_rpc_client_hello.rpc_id(1, cname)


@rpc("any_peer", "call_remote", "reliable")
func _rpc_client_hello(client_name: String) -> void:
	if not multiplayer.is_server():
		return
	GameManager.set_player_names(GameManager.player1_name, client_name)
	lobby_updated.emit(GameManager.player1_name, GameManager.player2_name, selected_online_level, true)
	broadcast_lobby_info()


@rpc("authority", "call_remote", "reliable")
func _rpc_lobby_info(p1_name: String, p2_name: String, level_num: int) -> void:
	GameManager.set_player_names(p1_name, p2_name)
	selected_online_level = clampi(level_num, 1, LevelData.get_count())
	lobby_updated.emit(p1_name, p2_name, selected_online_level, true)


# --- Shift Start & Ready ---

func broadcast_start_level(level_num: int) -> void:
	if is_host_connected():
		_rpc_start_level.rpc_id(remote_peer_id, level_num, GameManager.player1_name, GameManager.player2_name)


@rpc("authority", "call_remote", "reliable")
func _rpc_start_level(level_num: int, p1_name: String, p2_name: String) -> void:
	start_level_received.emit(level_num, p1_name, p2_name)


func send_client_level_ready(level_num: int) -> void:
	if is_client_connected():
		_rpc_client_level_ready.rpc_id(1, level_num)


@rpc("any_peer", "call_remote", "reliable")
func _rpc_client_level_ready(level_num: int) -> void:
	if not multiplayer.is_server():
		return
	client_level_ready_received.emit(level_num)


# --- Client P2 Input Streaming ---

func send_client_input_state(
	delta: float,
	up: float,
	down: float,
	left: float,
	right: float,
	interact_held: bool,
	action_held: bool,
	tpp_mode: bool
) -> void:
	if not is_client_connected():
		return
	_client_input_accum += delta
	var held_mask := (1 if interact_held else 0) | (2 if action_held else 0) | (4 if tpp_mode else 0)
	if held_mask != _last_sent_held or _client_input_accum >= 0.033:
		_last_sent_held = held_mask
		_client_input_accum = 0.0
		_rpc_client_input_state.rpc_id(1, up, down, left, right, interact_held, action_held, tpp_mode)


func send_client_input_tap(action_kind: String) -> void:
	if is_client_connected():
		_rpc_client_input_tap.rpc_id(1, action_kind)


@rpc("any_peer", "call_remote", "unreliable_ordered")
func _rpc_client_input_state(
	up: float,
	down: float,
	left: float,
	right: float,
	interact_held: bool,
	action_held: bool,
	tpp_mode: bool
) -> void:
	if not multiplayer.is_server():
		return
	_remote_p2_state["up"] = clampf(up, 0.0, 1.0)
	_remote_p2_state["down"] = clampf(down, 0.0, 1.0)
	_remote_p2_state["left"] = clampf(left, 0.0, 1.0)
	_remote_p2_state["right"] = clampf(right, 0.0, 1.0)
	_remote_p2_state["interact_held"] = interact_held
	_remote_p2_state["action_held"] = action_held
	_remote_p2_state["tpp_mode"] = tpp_mode


@rpc("any_peer", "call_remote", "reliable")
func _rpc_client_input_tap(action_kind: String) -> void:
	if not multiplayer.is_server():
		return
	if _remote_p2_taps.has(action_kind):
		_remote_p2_taps[action_kind] = true


func consume_remote_p2_input() -> Dictionary:
	var out := {
		"up": float(_remote_p2_state["up"]),
		"down": float(_remote_p2_state["down"]),
		"left": float(_remote_p2_state["left"]),
		"right": float(_remote_p2_state["right"]),
		"interact_held": bool(_remote_p2_state["interact_held"]),
		"action_held": bool(_remote_p2_state["action_held"]),
		"tpp_mode": bool(_remote_p2_state["tpp_mode"]),
		"interact_just": bool(_remote_p2_taps["interact"]),
		"action_just": bool(_remote_p2_taps["action"]),
		"pass_just": bool(_remote_p2_taps["pass"]),
		"dash_just": bool(_remote_p2_taps["dash"]),
		"emote_just": bool(_remote_p2_taps["emote"]),
	}
	for k in _remote_p2_taps.keys():
		_remote_p2_taps[k] = false
	return out


# --- World Snapshots & Task Spawn Sync ---

func broadcast_snapshot(snap: Dictionary) -> void:
	if is_host_connected():
		_rpc_snapshot.rpc_id(remote_peer_id, snap)


@rpc("authority", "call_remote", "unreliable_ordered")
func _rpc_snapshot(snap: Dictionary) -> void:
	snapshot_received.emit(snap)


func send_task_spawn(spawn_dict: Dictionary) -> void:
	if is_host_connected():
		_rpc_task_spawn.rpc_id(remote_peer_id, spawn_dict)


@rpc("authority", "call_remote", "reliable")
func _rpc_task_spawn(spawn_dict: Dictionary) -> void:
	task_spawn_received.emit(spawn_dict)


func request_task_spawn(net_id: int) -> void:
	if is_client_connected():
		_rpc_request_task_spawn.rpc_id(1, net_id)


@rpc("any_peer", "call_remote", "reliable")
func _rpc_request_task_spawn(net_id: int) -> void:
	if not multiplayer.is_server():
		return
	task_spawn_requested.emit(net_id)


# --- Minigame Sync ---

func send_open_client_minigame(task_net_id: int) -> void:
	if is_host_connected():
		_rpc_open_client_minigame.rpc_id(remote_peer_id, task_net_id)


@rpc("authority", "call_remote", "reliable")
func _rpc_open_client_minigame(task_net_id: int) -> void:
	minigame_open_received.emit(task_net_id)


func send_client_minigame_progress(task_net_id: int, ratio: float) -> void:
	if is_client_connected():
		_rpc_client_minigame_progress.rpc_id(1, task_net_id, ratio)


@rpc("any_peer", "call_remote", "unreliable_ordered")
func _rpc_client_minigame_progress(task_net_id: int, ratio: float) -> void:
	if not multiplayer.is_server():
		return
	minigame_progress_received.emit(task_net_id, ratio)


func send_client_minigame_cancel(task_net_id: int) -> void:
	if is_client_connected():
		_rpc_client_minigame_cancel.rpc_id(1, task_net_id)


@rpc("any_peer", "call_remote", "reliable")
func _rpc_client_minigame_cancel(task_net_id: int) -> void:
	if not multiplayer.is_server():
		return
	minigame_cancel_received.emit(task_net_id)


func send_client_minigame_complete(task_net_id: int, moral_style: String, harm: float, score_val: int, reply: String) -> void:
	if is_client_connected():
		_rpc_client_minigame_complete.rpc_id(1, task_net_id, moral_style, harm, score_val, reply)


@rpc("any_peer", "call_remote", "reliable")
func _rpc_client_minigame_complete(task_net_id: int, moral_style: String, harm: float, score_val: int, reply: String) -> void:
	if not multiplayer.is_server():
		return
	minigame_complete_received.emit(task_net_id, moral_style, harm, score_val, reply)


# --- Pause, Game End, FX & SFX Mirrors ---

func request_pause_state(should_pause: bool) -> void:
	if is_host_connected():
		pause_state_received.emit(should_pause, GameManager.player1_name)
		_rpc_pause_state.rpc_id(remote_peer_id, should_pause, GameManager.player1_name)
	elif is_client_connected():
		_rpc_request_pause.rpc_id(1, should_pause)


@rpc("any_peer", "call_remote", "reliable")
func _rpc_request_pause(should_pause: bool) -> void:
	if not multiplayer.is_server():
		return
	pause_state_received.emit(should_pause, GameManager.player2_name)
	if is_host_connected():
		_rpc_pause_state.rpc_id(remote_peer_id, should_pause, GameManager.player2_name)


@rpc("authority", "call_remote", "reliable")
func _rpc_pause_state(is_paused: bool, actor_label: String) -> void:
	pause_state_received.emit(is_paused, actor_label)


func broadcast_game_ended(won: bool, stars: int, summary: Dictionary) -> void:
	if is_host_connected():
		_rpc_game_ended.rpc_id(remote_peer_id, won, stars, summary)


@rpc("authority", "call_remote", "reliable")
func _rpc_game_ended(won: bool, stars: int, summary: Dictionary) -> void:
	game_ended_received.emit(won, stars, summary)


func broadcast_feedback(world_pos: Vector3, text: String, color: Color) -> void:
	if is_host_connected():
		_rpc_feedback.rpc_id(remote_peer_id, world_pos, text, color)


@rpc("authority", "call_remote", "reliable")
func _rpc_feedback(world_pos: Vector3, text: String, color: Color) -> void:
	GameManager.feedback_requested.emit(world_pos, text, color)


func broadcast_parcel_tossed(from_pos: Vector3, to_pos: Vector3, color: Color) -> void:
	if is_host_connected():
		_rpc_parcel_tossed.rpc_id(remote_peer_id, from_pos, to_pos, color)


@rpc("authority", "call_remote", "reliable")
func _rpc_parcel_tossed(from_pos: Vector3, to_pos: Vector3, color: Color) -> void:
	GameManager.parcel_tossed.emit(from_pos, to_pos, color)


func broadcast_npc_celebration(world_pos: Vector3, archetype: String, message: String, yaw: float) -> void:
	if is_host_connected():
		_rpc_npc_celebration.rpc_id(remote_peer_id, world_pos, archetype, message, yaw)


@rpc("authority", "call_remote", "reliable")
func _rpc_npc_celebration(world_pos: Vector3, archetype: String, message: String, yaw: float) -> void:
	GameManager.npc_celebration_requested.emit(world_pos, archetype, message, yaw)


func broadcast_player_emote(world_pos: Vector3, pid: int, emote_text: String) -> void:
	if is_host_connected():
		_rpc_player_emote.rpc_id(remote_peer_id, world_pos, pid, emote_text)


@rpc("authority", "call_remote", "reliable")
func _rpc_player_emote(world_pos: Vector3, pid: int, emote_text: String) -> void:
	GameManager.player_emoted.emit(world_pos, pid, emote_text)


func broadcast_sfx(sfx_name: String) -> void:
	if is_host_connected():
		_rpc_sfx.rpc_id(remote_peer_id, sfx_name)


@rpc("authority", "call_remote", "reliable")
func _rpc_sfx(sfx_name: String) -> void:
	SfxManager.play_by_name(sfx_name)
