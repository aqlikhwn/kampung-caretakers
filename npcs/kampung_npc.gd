class_name KampungNPC
extends Node3D

const NPC_SCENES := {
	"pak_cik": "res://assets/npcs/npc_pak_cik.tscn",
	"mak_cik": "res://assets/npcs/npc_mak_cik.tscn",
	"ustaz": "res://assets/npcs/npc_ustaz.tscn",
	"offender": "res://assets/npcs/npc_offender.tscn",
	"arguer_a": "res://assets/npcs/npc_arguer_a.tscn",
	"arguer_b": "res://assets/npcs/npc_arguer_b.tscn",
	"kid": "res://assets/npcs/npc_kid.tscn",
}

@export_enum("pak_cik", "mak_cik", "ustaz", "offender", "arguer_a", "arguer_b", "kid") var archetype: String = "pak_cik"
@export var display_name: String = "Pak Cik"
@export var mood_state: String = "idle" # idle, stroll, arguing, naughty, waiting, happy
var move_speed: float = 2.0
var waypoints: Array[Vector3] = []

var _wp_idx: int = 0
var _wait_timer: float = 0.0
var _anim_phase: float = 0.0
var _greet_cooldown: float = 0.0
var _speech_timer: float = 0.0
var _despawn_timer: float = -1.0

var _visual: Node3D
var _arm_l: Node3D
var _arm_r: Node3D
var _foot_l: Node3D
var _foot_r: Node3D
var _brow_l: MeshInstance3D
var _brow_r: MeshInstance3D
var _speech_label: Label3D
var _name_label: Label3D


static func instantiate_archetype(p_archetype: String) -> Node3D:
	var path: String = str(NPC_SCENES.get(p_archetype, NPC_SCENES["pak_cik"]))
	if ResourceLoader.exists(path):
		var packed := load(path) as PackedScene
		if packed != null:
			var inst := packed.instantiate() as Node3D
			if inst != null:
				return inst
	var fallback := Node3D.new()
	fallback.set_script(load("res://npcs/kampung_npc.gd"))
	return fallback


func _ready() -> void:
	_cache_scene_nodes()


func _cache_scene_nodes() -> void:
	if _visual == null:
		_visual = get_node_or_null("Visual") as Node3D
	if _visual != null:
		if _arm_l == null:
			_arm_l = _visual.get_node_or_null("ArmL") as Node3D
		if _arm_r == null:
			_arm_r = _visual.get_node_or_null("ArmR") as Node3D
		if _foot_l == null:
			_foot_l = _visual.get_node_or_null("FootL") as Node3D
		if _foot_r == null:
			_foot_r = _visual.get_node_or_null("FootR") as Node3D
		if _brow_l == null:
			_brow_l = _visual.get_node_or_null("MeshParts/BrowL") as MeshInstance3D
		if _brow_r == null:
			_brow_r = _visual.get_node_or_null("MeshParts/BrowR") as MeshInstance3D
	if _name_label == null:
		_name_label = get_node_or_null("NameLabel") as Label3D
	if _speech_label == null:
		_speech_label = get_node_or_null("SpeechLabel") as Label3D


func setup(p_archetype: String, p_name: String = "", p_mood: String = "idle", p_speech: String = "") -> void:
	archetype = p_archetype
	display_name = p_name if not p_name.is_empty() else _default_name(p_archetype)
	mood_state = p_mood
	_cache_scene_nodes()
	if _visual == null:
		_build_visuals()
	else:
		var angry := (mood_state == "arguing" or mood_state == "naughty")
		if _brow_l != null:
			_brow_l.rotation_degrees.z = -18.0 if angry else 8.0
		if _brow_r != null:
			_brow_r.rotation_degrees.z = 18.0 if angry else -8.0
		if _name_label != null:
			_name_label.text = display_name
			_name_label.visible = (mood_state == "stroll" or mood_state == "waiting")
	if not p_speech.is_empty():
		show_speech(p_speech, Color("#fde047") if p_mood == "waiting" else (Color("#fca5a5") if (p_mood == "arguing" or p_mood == "naughty") else Color("#a7f3d0")), 0.0)


func set_patrol_path(pts: Array[Vector3], speed: float = 2.0) -> void:
	waypoints = pts
	move_speed = speed
	_wp_idx = 0
	if not waypoints.is_empty():
		position = waypoints[0]
		mood_state = "stroll"


func show_speech(msg: String, color: Color = Color("#f8fafc"), duration: float = 2.2) -> void:
	if _speech_label == null:
		return
	_speech_label.text = msg
	_speech_label.modulate = color
	_speech_label.visible = not msg.is_empty()
	_speech_timer = duration


func trigger_happy_reaction(msg: String, despawn_after: float = 2.4) -> void:
	mood_state = "happy"
	_despawn_timer = despawn_after
	if _brow_l != null:
		_brow_l.rotation_degrees.z = 8.0
	if _brow_r != null:
		_brow_r.rotation_degrees.z = -8.0
	show_speech(msg, Color("#4ade80"), despawn_after)


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_anim_phase += delta * 5.2

	if _despawn_timer > 0.0:
		_despawn_timer -= delta
		if _despawn_timer <= 0.0:
			queue_free()
			return

	if _speech_timer > 0.0:
		_speech_timer -= delta
		if _speech_timer <= 0.0 and _speech_label != null:
			_speech_label.visible = false

	if _greet_cooldown > 0.0:
		_greet_cooldown = maxf(0.0, _greet_cooldown - delta)

	var is_moving := false
	if mood_state == "stroll" and waypoints.size() >= 2:
		if _wait_timer > 0.0:
			_wait_timer -= delta
		else:
			var target: Vector3 = waypoints[_wp_idx]
			var diff := target - position
			diff.y = 0.0
			var dist := diff.length()
			if dist < 0.25:
				_wp_idx = (_wp_idx + 1) % waypoints.size()
				_wait_timer = 1.2
			else:
				var step := diff.normalized() * minf(dist, move_speed * delta)
				position += step
				is_moving = true
				if _visual != null:
					var target_yaw := atan2(diff.x, diff.z)
					_visual.rotation.y = lerp_angle(_visual.rotation.y, target_yaw, clampf(delta * 8.0, 0.0, 1.0))

	_animate(is_moving)


func try_greet_nearby_player(player_pos: Vector3) -> void:
	if mood_state != "stroll" or _greet_cooldown > 0.0:
		return
	if Vector2(global_position.x - player_pos.x, global_position.z - player_pos.z).length() <= 4.0:
		_greet_cooldown = 12.0
		var greetings := [
			"Assalamualaikum!",
			"Semangat caretakers!",
			"Jaga kampung kita!",
			"Alhamdulillah, terima kasih!",
			"Terbaik gotong-royong!",
		]
		var idx := int(abs(global_position.x * 13.0 + global_position.z * 7.0)) % greetings.size()
		show_speech(greetings[idx], Color("#a7f3d0"), 2.4)


func _animate(is_moving: bool) -> void:
	if _visual == null:
		return
	match mood_state:
		"happy":
			_visual.position.y = absf(sin(_anim_phase * 2.1)) * 0.28
			if _arm_l != null:
				_arm_l.rotation_degrees.x = -142.0 + sin(_anim_phase * 3.0) * 16.0
			if _arm_r != null:
				_arm_r.rotation_degrees.x = -142.0 - sin(_anim_phase * 3.0) * 16.0
		"arguing":
			_visual.position.y = absf(sin(_anim_phase * 1.9)) * 0.10
			if _arm_l != null:
				_arm_l.rotation_degrees.x = -80.0 + sin(_anim_phase * 3.4) * 35.0
			if _arm_r != null:
				_arm_r.rotation_degrees.x = -80.0 - sin(_anim_phase * 3.4) * 35.0
		"naughty":
			_visual.position.y = absf(sin(_anim_phase * 1.4)) * 0.08
			if _arm_l != null:
				_arm_l.rotation_degrees.x = -40.0 + sin(_anim_phase * 2.2) * 20.0
			if _arm_r != null:
				_arm_r.rotation_degrees.x = -65.0 - sin(_anim_phase * 2.6) * 24.0
		"waiting":
			_visual.position.y = sin(_anim_phase * 0.9) * 0.03
			if _arm_r != null:
				_arm_r.rotation_degrees.x = -125.0 + sin(_anim_phase * 2.2) * 18.0
			if _arm_l != null:
				_arm_l.rotation_degrees.x = 6.0
		"stroll":
			if is_moving:
				_visual.position.y = absf(sin(_anim_phase * 1.7)) * 0.06
				var sw := sin(_anim_phase * 1.7) * 28.0
				if _arm_l != null:
					_arm_l.rotation_degrees.x = sw
				if _arm_r != null:
					_arm_r.rotation_degrees.x = -sw
				if _foot_l != null:
					_foot_l.position.z = sin(_anim_phase * 1.7) * 0.14
				if _foot_r != null:
					_foot_r.position.z = -sin(_anim_phase * 1.7) * 0.14
			else:
				_visual.position.y = sin(_anim_phase * 0.7) * 0.02
				if _arm_l != null:
					_arm_l.rotation_degrees.x = 0.0
				if _arm_r != null:
					_arm_r.rotation_degrees.x = 0.0
		_:
			_visual.position.y = sin(_anim_phase * 0.8) * 0.02


func _get_style() -> Dictionary:
	match archetype:
		"mak_cik":
			return {"tunic": Color("#db2777"), "sarong": Color("#9d174d"), "hat": "tudung", "hat_col": Color("#fbcfe8"), "skin": Color("#eab37e"), "scale": 0.92}
		"ustaz":
			return {"tunic": Color("#f8fafc"), "sarong": Color("#ecfdf5"), "hat": "kopiah", "hat_col": Color("#ffffff"), "skin": Color("#f0bc88"), "scale": 0.98}
		"offender":
			return {"tunic": Color("#dc2626"), "sarong": Color("#1e293b"), "hat": "cap", "hat_col": Color("#0f172a"), "skin": Color("#eab37e"), "scale": 0.94}
		"arguer_a":
			return {"tunic": Color("#ea580c"), "sarong": Color("#334155"), "hat": "hair", "hat_col": Color("#1e293b"), "skin": Color("#f0bc88"), "scale": 0.94}
		"arguer_b":
			return {"tunic": Color("#9333ea"), "sarong": Color("#1e293b"), "hat": "tudung", "hat_col": Color("#fde68a"), "skin": Color("#eab37e"), "scale": 0.92}
		"kid":
			return {"tunic": Color("#f59e0b"), "sarong": Color("#0284c7"), "hat": "cap", "hat_col": Color("#22c55e"), "skin": Color("#f0bc88"), "scale": 0.72}
		_:
			return {"tunic": Color("#0f766e"), "sarong": Color("#78350f"), "hat": "kopiah", "hat_col": Color("#fef3c7"), "skin": Color("#eab37e"), "scale": 0.96}


func _default_name(arch: String) -> String:
	match arch:
		"mak_cik": return "Mak Cik"
		"ustaz": return "Ustaz"
		"offender": return "Villager"
		"arguer_a": return "Neighbour A"
		"arguer_b": return "Neighbour B"
		"kid": return "Adik"
		_: return "Pak Cik"


func _build_visuals() -> void:
	var st := _get_style()
	var sc: float = float(st["scale"])
	var skin: Color = st["skin"]
	var tunic: Color = st["tunic"]
	var sarong: Color = st["sarong"]
	var angry := (mood_state == "arguing" or mood_state == "naughty")

	_visual = Node3D.new()
	_visual.scale = Vector3(sc, sc, sc)
	add_child(_visual)

	# Ground shadow
	var sh := _make_cyl(0.42, 0.42, 0.02, Color(0.04, 0.08, 0.06, 0.30))
	sh.position = Vector3(0.0, 0.02, 0.0)
	_visual.add_child(sh)

	# Feet
	_foot_l = Node3D.new()
	_foot_l.position = Vector3(-0.14, 0.14, 0.0)
	_visual.add_child(_foot_l)
	var flm := _make_box(Vector3(0.16, 0.14, 0.24), Color("#451a03"))
	_foot_l.add_child(flm)

	_foot_r = Node3D.new()
	_foot_r.position = Vector3(0.14, 0.14, 0.0)
	_visual.add_child(_foot_r)
	var frm := _make_box(Vector3(0.16, 0.14, 0.24), Color("#451a03"))
	_foot_r.add_child(frm)

	# Sarong / Pants + Tunic
	var lower := _make_cyl(0.25, 0.30, 0.38, sarong)
	lower.position = Vector3(0.0, 0.34, 0.0)
	_visual.add_child(lower)

	var torso := _make_capsule(0.30, 0.68, tunic)
	torso.position = Vector3(0.0, 0.74, 0.0)
	_visual.add_child(torso)

	# Arms
	_arm_l = Node3D.new()
	_arm_l.position = Vector3(-0.34, 0.92, 0.0)
	_visual.add_child(_arm_l)
	var sl_l := _make_capsule(0.085, 0.34, tunic.lightened(0.08))
	sl_l.position = Vector3(0.0, -0.14, 0.0)
	_arm_l.add_child(sl_l)
	var hd_l := _make_sphere(0.085, skin)
	hd_l.position = Vector3(0.0, -0.34, 0.0)
	_arm_l.add_child(hd_l)

	_arm_r = Node3D.new()
	_arm_r.position = Vector3(0.34, 0.92, 0.0)
	_visual.add_child(_arm_r)
	var sl_r := _make_capsule(0.085, 0.34, tunic.lightened(0.08))
	sl_r.position = Vector3(0.0, -0.14, 0.0)
	_arm_r.add_child(sl_r)
	var hd_r := _make_sphere(0.085, skin)
	hd_r.position = Vector3(0.0, -0.34, 0.0)
	_arm_r.add_child(hd_r)

	# Head + Face
	var head := _make_sphere(0.29, skin)
	head.position = Vector3(0.0, 1.34, 0.0)
	_visual.add_child(head)

	for sx in [-1.0, 1.0]:
		var eye_w := _make_sphere(0.06, Color.WHITE)
		eye_w.position = Vector3(sx * 0.105, 1.36, 0.245)
		_visual.add_child(eye_w)
		var pupil := _make_sphere(0.032, Color("#0f172a"))
		pupil.position = Vector3(sx * 0.105, 1.36, 0.285)
		_visual.add_child(pupil)
		var brow := _make_box(Vector3(0.085, 0.024, 0.028), Color("#1e293b"))
		brow.position = Vector3(sx * 0.105, 1.445, 0.255)
		brow.rotation_degrees.z = (18.0 * sx) if angry else (-8.0 * sx)
		_visual.add_child(brow)
		if sx < 0.0:
			_brow_l = brow
		else:
			_brow_r = brow

	var mouth := _make_box(Vector3(0.095, 0.022, 0.03), Color("#9f1239"))
	mouth.position = Vector3(0.0, 1.24, 0.265)
	_visual.add_child(mouth)

	# Headwear
	var hat_kind: String = str(st["hat"])
	var hat_col: Color = st["hat_col"]
	match hat_kind:
		"tudung":
			var crown := _make_sphere(0.315, hat_col)
			crown.position = Vector3(0.0, 1.38, -0.06)
			_visual.add_child(crown)
			var drape := _make_cyl(0.26, 0.35, 0.22, tunic.lightened(0.12))
			drape.position = Vector3(0.0, 1.06, -0.02)
			_visual.add_child(drape)
		"kopiah":
			var hair := _make_sphere(0.295, Color("#334155"))
			hair.position = Vector3(0.0, 1.38, -0.04)
			_visual.add_child(hair)
			var kp := _make_cyl(0.23, 0.25, 0.18, hat_col)
			kp.position = Vector3(0.0, 1.57, 0.0)
			_visual.add_child(kp)
		"cap":
			var dome := _make_sphere(0.30, hat_col)
			dome.scale = Vector3(1.0, 0.84, 1.0)
			dome.position = Vector3(0.0, 1.46, -0.01)
			_visual.add_child(dome)
			var visor := _make_box(Vector3(0.34, 0.045, 0.22), hat_col.lightened(0.2))
			visor.position = Vector3(0.0, 1.47, 0.24)
			_visual.add_child(visor)
		_:
			var hair := _make_sphere(0.305, hat_col)
			hair.position = Vector3(0.0, 1.39, -0.04)
			_visual.add_child(hair)

	# Subtle name tag (only for strolling / waiting NPCs)
	if mood_state == "stroll" or mood_state == "waiting":
		_name_label = Label3D.new()
		_name_label.text = display_name
		_name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_name_label.font_size = 24
		_name_label.outline_size = 6
		_name_label.pixel_size = 0.0095
		_name_label.modulate = Color("#e2e8f0")
		_name_label.outline_modulate = Color(0.05, 0.08, 0.14, 0.9)
		_name_label.position = Vector3(0.0, 2.02 * sc, 0.0)
		add_child(_name_label)

	# Floating 3D Speech Bubble
	_speech_label = Label3D.new()
	_speech_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_speech_label.no_depth_test = true
	_speech_label.font_size = 28
	_speech_label.outline_size = 7
	_speech_label.pixel_size = 0.010
	_speech_label.outline_modulate = Color(0.04, 0.06, 0.12, 0.95)
	_speech_label.position = Vector3(0.0, 2.38 * sc, 0.0)
	_speech_label.visible = false
	add_child(_speech_label)


func _make_box(sz: Vector3, col: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = sz
	mi.mesh = m
	mi.material_override = _make_mat(col)
	return mi


func _make_capsule(r: float, h: float, col: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := CapsuleMesh.new()
	m.radius = r
	m.height = h
	mi.mesh = m
	mi.material_override = _make_mat(col)
	return mi


func _make_cyl(top_r: float, br: float, h: float, col: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.top_radius = top_r
	m.bottom_radius = br
	m.height = h
	mi.mesh = m
	mi.material_override = _make_mat(col)
	return mi


func _make_sphere(r: float, col: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	mi.mesh = m
	mi.material_override = _make_mat(col)
	return mi


func _make_mat(col: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = 0.62
	if col.a < 0.99:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat
