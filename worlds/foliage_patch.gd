@tool
class_name FoliagePatch
extends Node3D

const WORLD_BOUNDS := Vector2(63.0, 43.4)
const FOLIAGE_SHADER_PATH := "res://worlds/shaders/foliage_sway.gdshader"

@export_enum("grass", "flowers", "rice") var foliage_kind: String = "grass":
	set(value):
		foliage_kind = value
		if is_inside_tree():
			_rebuild()

@export_range(1, 10) var level_number: int = 1:
	set(value):
		level_number = clampi(value, 1, 10)
		if is_inside_tree():
			_rebuild()

@export var patch_count: int = 240:
	set(value):
		patch_count = maxi(0, value)
		if is_inside_tree():
			_rebuild()

@export var paddy_rect: Rect2 = Rect2():
	set(value):
		paddy_rect = value
		if is_inside_tree():
			_rebuild()

var _mmi: MultiMeshInstance3D


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	if _mmi != null and is_instance_valid(_mmi):
		remove_child(_mmi)
		_mmi.queue_free()
		_mmi = null

	var rng := RandomNumberGenerator.new()
	var kind_salt := 17 if foliage_kind == "grass" else (53 if foliage_kind == "flowers" else 97)
	rng.seed = level_number * 997 + kind_salt + int(paddy_rect.position.x * 13.0 + paddy_rect.position.y * 7.0)

	var xforms: Array[Transform3D] = []
	var cols: Array[Color] = []
	var mesh: ArrayMesh
	var shader_mat: ShaderMaterial

	match foliage_kind:
		"rice":
			if paddy_rect.size.x <= 0.1 or paddy_rect.size.y <= 0.1:
				return
			var c_cnt: int = maxi(5, int(paddy_rect.size.x / 0.95))
			var r_cnt: int = maxi(3, int(paddy_rect.size.y / 0.95))
			for ix in c_cnt:
				for iz in r_cnt:
					var fx: float = float(ix) / maxf(1.0, float(c_cnt - 1))
					var fz: float = float(iz) / maxf(1.0, float(r_cnt - 1))
					var px: float = lerpf(paddy_rect.position.x + 0.55, paddy_rect.end.x - 0.55, fx) + rng.randf_range(-0.14, 0.14)
					var pz: float = lerpf(paddy_rect.position.y + 0.55, paddy_rect.end.y - 0.55, fz) + rng.randf_range(-0.14, 0.14)
					var sc: float = rng.randf_range(0.88, 1.18)
					var rice_basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(sc, sc * rng.randf_range(0.9, 1.15), sc))
					xforms.append(Transform3D(rice_basis, Vector3(px, 0.05, pz)))
					var rc := Color("#a3e635") if (ix + iz) % 3 == 0 else (Color("#eab308") if (ix + iz) % 3 == 1 else Color("#84cc16"))
					cols.append(rc)
			mesh = _build_grass_tuft_mesh(0.62, 0.16)
			shader_mat = _make_foliage_mat(0.08, 2.0, 0.62, 1.25)

		"flowers":
			var cfg := LevelData.get_raw_level(level_number) if Engine.is_editor_hint() else LevelData.get_level(level_number)
			var cnt_f := patch_count if Engine.is_editor_hint() else int(round(float(patch_count) * 1.65))
			var pts := _sample_open_points(cfg, rng, cnt_f, 0.80)
			var f_pal := [Color("#f43f5e"), Color("#facc15"), Color("#ec4899"), Color("#fff7ed"), Color("#fb923c"), Color("#c084fc")]
			for i in pts.size():
				var sc: float = rng.randf_range(0.95, 1.38)
				var b := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(sc, sc, sc))
				xforms.append(Transform3D(b, pts[i]))
				cols.append(f_pal[i % f_pal.size()])
			mesh = _build_flower_mesh()
			shader_mat = _make_foliage_mat(0.055, 2.2, 0.38, 1.22)

		_:
			var cfg := LevelData.get_raw_level(level_number) if Engine.is_editor_hint() else LevelData.get_level(level_number)
			var cnt_g := patch_count if Engine.is_editor_hint() else int(round(float(patch_count) * 1.65))
			var pts := _sample_open_points(cfg, rng, cnt_g, 0.55)
			var g_pal := [Color("#2d7a36"), Color("#3e9940"), Color("#256b32"), Color("#65b844")]
			for i in pts.size():
				var sc: float = rng.randf_range(0.85, 1.35)
				var b := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(sc, sc * rng.randf_range(0.85, 1.2), sc))
				xforms.append(Transform3D(b, pts[i]))
				cols.append(g_pal[i % g_pal.size()])
			mesh = _build_grass_tuft_mesh(0.42, 0.14)
			shader_mat = _make_foliage_mat(0.065, 1.9, 0.42, 1.26)

	if xforms.is_empty():
		return

	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
		mm.set_instance_color(i, cols[i])

	_mmi = MultiMeshInstance3D.new()
	_mmi.name = "_Instances"
	_mmi.multimesh = mm
	_mmi.material_override = shader_mat
	# Intentionally leave owner = null so this runtime MultiMesh is never serialized into .tscn
	add_child(_mmi)


func _sample_open_points(cfg: Dictionary, rng: RandomNumberGenerator, target: int, pad: float) -> Array[Vector3]:
	var pts: Array[Vector3] = []
	var bounds: Vector2 = LevelData.BASE_WORLD_BOUNDS if Engine.is_editor_hint() else LevelData.WORLD_BOUNDS
	var half_x: float = bounds.x * 0.5 - 1.2
	var half_z: float = bounds.y * 0.5 - 1.2
	var max_attempts: int = target * 3
	for _a in max_attempts:
		if pts.size() >= target:
			break
		var p := Vector3(rng.randf_range(-half_x, half_x), 0.0, rng.randf_range(-half_z, half_z))
		if _is_open_grass_point(p, cfg, pad):
			pts.append(p)
	return pts


func _is_open_grass_point(p: Vector3, cfg: Dictionary, pad: float) -> bool:
	var pt := Vector2(p.x, p.z)
	for wr in cfg.get("walkways", []):
		if (wr as Rect2).grow(pad).has_point(pt):
			return false
	for wv in cfg.get("water_visuals", []):
		if (wv as Rect2).grow(pad + 0.4).has_point(pt):
			return false
	for sr in cfg.get("sand_zones", []):
		if (sr as Rect2).grow(pad * 0.5).has_point(pt):
			return false
	for pr in cfg.get("paddy_zones", []):
		if (pr as Rect2).grow(pad).has_point(pt):
			return false
	for b in cfg.get("buildings", []):
		var bpos: Vector3 = b["pos"]
		var bsz: Vector3 = b["size"]
		var brect := Rect2(bpos.x - bsz.x * 0.5, bpos.z - bsz.z * 0.5, bsz.x, bsz.z).grow(pad + 0.7)
		if brect.has_point(pt):
			return false
	if cfg.get("has_fountain", false):
		var fo: Vector3 = cfg.get("fountain_pos", Vector3.ZERO)
		var f_rad: float = 6.0 if Engine.is_editor_hint() else (6.0 * LevelData.MAP_SCALE)
		if Vector2(p.x - fo.x, p.z - fo.z).length() < f_rad:
			return false
	for sp in cfg.get("spots", []):
		var spos: Vector3 = sp["pos"]
		if Vector2(p.x - spos.x, p.z - spos.z).length() < 1.65:
			return false
	return true


func _build_grass_tuft_mesh(height: float, half_w: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for a in [0.0, PI / 3.0, 2.0 * PI / 3.0]:
		var dx: float = cos(a) * half_w
		var dz: float = sin(a) * half_w
		var tip_x: float = cos(a + 0.35) * half_w * 0.45
		var tip_z: float = sin(a + 0.35) * half_w * 0.45
		st.set_normal(Vector3.UP)
		st.set_color(Color.WHITE)
		st.add_vertex(Vector3(-dx, 0.0, -dz))
		st.set_color(Color.WHITE)
		st.add_vertex(Vector3(dx, 0.0, dz))
		st.set_color(Color.WHITE)
		st.add_vertex(Vector3(tip_x, height, tip_z))
	return st.commit()


func _build_flower_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stem_c := Color("#2e8b47")
	for a in [0.0, PI * 0.5]:
		var dx: float = cos(a) * 0.025
		var dz: float = sin(a) * 0.025
		st.set_normal(Vector3.UP)
		st.set_color(stem_c)
		st.add_vertex(Vector3(-dx, 0.0, -dz))
		st.set_color(stem_c)
		st.add_vertex(Vector3(dx, 0.0, dz))
		st.set_color(stem_c)
		st.add_vertex(Vector3(0.0, 0.28, 0.0))
	var petal_y := 0.34
	for pi in 5:
		var a0: float = float(pi) * TAU / 5.0
		var a1: float = a0 + 0.68
		var r := 0.22
		st.set_normal(Vector3.UP)
		st.set_color(Color.WHITE)
		st.add_vertex(Vector3(0.0, petal_y - 0.02, 0.0))
		st.set_color(Color.WHITE)
		st.add_vertex(Vector3(cos(a0) * r, petal_y + 0.05, sin(a0) * r))
		st.set_color(Color.WHITE)
		st.add_vertex(Vector3(cos(a1) * r, petal_y + 0.05, sin(a1) * r))
	return st.commit()


func _make_foliage_mat(sway_str: float, sway_spd: float, sway_h: float, tip_b: float) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = load(FOLIAGE_SHADER_PATH)
	sm.set_shader_parameter("sway_strength", sway_str)
	sm.set_shader_parameter("sway_speed", sway_spd)
	sm.set_shader_parameter("sway_height", sway_h)
	sm.set_shader_parameter("tip_brightness", tip_b)
	return sm
