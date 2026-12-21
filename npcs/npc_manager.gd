class_name NpcManager
extends Node3D

const KAMPUNG_NPC_SCRIPT := preload("res://npcs/kampung_npc.gd")

var _strollers: Array[Node3D] = []
var _player_1: Node3D
var _player_2: Node3D


func _ready() -> void:
	var gm := get_node_or_null("/root/GameManager")
	if gm != null and not gm.player_emoted.is_connected(_on_player_emoted):
		gm.player_emoted.connect(_on_player_emoted)


func _on_player_emoted(world_pos: Vector3, _pid: int, emote_text: String) -> void:
	var best_npc: Node3D = null
	var best_d := 6.0
	for npc in _strollers:
		if not is_instance_valid(npc):
			continue
		var d := Vector2(npc.global_position.x - world_pos.x, npc.global_position.z - world_pos.z).length()
		if d <= best_d:
			best_d = d
			best_npc = npc
	if best_npc != null and best_npc.has_method("show_speech"):
		var reply := "Waalaikumussalam!" if "Assalam" in emote_text else "Semangat! Alhamdulillah!"
		best_npc.call("show_speech", reply, Color("#6ee7b7"), 2.4)


func setup_for_level(level_cfg: Dictionary, p1: Node3D, p2: Node3D) -> void:
	_player_1 = p1
	_player_2 = p2
	for child in get_children():
		child.queue_free()
	_strollers.clear()

	var walkways: Array = level_cfg.get("walkways", [])
	var water_cols: Array = level_cfg.get("water_colliders", [])
	var has_fountain: bool = bool(level_cfg.get("has_fountain", false))
	var fountain_pos: Vector3 = level_cfg.get("fountain_pos", Vector3.ZERO)

	var roster := [
		{"arch": "pak_cik", "name": "Pak Cik Hassan", "speed": 1.65},
		{"arch": "mak_cik", "name": "Mak Cik Aminah", "speed": 1.75},
		{"arch": "ustaz", "name": "Ustaz Farid", "speed": 1.70},
		{"arch": "kid", "name": "Adik Adam", "speed": 2.35},
		{"arch": "mak_cik", "name": "Mak Cik Zainab", "speed": 1.60},
	]

	var paths := _extract_safe_paths(walkways, water_cols, has_fountain, fountain_pos)
	if paths.is_empty():
		return

	var count := mini(roster.size(), paths.size())
	for i in count:
		var info: Dictionary = roster[i]
		var arch := str(info["arch"])
		var npc: Node3D = KAMPUNG_NPC_SCRIPT.instantiate_archetype(arch)
		npc.name = "Villager_%d" % (i + 1)
		add_child(npc)
		npc.setup(arch, str(info["name"]), "stroll")
		npc.set_patrol_path(paths[i], float(info["speed"]))
		_strollers.append(npc)


func spawn_happy_celebration(world_pos: Vector3, archetype: String, message: String, yaw: float = 0.0) -> void:
	var npc: Node3D = KAMPUNG_NPC_SCRIPT.instantiate_archetype(archetype)
	npc.name = "HappyNPC"
	add_child(npc)
	npc.global_position = world_pos
	npc.setup(archetype, "", "idle")
	if npc._visual != null:
		npc._visual.rotation.y = yaw
	npc.trigger_happy_reaction(message, 2.4)


func _process(_delta: float) -> void:
	if get_tree().paused:
		return
	for npc in _strollers:
		if not is_instance_valid(npc):
			continue
		if _player_1 != null and is_instance_valid(_player_1):
			npc.try_greet_nearby_player(_player_1.global_position)
		if _player_2 != null and is_instance_valid(_player_2):
			npc.try_greet_nearby_player(_player_2.global_position)


func _extract_safe_paths(walkways: Array, water_cols: Array, has_fountain: bool, fountain_pos: Vector3) -> Array:
	var out: Array = []
	for wr in walkways:
		var r: Rect2 = wr
		var horiz := r.size.x >= r.size.y
		var a: Vector3
		var b: Vector3
		if horiz:
			var cz := r.position.y + r.size.y * 0.5
			a = Vector3(r.position.x + 1.4, 0.0, cz)
			b = Vector3(r.end.x - 1.4, 0.0, cz)
		else:
			var cx := r.position.x + r.size.x * 0.5
			a = Vector3(cx, 0.0, r.position.y + 1.4)
			b = Vector3(cx, 0.0, r.end.y - 1.4)

		# Keep strollers clear of central fountain or blocked water colliders
		if has_fountain:
			var mid := (a + b) * 0.5
			if Vector2(mid.x - fountain_pos.x, mid.z - fountain_pos.z).length() < 3.6:
				a = a.lerp(b, 0.0)
				b = a.lerp(b, 0.32)

		if _segment_crosses_water(a, b, water_cols):
			b = a.lerp(b, 0.28)
			if _segment_crosses_water(a, b, water_cols):
				continue

		if a.distance_to(b) >= 3.2:
			var seg: Array[Vector3] = [a, b]
			out.append(seg)
	return out


func _segment_crosses_water(a: Vector3, b: Vector3, water_cols: Array) -> bool:
	for s in 9:
		var t := float(s) / 8.0
		var p := a.lerp(b, t)
		var pt := Vector2(p.x, p.z)
		for wc in water_cols:
			if (wc as Rect2).grow(0.45).has_point(pt):
				return true
	return false
