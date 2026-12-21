extends Node

enum NetMode { OFFLINE, HOST, CLIENT }

const DEFAULT_PORT := 7777
const CODE_ALPHABET := "0123456789ABCDEFGHJKMNPQRSTVWXYZ"
const XOR_LAN_192 := 0x5A3C9
const XOR_LAN_10 := 0x6C5A3
const XOR_ANY_IP := 0x3A5C96E2B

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
var active_room_code: String = ""
var selected_host_ip: String = ""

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


func get_host_network_choices() -> Array[Dictionary]:
	var choices: Array[Dictionary] = []
	var seen: Dictionary = {}
	for addr in IP.get_local_addresses():
		var s := str(addr).strip_edges()
		if s.contains(":") or s.begins_with("127.") or s.is_empty() or seen.has(s):
			continue
		var parts := s.split(".")
		if parts.size() != 4:
			continue
		var a := int(parts[0])
		var b := int(parts[1])
		var kind := ""
		var prio := 3
		if a == 100 and b >= 64 and b <= 127:
			kind = "Tailscale / VPN"
			prio = 1
		elif a == 192 and b == 168:
			kind = "Wi-Fi / LAN"
			prio = 0
		elif a == 10:
			kind = "LAN / Hotspot"
			prio = 1
		elif a == 172 and b >= 16 and b <= 31:
			kind = "Private / VPN"
			prio = 2
		else:
			continue
		seen[s] = true
		choices.append({
			"label": "%s (%s)" % [kind, encode_room_code(s)],
			"ip": s,
			"code": encode_room_code(s),
			"prio": prio,
		})
	choices.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return int(x["prio"]) < int(y["prio"]))
	choices.append({
		"label": "Same PC Test (LOCAL)",
		"ip": "127.0.0.1",
		"code": "LOCAL",
		"prio": 9,
	})
	return choices


func encode_room_code(ip_str: String) -> String:
	var s := ip_str.strip_edges()
	if s.is_empty() or s == "127.0.0.1":
		return "LOCAL"
	var parts := s.split(".")
	if parts.size() != 4:
		return "LOCAL"
	var a := int(parts[0])
	var b := int(parts[1])
	var c := int(parts[2])
	var d := int(parts[3])
	if a < 0 or a > 255 or b < 0 or b > 255 or c < 0 or c > 255 or d < 0 or d > 255:
		return "LOCAL"
	if a == 192 and b == 168:
		var chk := (c * 7 + d * 13 + 5) & 0x0F
		var payload := ((c << 12) | (d << 4) | chk) ^ XOR_LAN_192
		return "L-" + _encode_base32(payload, 4)
	if a == 10 and b == 0:
		var chk_a := (c * 7 + d * 13 + 5) & 0x0F
		var payload_a := ((c << 12) | (d << 4) | chk_a) ^ XOR_LAN_10
		return "A-" + _encode_base32(payload_a, 4)
	var chk_x := (a * 3 + b * 5 + c * 7 + d * 11 + 3) & 0x07
	var payload_x := ((a << 27) | (b << 19) | (c << 11) | (d << 3) | chk_x) ^ XOR_ANY_IP
	var body_x := _encode_base32(payload_x, 7)
	return "X-" + body_x.substr(0, 4) + "-" + body_x.substr(4, 3)


func decode_room_code(raw_input: String) -> Dictionary:
	var raw := raw_input.strip_edges()
	if raw.is_empty():
		return {"ok": false, "error": "Please enter a Room Code (e.g. L-B94K or LOCAL)."}

	# Transparent fallback for raw IPv4 or IP:port input
	if raw.contains("."):
		var ip_part := raw
		var port_val := DEFAULT_PORT
		if raw.contains(":"):
			var sp := raw.split(":")
			ip_part = sp[0].strip_edges()
			var p_try := int(sp[1].strip_edges())
			if p_try >= 1024 and p_try <= 65535:
				port_val = p_try
		if _is_valid_ipv4(ip_part):
			return {"ok": true, "ip": ip_part, "port": port_val, "code": encode_room_code(ip_part)}

	var clean := raw.to_upper().replace("-", "").replace(" ", "")
	if clean == "LOCAL":
		return {"ok": true, "ip": "127.0.0.1", "port": DEFAULT_PORT, "code": "LOCAL"}

	if clean.begins_with("L") and clean.length() == 5:
		var payload_l := _decode_base32(clean.substr(1, 4))
		if payload_l >= 0:
			var val_l := payload_l ^ XOR_LAN_192
			var c_l := (val_l >> 12) & 0xFF
			var d_l := (val_l >> 4) & 0xFF
			var chk_l := val_l & 0x0F
			if chk_l == ((c_l * 7 + d_l * 13 + 5) & 0x0F):
				var ip_l := "192.168.%d.%d" % [c_l, d_l]
				return {"ok": true, "ip": ip_l, "port": DEFAULT_PORT, "code": "L-" + clean.substr(1, 4)}

	if clean.begins_with("A") and clean.length() == 5:
		var payload_a := _decode_base32(clean.substr(1, 4))
		if payload_a >= 0:
			var val_a := payload_a ^ XOR_LAN_10
			var c_a := (val_a >> 12) & 0xFF
			var d_a := (val_a >> 4) & 0xFF
			var chk_a := val_a & 0x0F
			if chk_a == ((c_a * 7 + d_a * 13 + 5) & 0x0F):
				var ip_a := "10.0.%d.%d" % [c_a, d_a]
				return {"ok": true, "ip": ip_a, "port": DEFAULT_PORT, "code": "A-" + clean.substr(1, 4)}

	if clean.begins_with("X") and clean.length() == 8:
		var payload_x := _decode_base32(clean.substr(1, 7))
		if payload_x >= 0:
			var val_x := payload_x ^ XOR_ANY_IP
			var a_x := (val_x >> 27) & 0xFF
			var b_x := (val_x >> 19) & 0xFF
			var c_x := (val_x >> 11) & 0xFF
			var d_x := (val_x >> 3) & 0xFF
			var chk_x := val_x & 0x07
			if chk_x == ((a_x * 3 + b_x * 5 + c_x * 7 + d_x * 11 + 3) & 0x07):
				var ip_x := "%d.%d.%d.%d" % [a_x, b_x, c_x, d_x]
				var fmt_x := "X-%s-%s" % [clean.substr(1, 4), clean.substr(5, 3)]
				return {"ok": true, "ip": ip_x, "port": DEFAULT_PORT, "code": fmt_x}

	return {"ok": false, "error": "Invalid Room Code — please double-check with Host."}


func _encode_base32(val: int, num_chars: int) -> String:
	var out := ""
	for i in range(num_chars - 1, -1, -1):
		var idx := (val >> (i * 5)) & 0x1F
		out += CODE_ALPHABET.substr(idx, 1)
	return out


func _decode_base32(text_val: String) -> int:
	var out := 0
	for i in text_val.length():
		var ch := text_val.substr(i, 1)
		if ch == "O":
			ch = "0"
		elif ch == "I" or ch == "L":
			ch = "1"
		var idx := CODE_ALPHABET.find(ch)
		if idx < 0:
			return -1
		out = (out << 5) | idx
	return out


func _is_valid_ipv4(ip_str: String) -> bool:
	var parts := ip_str.split(".")
	if parts.size() != 4:
		return false
	for p in parts:
		if p.is_empty() or not p.is_valid_int():
			return false
		var n := int(p)
		if n < 0 or n > 255:
			return false
	return true


func host_room(host_ip: String = "", port: int = DEFAULT_PORT) -> Error:
	selected_host_ip = get_local_ipv4() if host_ip.strip_edges().is_empty() else host_ip.strip_edges()
	var err := host_game(port)
	if err == OK:
		active_room_code = encode_room_code(selected_host_ip)
		connection_state_changed.emit("Room %s is open! Share this Room Code with Player 2..." % active_room_code, "waiting")
	return err


func join_by_room_code(code_input: String) -> Error:
	var decoded := decode_room_code(code_input)
	if not bool(decoded.get("ok", false)):
		connection_state_changed.emit(str(decoded.get("error", "Invalid Room Code.")), "error")
		return ERR_INVALID_PARAMETER
	var code_lbl := str(decoded.get("code", code_input.strip_edges().to_upper()))
	var err := join_game(str(decoded["ip"]), int(decoded.get("port", DEFAULT_PORT)))
	if err == OK:
		active_room_code = code_lbl
		connection_state_changed.emit("Joining Room %s..." % code_lbl, "waiting")
	return err


func host_game(port: int = DEFAULT_PORT) -> Error:
	disconnect_game(false)
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(port, 1)
	if err != OK:
		connection_state_changed.emit("Failed to host room (UDP port %d busy, code %d)." % [port, err], "error")
		return err
	multiplayer.multiplayer_peer = peer
	mode = NetMode.HOST
	is_connected_to_partner = false
	remote_peer_id = 0
	if selected_host_ip.is_empty():
		selected_host_ip = get_local_ipv4()
	active_room_code = encode_room_code(selected_host_ip)
	_reset_remote_input_buffers()
	connection_state_changed.emit("Room %s is open! Waiting for Player 2..." % active_room_code, "waiting")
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
	active_room_code = ""
	_reset_remote_input_buffers()
	if emit_idle:
		connection_state_changed.emit("Offline — Create a room to get a Room Code, or join with your partner's code.", "idle")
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
	connection_state_changed.emit("Could not join room! Check the Room Code, Wi-Fi/Tailscale, and Firewall.", "error")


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
