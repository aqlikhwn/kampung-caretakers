extends Node

const SAMPLE_RATE := 22050
const POOL_SIZE := 6

var _players: Array[AudioStreamPlayer] = []
var _next_idx: int = 0

var _sfx_pickup: AudioStreamWAV
var _sfx_maruf: AudioStreamWAV
var _sfx_mungkar: AudioStreamWAV
var _sfx_alert: AudioStreamWAV
var _sfx_win: AudioStreamWAV
var _sfx_lose: AudioStreamWAV
var _sfx_pass: AudioStreamWAV
var _sfx_coop_lock: AudioStreamWAV
var _sfx_dash: AudioStreamWAV
var _sfx_step_hit: AudioStreamWAV


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.volume_db = -8.0
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(player)
		_players.append(player)

	_sfx_pickup = _build_sequence([
		{"freq": 520.0, "end_freq": 760.0, "dur": 0.09, "amp": 0.35},
	])
	_sfx_maruf = _build_sequence([
		{"freq": 523.25, "end_freq": 523.25, "dur": 0.09, "amp": 0.35},
		{"freq": 659.25, "end_freq": 783.99, "dur": 0.16, "amp": 0.38},
	])
	_sfx_mungkar = _build_sequence([
		{"freq": 440.0, "end_freq": 440.0, "dur": 0.08, "amp": 0.34},
		{"freq": 587.33, "end_freq": 659.25, "dur": 0.14, "amp": 0.36},
	])
	_sfx_alert = _build_sequence([
		{"freq": 660.0, "end_freq": 580.0, "dur": 0.08, "amp": 0.25},
		{"freq": 0.0, "end_freq": 0.0, "dur": 0.04, "amp": 0.0},
		{"freq": 660.0, "end_freq": 580.0, "dur": 0.09, "amp": 0.25},
	])
	_sfx_win = _build_sequence([
		{"freq": 523.25, "end_freq": 523.25, "dur": 0.10, "amp": 0.35},
		{"freq": 659.25, "end_freq": 659.25, "dur": 0.10, "amp": 0.35},
		{"freq": 783.99, "end_freq": 1046.5, "dur": 0.24, "amp": 0.40},
	])
	_sfx_lose = _build_sequence([
		{"freq": 392.0, "end_freq": 349.23, "dur": 0.16, "amp": 0.35},
		{"freq": 311.13, "end_freq": 246.94, "dur": 0.26, "amp": 0.35},
	])
	_sfx_pass = _build_sequence([
		{"freq": 480.0, "end_freq": 880.0, "dur": 0.07, "amp": 0.36},
		{"freq": 920.0, "end_freq": 1046.5, "dur": 0.08, "amp": 0.34},
	])
	_sfx_coop_lock = _build_sequence([
		{"freq": 440.0, "end_freq": 554.37, "dur": 0.08, "amp": 0.32},
		{"freq": 659.25, "end_freq": 880.0, "dur": 0.12, "amp": 0.34},
	])
	_sfx_dash = _build_sequence([
		{"freq": 300.0, "end_freq": 620.0, "dur": 0.08, "amp": 0.28},
	])
	_sfx_step_hit = _build_sequence([
		{"freq": 698.46, "end_freq": 880.0, "dur": 0.07, "amp": 0.34},
	])


func _mirror_sfx(sfx_name: String) -> void:
	var net := get_node_or_null("/root/NetworkManager")
	if net != null and net.is_host_connected():
		net.broadcast_sfx(sfx_name)


func play_by_name(sfx_name: String) -> void:
	match sfx_name:
		"pickup":
			_play(_sfx_pickup, -6.0)
		"maruf":
			_play(_sfx_maruf, -5.0)
		"mungkar":
			_play(_sfx_mungkar, -5.0)
		"alert":
			_play(_sfx_alert, -11.0)
		"win":
			_play(_sfx_win, -4.0)
		"lose":
			_play(_sfx_lose, -5.0)
		"pass":
			_play(_sfx_pass, -5.0)
		"coop_lock":
			_play(_sfx_coop_lock, -6.0)
		"dash":
			_play(_sfx_dash, -8.0)
		"step_hit":
			_play(_sfx_step_hit, -6.0)


func play_pickup() -> void:
	_play(_sfx_pickup, -6.0)
	_mirror_sfx("pickup")


func play_maruf_complete() -> void:
	_play(_sfx_maruf, -5.0)
	_mirror_sfx("maruf")


func play_mungkar_stopped() -> void:
	_play(_sfx_mungkar, -5.0)
	_mirror_sfx("mungkar")


func play_alert() -> void:
	_play(_sfx_alert, -11.0)
	_mirror_sfx("alert")


func play_win() -> void:
	_play(_sfx_win, -4.0)
	_mirror_sfx("win")


func play_lose() -> void:
	_play(_sfx_lose, -5.0)
	_mirror_sfx("lose")


func play_pass() -> void:
	_play(_sfx_pass, -5.0)
	_mirror_sfx("pass")


func play_coop_lock() -> void:
	_play(_sfx_coop_lock, -6.0)
	_mirror_sfx("coop_lock")


func play_dash() -> void:
	_play(_sfx_dash, -8.0)
	_mirror_sfx("dash")


func play_step_hit() -> void:
	_play(_sfx_step_hit, -6.0)
	_mirror_sfx("step_hit")


func _play(stream: AudioStreamWAV, volume_db: float = -6.0) -> void:
	if stream == null or _players.is_empty():
		return
	var p := _players[_next_idx]
	_next_idx = (_next_idx + 1) % _players.size()
	p.stream = stream
	p.volume_db = volume_db
	p.play()


func _build_sequence(notes: Array) -> AudioStreamWAV:
	var total_samples := 0
	for note in notes:
		total_samples += int(float(note.get("dur", 0.1)) * SAMPLE_RATE)

	var data := PackedByteArray()
	data.resize(total_samples * 2)

	var sample_offset := 0
	var phase := 0.0
	for note in notes:
		var dur: float = float(note.get("dur", 0.1))
		var start_f: float = float(note.get("freq", 440.0))
		var end_f: float = float(note.get("end_freq", start_f))
		var amp: float = float(note.get("amp", 0.3))
		var count := int(dur * SAMPLE_RATE)
		for i in count:
			var t := float(i) / maxf(1.0, float(count))
			var env := sin(t * PI)
			var freq := lerpf(start_f, end_f, t)
			var val := 0.0
			if freq > 0.0:
				phase += TAU * freq / float(SAMPLE_RATE)
				val = (sin(phase) * 0.78 + sin(phase * 2.0) * 0.22) * amp * env
			var pcm := int(clampf(val, -1.0, 1.0) * 32767.0)
			var byte_idx := (sample_offset + i) * 2
			data[byte_idx] = pcm & 0xFF
			data[byte_idx + 1] = (pcm >> 8) & 0xFF
		sample_offset += count

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav
