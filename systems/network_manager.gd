extends Node

enum NetMode { OFFLINE, HOST, CLIENT }
enum Transport { CLOUD, LAN }

const DEFAULT_PORT := 7777
const DISCOVERY_PORT := 7778
const ROOM_CODE_LEN := 6
const ROOM_LETTERS := "ABCDEFGHJKMNPQRSTUVWXYZ"
const SESSION_ALNUM := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
const CFG_SAVE_PATH := "user://kampung_online_cfg.json"

# Built-in free public MQTT-over-WSS brokers with automatic failover (zero setup, zero links to paste!)
const PUBLIC_MQTT_BROKERS: Array[Dictionary] = [
	{"name": "Cloud #1 (EMQX)", "url": "wss://broker.emqx.io:8084/mqtt"},
	{"name": "Cloud #2 (HiveMQ)", "url": "wss://broker.hivemq.com:8884/mqtt"},
	{"name": "Cloud #3 (Mosquitto)", "url": "wss://test.mosquitto.org:8081"},
]

const MQTT_TOPIC_PREFIX := "kampung_caretakers_v1"
const MQTT_KEEPALIVE_SEC := 30
const MQTT_PING_INTERVAL := 15.0
const CLOUD_CONNECT_TIMEOUT := 5.0
const CLOUD_JOIN_RETRY_INTERVAL := 0.9
const CLOUD_JOIN_BROKER_TIMEOUT := 3.2
const DISCOVERY_INTERVAL := 0.35
const DISCOVERY_TIMEOUT := 5.5
const WS_BUFFER_SIZE := 512 * 1024
const WS_UNRELIABLE_CAP := 65536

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
var transport: Transport = Transport.CLOUD
var remote_peer_id: int = 0
var is_connected_to_partner: bool = false
var selected_online_level: int = 1
var local_input_blocked: bool = false
var active_room_code: String = ""

var use_online_cloud: bool = true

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
var _last_sent_input: Array = []
var _rng := RandomNumberGenerator.new()

# LAN UDP Room Code Discovery
var _udp_host: PacketPeerUDP = null
var _udp_client: PacketPeerUDP = null
var _discovering: bool = false
var _discovery_code: String = ""
var _discovery_elapsed: float = 0.0
var _discovery_send_accum: float = 0.0

# Built-in Global Cloud (MQTT 3.1.1 over Secure WebSocket)
var _ws: WebSocketPeer = null
var _broker_idx: int = 0
var _session_id: String = ""
var _partner_sid: String = ""
var _mqtt_connect_sent: bool = false
var _mqtt_connected: bool = false
var _mqtt_room_ready: bool = false
var _mqtt_rx_buf: PackedByteArray = PackedByteArray()
var _mqtt_ping_accum: float = 0.0
var _mqtt_state_timer: float = 0.0
var _mqtt_join_retry_accum: float = 0.0
var _mqtt_join_wait_timer: float = 0.0
var _mqtt_packet_id: int = 1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	_load_online_cfg()
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)


func _process(delta: float) -> void:
	# 1. Host LAN discovery responder
	if _udp_host != null:
		while _udp_host.get_available_packet_count() > 0:
			var pkt_bytes := _udp_host.get_packet()
			var msg := pkt_bytes.get_string_from_utf8().strip_edges()
			var sender_ip := _udp_host.get_packet_ip()
			var sender_port := _udp_host.get_packet_port()
			if msg.begins_with("KAMPUNG_FIND:"):
				var wanted := clean_room_code(msg.substr(13))
				if not active_room_code.is_empty() and wanted == active_room_code:
					var reply := "KAMPUNG_HERE:%s:%d" % [active_room_code, DEFAULT_PORT]
					_udp_host.set_dest_address(sender_ip, sender_port)
					_udp_host.put_packet(reply.to_utf8_buffer())

	# 2. Client LAN discovery broadcaster & listener
	if _discovering and _udp_client != null:
		_discovery_elapsed += delta
		_discovery_send_accum += delta
		if _discovery_send_accum >= DISCOVERY_INTERVAL:
			_discovery_send_accum = 0.0
			_broadcast_lan_find(_discovery_code)
		while _udp_client.get_available_packet_count() > 0:
			var reply_bytes := _udp_client.get_packet()
			var reply_msg := reply_bytes.get_string_from_utf8().strip_edges()
			var found_ip := _udp_client.get_packet_ip()
			if reply_msg.begins_with("KAMPUNG_HERE:"):
				var parts := reply_msg.split(":")
				if parts.size() >= 3 and clean_room_code(parts[1]) == _discovery_code:
					var found_port := clampi(int(parts[2]), 1024, 65535)
					var matched_code := _discovery_code
					_stop_udp_client()
					var enet_err := _start_enet_client(found_ip, found_port, matched_code)
					if enet_err == OK:
						connection_state_changed.emit(
							"Found Room %s! Connecting..." % format_room_code(matched_code),
							"waiting"
						)
					return
		if _discovery_elapsed >= DISCOVERY_TIMEOUT:
			var missed := _discovery_code
			_stop_udp_client()
			mode = NetMode.OFFLINE
			active_room_code = ""
			connection_state_changed.emit(
				"Room %s not found on local Wi-Fi. Check the code, Windows Firewall (UDP 7777/7778), or switch Mode to Online Internet." % format_room_code(missed),
				"error"
			)

	# 3. Built-in Global Cloud MQTT-over-WSS polling
	if _ws != null:
		_poll_cloud_ws(delta)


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
	_last_sent_input = []


# --- Config & Room Code Helpers ---

func set_online_mode(cloud_enabled: bool) -> void:
	use_online_cloud = cloud_enabled
	_save_online_cfg()


func get_snapshot_interval() -> float:
	return 0.066 if transport == Transport.CLOUD else 0.05


func _save_online_cfg() -> void:
	var f := FileAccess.open(CFG_SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({
		"use_online_cloud": use_online_cloud,
	}))


func _load_online_cfg() -> void:
	use_online_cloud = true
	if not FileAccess.file_exists(CFG_SAVE_PATH):
		return
	var f := FileAccess.open(CFG_SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		use_online_cloud = bool(parsed.get("use_online_cloud", true))


func generate_room_code() -> String:
	var out := ""
	var n := ROOM_LETTERS.length()
	for i in ROOM_CODE_LEN:
		out += ROOM_LETTERS.substr(_rng.randi_range(0, n - 1), 1)
	return out


func _generate_session_id() -> String:
	var out := "kc"
	var n := SESSION_ALNUM.length()
	for i in 12:
		out += SESSION_ALNUM.substr(_rng.randi_range(0, n - 1), 1)
	return out


func clean_room_code(raw: String) -> String:
	var upper := raw.strip_edges().to_upper()
	var out := ""
	for i in upper.length():
		var ch := upper.substr(i, 1)
		if ch == " " or ch == "-" or ch == "_":
			continue
		out += ch
	return out


func format_room_code(code: String) -> String:
	var c := clean_room_code(code)
	if c.is_empty():
		return "— — — — — —"
	var parts: Array[String] = []
	for i in c.length():
		parts.append(c.substr(i, 1))
	return " ".join(parts)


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


func _get_lan_broadcast_targets() -> Array[String]:
	var targets: Array[String] = ["127.0.0.1", "255.255.255.255"]
	for addr in IP.get_local_addresses():
		var s := str(addr).strip_edges()
		if s.contains(":") or s.begins_with("127.") or s.is_empty():
			continue
		var parts := s.split(".")
		if parts.size() == 4:
			var bcast := "%s.%s.%s.255" % [parts[0], parts[1], parts[2]]
			if not targets.has(bcast):
				targets.append(bcast)
	return targets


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


# --- Hosting & Joining ---

func host_room(use_cloud_override: Variant = null) -> Error:
	var want_cloud := use_online_cloud if use_cloud_override == null else bool(use_cloud_override)
	set_online_mode(want_cloud)
	if want_cloud:
		return _start_cloud_host()
	return host_game(DEFAULT_PORT)


func join_by_room_code(code_input: String, use_cloud_override: Variant = null) -> Error:
	var raw := code_input.strip_edges()
	if raw.is_empty():
		connection_state_changed.emit("Please enter the 6-letter Room Code shown on Host's screen.", "error")
		return ERR_INVALID_PARAMETER

	# Allow direct IPv4 or IP:port fallback on LAN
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
			return join_game(ip_part, port_val)

	var code := clean_room_code(raw)
	if code.length() != ROOM_CODE_LEN:
		connection_state_changed.emit("Room Code must be %d letters (e.g. HXQMPR)." % ROOM_CODE_LEN, "error")
		return ERR_INVALID_PARAMETER

	var want_cloud := use_online_cloud if use_cloud_override == null else bool(use_cloud_override)
	set_online_mode(want_cloud)
	if want_cloud:
		return _start_cloud_join(code)
	return _start_lan_discovery(code)


func host_game(port: int = DEFAULT_PORT) -> Error:
	disconnect_game(false)
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(port, 1)
	if err != OK:
		connection_state_changed.emit("Failed to open local room (UDP port %d busy, code %d)." % [port, err], "error")
		return err
	multiplayer.multiplayer_peer = peer
	mode = NetMode.HOST
	transport = Transport.LAN
	is_connected_to_partner = false
	remote_peer_id = 0
	active_room_code = generate_room_code()
	_reset_remote_input_buffers()
	_start_udp_host()
	connection_state_changed.emit(
		"Room %s open on Local / Same Wi-Fi! Share this 6-letter code with Player 2." % format_room_code(active_room_code),
		"waiting"
	)
	lobby_updated.emit(GameManager.player1_name, "Waiting...", selected_online_level, false)
	return OK


func join_game(ip: String, port: int = DEFAULT_PORT) -> Error:
	disconnect_game(false)
	return _start_enet_client(ip, port, "")


func _start_enet_client(ip: String, port: int, matched_code: String) -> Error:
	var clean_ip := ip.strip_edges()
	if clean_ip.is_empty():
		clean_ip = "127.0.0.1"
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_client(clean_ip, port)
	if err != OK:
		mode = NetMode.OFFLINE
		active_room_code = ""
		connection_state_changed.emit("Could not connect to %s:%d (code %d)." % [clean_ip, port, err], "error")
		return err
	multiplayer.multiplayer_peer = peer
	mode = NetMode.CLIENT
	transport = Transport.LAN
	is_connected_to_partner = false
	remote_peer_id = 1
	active_room_code = matched_code
	_reset_remote_input_buffers()
	connection_state_changed.emit("Connecting to %s:%d..." % [clean_ip, port], "waiting")
	return OK


func _start_udp_host() -> void:
	_stop_udp_host()
	var udp := PacketPeerUDP.new()
	udp.set_broadcast_enabled(true)
	var err := udp.bind(DISCOVERY_PORT, "0.0.0.0")
	if err == OK:
		_udp_host = udp


func _stop_udp_host() -> void:
	if _udp_host != null:
		_udp_host.close()
		_udp_host = null


func _start_lan_discovery(code: String) -> Error:
	disconnect_game(false)
	var udp := PacketPeerUDP.new()
	udp.set_broadcast_enabled(true)
	var err := udp.bind(0, "0.0.0.0")
	if err != OK:
		connection_state_changed.emit("Could not start local room search (UDP error %d)." % err, "error")
		return err
	_udp_client = udp
	_discovering = true
	_discovery_code = code
	_discovery_elapsed = 0.0
	_discovery_send_accum = DISCOVERY_INTERVAL
	mode = NetMode.CLIENT
	transport = Transport.LAN
	is_connected_to_partner = false
	remote_peer_id = 1
	active_room_code = code
	_reset_remote_input_buffers()
	connection_state_changed.emit("Searching Same Wi-Fi / PC for Room %s..." % format_room_code(code), "waiting")
	return OK


func _stop_udp_client() -> void:
	_discovering = false
	_discovery_code = ""
	_discovery_elapsed = 0.0
	_discovery_send_accum = 0.0
	if _udp_client != null:
		_udp_client.close()
		_udp_client = null


func _broadcast_lan_find(code: String) -> void:
	if _udp_client == null:
		return
	var payload := ("KAMPUNG_FIND:" + code).to_utf8_buffer()
	for target in _get_lan_broadcast_targets():
		_udp_client.set_dest_address(target, DISCOVERY_PORT)
		_udp_client.put_packet(payload)


# --- Built-in Global Cloud (MQTT 3.1.1 over WSS, Zero Links Required) ---

func _topic_sys(code: String) -> String:
	return "%s/%s/sys" % [MQTT_TOPIC_PREFIX, code]


func _topic_h2c(code: String) -> String:
	return "%s/%s/h2c" % [MQTT_TOPIC_PREFIX, code]


func _topic_c2h(code: String) -> String:
	return "%s/%s/c2h" % [MQTT_TOPIC_PREFIX, code]


func _start_cloud_host() -> Error:
	disconnect_game(false)
	mode = NetMode.HOST
	transport = Transport.CLOUD
	is_connected_to_partner = false
	remote_peer_id = 0
	active_room_code = generate_room_code()
	_session_id = _generate_session_id()
	_partner_sid = ""
	_broker_idx = 0
	_reset_remote_input_buffers()
	lobby_updated.emit(GameManager.player1_name, "Waiting...", selected_online_level, false)
	return _open_cloud_broker(_broker_idx)


func _start_cloud_join(code: String) -> Error:
	disconnect_game(false)
	mode = NetMode.CLIENT
	transport = Transport.CLOUD
	is_connected_to_partner = false
	remote_peer_id = 1
	active_room_code = code
	_session_id = _generate_session_id()
	_partner_sid = ""
	_broker_idx = 0
	_reset_remote_input_buffers()
	return _open_cloud_broker(_broker_idx)


func _open_cloud_broker(idx: int) -> Error:
	if idx < 0 or idx >= PUBLIC_MQTT_BROKERS.size():
		return ERR_CANT_CONNECT
	var entry: Dictionary = PUBLIC_MQTT_BROKERS[idx]
	var broker_name := str(entry["name"])
	var broker_url := str(entry["url"])

	var ws := WebSocketPeer.new()
	ws.supported_protocols = PackedStringArray(["mqtt"])
	ws.inbound_buffer_size = WS_BUFFER_SIZE
	ws.outbound_buffer_size = WS_BUFFER_SIZE
	var err := ws.connect_to_url(broker_url)
	if err != OK:
		return _try_next_cloud_broker()

	_ws = ws
	_mqtt_connect_sent = false
	_mqtt_connected = false
	_mqtt_room_ready = false
	_mqtt_rx_buf = PackedByteArray()
	_mqtt_ping_accum = 0.0
	_mqtt_state_timer = 0.0
	_mqtt_join_retry_accum = 0.0
	_mqtt_join_wait_timer = 0.0

	if mode == NetMode.HOST:
		connection_state_changed.emit("Creating Online Room %s via %s..." % [format_room_code(active_room_code), broker_name], "waiting")
	else:
		connection_state_changed.emit("Searching %s for Room %s..." % [broker_name, format_room_code(active_room_code)], "waiting")
	return OK


func _try_next_cloud_broker() -> Error:
	if _ws != null:
		_ws.close(1000, "switch")
		_ws = null
	_mqtt_connect_sent = false
	_mqtt_connected = false
	_mqtt_room_ready = false
	_mqtt_rx_buf = PackedByteArray()

	_broker_idx += 1
	if _broker_idx >= PUBLIC_MQTT_BROKERS.size():
		var was_host := mode == NetMode.HOST
		var missed_code := active_room_code
		disconnect_game(false)
		if was_host:
			connection_state_changed.emit(
				"Could not reach Online Cloud servers. Check your internet or switch Mode to Local / Same Wi-Fi Only.",
				"error"
			)
		else:
			connection_state_changed.emit(
				"Room %s not found on Online Cloud! Double-check the 6-letter code or your internet." % format_room_code(missed_code),
				"error"
			)
		return ERR_CANT_CONNECT
	return _open_cloud_broker(_broker_idx)


func _mqtt_encode_len(len_val: int) -> PackedByteArray:
	var out := PackedByteArray()
	var n := maxi(0, len_val)
	while true:
		var digit := n % 128
		n = int(n / 128)
		if n > 0:
			digit |= 0x80
		out.append(digit)
		if n == 0:
			break
	return out


func _mqtt_decode_len(buf: PackedByteArray, start_idx: int) -> Dictionary:
	var multiplier := 1
	var value := 0
	var idx := start_idx
	for i in 4:
		if idx >= buf.size():
			return {"ok": false, "need_more": true, "len": 0, "header_end": 0}
		var encoded := int(buf[idx])
		value += (encoded & 0x7F) * multiplier
		idx += 1
		if (encoded & 0x80) == 0:
			return {"ok": true, "need_more": false, "len": value, "header_end": idx}
		multiplier *= 128
	return {"ok": false, "need_more": false, "len": 0, "header_end": 0}


func _mqtt_str(s: String) -> PackedByteArray:
	var utf8 := s.to_utf8_buffer()
	var out := PackedByteArray()
	var slen := utf8.size()
	out.append((slen >> 8) & 0xFF)
	out.append(slen & 0xFF)
	out.append_array(utf8)
	return out


func _mqtt_build_connect(client_id: String, will_topic: String, will_msg: String) -> PackedByteArray:
	var var_hdr := PackedByteArray()
	var_hdr.append_array(_mqtt_str("MQTT"))
	var_hdr.append(0x04) # Protocol Level 4 = MQTT 3.1.1
	var_hdr.append(0x06) # Clean Session (0x02) | Will Flag (0x04), Will QoS 0, Retain 0
	var_hdr.append((MQTT_KEEPALIVE_SEC >> 8) & 0xFF)
	var_hdr.append(MQTT_KEEPALIVE_SEC & 0xFF)

	var body := PackedByteArray()
	body.append_array(_mqtt_str(client_id))
	body.append_array(_mqtt_str(will_topic))
	body.append_array(_mqtt_str(will_msg))

	var pkt := PackedByteArray()
	pkt.append(0x10) # CONNECT
	pkt.append_array(_mqtt_encode_len(var_hdr.size() + body.size()))
	pkt.append_array(var_hdr)
	pkt.append_array(body)
	return pkt


func _mqtt_build_subscribe(topics: Array[String]) -> PackedByteArray:
	var pid := _mqtt_packet_id
	_mqtt_packet_id += 1
	if _mqtt_packet_id > 65535:
		_mqtt_packet_id = 1

	var var_hdr := PackedByteArray()
	var_hdr.append((pid >> 8) & 0xFF)
	var_hdr.append(pid & 0xFF)

	var body := PackedByteArray()
	for topic in topics:
		body.append_array(_mqtt_str(topic))
		body.append(0x00) # QoS 0

	var pkt := PackedByteArray()
	pkt.append(0x82) # SUBSCRIBE (fixed flags 0010)
	pkt.append_array(_mqtt_encode_len(var_hdr.size() + body.size()))
	pkt.append_array(var_hdr)
	pkt.append_array(body)
	return pkt


func _mqtt_publish(topic: String, payload: PackedByteArray, reliable: bool = true) -> void:
	if _ws == null or _ws.get_ready_state() != WebSocketPeer.STATE_OPEN or not _mqtt_connected:
		return
	if not reliable and _ws.get_current_outbound_buffered_amount() > WS_UNRELIABLE_CAP:
		return
	var body := PackedByteArray()
	body.append_array(_mqtt_str(topic))
	body.append_array(payload)
	var pkt := PackedByteArray()
	pkt.append(0x30) # PUBLISH (QoS 0, Retain 0)
	pkt.append_array(_mqtt_encode_len(body.size()))
	pkt.append_array(body)
	_ws.send(pkt, WebSocketPeer.WRITE_MODE_BINARY)


func _mqtt_publish_sys(obj: Dictionary) -> void:
	if active_room_code.is_empty():
		return
	_mqtt_publish(_topic_sys(active_room_code), JSON.stringify(obj).to_utf8_buffer(), true)


func _send_join_request() -> void:
	_mqtt_publish_sys({
		"type": "join_req",
		"sid": _session_id,
		"name": GameManager.player2_name,
	})


func _poll_cloud_ws(delta: float) -> void:
	_ws.poll()
	var st := _ws.get_ready_state()
	match st:
		WebSocketPeer.STATE_CONNECTING:
			_mqtt_state_timer += delta
			if _mqtt_state_timer >= CLOUD_CONNECT_TIMEOUT:
				_try_next_cloud_broker()
		WebSocketPeer.STATE_OPEN:
			if not _mqtt_connect_sent:
				_mqtt_connect_sent = true
				_mqtt_state_timer = 0.0
				var leave_type := "host_left" if mode == NetMode.HOST else "partner_left"
				var will_msg := JSON.stringify({"type": leave_type, "sid": _session_id})
				var connect_pkt := _mqtt_build_connect(_session_id, _topic_sys(active_room_code), will_msg)
				_ws.send(connect_pkt, WebSocketPeer.WRITE_MODE_BINARY)

			if not _mqtt_connected:
				_mqtt_state_timer += delta
				if _mqtt_state_timer >= CLOUD_CONNECT_TIMEOUT:
					_try_next_cloud_broker()
					return
			else:
				_mqtt_ping_accum += delta
				if _mqtt_ping_accum >= MQTT_PING_INTERVAL:
					_mqtt_ping_accum = 0.0
					_ws.send(PackedByteArray([0xC0, 0x00]), WebSocketPeer.WRITE_MODE_BINARY)

				if mode == NetMode.CLIENT and _mqtt_room_ready and not is_connected_to_partner:
					_mqtt_join_retry_accum += delta
					_mqtt_join_wait_timer += delta
					if _mqtt_join_retry_accum >= CLOUD_JOIN_RETRY_INTERVAL:
						_mqtt_join_retry_accum = 0.0
						_send_join_request()
					if _mqtt_join_wait_timer >= CLOUD_JOIN_BROKER_TIMEOUT:
						_try_next_cloud_broker()
						return

			while _ws != null and _ws.get_available_packet_count() > 0:
				_mqtt_rx_buf.append_array(_ws.get_packet())

			while _ws != null and _mqtt_rx_buf.size() >= 2:
				var len_info := _mqtt_decode_len(_mqtt_rx_buf, 1)
				if bool(len_info["need_more"]):
					break
				if not bool(len_info["ok"]):
					_try_next_cloud_broker()
					return
				var hdr_end := int(len_info["header_end"])
				var rem_len := int(len_info["len"])
				var total_len := hdr_end + rem_len
				if _mqtt_rx_buf.size() < total_len:
					break
				var byte0 := int(_mqtt_rx_buf[0])
				var frame_body := _mqtt_rx_buf.slice(hdr_end, total_len)
				_mqtt_rx_buf = _mqtt_rx_buf.slice(total_len)
				_mqtt_handle_frame(byte0, frame_body)
		WebSocketPeer.STATE_CLOSED:
			var was_online := mode != NetMode.OFFLINE
			var was_client := mode == NetMode.CLIENT
			var was_ready := _mqtt_room_ready
			var had_partner := is_connected_to_partner
			if was_online and not was_ready and not had_partner:
				_try_next_cloud_broker()
				return
			disconnect_game(false)
			if was_online:
				var msg := "Disconnected from Online Cloud."
				connection_state_changed.emit(msg, "error")
				if was_client or was_ready:
					partner_disconnected.emit(msg)


func _mqtt_handle_frame(byte0: int, frame_body: PackedByteArray) -> void:
	var pkt_type := (byte0 >> 4) & 0x0F
	match pkt_type:
		2: # CONNACK
			if frame_body.size() >= 2 and frame_body[1] == 0:
				_mqtt_connected = true
				_mqtt_ping_accum = 0.0
				var topics: Array[String] = []
				topics.append(_topic_sys(active_room_code))
				if mode == NetMode.HOST:
					topics.append(_topic_c2h(active_room_code))
				else:
					topics.append(_topic_h2c(active_room_code))
				var sub_pkt := _mqtt_build_subscribe(topics)
				if _ws != null:
					_ws.send(sub_pkt, WebSocketPeer.WRITE_MODE_BINARY)
			else:
				_try_next_cloud_broker()
		9: # SUBACK
			for i in range(2, frame_body.size()):
				if frame_body[i] == 0x80:
					_try_next_cloud_broker()
					return
			_mqtt_room_ready = true
			if mode == NetMode.HOST:
				connection_state_changed.emit(
					"Online Room %s is LIVE! Share this 6-letter code with Player 2 anywhere!" % format_room_code(active_room_code),
					"waiting"
				)
				lobby_updated.emit(GameManager.player1_name, "Waiting...", selected_online_level, false)
			else:
				_mqtt_join_wait_timer = 0.0
				_mqtt_join_retry_accum = 0.0
				_send_join_request()
		3: # PUBLISH
			if frame_body.size() < 2:
				return
			var qos := (byte0 >> 1) & 0x03
			var topic_len := (int(frame_body[0]) << 8) | int(frame_body[1])
			var topic_end := 2 + topic_len
			if frame_body.size() < topic_end:
				return
			var topic := frame_body.slice(2, topic_end).get_string_from_utf8()
			var payload_start := topic_end + (2 if qos > 0 else 0)
			if frame_body.size() < payload_start:
				return
			var payload := frame_body.slice(payload_start)
			if topic.ends_with("/sys"):
				_mqtt_handle_sys(payload.get_string_from_utf8())
			else:
				var decoded: Variant = bytes_to_var(payload)
				if decoded is Dictionary:
					_handle_packet(str(decoded.get("op", "")), decoded.get("d", {}))
		13: # PINGRESP
			pass


func _mqtt_handle_sys(raw_json: String) -> void:
	var parsed: Variant = JSON.parse_string(raw_json)
	if not (parsed is Dictionary):
		return
	var sid := str(parsed.get("sid", ""))
	if sid.is_empty() or sid == _session_id:
		return
	var msg_type := str(parsed.get("type", ""))
	match msg_type:
		"join_req":
			if mode != NetMode.HOST:
				return
			if _partner_sid.is_empty() or _partner_sid == sid:
				var is_new := (_partner_sid != sid)
				_partner_sid = sid
				remote_peer_id = 2
				is_connected_to_partner = true
				_mqtt_publish_sys({"type": "join_ok", "sid": _session_id, "to": sid})
				if is_new:
					_reset_remote_input_buffers()
					var p2_cand := str(parsed.get("name", "")).strip_edges()
					if not p2_cand.is_empty():
						GameManager.set_player_names(GameManager.player1_name, p2_cand)
					connection_state_changed.emit("Player 2 joined Online Room! Ready to start.", "connected")
					lobby_updated.emit(GameManager.player1_name, GameManager.player2_name, selected_online_level, true)
					broadcast_lobby_info()
			else:
				_mqtt_publish_sys({"type": "join_full", "sid": _session_id, "to": sid})
		"join_ok":
			if mode != NetMode.CLIENT:
				return
			if str(parsed.get("to", "")) != _session_id:
				return
			if is_connected_to_partner:
				return
			_partner_sid = sid
			is_connected_to_partner = true
			remote_peer_id = 1
			connection_state_changed.emit(
				"Joined Room %s! Waiting for Host to start shift..." % format_room_code(active_room_code),
				"connected"
			)
			_send_packet("c_hello", {"name": GameManager.player2_name}, true)
		"join_full":
			if mode != NetMode.CLIENT:
				return
			if str(parsed.get("to", "")) != _session_id:
				return
			var full_code := active_room_code
			disconnect_game(false)
			connection_state_changed.emit("Room %s is already full (2/2 players)." % format_room_code(full_code), "error")
		"partner_left":
			if mode == NetMode.HOST and sid == _partner_sid and is_connected_to_partner:
				_partner_sid = ""
				remote_peer_id = 0
				is_connected_to_partner = false
				_reset_remote_input_buffers()
				connection_state_changed.emit(
					"Player 2 disconnected. Share Room %s to let them rejoin." % format_room_code(active_room_code),
					"waiting"
				)
				lobby_updated.emit(GameManager.player1_name, "Waiting...", selected_online_level, false)
				partner_disconnected.emit("Player 2 disconnected from the room.")
		"host_left":
			if mode == NetMode.CLIENT and is_connected_to_partner and (_partner_sid.is_empty() or sid == _partner_sid):
				disconnect_game(false)
				connection_state_changed.emit("Disconnected: Host closed the room.", "error")
				partner_disconnected.emit("Host closed the room.")


func disconnect_game(emit_idle: bool = true) -> void:
	_stop_udp_host()
	_stop_udp_client()
	if _ws != null:
		if _ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
			if _mqtt_connected and not active_room_code.is_empty():
				var leave_type := "host_left" if mode == NetMode.HOST else "partner_left"
				_mqtt_publish_sys({"type": leave_type, "sid": _session_id})
				_ws.send(PackedByteArray([0xE0, 0x00]), WebSocketPeer.WRITE_MODE_BINARY)
			_ws.close(1000, "leave")
		_ws = null
	_mqtt_connect_sent = false
	_mqtt_connected = false
	_mqtt_room_ready = false
	_mqtt_rx_buf = PackedByteArray()
	_mqtt_ping_accum = 0.0
	_mqtt_state_timer = 0.0
	_mqtt_join_retry_accum = 0.0
	_mqtt_join_wait_timer = 0.0
	_session_id = ""
	_partner_sid = ""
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
		connection_state_changed.emit("Offline — Create a room for a 6-letter Room Code, or join your partner's code.", "idle")
		lobby_updated.emit(GameManager.player1_name, GameManager.player2_name, selected_online_level, false)


# --- ENet Signals ---

func _on_peer_connected(id: int) -> void:
	if transport == Transport.LAN and mode == NetMode.HOST:
		remote_peer_id = id
		is_connected_to_partner = true
		_reset_remote_input_buffers()
		connection_state_changed.emit("Player 2 connected! Ready to start.", "connected")
		lobby_updated.emit(GameManager.player1_name, GameManager.player2_name, selected_online_level, true)
		broadcast_lobby_info()


func _on_peer_disconnected(id: int) -> void:
	if transport == Transport.LAN and mode == NetMode.HOST and id == remote_peer_id:
		remote_peer_id = 0
		is_connected_to_partner = false
		_reset_remote_input_buffers()
		connection_state_changed.emit("Player 2 disconnected. Waiting for a partner to rejoin...", "waiting")
		lobby_updated.emit(GameManager.player1_name, "Waiting...", selected_online_level, false)
		partner_disconnected.emit("Player 2 disconnected from the room.")


func _on_connected_to_server() -> void:
	if transport == Transport.LAN and mode == NetMode.CLIENT:
		is_connected_to_partner = true
		remote_peer_id = 1
		connection_state_changed.emit("Connected to Host! Waiting for Host to start shift...", "connected")
		_send_packet("c_hello", {"name": GameManager.player2_name}, true)


func _on_connection_failed() -> void:
	if transport == Transport.LAN:
		disconnect_game(false)
		connection_state_changed.emit("Could not join local room! Check the Room Code and Windows Firewall.", "error")


func _on_server_disconnected() -> void:
	if transport == Transport.LAN:
		disconnect_game(false)
		connection_state_changed.emit("Disconnected: Host closed the room.", "error")
		partner_disconnected.emit("Host closed the room.")


# --- Unified Packet Transport (21 Ops over Built-in Cloud WSS OR ENet LAN) ---

func _send_packet(op: String, payload: Dictionary, reliable: bool = true) -> void:
	if not is_connected_to_partner:
		return
	if transport == Transport.CLOUD:
		if active_room_code.is_empty():
			return
		var target_topic := _topic_h2c(active_room_code) if mode == NetMode.HOST else _topic_c2h(active_room_code)
		_mqtt_publish(target_topic, var_to_bytes({"op": op, "d": payload}), reliable)
		return
	if remote_peer_id <= 0 or multiplayer.multiplayer_peer == null:
		return
	if reliable:
		_rpc_pkt_reliable.rpc_id(remote_peer_id, op, payload)
	else:
		_rpc_pkt_unreliable.rpc_id(remote_peer_id, op, payload)


@rpc("any_peer", "call_remote", "reliable")
func _rpc_pkt_reliable(op: String, payload: Dictionary) -> void:
	_handle_packet(op, payload)


@rpc("any_peer", "call_remote", "unreliable_ordered")
func _rpc_pkt_unreliable(op: String, payload: Dictionary) -> void:
	_handle_packet(op, payload)


func _handle_packet(op: String, d: Variant) -> void:
	var data: Dictionary = d if d is Dictionary else {}
	match op:
		# Client -> Host ops
		"c_hello":
			if not is_host():
				return
			GameManager.set_player_names(GameManager.player1_name, str(data.get("name", GameManager.player2_name)))
			lobby_updated.emit(GameManager.player1_name, GameManager.player2_name, selected_online_level, true)
			broadcast_lobby_info()
		"c_ready":
			if not is_host():
				return
			client_level_ready_received.emit(int(data.get("lv", 1)))
		"c_in":
			if not is_host():
				return
			_remote_p2_state["up"] = clampf(float(data.get("up", 0.0)), 0.0, 1.0)
			_remote_p2_state["down"] = clampf(float(data.get("down", 0.0)), 0.0, 1.0)
			_remote_p2_state["left"] = clampf(float(data.get("left", 0.0)), 0.0, 1.0)
			_remote_p2_state["right"] = clampf(float(data.get("right", 0.0)), 0.0, 1.0)
			_remote_p2_state["interact_held"] = bool(data.get("ih", false))
			_remote_p2_state["action_held"] = bool(data.get("ah", false))
			_remote_p2_state["tpp_mode"] = bool(data.get("tpp", true))
		"c_tap":
			if not is_host():
				return
			var kind := str(data.get("k", ""))
			if _remote_p2_taps.has(kind):
				_remote_p2_taps[kind] = true
		"c_req_task":
			if not is_host():
				return
			task_spawn_requested.emit(int(data.get("id", 0)))
		"c_mg_prog":
			if not is_host():
				return
			minigame_progress_received.emit(int(data.get("id", 0)), float(data.get("r", 0.0)))
		"c_mg_cancel":
			if not is_host():
				return
			minigame_cancel_received.emit(int(data.get("id", 0)))
		"c_mg_done":
			if not is_host():
				return
			minigame_complete_received.emit(
				int(data.get("id", 0)),
				str(data.get("m", "")),
				float(data.get("h", 0.0)),
				int(data.get("s", 0)),
				str(data.get("rep", ""))
			)
		"c_req_pause":
			if not is_host():
				return
			var req_pause := bool(data.get("p", false))
			pause_state_received.emit(req_pause, GameManager.player2_name)
			_send_packet("pause", {"p": req_pause, "by": GameManager.player2_name}, true)

		# Host -> Client ops
		"lobby":
			if not is_client():
				return
			var p1_lbl := str(data.get("p1", GameManager.player1_name))
			var p2_lbl := str(data.get("p2", GameManager.player2_name))
			GameManager.set_player_names(p1_lbl, p2_lbl)
			selected_online_level = clampi(int(data.get("lv", 1)), 1, LevelData.get_count())
			lobby_updated.emit(p1_lbl, p2_lbl, selected_online_level, true)
		"start":
			if not is_client():
				return
			start_level_received.emit(
				int(data.get("lv", 1)),
				str(data.get("p1", GameManager.player1_name)),
				str(data.get("p2", GameManager.player2_name))
			)
		"snap":
			if not is_client():
				return
			snapshot_received.emit(data)
		"task_spawn":
			if not is_client():
				return
			task_spawn_received.emit(data)
		"mg_open":
			if not is_client():
				return
			minigame_open_received.emit(int(data.get("id", 0)))
		"pause":
			pause_state_received.emit(bool(data.get("p", false)), str(data.get("by", "")))
		"end":
			if not is_client():
				return
			game_ended_received.emit(bool(data.get("w", false)), int(data.get("st", 0)), data.get("sum", {}))
		"fb":
			if not is_client():
				return
			GameManager.feedback_requested.emit(data.get("pos", Vector3.ZERO), str(data.get("txt", "")), data.get("col", Color.WHITE))
		"toss":
			if not is_client():
				return
			GameManager.parcel_tossed.emit(data.get("f", Vector3.ZERO), data.get("t", Vector3.ZERO), data.get("col", Color.WHITE))
		"npc_cel":
			if not is_client():
				return
			GameManager.npc_celebration_requested.emit(
				data.get("pos", Vector3.ZERO),
				str(data.get("a", "")),
				str(data.get("msg", "")),
				float(data.get("yaw", 0.0))
			)
		"emote":
			if not is_client():
				return
			GameManager.player_emoted.emit(data.get("pos", Vector3.ZERO), int(data.get("pid", 1)), str(data.get("txt", "")))
		"sfx":
			if not is_client():
				return
			SfxManager.play_by_name(str(data.get("n", "")))


# --- Public API (100% Compatible With Existing Callers) ---

func set_host_selected_level(lv: int) -> void:
	selected_online_level = clampi(lv, 1, LevelData.get_count())
	if is_host_connected():
		broadcast_lobby_info()
	elif is_host():
		lobby_updated.emit(GameManager.player1_name, "Waiting...", selected_online_level, false)


func broadcast_lobby_info() -> void:
	if is_host_connected():
		_send_packet("lobby", {
			"p1": GameManager.player1_name,
			"p2": GameManager.player2_name,
			"lv": selected_online_level,
		}, true)


func send_client_name(cname: String) -> void:
	if is_client_connected():
		_send_packet("c_hello", {"name": cname}, true)


func broadcast_start_level(level_num: int) -> void:
	if is_host_connected():
		_send_packet("start", {
			"lv": level_num,
			"p1": GameManager.player1_name,
			"p2": GameManager.player2_name,
		}, true)


func send_client_level_ready(level_num: int) -> void:
	if is_client_connected():
		_send_packet("c_ready", {"lv": level_num}, true)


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
	var snap_in := [
		snappedf(up, 0.05),
		snappedf(down, 0.05),
		snappedf(left, 0.05),
		snappedf(right, 0.05),
		interact_held,
		action_held,
		tpp_mode,
	]
	var is_moving := (up > 0.01 or down > 0.01 or left > 0.01 or right > 0.01 or interact_held or action_held)
	var resend_interval := (0.066 if transport == Transport.CLOUD else 0.033) if is_moving else 0.35
	if snap_in != _last_sent_input or _client_input_accum >= resend_interval:
		_last_sent_input = snap_in
		_client_input_accum = 0.0
		_send_packet("c_in", {
			"up": up,
			"down": down,
			"left": left,
			"right": right,
			"ih": interact_held,
			"ah": action_held,
			"tpp": tpp_mode,
		}, false)


func send_client_input_tap(action_kind: String) -> void:
	if is_client_connected():
		_send_packet("c_tap", {"k": action_kind}, true)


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


func broadcast_snapshot(snap: Dictionary) -> void:
	if is_host_connected():
		_send_packet("snap", snap, false)


func send_task_spawn(spawn_dict: Dictionary) -> void:
	if is_host_connected():
		_send_packet("task_spawn", spawn_dict, true)


func request_task_spawn(net_id: int) -> void:
	if is_client_connected():
		_send_packet("c_req_task", {"id": net_id}, true)


func send_open_client_minigame(task_net_id: int) -> void:
	if is_host_connected():
		_send_packet("mg_open", {"id": task_net_id}, true)


func send_client_minigame_progress(task_net_id: int, ratio: float) -> void:
	if is_client_connected():
		_send_packet("c_mg_prog", {"id": task_net_id, "r": ratio}, false)


func send_client_minigame_cancel(task_net_id: int) -> void:
	if is_client_connected():
		_send_packet("c_mg_cancel", {"id": task_net_id}, true)


func send_client_minigame_complete(task_net_id: int, moral_style: String, harm: float, score_val: int, reply: String) -> void:
	if is_client_connected():
		_send_packet("c_mg_done", {
			"id": task_net_id,
			"m": moral_style,
			"h": harm,
			"s": score_val,
			"rep": reply,
		}, true)


func request_pause_state(should_pause: bool) -> void:
	if is_host_connected():
		pause_state_received.emit(should_pause, GameManager.player1_name)
		_send_packet("pause", {"p": should_pause, "by": GameManager.player1_name}, true)
	elif is_client_connected():
		_send_packet("c_req_pause", {"p": should_pause}, true)


func broadcast_game_ended(won: bool, stars: int, summary: Dictionary) -> void:
	if is_host_connected():
		_send_packet("end", {"w": won, "st": stars, "sum": summary}, true)


func broadcast_feedback(world_pos: Vector3, text_val: String, color: Color) -> void:
	if is_host_connected():
		_send_packet("fb", {"pos": world_pos, "txt": text_val, "col": color}, true)


func broadcast_parcel_tossed(from_pos: Vector3, to_pos: Vector3, color: Color) -> void:
	if is_host_connected():
		_send_packet("toss", {"f": from_pos, "t": to_pos, "col": color}, true)


func broadcast_npc_celebration(world_pos: Vector3, archetype: String, message: String, yaw: float) -> void:
	if is_host_connected():
		_send_packet("npc_cel", {"pos": world_pos, "a": archetype, "msg": message, "yaw": yaw}, true)


func broadcast_player_emote(world_pos: Vector3, pid: int, emote_text: String) -> void:
	if is_host_connected():
		_send_packet("emote", {"pos": world_pos, "pid": pid, "txt": emote_text}, true)


func broadcast_sfx(sfx_name: String) -> void:
	if is_host_connected():
		_send_packet("sfx", {"n": sfx_name}, true)
