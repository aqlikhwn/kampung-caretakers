extends Node3D

const WORLD_BOUNDS := Vector2(63.0, 43.4)
const NPC_MANAGER_SCRIPT := preload("res://npcs/npc_manager.gd")

@export_range(1, 10) var level_number: int = 1

@onready var player_1: CaretakerPlayer = $Players/Player1
@onready var player_2: CaretakerPlayer = $Players/Player2
@onready var tasks_container: Node3D = $Gameplay/TasksContainer
@onready var feedback_container: Node3D = $Gameplay/FeedbackContainer
@onready var task_spawner: TaskSpawner = $Gameplay/TaskSpawner

@onready var _world_env: WorldEnvironment = $Environment/WorldEnvironment
@onready var _sun: DirectionalLight3D = $Environment/SunLight
@onready var _fill: DirectionalLight3D = $Environment/FillLight
@onready var _synergy_beam: MeshInstance3D = $SynergyBeam

var current_map_cfg: Dictionary = {}

var _lamp_lights: Array[OmniLight3D] = []
var _lamp_mats: Array[StandardMaterial3D] = []
var _fountain_ring: MeshInstance3D
var _fountain_drops: Array[MeshInstance3D] = []
var _sampan: Node3D
var _sampan_base_pos: Vector3 = Vector3.ZERO
var _clouds: Array[Node3D] = []
var _fireflies: Array[MeshInstance3D] = []
var _firefly_base_y: Array[float] = []
var _flying_parcels: Array[Dictionary] = []
var _anim_time: float = 0.0
var _npc_manager: Node3D
var _camera_offset: Vector3 = Vector3(0.0, 17.5, 7.0)
var _occluder_fade_enabled: bool = false
var _building_occluders: Array[Dictionary] = []
var _tree_occluders: Array[Dictionary] = []
var _sway_fronds: Array[Dictionary] = []
var _sway_trees: Array[Dictionary] = []
var _butterflies: Array[Dictionary] = []
var _butterfly_container: Node3D
var _client_tasks_by_net_id: Dictionary = {}
var _requested_task_cooldowns: Dictionary = {}
var _map_scale_applied: bool = false


func _gm() -> Node:
	return get_node_or_null("/root/GameManager")


func _net() -> Node:
	return get_node_or_null("/root/NetworkManager")


func _ready() -> void:
	if player_1 != null and player_2 != null:
		player_1.partner = player_2
		player_2.partner = player_1

	_apply_map_scale()
	_cache_scene_anim_nodes()

	if task_spawner != null:
		task_spawner.tasks_container = tasks_container

	_npc_manager = get_node_or_null("NPCs") as Node3D
	if _npc_manager == null:
		_npc_manager = NPC_MANAGER_SCRIPT.new()
		_npc_manager.name = "NPCs"
		add_child(_npc_manager)

	var gm := _gm()
	if gm != null:
		if not gm.feedback_requested.is_connected(_on_feedback_requested):
			gm.feedback_requested.connect(_on_feedback_requested)
		if not gm.parcel_tossed.is_connected(_on_parcel_tossed):
			gm.parcel_tossed.connect(_on_parcel_tossed)
		if not gm.npc_celebration_requested.is_connected(_on_npc_celebration_requested):
			gm.npc_celebration_requested.connect(_on_npc_celebration_requested)

	reset_world(LevelData.get_level(level_number))


func _apply_map_scale() -> void:
	var s: float = LevelData.MAP_SCALE
	if _map_scale_applied or is_equal_approx(s, 1.0):
		return
	_map_scale_applied = true

	if _sun != null:
		_sun.directional_shadow_max_distance = 125.0

	var horizon := get_node_or_null("DistantHorizon") as Node3D
	if horizon != null:
		horizon.scale = Vector3(s, 1.0, s)

	var ground := get_node_or_null("Ground") as Node3D
	if ground != null:
		for g_name in ["Lawn", "Walkways", "PaddyZones", "SandZones"]:
			var gnode := ground.get_node_or_null(g_name) as Node3D
			if gnode != null:
				gnode.scale = Vector3(s, 1.0, s)
		var rocks := ground.get_node_or_null("Rocks") as Node3D
		if rocks != null:
			for r_child in rocks.get_children():
				if r_child is Node3D:
					var rn := r_child as Node3D
					rn.position.x *= s
					rn.position.z *= s

	var water := get_node_or_null("Water") as Node3D
	if water != null:
		for w_name in ["WaterBands", "Bridges"]:
			var wnode := water.get_node_or_null(w_name) as Node3D
			if wnode != null:
				wnode.scale = Vector3(s, 1.0, s)
		var sampan_node := water.get_node_or_null("Sampan") as Node3D
		if sampan_node != null:
			sampan_node.position.x *= s
			sampan_node.position.z *= s

	var plaza := get_node_or_null("Plaza") as Node3D
	if plaza != null:
		var hedges := plaza.get_node_or_null("BorderHedges") as Node3D
		if hedges != null:
			hedges.scale = Vector3(s, 1.0, s)
		var fountain := plaza.get_node_or_null("Fountain") as Node3D
		if fountain != null:
			fountain.position.x *= s
			fountain.position.z *= s
			for f_name in ["PlazaBorder", "PlazaFloor", "InnerRing"]:
				var fn := fountain.get_node_or_null(f_name) as Node3D
				if fn != null:
					fn.scale = Vector3(s, 1.0, s)
		var benches := plaza.get_node_or_null("Benches") as Node3D
		if benches != null:
			for b_child in benches.get_children():
				if b_child is Node3D:
					var bn := b_child as Node3D
					bn.position.x *= s
					bn.position.z *= s

	var buildings_node := get_node_or_null("Buildings") as Node3D
	if buildings_node != null:
		for b_child in buildings_node.get_children():
			if b_child is Node3D:
				var bn := b_child as Node3D
				bn.position.x *= s
				bn.position.z *= s

	var trees_node := get_node_or_null("Trees") as Node3D
	if trees_node != null:
		for t_child in trees_node.get_children():
			if not (t_child is Node3D):
				continue
			if t_child.name == "Fireflies":
				for ff_child in t_child.get_children():
					if ff_child is Node3D:
						var ffn := ff_child as Node3D
						ffn.position.x *= s
						ffn.position.z *= s
			else:
				var tn := t_child as Node3D
				tn.position.x *= s
				tn.position.z *= s

	var lamps_node := get_node_or_null("Lamps") as Node3D
	if lamps_node != null:
		for l_child in lamps_node.get_children():
			if l_child is Node3D:
				var ln := l_child as Node3D
				ln.position.x *= s
				ln.position.z *= s
				var ol := ln.get_node_or_null("OmniLight") as OmniLight3D
				if ol != null:
					ol.omni_range = 13.5

	var colliders_node := get_node_or_null("Colliders") as Node3D
	if colliders_node != null:
		for c_child in colliders_node.get_children():
			if c_child is CollisionShape3D:
				var cs := c_child as CollisionShape3D
				cs.position.x *= s
				cs.position.z *= s
				if cs.shape != null and not str(cs.name).begins_with("Building_") and str(cs.name) != "Fountain":
					var dup_shape := cs.shape.duplicate()
					if dup_shape is BoxShape3D:
						(dup_shape as BoxShape3D).size.x *= s
						(dup_shape as BoxShape3D).size.z *= s
					cs.shape = dup_shape


func _cache_scene_anim_nodes() -> void:
	_clouds.clear()
	var clouds_node := get_node_or_null("DistantHorizon/Clouds")
	if clouds_node != null:
		for c in clouds_node.get_children():
			if c is Node3D:
				_clouds.append(c as Node3D)

	_fountain_ring = get_node_or_null("Plaza/Fountain/RippleRing") as MeshInstance3D
	_fountain_drops.clear()
	var drops_node := get_node_or_null("Plaza/Fountain/Drops")
	if drops_node != null:
		for d in drops_node.get_children():
			if d is MeshInstance3D:
				_fountain_drops.append(d as MeshInstance3D)

	_sampan = get_node_or_null("Water/Sampan") as Node3D
	if _sampan != null:
		_sampan_base_pos = _sampan.position

	_fireflies.clear()
	_firefly_base_y.clear()
	var ff_node := get_node_or_null("Trees/Fireflies")
	if ff_node != null:
		for f in ff_node.get_children():
			if f is MeshInstance3D:
				var mi := f as MeshInstance3D
				_fireflies.append(mi)
				_firefly_base_y.append(mi.position.y)

	_lamp_lights.clear()
	_lamp_mats.clear()
	var lamps_node := get_node_or_null("Lamps")
	if lamps_node != null:
		for lamp in lamps_node.get_children():
			var ol := lamp.get_node_or_null("OmniLight") as OmniLight3D
			if ol != null:
				_lamp_lights.append(ol)
			var glass := lamp.get_node_or_null("LanternGlass") as MeshInstance3D
			if glass != null and glass.material_override is StandardMaterial3D:
				_lamp_mats.append(glass.material_override as StandardMaterial3D)

	_sway_fronds.clear()
	_sway_trees.clear()
	var trees_root := get_node_or_null("Trees")
	if trees_root != null:
		var t_idx := 0
		for child in trees_root.get_children():
			if not (child is Node3D) or child.name == "Fireflies" or child.name == "Butterflies":
				continue
			var tnode := child as Node3D
			var found_frond := false
			var f_idx := 0
			for sub in tnode.get_children():
				if sub is Node3D and str(sub.name).begins_with("Frond_"):
					found_frond = true
					var fnode := sub as Node3D
					_sway_fronds.append({
						"node": fnode,
						"base_rx": fnode.rotation.x,
						"phase": float(t_idx) * 1.17 + float(f_idx) * 0.65,
					})
					f_idx += 1
			if not found_frond:
				_sway_trees.append({
					"node": tnode,
					"base_rx": tnode.rotation.x,
					"base_rz": tnode.rotation.z,
					"phase": float(t_idx) * 1.31,
				})
			t_idx += 1

	_spawn_ambient_butterflies()
	_cache_occluders()


func _spawn_ambient_butterflies() -> void:
	if _butterfly_container != null and is_instance_valid(_butterfly_container):
		_butterfly_container.queue_free()
	_butterflies.clear()

	_butterfly_container = Node3D.new()
	_butterfly_container.name = "Butterflies"
	add_child(_butterfly_container)

	var palette := [
		Color("#fde047"),
		Color("#38bdf8"),
		Color("#fb7185"),
		Color("#f8fafc"),
		Color("#a7f3d0"),
		Color("#f9a8d4"),
	]
	var s_bf: float = LevelData.MAP_SCALE
	var anchors := [
		Vector3(-6.0 * s_bf, 2.0, -3.5 * s_bf),
		Vector3(6.5 * s_bf, 2.2, -4.0 * s_bf),
		Vector3(-5.0 * s_bf, 1.8, 5.5 * s_bf),
		Vector3(5.5 * s_bf, 2.1, 4.8 * s_bf),
		Vector3(0.0, 2.5, 0.5 * s_bf),
		Vector3(-11.0 * s_bf, 2.0, 0.0),
	]

	var wing_mesh := BoxMesh.new()
	wing_mesh.size = Vector3(0.22, 0.02, 0.16)
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(0.04, 0.04, 0.18)
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color("#1e293b")
	body_mat.roughness = 0.6

	for i in anchors.size():
		var bf := Node3D.new()
		bf.name = "Butterfly_%d" % (i + 1)
		bf.position = anchors[i]
		_butterfly_container.add_child(bf)

		var wmat := StandardMaterial3D.new()
		wmat.albedo_color = palette[i]
		wmat.emission_enabled = true
		wmat.emission = palette[i]
		wmat.emission_energy_multiplier = 0.35
		wmat.roughness = 0.45

		var body := MeshInstance3D.new()
		body.mesh = body_mesh
		body.material_override = body_mat
		bf.add_child(body)

		var wing_l_pivot := Node3D.new()
		wing_l_pivot.position = Vector3(-0.02, 0.0, 0.0)
		bf.add_child(wing_l_pivot)
		var wl := MeshInstance3D.new()
		wl.mesh = wing_mesh
		wl.material_override = wmat
		wl.position = Vector3(-0.11, 0.0, 0.0)
		wing_l_pivot.add_child(wl)

		var wing_r_pivot := Node3D.new()
		wing_r_pivot.position = Vector3(0.02, 0.0, 0.0)
		bf.add_child(wing_r_pivot)
		var wr := MeshInstance3D.new()
		wr.mesh = wing_mesh
		wr.material_override = wmat
		wr.position = Vector3(0.11, 0.0, 0.0)
		wing_r_pivot.add_child(wr)

		_butterflies.append({
			"node": bf,
			"wing_l": wing_l_pivot,
			"wing_r": wing_r_pivot,
			"anchor": anchors[i],
			"radius": (2.4 + float(i % 3) * 0.9) * 1.25,
			"speed": 0.65 + float(i % 4) * 0.16,
			"phase": float(i) * 1.45,
		})


func set_camera_offset(offset: Vector3) -> void:
	_camera_offset = offset


func set_occluder_fade_enabled(enabled: bool) -> void:
	_occluder_fade_enabled = enabled


func _cache_occluders() -> void:
	_building_occluders.clear()
	var buildings_node := get_node_or_null("Buildings")
	if buildings_node != null:
		for child in buildings_node.get_children():
			if not (child is Node3D):
				continue
			var bnode := child as Node3D
			var meshes: Array = []
			var labels: Array = []
			_collect_occluder_visuals(bnode, ["Plinth"], meshes, labels)
			var fallback_sz := Vector3(7.4, 3.8, 4.8)
			var walls := bnode.get_node_or_null("Walls") as MeshInstance3D
			if walls != null and walls.mesh is BoxMesh:
				fallback_sz = (walls.mesh as BoxMesh).size
			_building_occluders.append({
				"node": bnode,
				"meshes": meshes,
				"labels": labels,
				"half_x": fallback_sz.x * 0.5,
				"half_z": fallback_sz.z * 0.5,
				"top_y": fallback_sz.y + 2.2,
				"fade": 0.0,
			})

	_tree_occluders.clear()
	var trees_node := get_node_or_null("Trees")
	if trees_node != null:
		for child in trees_node.get_children():
			if not (child is Node3D) or child.name == "Fireflies":
				continue
			var tnode := child as Node3D
			var meshes: Array = []
			var labels: Array = []
			_collect_occluder_visuals(tnode, ["GroundShadow", "RootFlare"], meshes, labels)
			if not meshes.is_empty():
				_tree_occluders.append({
					"node": tnode,
					"meshes": meshes,
					"labels": labels,
					"fade": 0.0,
				})


func _collect_occluder_visuals(node: Node, skip_names: Array[String], meshes_out: Array, labels_out: Array) -> void:
	for child in node.get_children():
		if str(child.name) in skip_names:
			continue
		if child is MeshInstance3D:
			var mi := child as MeshInstance3D
			meshes_out.append({
				"mesh": mi,
				"orig_shadow": mi.cast_shadow,
			})
		elif child is Label3D:
			var lbl := child as Label3D
			labels_out.append({
				"label": lbl,
				"base_alpha": lbl.modulate.a,
				"base_outline_alpha": lbl.outline_modulate.a,
			})
		_collect_occluder_visuals(child, skip_names, meshes_out, labels_out)


func _sync_occluder_bounds(cfg: Dictionary) -> void:
	var cfg_buildings: Array = cfg.get("buildings", [])
	for occ in _building_occluders:
		var bnode: Node3D = occ["node"]
		if not is_instance_valid(bnode):
			continue
		for b in cfg_buildings:
			var bpos: Vector3 = b["pos"]
			if bpos.distance_to(bnode.position) < 1.5:
				var sz: Vector3 = b["size"]
				var style := str(b.get("style", "rumah"))
				var roof_h := 3.8 if (style == "masjid" or style == "surau") else (2.5 if (style == "rumah" or style == "canopy") else 2.0)
				occ["half_x"] = sz.x * 0.5
				occ["half_z"] = sz.z * 0.5
				occ["top_y"] = sz.y + roof_h
				break
		_apply_occluder_fade(occ, 0.0)
	for occ in _tree_occluders:
		_apply_occluder_fade(occ, 0.0)


func _apply_occluder_fade(occ: Dictionary, fade: float) -> void:
	occ["fade"] = fade
	var meshes: Array = occ["meshes"]
	for m_entry in meshes:
		var mi: MeshInstance3D = m_entry["mesh"]
		if not is_instance_valid(mi):
			continue
		mi.transparency = fade
		var orig_shadow: GeometryInstance3D.ShadowCastingSetting = m_entry["orig_shadow"]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if fade > 0.22 else orig_shadow

	var labels: Array = occ["labels"]
	var label_ratio := clampf(fade / 0.80, 0.0, 1.0)
	for l_entry in labels:
		var lbl: Label3D = l_entry["label"]
		if not is_instance_valid(lbl):
			continue
		var base_a: float = float(l_entry["base_alpha"])
		var base_oa: float = float(l_entry["base_outline_alpha"])
		lbl.modulate.a = lerpf(base_a, 0.10, label_ratio)
		lbl.outline_modulate.a = lerpf(base_oa, 0.10, label_ratio)


func _update_occluder_fades(delta: float) -> void:
	var check_points: Array[Vector3] = []
	var gm := _gm()
	var is_playing := _occluder_fade_enabled and gm != null and int(gm.get("state")) == 1
	if is_playing:
		var p1_pos := Vector3.ZERO
		var p2_pos := Vector3.ZERO
		var has_p1 := player_1 != null and is_instance_valid(player_1)
		var has_p2 := player_2 != null and is_instance_valid(player_2)
		if has_p1:
			p1_pos = player_1.global_position
			check_points.append(p1_pos)
		if has_p2:
			p2_pos = player_2.global_position
			check_points.append(p2_pos)

		for item in gm.active_tasks:
			if not is_instance_valid(item) or not item.has_method("get_active_station_positions"):
				continue
			var stations: Array = item.call("get_active_station_positions")
			for pos_var in stations:
				var tpos: Vector3 = pos_var
				var near_player := (has_p1 and p1_pos.distance_to(tpos) <= 17.5) or (has_p2 and p2_pos.distance_to(tpos) <= 17.5)
				if near_player:
					check_points.append(tpos)

	var cam_slope: float = _camera_offset.z / maxf(1.0, _camera_offset.y)
	var blend: float = clampf(delta * 9.0, 0.0, 1.0)

	for occ in _building_occluders:
		var bnode: Node3D = occ["node"]
		if not is_instance_valid(bnode):
			continue
		var bpos := bnode.global_position
		var hx: float = float(occ["half_x"]) + 2.2
		var hz: float = float(occ["half_z"])
		var shadow_len: float = float(occ["top_y"]) * cam_slope + 2.0
		var occluded := false
		for pt in check_points:
			if absf(pt.x - bpos.x) <= hx and pt.z <= bpos.z + 0.6 and pt.z >= (bpos.z - hz) - shadow_len:
				occluded = true
				break
		var target_fade := 0.80 if occluded else 0.0
		var cur_fade: float = float(occ["fade"])
		var next_fade := lerpf(cur_fade, target_fade, blend)
		if absf(next_fade - target_fade) < 0.004:
			next_fade = target_fade
		if absf(next_fade - cur_fade) > 0.001:
			_apply_occluder_fade(occ, next_fade)

	for occ in _tree_occluders:
		var tnode: Node3D = occ["node"]
		if not is_instance_valid(tnode):
			continue
		var tpos := tnode.global_position
		var shadow_len: float = 3.6 * cam_slope + 1.2
		var occluded := false
		for pt in check_points:
			if absf(pt.x - tpos.x) <= 2.1 and pt.z <= tpos.z + 0.4 and pt.z >= tpos.z - shadow_len:
				occluded = true
				break
		var target_fade := 0.72 if occluded else 0.0
		var cur_fade: float = float(occ["fade"])
		var next_fade := lerpf(cur_fade, target_fade, blend)
		if absf(next_fade - target_fade) < 0.004:
			next_fade = target_fade
		if absf(next_fade - cur_fade) > 0.001:
			_apply_occluder_fade(occ, next_fade)


func _process(delta: float) -> void:
	_anim_time += delta

	if _fountain_ring != null and is_instance_valid(_fountain_ring):
		var s := 0.52 + fmod(_anim_time * 0.65, 0.88)
		_fountain_ring.scale = Vector3(s, 1.0, s)

	for i in _fountain_drops.size():
		var d := _fountain_drops[i]
		if not is_instance_valid(d):
			continue
		var ang := float(i) * TAU / float(_fountain_drops.size()) + _anim_time * 1.4
		var t := fmod(_anim_time * 1.5 + float(i) * 0.13, 1.0)
		var r := lerpf(0.16, 0.96, t)
		var y := 1.44 + sin(t * PI) * 0.54 - t * 0.44
		d.position = Vector3(cos(ang) * r, y, sin(ang) * r)

	if _sampan != null and is_instance_valid(_sampan):
		_sampan.position.y = _sampan_base_pos.y + sin(_anim_time * 2.1) * 0.08
		_sampan.rotation.z = sin(_anim_time * 1.7) * 0.055
		_sampan.rotation.x = cos(_anim_time * 1.3) * 0.035

	for cl in _clouds:
		if is_instance_valid(cl):
			cl.position.x += delta * 0.65
			if cl.position.x > 48.0:
				cl.position.x = -48.0

	for fi in _fireflies.size():
		var ff := _fireflies[fi]
		if is_instance_valid(ff) and ff.visible:
			ff.position.y = _firefly_base_y[fi] + sin(_anim_time * 2.8 + float(fi) * 1.7) * 0.35

	# Gentle tropical breeze on palm fronds and shade trees
	for fr in _sway_fronds:
		var fnode: Node3D = fr["node"]
		if is_instance_valid(fnode):
			fnode.rotation.x = float(fr["base_rx"]) + sin(_anim_time * 1.85 + float(fr["phase"])) * 0.065
	for tree_item in _sway_trees:
		var tnode: Node3D = tree_item["node"]
		if is_instance_valid(tnode):
			var ph: float = float(tree_item["phase"])
			tnode.rotation.z = float(tree_item["base_rz"]) + sin(_anim_time * 1.35 + ph) * 0.018
			tnode.rotation.x = float(tree_item["base_rx"]) + cos(_anim_time * 1.05 + ph) * 0.010

	# Fluttering daytime kampung butterflies
	if _butterfly_container != null and _butterfly_container.visible:
		for b_item in _butterflies:
			var bf: Node3D = b_item["node"]
			if not is_instance_valid(bf):
				continue
			var ph: float = float(b_item["phase"])
			var spd: float = float(b_item["speed"])
			var rad: float = float(b_item["radius"])
			var anchor: Vector3 = b_item["anchor"]
			var t := _anim_time * spd + ph
			var next_pos := Vector3(
				anchor.x + cos(t) * rad,
				anchor.y + sin(t * 2.3) * 0.48,
				anchor.z + sin(t * 2.0) * (rad * 0.55)
			)
			var move_dir := next_pos - bf.position
			move_dir.y = 0.0
			bf.position = next_pos
			if move_dir.length_squared() > 0.00001:
				bf.rotation.y = atan2(move_dir.x, move_dir.z)
			var flap := 0.25 + sin(_anim_time * 24.0 + ph) * 0.68
			(b_item["wing_l"] as Node3D).rotation.z = -flap
			(b_item["wing_r"] as Node3D).rotation.z = flap

	for pi in range(_flying_parcels.size() - 1, -1, -1):
		var item: Dictionary = _flying_parcels[pi]
		var node: Node3D = item["node"]
		if not is_instance_valid(node):
			_flying_parcels.remove_at(pi)
			continue
		item["t"] += delta / float(item["dur"])
		var t: float = clampf(float(item["t"]), 0.0, 1.0)
		var pos: Vector3 = (item["from"] as Vector3).lerp(item["to"], t)
		pos.y += sin(t * PI) * 2.35
		node.global_position = pos
		node.rotation.y += delta * 10.0
		node.rotation.x += delta * 6.0
		if t >= 1.0:
			node.queue_free()
			_flying_parcels.remove_at(pi)

	_update_synergy_beam()
	_update_occluder_fades(delta)


func reset_world(level_cfg: Dictionary = {}) -> void:
	var cfg := level_cfg
	if cfg.is_empty():
		var gm := _gm()
		var lv: int = int(gm.current_level) if gm != null else level_number
		cfg = LevelData.get_level(lv)
	level_number = int(cfg.get("level", level_number))
	current_map_cfg = cfg
	apply_level_theme(cfg)
	_sync_occluder_bounds(cfg)

	var outfit_id := str(cfg.get("outfit", "casual_kampung"))
	if player_1 != null:
		player_1.apply_outfit(outfit_id)
		player_1.reset_state(cfg.get("p1_spawn", Vector3(-2.6, 0.0, 1.0)))
	if player_2 != null:
		player_2.apply_outfit(outfit_id)
		player_2.reset_state(cfg.get("p2_spawn", Vector3(2.6, 0.0, 1.0)))

	if feedback_container != null:
		for child in feedback_container.get_children():
			child.queue_free()

	if task_spawner != null:
		task_spawner.configure_for_level(cfg)
		task_spawner.reset_and_start()

	_client_tasks_by_net_id.clear()
	_requested_task_cooldowns.clear()

	if _npc_manager != null:
		_npc_manager.setup_for_level(cfg, player_1, player_2)


func find_task_by_net_id(nid: int) -> CampusTask:
	if nid <= 0:
		return null
	if _client_tasks_by_net_id.has(nid):
		var cached: Variant = _client_tasks_by_net_id[nid]
		if is_instance_valid(cached) and not cached.is_queued_for_deletion():
			return cached as CampusTask
	var gm := _gm()
	if gm != null:
		for item in gm.active_tasks:
			if is_instance_valid(item) and not item.is_queued_for_deletion():
				var t := item as CampusTask
				if t != null and t.net_id == nid:
					return t
	return null


func get_task_spawn_dict(nid: int) -> Dictionary:
	var t := find_task_by_net_id(nid)
	if t == null or bool(t.get("_completed")):
		return {}
	return t.to_net_spawn_dict()


func get_all_task_spawn_dicts() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var gm := _gm()
	if gm == null:
		return out
	for item in gm.active_tasks:
		if is_instance_valid(item) and not item.is_queued_for_deletion() and not bool(item.get("_completed")):
			var t := item as CampusTask
			if t != null:
				out.append(t.to_net_spawn_dict())
	return out


func spawn_network_task(spawn_dict: Dictionary) -> CampusTask:
	var nid := int(spawn_dict.get("net_id", 0))
	if nid <= 0 or tasks_container == null:
		return null
	if _client_tasks_by_net_id.has(nid):
		var existing: Variant = _client_tasks_by_net_id[nid]
		if is_instance_valid(existing) and not existing.is_queued_for_deletion():
			return existing as CampusTask
	var task := CampusTask.new()
	task.configure(spawn_dict)
	task.position = spawn_dict.get("spawn_pos", Vector3.ZERO)
	tasks_container.add_child(task)
	_client_tasks_by_net_id[nid] = task
	_requested_task_cooldowns.erase(nid)
	return task


func build_net_snapshot() -> Dictionary:
	var gm := _gm()
	var task_states: Array = []
	if gm != null:
		for item in gm.active_tasks:
			if is_instance_valid(item) and not item.is_queued_for_deletion() and not bool(item.get("_completed")):
				var t := item as CampusTask
				if t != null:
					task_states.append(t.to_net_state_dict())
	var hud := {}
	if gm != null:
		hud = {
			"h": gm.harmony,
			"t": gm.time_left,
			"sc": gm.score,
			"cb": gm.combo_count,
			"ma": gm.maruf_completed,
			"mu": gm.mungkar_stopped,
			"co": gm.coop_completed,
			"hi": gm.hikmah_choices,
			"ex": gm.example_choices,
			"fi": gm.firm_choices,
			"em": gm.emotes_used,
		}
	return {
		"lv": level_number,
		"p1": player_1.to_net_state_dict() if is_instance_valid(player_1) else {},
		"p2": player_2.to_net_state_dict() if is_instance_valid(player_2) else {},
		"hud": hud,
		"tasks": task_states,
	}


func apply_net_snapshot(snap: Dictionary) -> void:
	if snap.is_empty():
		return
	if int(snap.get("lv", 0)) != level_number:
		return
	var gm := _gm()
	var net := _net()
	if gm != null:
		gm.apply_client_hud_snapshot(snap.get("hud", {}))

	var seen_ids: Dictionary = {}
	var now_ms := Time.get_ticks_msec()
	var task_list: Array = snap.get("tasks", [])
	for td_var in task_list:
		if not (td_var is Dictionary):
			continue
		var td: Dictionary = td_var
		var nid := int(td.get("id", 0))
		if nid <= 0:
			continue
		seen_ids[nid] = true
		if _client_tasks_by_net_id.has(nid):
			var cached: Variant = _client_tasks_by_net_id[nid]
			if is_instance_valid(cached) and not cached.is_queued_for_deletion():
				(cached as CampusTask).apply_net_state(td)
				continue
		var last_req := int(_requested_task_cooldowns.get(nid, 0))
		if net != null and (now_ms - last_req) >= 350:
			_requested_task_cooldowns[nid] = now_ms
			net.request_task_spawn(nid)

	var stale_ids: Array = []
	for existing_id in _client_tasks_by_net_id.keys():
		if not seen_ids.has(existing_id):
			stale_ids.append(existing_id)
	for sid in stale_ids:
		var node: Variant = _client_tasks_by_net_id[sid]
		if is_instance_valid(node):
			if gm != null:
				gm.unregister_task(node)
			node.queue_free()
		_client_tasks_by_net_id.erase(sid)
		_requested_task_cooldowns.erase(sid)

	var p1_dict: Dictionary = snap.get("p1", {})
	var p2_dict: Dictionary = snap.get("p2", {})
	var p1_cid := int(p1_dict.get("cid", 0))
	var p2_cid := int(p2_dict.get("cid", 0))
	var p1_carry: CampusTask = _client_tasks_by_net_id.get(p1_cid, null) if p1_cid > 0 else null
	var p2_carry: CampusTask = _client_tasks_by_net_id.get(p2_cid, null) if p2_cid > 0 else null
	if p1_carry != null and (not is_instance_valid(p1_carry) or p1_carry.is_queued_for_deletion()):
		p1_carry = null
	if p2_carry != null and (not is_instance_valid(p2_carry) or p2_carry.is_queued_for_deletion()):
		p2_carry = null
	if is_instance_valid(player_1) and not p1_dict.is_empty():
		player_1.apply_network_state(p1_dict, p1_carry)
	if is_instance_valid(player_2) and not p2_dict.is_empty():
		player_2.apply_network_state(p2_dict, p2_carry)


func apply_level_theme(level_cfg: Dictionary) -> void:
	var mood := str(level_cfg.get("mood", "morning"))
	var pal := LevelData.get_mood_palette(mood)
	if _world_env != null and _world_env.environment != null:
		var env := _world_env.environment
		env.ambient_light_energy = float(pal["ambient"])
		env.fog_light_color = pal.get("fog_color", pal["sky_horizon"])
		env.fog_density = float(pal.get("fog_density", 0.0032))
		env.tonemap_exposure = float(pal.get("exposure", 0.94))
		if env.sky != null and env.sky.sky_material is ProceduralSkyMaterial:
			var sky_mat := env.sky.sky_material as ProceduralSkyMaterial
			sky_mat.sky_top_color = pal["sky_top"]
			sky_mat.sky_horizon_color = pal["sky_horizon"]
			sky_mat.ground_horizon_color = pal["ground_horizon"]
	if _sun != null:
		_sun.light_color = pal["sun_color"]
		_sun.light_energy = float(pal["sun_energy"])
		_sun.rotation_degrees = pal["sun_rot"]
	if _fill != null:
		_fill.light_color = pal.get("fill_color", Color("#b8e1ff"))
		_fill.light_energy = float(pal.get("fill_energy", 0.24))

	var lamp_e := float(pal["lamp_energy"])
	for l in _lamp_lights:
		if is_instance_valid(l):
			l.light_energy = lamp_e
			l.visible = lamp_e > 0.05
	for m in _lamp_mats:
		m.emission_energy_multiplier = 0.40 + lamp_e * 0.90
	for ff in _fireflies:
		if is_instance_valid(ff):
			ff.visible = lamp_e >= 1.0
	if _butterfly_container != null and is_instance_valid(_butterfly_container):
		_butterfly_container.visible = lamp_e < 1.0


func get_player(id: int) -> CaretakerPlayer:
	return player_1 if id == 1 else player_2


func _on_feedback_requested(world_pos: Vector3, text: String, color: Color) -> void:
	var popup := Node3D.new()
	popup.set_script(preload("res://tasks/floating_text.gd"))
	popup.position = world_pos
	feedback_container.add_child(popup)
	popup.setup(text, color)


func _on_npc_celebration_requested(world_pos: Vector3, archetype: String, message: String, yaw: float) -> void:
	if _npc_manager != null:
		_npc_manager.spawn_happy_celebration(world_pos, archetype, message, yaw)


func _on_parcel_tossed(from_pos: Vector3, to_pos: Vector3, color: Color) -> void:
	var parcel := Node3D.new()
	var box := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.46, 0.34, 0.42)
	box.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 0.35
	box.material_override = mat
	parcel.add_child(box)

	var ribbon := MeshInstance3D.new()
	var rm := BoxMesh.new()
	rm.size = Vector3(0.48, 0.10, 0.44)
	ribbon.mesh = rm
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color.WHITE
	ribbon.material_override = rmat
	ribbon.position = Vector3(0.0, 0.06, 0.0)
	parcel.add_child(ribbon)

	parcel.position = from_pos
	add_child(parcel)
	_flying_parcels.append({
		"node": parcel,
		"from": from_pos,
		"to": to_pos,
		"t": 0.0,
		"dur": 0.28,
	})


func _update_synergy_beam() -> void:
	if _synergy_beam == null:
		return
	var gm := _gm()
	if gm == null:
		return
	var coop_active := false
	for item in gm.active_tasks:
		if is_instance_valid(item) and item.has_method("is_coop_engaged") and item.is_coop_engaged():
			coop_active = true
			break

	_synergy_beam.visible = coop_active
	if not coop_active:
		return

	var a := player_1.global_position + Vector3(0.0, 1.0, 0.0)
	var b := player_2.global_position + Vector3(0.0, 1.0, 0.0)
	var diff := b - a
	var dist := diff.length()
	if dist < 0.05:
		_synergy_beam.visible = false
		return

	_synergy_beam.global_position = (a + b) * 0.5
	_synergy_beam.scale = Vector3(1.0, dist, 1.0)
	_synergy_beam.basis = Basis.looking_at(diff.normalized(), Vector3.UP) * Basis(Vector3.RIGHT, PI * 0.5)
