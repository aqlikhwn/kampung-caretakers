class_name WorldBuilder
extends RefCounted

const WORLD_BOUNDS := Vector2(45.0, 31.0)
const GROUND_SHADER_PATH := "res://worlds/shaders/ground.gdshader"
const WATER_SHADER_PATH := "res://worlds/shaders/water.gdshader"
const FOLIAGE_PATCH_SCRIPT_PATH := "res://worlds/foliage_patch.gd"
const PLAYER_SCENE_PATH := "res://player/player.tscn"
const SPAWNER_SCRIPT_PATH := "res://tasks/task_spawner.gd"

var _mat_cache: Dictionary = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func build_level_scene(level_num: int, world_script: Script) -> Node3D:
	_mat_cache.clear()
	_rng.seed = level_num * 997 + 41

	var cfg: Dictionary = LevelData.get_level(level_num)
	var root := Node3D.new()
	root.name = "KampungWorld"
	root.set_script(world_script)
	root.set("level_number", level_num)

	# 1. Environment & Lighting
	var env_group := _make_group(root, "Environment")
	_build_environment(env_group, cfg)

	# 2. Distant Horizon & Clouds
	var horizon_group := _make_group(root, "DistantHorizon")
	_build_distant_horizon(horizon_group)

	# 3. Ground, Walkways, Sand, Paddy, Swaying Grass, Wildflowers & Rocks
	var ground_group := _make_group(root, "Ground")
	var colliders := StaticBody3D.new()
	colliders.name = "Colliders"
	_build_ground(ground_group, colliders, cfg)

	# 4. Water, Riverbanks, Bridges & Sampan
	var water_group := _make_group(root, "Water")
	_build_water_and_bridges(water_group, colliders, cfg)

	# 5. Plaza, Fountain, Benches, Welcome Arch & Border Hedges
	var plaza_group := _make_group(root, "Plaza")
	_build_plaza_and_borders(plaza_group, colliders, cfg)

	# 6. Detailed Kampung Buildings
	var buildings_group := _make_group(root, "Buildings")
	_build_all_buildings(buildings_group, colliders, cfg)

	# 7. Trees, Coconut Palms & Twilight Fireflies
	var trees_group := _make_group(root, "Trees")
	_build_trees_and_palms(trees_group, cfg)

	# 8. Kampung Pelita / Streetlamps
	var lamps_group := _make_group(root, "Lamps")
	_build_lamps(lamps_group, cfg)

	# 9. Colliders (placed cleanly as its own top-level node)
	root.add_child(colliders)

	# 10. Co-op Synergy Beam
	_build_synergy_beam(root)

	# 11. Players
	var players_group := _make_group(root, "Players")
	_build_players(players_group, cfg)

	# 12. Gameplay Containers & Spawner
	var gameplay_group := _make_group(root, "Gameplay")
	var tasks_c := Node3D.new()
	tasks_c.name = "TasksContainer"
	gameplay_group.add_child(tasks_c)
	var fb_c := Node3D.new()
	fb_c.name = "FeedbackContainer"
	gameplay_group.add_child(fb_c)
	var spawner := Node.new()
	spawner.name = "TaskSpawner"
	spawner.set_script(load(SPAWNER_SCRIPT_PATH))
	gameplay_group.add_child(spawner)

	# Set owner recursively so PackedScene saves every single node visibly in the scene tree
	_set_owners_recursive(root, root)
	return root


func _set_owners_recursive(node: Node, owner_root: Node) -> void:
	for child in node.get_children():
		child.owner = owner_root
		# Do not overwrite internal child owners of instanced PackedScenes (like Player1/Player2)
		if child.scene_file_path.is_empty():
			_set_owners_recursive(child, owner_root)


func _make_group(parent: Node, group_name: String) -> Node3D:
	var g := Node3D.new()
	g.name = group_name
	parent.add_child(g)
	return g


# ------------------------------------------------------------------------------
# 1. ENVIRONMENT & LIGHTING
# ------------------------------------------------------------------------------
func _build_environment(parent: Node3D, cfg: Dictionary) -> void:
	var pal: Dictionary = LevelData.get_mood_palette(str(cfg.get("mood", "morning")))

	var world_env := WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	var env := Environment.new()
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = pal["sky_top"]
	sky_mat.sky_horizon_color = pal["sky_horizon"]
	sky_mat.ground_bottom_color = Color("#1e293b")
	sky_mat.ground_horizon_color = pal["ground_horizon"]
	sky_mat.sky_curve = 0.22
	sky_mat.ground_curve = 0.08
	sky_mat.sun_angle_max = 18.0
	sky_mat.sun_curve = 0.14
	sky.sky_material = sky_mat

	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = float(pal["ambient"])
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = float(pal.get("exposure", 0.94))
	env.glow_enabled = true
	env.glow_intensity = 0.28
	env.glow_bloom = 0.08
	env.glow_hdr_threshold = 1.02
	env.ssao_enabled = true
	env.ssao_radius = 0.9
	env.ssao_intensity = 1.25
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_density = float(pal.get("fog_density", 0.0032))
	env.fog_light_color = pal.get("fog_color", pal["sky_horizon"])
	world_env.environment = env
	parent.add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.name = "SunLight"
	sun.light_color = pal["sun_color"]
	sun.light_energy = float(pal["sun_energy"])
	sun.rotation_degrees = pal["sun_rot"]
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.shadow_blur = 1.8
	sun.shadow_bias = 0.03
	sun.shadow_normal_bias = 1.2
	sun.directional_shadow_max_distance = 85.0
	parent.add_child(sun)

	var fill := DirectionalLight3D.new()
	fill.name = "FillLight"
	fill.light_color = pal.get("fill_color", Color("#b8e1ff"))
	fill.light_energy = float(pal.get("fill_energy", 0.24))
	fill.rotation_degrees = Vector3(-30.0, 145.0, 0.0)
	fill.shadow_enabled = false
	parent.add_child(fill)


# ------------------------------------------------------------------------------
# 2. DISTANT HORIZON & CLOUDS
# ------------------------------------------------------------------------------
func _build_distant_horizon(parent: Node3D) -> void:
	var outer_meadow := MeshInstance3D.new()
	outer_meadow.name = "OuterMeadow"
	var om_mesh := BoxMesh.new()
	om_mesh.size = Vector3(160.0, 0.25, 130.0)
	outer_meadow.mesh = om_mesh
	outer_meadow.material_override = _make_ground_shader_mat(Color("#2d6338"), Color("#3e7c44"), Color("#56964e"), 0.08, 0.22, 0.96)
	outer_meadow.position = Vector3(0.0, -0.38, -10.0)
	parent.add_child(outer_meadow)

	var hills_group := _make_group(parent, "Hills")
	var hills := [
		{"pos": Vector3(-42.0, -1.5, -31.0), "scale": Vector3(20.0, 8.2, 12.0), "col": Color("#2b674b")},
		{"pos": Vector3(-16.0, -2.0, -35.0), "scale": Vector3(24.0, 10.6, 13.0), "col": Color("#1f513b")},
		{"pos": Vector3(12.0, -1.8, -34.0), "scale": Vector3(22.0, 9.8, 13.0), "col": Color("#2b674b")},
		{"pos": Vector3(40.0, -1.4, -30.0), "scale": Vector3(20.0, 8.0, 12.0), "col": Color("#387d5a")},
		{"pos": Vector3(-38.0, -2.0, -6.0), "scale": Vector3(12.0, 6.8, 22.0), "col": Color("#2d6b4e")},
		{"pos": Vector3(38.0, -2.0, -6.0), "scale": Vector3(12.0, 6.8, 22.0), "col": Color("#2d6b4e")},
		{"pos": Vector3(0.0, -2.6, -46.0), "scale": Vector3(42.0, 14.5, 16.0), "col": Color("#38665a")},
	]
	for i in hills.size():
		var h: Dictionary = hills[i]
		var mound := _make_sphere(1.0, h["col"], false, 0.94)
		mound.name = "Hill_%d" % (i + 1)
		mound.scale = h["scale"]
		mound.position = h["pos"]
		hills_group.add_child(mound)

	var clouds_group := _make_group(parent, "Clouds")
	var cloud_coords := [
		Vector3(-34.0, 15.8, -24.0),
		Vector3(-16.0, 17.2, -27.0),
		Vector3(4.0, 15.2, -22.0),
		Vector3(24.0, 16.8, -26.0),
		Vector3(-26.0, 16.2, -12.0),
		Vector3(16.0, 17.5, -14.0),
		Vector3(38.0, 16.0, -20.0),
	]
	var cloud_mat := _make_mat(Color("#f8fafc"), true, 0.92, 0.0, 0.08)
	for ci in cloud_coords.size():
		var cl := Node3D.new()
		cl.name = "Cloud_%d" % (ci + 1)
		cl.position = cloud_coords[ci]
		var puffs := [
			{"off": Vector3(-1.4, -0.05, 0.0), "r": 1.15},
			{"off": Vector3(0.0, 0.42, 0.0), "r": 1.48},
			{"off": Vector3(1.45, -0.08, 0.1), "r": 1.18},
			{"off": Vector3(0.55, 0.22, -0.55), "r": 1.05},
			{"off": Vector3(-0.65, 0.16, 0.45), "r": 0.95},
		]
		for pi in puffs.size():
			var puff := MeshInstance3D.new()
			puff.name = "Puff_%d" % (pi + 1)
			var sm := SphereMesh.new()
			sm.radius = float(puffs[pi]["r"])
			sm.height = float(puffs[pi]["r"]) * 1.55
			sm.radial_segments = 16
			sm.rings = 10
			puff.mesh = sm
			puff.material_override = cloud_mat
			puff.position = puffs[pi]["off"]
			cl.add_child(puff)
		clouds_group.add_child(cl)


# ------------------------------------------------------------------------------
# 3. GROUND, WALKWAYS, SAND, PADDY, GRASS TUFTS, WILDFLOWERS & ROCKS
# ------------------------------------------------------------------------------
func _build_ground(parent: Node3D, colliders: StaticBody3D, cfg: Dictionary) -> void:
	# Painterly lush kampung lawn
	var lawn := MeshInstance3D.new()
	lawn.name = "Lawn"
	var lmesh := BoxMesh.new()
	lmesh.size = Vector3(WORLD_BOUNDS.x + 4.0, 0.4, WORLD_BOUNDS.y + 4.0)
	lawn.mesh = lmesh
	lawn.material_override = _make_ground_shader_mat(Color("#3a7c3f"), Color("#4d9748"), Color("#6eb554"), 0.17, 0.34, 0.94)
	lawn.position = Vector3(0.0, -0.2, 0.0)
	parent.add_child(lawn)

	# Sandy beach zones
	var sand_zones: Array = cfg.get("sand_zones", [])
	if not sand_zones.is_empty():
		var sand_group := _make_group(parent, "SandZones")
		var sand_mat := _make_ground_shader_mat(Color("#e8ca82"), Color("#f5dc9c"), Color("#fff0c4"), 0.22, 0.28, 0.92)
		for si in sand_zones.size():
			var sr: Rect2 = sand_zones[si]
			var sand := MeshInstance3D.new()
			sand.name = "SandZone_%d" % (si + 1)
			var sm := BoxMesh.new()
			sm.size = Vector3(sr.size.x, 0.05, sr.size.y)
			sand.mesh = sm
			sand.material_override = sand_mat
			sand.position = Vector3(sr.position.x + sr.size.x * 0.5, 0.015, sr.position.y + sr.size.y * 0.5)
			sand_group.add_child(sand)

	# Cobblestone / village earth walkways with carved stone curbs
	var walkways_group := _make_group(parent, "Walkways")
	var path_mat := _make_ground_shader_mat(Color("#c4baa8"), Color("#d6ccba"), Color("#b5a48e"), 0.52, 0.38, 0.90)
	var curb_mat := _make_mat(Color("#8c8376"), false, 0.88)
	var walkways: Array = cfg.get("walkways", [])
	for wi in walkways.size():
		var wr: Rect2 = walkways[wi]
		var wnode := _make_group(walkways_group, "Walkway_%d" % (wi + 1))
		var cx: float = wr.position.x + wr.size.x * 0.5
		var cz: float = wr.position.y + wr.size.y * 0.5
		var curb := MeshInstance3D.new()
		curb.name = "Curb"
		var cm := BoxMesh.new()
		cm.size = Vector3(wr.size.x + 0.34, 0.032, wr.size.y + 0.34)
		curb.mesh = cm
		curb.material_override = curb_mat
		curb.position = Vector3(cx, 0.011, cz)
		wnode.add_child(curb)

		var path := MeshInstance3D.new()
		path.name = "Surface"
		var pm := BoxMesh.new()
		pm.size = Vector3(wr.size.x, 0.042, wr.size.y)
		path.mesh = pm
		path.material_override = path_mat
		path.position = Vector3(cx, 0.019, cz)
		wnode.add_child(path)

	# Paddy terraces with swaying rice shoots (via FoliagePatch)
	var paddy_zones: Array = cfg.get("paddy_zones", [])
	if not paddy_zones.is_empty():
		var paddy_group := _make_group(parent, "PaddyZones")
		for pi in paddy_zones.size():
			_build_paddy_zone(paddy_group, colliders, paddy_zones[pi], pi + 1, int(cfg.get("level", 1)))

	# Wind-swaying grass tufts & colorful tropical wildflowers (via FoliagePatch)
	_build_ground_foliage(parent, cfg)

	# Smooth decorative river boulders & garden stones
	_build_decorative_rocks(parent, cfg)


func _build_paddy_zone(parent: Node3D, colliders: StaticBody3D, pr: Rect2, idx: int, level_num: int) -> void:
	var pnode := _make_group(parent, "PaddyZone_%d" % idx)
	var cx: float = pr.position.x + pr.size.x * 0.5
	var cz: float = pr.position.y + pr.size.y * 0.5

	# Irrigated paddy water-mud bed
	var bed := MeshInstance3D.new()
	bed.name = "TerraceBed"
	var bm := BoxMesh.new()
	bm.size = Vector3(pr.size.x, 0.07, pr.size.y)
	bed.mesh = bm
	bed.material_override = _make_ground_shader_mat(Color("#365314"), Color("#4d7c0f"), Color("#65a30d"), 0.35, 0.25, 0.45)
	bed.position = Vector3(cx, 0.025, cz)
	pnode.add_child(bed)

	# Wooden bund frame (all 4 edges)
	var bund_col := Color("#7c4a1d")
	var bund_t := _make_box(Vector3(pr.size.x + 0.1, 0.26, 0.26), bund_col, false, 0.88)
	bund_t.name = "BundNorth"
	bund_t.position = Vector3(cx, 0.13, pr.position.y + 0.12)
	pnode.add_child(bund_t)
	var bund_b := _make_box(Vector3(pr.size.x + 0.1, 0.26, 0.26), bund_col, false, 0.88)
	bund_b.name = "BundSouth"
	bund_b.position = Vector3(cx, 0.13, pr.end.y - 0.12)
	pnode.add_child(bund_b)
	var bund_l := _make_box(Vector3(0.26, 0.26, pr.size.y), bund_col, false, 0.88)
	bund_l.name = "BundWest"
	bund_l.position = Vector3(pr.position.x + 0.12, 0.13, cz)
	pnode.add_child(bund_l)
	var bund_r := _make_box(Vector3(0.26, 0.26, pr.size.y), bund_col, false, 0.88)
	bund_r.name = "BundEast"
	bund_r.position = Vector3(pr.end.x - 0.12, 0.13, cz)
	pnode.add_child(bund_r)

	# Swaying rice stalks via FoliagePatch (avoids MultiMesh .tscn reload errors)
	var rice := Node3D.new()
	rice.name = "RiceStalks"
	rice.set_script(load(FOLIAGE_PATCH_SCRIPT_PATH))
	rice.set("foliage_kind", "rice")
	rice.set("level_number", level_num)
	rice.set("paddy_rect", pr)
	pnode.add_child(rice)

	_add_box_collider(colliders, "Paddy_%d" % idx, Vector3(cx, 0.8, cz), Vector3(pr.size.x, 1.8, pr.size.y))


func _build_ground_foliage(parent: Node3D, cfg: Dictionary) -> void:
	var lv: int = int(cfg.get("level", 1))
	var patch_script: Script = load(FOLIAGE_PATCH_SCRIPT_PATH)

	var grass := Node3D.new()
	grass.name = "GrassTufts"
	grass.set_script(patch_script)
	grass.set("foliage_kind", "grass")
	grass.set("level_number", lv)
	grass.set("patch_count", 260)
	parent.add_child(grass)

	var flowers := Node3D.new()
	flowers.name = "Wildflowers"
	flowers.set_script(patch_script)
	flowers.set("foliage_kind", "flowers")
	flowers.set("level_number", lv)
	flowers.set("patch_count", 96)
	parent.add_child(flowers)


func _build_decorative_rocks(parent: Node3D, cfg: Dictionary) -> void:
	var rocks_group := _make_group(parent, "Rocks")
	var rock_cols := [Color("#78716c"), Color("#8c857e"), Color("#64748b")]
	var rock_idx := 0

	# Place natural stone clusters near trees and water banks
	for tpos in cfg.get("trees", []):
		if _rng.randf() > 0.65:
			continue
		rock_idx += 1
		var cluster := _make_group(rocks_group, "RockCluster_%d" % rock_idx)
		var off := Vector3(_rng.randf_range(-1.3, 1.3), 0.0, _rng.randf_range(-1.3, 1.3))
		if off.length() < 0.7:
			off = Vector3(0.95, 0.0, 0.65)
		cluster.position = tpos + off
		for ri in 2:
			var r := _rng.randf_range(0.18, 0.34) if ri == 0 else _rng.randf_range(0.12, 0.22)
			var rock := _make_sphere(r, rock_cols[(rock_idx + ri) % rock_cols.size()], false, 0.90)
			rock.name = "Rock_%d" % (ri + 1)
			rock.scale = Vector3(1.25, 0.62, 0.98)
			rock.rotation_degrees.y = _rng.randf_range(0.0, 180.0)
			rock.position = Vector3(float(ri) * 0.28, r * 0.36, float(ri) * 0.16)
			cluster.add_child(rock)


# ------------------------------------------------------------------------------
# 4. WATER, RIVERBANKS, BRIDGES & SAMPAN
# ------------------------------------------------------------------------------
func _build_water_and_bridges(parent: Node3D, colliders: StaticBody3D, cfg: Dictionary) -> void:
	var water_vis: Array = cfg.get("water_visuals", [])
	var water_mat := _make_water_shader_mat()

	if not water_vis.is_empty():
		var bands_group := _make_group(parent, "WaterBands")
		for wi in water_vis.size():
			var wv: Rect2 = water_vis[wi]
			var wnode := _make_group(bands_group, "WaterBand_%d" % (wi + 1))
			var cx: float = wv.position.x + wv.size.x * 0.5
			var cz: float = wv.position.y + wv.size.y * 0.5

			# Dark riverbed floor underneath
			var bed := _make_box(Vector3(wv.size.x, 0.04, wv.size.y), Color("#0c4a6e"), false, 0.85)
			bed.name = "Riverbed"
			bed.position = Vector3(cx, -0.02, cz)
			wnode.add_child(bed)

			# Animated shader water plane
			var surf := MeshInstance3D.new()
			surf.name = "WaterSurface"
			var pm := PlaneMesh.new()
			pm.size = Vector2(wv.size.x, wv.size.y)
			pm.subdivide_width = clampi(int(wv.size.x * 1.5), 4, 24)
			pm.subdivide_depth = clampi(int(wv.size.y * 1.5), 4, 24)
			surf.mesh = pm
			surf.material_override = water_mat
			surf.position = Vector3(cx, 0.045, cz)
			wnode.add_child(surf)

			# Stone banks + mossy riverbank pebbles
			var bank_col := Color("#9c9286")
			if wv.size.x < wv.size.y and wv.size.x < 8.5:
				for sx in [-1.0, 1.0]:
					var bank := _make_box(Vector3(0.36, 0.16, wv.size.y), bank_col, false, 0.88)
					bank.name = "Bank_%s" % ("East" if sx > 0.0 else "West")
					bank.position = Vector3(cx + sx * (wv.size.x * 0.5 + 0.16), 0.06, cz)
					wnode.add_child(bank)
			elif wv.size.y < wv.size.x and wv.size.y < 8.5:
				for sz in [-1.0, 1.0]:
					var bank := _make_box(Vector3(wv.size.x, 0.16, 0.36), bank_col, false, 0.88)
					bank.name = "Bank_%s" % ("South" if sz > 0.0 else "North")
					bank.position = Vector3(cx, 0.06, cz + sz * (wv.size.y * 0.5 + 0.16))
					wnode.add_child(bank)

	var water_cols: Array = cfg.get("water_colliders", [])
	for ci in water_cols.size():
		var wc: Rect2 = water_cols[ci]
		var wpos := Vector3(wc.position.x + wc.size.x * 0.5, 0.8, wc.position.y + wc.size.y * 0.5)
		_add_box_collider(colliders, "Water_%d" % (ci + 1), wpos, Vector3(wc.size.x, 2.0, wc.size.y))

	# Wooden bridges / coastal jetties
	var bridges: Array = cfg.get("bridges", [])
	if not bridges.is_empty():
		var bridges_group := _make_group(parent, "Bridges")
		for bi in bridges.size():
			_build_wooden_bridge(bridges_group, bridges[bi], bi + 1)

	# Coastal sampan boat (on maps with sandy beach)
	var sand_zones: Array = cfg.get("sand_zones", [])
	if not sand_zones.is_empty():
		_build_sampan(parent, Vector3(17.5, 0.10, -6.5))


func _build_wooden_bridge(parent: Node3D, br: Rect2, idx: int) -> void:
	var bnode := _make_group(parent, "Bridge_%d" % idx)
	var cx: float = br.position.x + br.size.x * 0.5
	var cz: float = br.position.y + br.size.y * 0.5

	var deck := _make_box(Vector3(br.size.x, 0.10, br.size.y), Color("#92400e"), false, 0.86)
	deck.name = "Deck"
	deck.position = Vector3(cx, 0.055, cz)
	bnode.add_child(deck)

	var span_x: bool = br.size.x >= br.size.y
	var count: int = maxi(3, int((br.size.x if span_x else br.size.y) / 0.55))
	var planks_group := _make_group(bnode, "Planks")
	for i in count:
		var t: float = (float(i) + 0.5) / float(count)
		var plank_col := Color("#c26d1f") if i % 2 == 0 else Color("#b45d18")
		if span_x:
			var px: float = lerpf(br.position.x + 0.15, br.end.x - 0.15, t)
			var plank := _make_box(Vector3(0.42, 0.04, br.size.y - 0.14), plank_col, false, 0.84)
			plank.name = "Plank_%d" % (i + 1)
			plank.position = Vector3(px, 0.115, cz)
			planks_group.add_child(plank)
		else:
			var pz: float = lerpf(br.position.y + 0.15, br.end.y - 0.15, t)
			var plank := _make_box(Vector3(br.size.x - 0.14, 0.04, 0.42), plank_col, false, 0.84)
			plank.name = "Plank_%d" % (i + 1)
			plank.position = Vector3(cx, 0.115, pz)
			planks_group.add_child(plank)

	var rails_group := _make_group(bnode, "Railings")
	if span_x:
		for sz in [-1.0, 1.0]:
			var side_name := "South" if sz > 0.0 else "North"
			var z_pos: float = cz + sz * (br.size.y * 0.5 - 0.12)
			for ry in [0.32, 0.58]:
				var rail := _make_box(Vector3(br.size.x, 0.09, 0.11), Color("#78350f"), false, 0.86)
				rail.name = "Rail_%s_%d" % [side_name, int(ry * 10)]
				rail.position = Vector3(cx, ry, z_pos)
				rails_group.add_child(rail)
			var post_xs := [br.position.x + 0.26, cx, br.end.x - 0.26]
			for pi in post_xs.size():
				var post := _make_box(Vector3(0.18, 0.72, 0.18), Color("#451a03"), false, 0.88)
				post.name = "Post_%s_%d" % [side_name, pi + 1]
				post.position = Vector3(post_xs[pi], 0.36, z_pos)
				rails_group.add_child(post)
				var cap := _make_box(Vector3(0.24, 0.08, 0.24), Color("#b45309"), false, 0.82)
				cap.name = "Cap_%s_%d" % [side_name, pi + 1]
				cap.position = Vector3(post_xs[pi], 0.75, z_pos)
				rails_group.add_child(cap)
	else:
		for sx in [-1.0, 1.0]:
			var side_name := "East" if sx > 0.0 else "West"
			var x_pos: float = cx + sx * (br.size.x * 0.5 - 0.12)
			for ry in [0.32, 0.58]:
				var rail := _make_box(Vector3(0.11, 0.09, br.size.y), Color("#78350f"), false, 0.86)
				rail.name = "Rail_%s_%d" % [side_name, int(ry * 10)]
				rail.position = Vector3(x_pos, ry, cz)
				rails_group.add_child(rail)
			var post_zs := [br.position.y + 0.26, cz, br.end.y - 0.26]
			for pi in post_zs.size():
				var post := _make_box(Vector3(0.18, 0.72, 0.18), Color("#451a03"), false, 0.88)
				post.name = "Post_%s_%d" % [side_name, pi + 1]
				post.position = Vector3(x_pos, 0.36, post_zs[pi])
				rails_group.add_child(post)
				var cap := _make_box(Vector3(0.24, 0.08, 0.24), Color("#b45309"), false, 0.82)
				cap.name = "Cap_%s_%d" % [side_name, pi + 1]
				cap.position = Vector3(x_pos, 0.75, post_zs[pi])
				rails_group.add_child(cap)


func _build_sampan(parent: Node3D, pos: Vector3) -> void:
	var sampan := _make_group(parent, "Sampan")
	sampan.position = pos
	sampan.rotation_degrees.y = 18.0

	var hull := _make_box(Vector3(1.45, 0.40, 3.1), Color("#78350f"), false, 0.82)
	hull.name = "Hull"
	sampan.add_child(hull)
	for sz in [-1.0, 1.0]:
		var prow := _make_cylinder(0.18, 0.68, 0.95, Color("#92400e"), false, 0.82)
		prow.name = "Bow" if sz > 0.0 else "Stern"
		prow.rotation_degrees.x = 76.0 * sz
		prow.position = Vector3(0.0, 0.16, sz * 1.72)
		sampan.add_child(prow)
	var trim := _make_box(Vector3(1.56, 0.12, 3.22), Color("#f59e0b"), false, 0.62)
	trim.name = "Trim"
	trim.position = Vector3(0.0, 0.22, 0.0)
	sampan.add_child(trim)
	for bz in [-0.75, 0.65]:
		var seat := _make_box(Vector3(1.26, 0.08, 0.32), Color("#d97706"), false, 0.82)
		seat.name = "Seat_%d" % (1 if bz < 0.0 else 2)
		seat.position = Vector3(0.0, 0.24, bz)
		sampan.add_child(seat)
	var mast := _make_cylinder(0.055, 0.075, 1.95, Color("#fef3c7"), false, 0.80)
	mast.name = "Mast"
	mast.position = Vector3(0.0, 1.08, -0.1)
	sampan.add_child(mast)
	var lamp := _make_sphere(0.17, Color("#fde047"), true, 0.3, 0.0, 1.1)
	lamp.name = "Lantern"
	lamp.position = Vector3(0.0, 2.08, -0.1)
	sampan.add_child(lamp)


# ------------------------------------------------------------------------------
# 5. PLAZA, FOUNTAIN, BENCHES, WELCOME ARCH & BORDER HEDGES
# ------------------------------------------------------------------------------
func _build_plaza_and_borders(parent: Node3D, colliders: StaticBody3D, cfg: Dictionary) -> void:
	if cfg.get("has_fountain", false):
		var fo: Vector3 = cfg.get("fountain_pos", Vector3.ZERO)
		_build_fountain(parent, colliders, fo)
		var benches_group := _make_group(parent, "Benches")
		var bi := 0
		for sx in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				bi += 1
				_build_bench(benches_group, fo + Vector3(sx * 3.5, 0.0, sz * 3.5), fo, bi)

	# Border Hedges & Kampung Timber Fence Posts
	var hedges_group := _make_group(parent, "BorderHedges")
	var half_x: float = WORLD_BOUNDS.x * 0.5
	var half_z: float = WORLD_BOUNDS.y * 0.5
	var hedges := [
		{"name": "Hedge_North", "pos": Vector3(0.0, 0.62, -half_z), "size": Vector3(WORLD_BOUNDS.x + 1.0, 1.24, 1.05)},
		{"name": "Hedge_South", "pos": Vector3(0.0, 0.62, half_z), "size": Vector3(WORLD_BOUNDS.x + 1.0, 1.24, 1.05)},
		{"name": "Hedge_West", "pos": Vector3(-half_x, 0.62, 0.0), "size": Vector3(1.05, 1.24, WORLD_BOUNDS.y + 1.0)},
		{"name": "Hedge_East", "pos": Vector3(half_x, 0.62, 0.0), "size": Vector3(1.05, 1.24, WORLD_BOUNDS.y + 1.0)},
	]
	for h in hedges:
		var hnode := _make_group(hedges_group, h["name"])
		var hpos: Vector3 = h["pos"]
		var hsz: Vector3 = h["size"]
		var hedge_base := _make_box(hsz, Color("#166534"), false, 0.90)
		hedge_base.name = "Base"
		hedge_base.position = hpos
		hnode.add_child(hedge_base)
		var hedge_crown := _make_box(hsz * Vector3(0.99, 0.28, 0.84), Color("#2e9e4f"), false, 0.86)
		hedge_crown.name = "Crown"
		hedge_crown.position = hpos + Vector3(0.0, 0.60, 0.0)
		hnode.add_child(hedge_crown)
		# Timber fence accents along top
		var span_x: bool = hsz.x > hsz.z
		var span_len: float = hsz.x if span_x else hsz.z
		var post_count: int = int(span_len / 4.5)
		for pi in post_count:
			var t: float = (float(pi) + 0.5) / float(post_count)
			var post := _make_box(Vector3(0.24, 1.48, 0.24), Color("#78350f"), false, 0.86)
			post.name = "Post_%d" % (pi + 1)
			if span_x:
				post.position = Vector3(lerpf(-span_len * 0.48, span_len * 0.48, t), 0.74, hpos.z)
			else:
				post.position = Vector3(hpos.x, 0.74, lerpf(-span_len * 0.48, span_len * 0.48, t))
			hnode.add_child(post)
		_add_box_collider(colliders, h["name"], hpos, hsz + Vector3(0.0, 1.5, 0.0))

	# Traditional Malaysian Welcome Arch (Pintu Gerbang)
	if (cfg.get("water_visuals", []) as Array).is_empty():
		_build_welcome_arch(parent, Vector3(0.0, 0.0, -13.8), str(cfg.get("title", "KAMPUNG")))


func _build_fountain(parent: Node3D, colliders: StaticBody3D, origin: Vector3) -> void:
	var fnode := _make_group(parent, "Fountain")
	fnode.position = origin

	var outer := _make_cylinder(5.35, 5.55, 0.07, Color("#8c8376"), false, 0.88)
	outer.name = "PlazaBorder"
	outer.position = Vector3(0.0, 0.025, 0.0)
	fnode.add_child(outer)

	var inner := _make_cylinder(5.0, 5.1, 0.09, Color("#d4cab8"), false, 0.88)
	inner.name = "PlazaFloor"
	inner.position = Vector3(0.0, 0.04, 0.0)
	fnode.add_child(inner)

	var deco_ring := _make_cylinder(3.15, 3.22, 0.10, Color("#bfb29b"), false, 0.88)
	deco_ring.name = "InnerRing"
	deco_ring.position = Vector3(0.0, 0.045, 0.0)
	fnode.add_child(deco_ring)

	var basin := _make_cylinder(1.62, 1.78, 0.52, Color("#78716c"), false, 0.82)
	basin.name = "StoneBasin"
	basin.position = Vector3(0.0, 0.26, 0.0)
	fnode.add_child(basin)

	# Hollow carved stone rim so the sparkling fountain water pool shows clearly inside!
	var rim := MeshInstance3D.new()
	rim.name = "BasinRim"
	var rim_tm := TorusMesh.new()
	rim_tm.outer_radius = 1.74
	rim_tm.inner_radius = 1.44
	rim_tm.rings = 32
	rim.mesh = rim_tm
	rim.material_override = _make_mat(Color("#a8a29e"), false, 0.78)
	rim.position = Vector3(0.0, 0.56, 0.0)
	fnode.add_child(rim)

	var water := MeshInstance3D.new()
	water.name = "PoolWater"
	var wcm := CylinderMesh.new()
	wcm.top_radius = 1.48
	wcm.bottom_radius = 1.48
	wcm.height = 0.06
	wcm.radial_segments = 28
	water.mesh = wcm
	water.material_override = _make_water_shader_mat()
	water.position = Vector3(0.0, 0.54, 0.0)
	fnode.add_child(water)

	var tier1 := _make_cylinder(0.28, 0.42, 1.24, Color("#cbd5e1"), false, 0.72)
	tier1.name = "Pedestal"
	tier1.position = Vector3(0.0, 0.68, 0.0)
	fnode.add_child(tier1)

	var bowl := _make_cylinder(0.78, 0.42, 0.24, Color("#94a3b8"), false, 0.72)
	bowl.name = "UpperBowl"
	bowl.position = Vector3(0.0, 1.24, 0.0)
	fnode.add_child(bowl)

	var finial := _make_sphere(0.18, Color("#eab308"), false, 0.35, 0.45)
	finial.name = "Finial"
	finial.position = Vector3(0.0, 1.50, 0.0)
	fnode.add_child(finial)

	var ring := MeshInstance3D.new()
	ring.name = "RippleRing"
	var frm := TorusMesh.new()
	frm.outer_radius = 0.90
	frm.inner_radius = 0.82
	ring.mesh = frm
	var frm_mat := StandardMaterial3D.new()
	frm_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	frm_mat.albedo_color = Color(0.92, 0.98, 1.0, 0.70)
	frm_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring.material_override = frm_mat
	ring.position = Vector3(0.0, 0.62, 0.0)
	fnode.add_child(ring)

	var drops_group := _make_group(fnode, "Drops")
	for i in 8:
		var drop := _make_sphere(0.085, Color("#e0f2fe"), true, 0.25, 0.0, 0.55)
		drop.name = "Drop_%d" % (i + 1)
		drop.position = Vector3(cos(float(i) * TAU / 8.0) * 0.45, 1.4, sin(float(i) * TAU / 8.0) * 0.45)
		drops_group.add_child(drop)

	var f_col := CollisionShape3D.new()
	f_col.name = "Fountain"
	var f_cyl := CylinderShape3D.new()
	f_cyl.radius = 1.72
	f_cyl.height = 2.0
	f_col.shape = f_cyl
	f_col.position = origin + Vector3(0.0, 1.0, 0.0)
	colliders.add_child(f_col)


func _build_bench(parent: Node3D, pos: Vector3, face_target: Vector3, idx: int) -> void:
	var bench := _make_group(parent, "Bench_%d" % idx)
	bench.position = pos
	bench.rotation.y = atan2(face_target.x - pos.x, face_target.z - pos.z)

	for sz in [-0.14, 0.14]:
		var slat := _make_box(Vector3(1.42, 0.07, 0.20), Color("#b45309"), false, 0.82)
		slat.name = "SeatSlat_%d" % (1 if sz < 0.0 else 2)
		slat.position = Vector3(0.0, 0.40, sz)
		bench.add_child(slat)
	for by in [0.58, 0.74]:
		var back := _make_box(Vector3(1.42, 0.12, 0.06), Color("#92400e"), false, 0.82)
		back.name = "BackSlat_%d" % (1 if by < 0.65 else 2)
		back.position = Vector3(0.0, by, -0.22)
		bench.add_child(back)
	for lx in [-0.58, 0.58]:
		var leg := _make_box(Vector3(0.09, 0.42, 0.48), Color("#1e293b"), false, 0.55, 0.35)
		leg.name = "Leg_%s" % ("Left" if lx < 0.0 else "Right")
		leg.position = Vector3(lx, 0.21, 0.0)
		bench.add_child(leg)
		var arm := _make_box(Vector3(0.09, 0.06, 0.46), Color("#1e293b"), false, 0.55, 0.35)
		arm.name = "Arm_%s" % ("Left" if lx < 0.0 else "Right")
		arm.position = Vector3(lx, 0.56, -0.02)
		bench.add_child(arm)


func _build_welcome_arch(parent: Node3D, pos: Vector3, title_txt: String) -> void:
	var arch := _make_group(parent, "WelcomeArch")
	arch.position = pos
	for px in [-2.35, 2.35]:
		var side := "Left" if px < 0.0 else "Right"
		var base := _make_box(Vector3(0.82, 0.55, 0.82), Color("#cbd5e1"), false, 0.82)
		base.name = "PillarBase_%s" % side
		base.position = Vector3(px, 0.275, 0.0)
		arch.add_child(base)
		var pillar := _make_box(Vector3(0.56, 3.6, 0.56), Color("#f8fafc"), false, 0.78)
		pillar.name = "Pillar_%s" % side
		pillar.position = Vector3(px, 2.1, 0.0)
		arch.add_child(pillar)
		var trim := _make_box(Vector3(0.64, 0.22, 0.64), Color("#eab308"), false, 0.45, 0.35)
		trim.name = "PillarTrim_%s" % side
		trim.position = Vector3(px, 3.65, 0.0)
		arch.add_child(trim)
		var cap := _make_box(Vector3(0.82, 0.24, 0.82), Color("#0f766e"), false, 0.72)
		cap.name = "PillarCap_%s" % side
		cap.position = Vector3(px, 3.92, 0.0)
		arch.add_child(cap)
	var beam := _make_box(Vector3(5.6, 0.78, 0.66), Color("#0f766e"), false, 0.72)
	beam.name = "MainBeam"
	beam.position = Vector3(0.0, 3.65, 0.0)
	arch.add_child(beam)
	var gold_bar := _make_box(Vector3(5.68, 0.12, 0.72), Color("#eab308"), false, 0.40, 0.40)
	gold_bar.name = "GoldTrim"
	gold_bar.position = Vector3(0.0, 3.24, 0.0)
	arch.add_child(gold_bar)
	var roof_peak := MeshInstance3D.new()
	roof_peak.name = "ArchRoof"
	var pm := PrismMesh.new()
	pm.size = Vector3(6.1, 0.85, 1.15)
	roof_peak.mesh = pm
	roof_peak.material_override = _make_mat(Color("#7c2d12"), false, 0.76)
	roof_peak.position = Vector3(0.0, 4.42, 0.0)
	arch.add_child(roof_peak)

	var lbl := Label3D.new()
	lbl.name = "TitleLabel"
	lbl.text = title_txt.to_upper()
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.font_size = 40
	lbl.outline_size = 10
	lbl.pixel_size = 0.012
	lbl.modulate = Color("#fef08a")
	lbl.outline_modulate = Color("#064e3b")
	lbl.position = Vector3(0.0, 5.18, 0.0)
	arch.add_child(lbl)


# ------------------------------------------------------------------------------
# 6. DETAILED KAMPUNG BUILDINGS
# ------------------------------------------------------------------------------
func _build_all_buildings(parent: Node3D, colliders: StaticBody3D, cfg: Dictionary) -> void:
	for b in cfg.get("buildings", []):
		_build_kampung_building(parent, colliders, b)


func _sanitize_node_name(raw: String) -> String:
	var words := raw.strip_edges().split(" ", false)
	var out := ""
	for w in words:
		var clean := ""
		for i in w.length():
			var ch := w.substr(i, 1)
			if (ch >= "A" and ch <= "Z") or (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9"):
				clean += ch
		if not clean.is_empty():
			out += clean.substr(0, 1).to_upper() + clean.substr(1).to_lower()
	return out if not out.is_empty() else "Building"


func _build_kampung_building(parent: Node3D, colliders: StaticBody3D, b: Dictionary) -> void:
	var pos: Vector3 = b["pos"]
	var sz: Vector3 = b["size"]
	var wall_col: Color = b["wall"]
	var roof_col: Color = b["roof"]
	var accent_col: Color = b["accent"]
	var style := str(b.get("style", "rumah"))
	var bname := _sanitize_node_name(str(b["name"]))

	var bnode := _make_group(parent, bname)
	bnode.position = pos

	# Stone foundation plinth
	var plinth := _make_box(Vector3(sz.x + 0.36, 0.34, sz.z + 0.36), Color("#857d75"), false, 0.88)
	plinth.name = "Plinth"
	plinth.position = Vector3(0.0, 0.17, 0.0)
	bnode.add_child(plinth)

	# Main wall body
	var body := _make_box(sz, wall_col, false, 0.78)
	body.name = "Walls"
	body.position = Vector3(0.0, sz.y * 0.5, 0.0)
	bnode.add_child(body)

	# Corner trim pillars & timber wainscot band
	var trim_col := roof_col.darkened(0.22)
	var trim_group := _make_group(bnode, "CornerTrim")
	for sx in [-1.0, 1.0]:
		for sz_s in [-1.0, 1.0]:
			var cp := _make_box(Vector3(0.24, sz.y + 0.04, 0.24), trim_col, false, 0.80)
			cp.name = "Corner_%s_%s" % ["E" if sx > 0.0 else "W", "S" if sz_s > 0.0 else "N"]
			cp.position = Vector3(sx * (sz.x * 0.5 - 0.02), sz.y * 0.5, sz_s * (sz.z * 0.5 - 0.02))
			trim_group.add_child(cp)

	var eave := _make_box(Vector3(sz.x + 0.76, 0.28, sz.z + 0.76), roof_col, false, 0.74)
	eave.name = "RoofEave"
	eave.position = Vector3(0.0, sz.y + 0.14, 0.0)
	bnode.add_child(eave)

	# Detailed framed windows with wooden shutters, warm interior glow & sill
	var win_group := _make_group(bnode, "Windows")
	var win_count: int = 3 if sz.x >= 7.2 else 2
	for wi in win_count:
		var wx: float = (float(wi) - float(win_count - 1) * 0.5) * 2.15
		for side_z in [-1.0, 1.0]:
			var side_lbl := "Front" if side_z > 0.0 else "Back"
			var z_face: float = side_z * (sz.z * 0.5)
			var frame := _make_box(Vector3(1.18, 1.22, 0.12), trim_col, false, 0.78)
			frame.name = "Frame_%s_%d" % [side_lbl, wi + 1]
			frame.position = Vector3(wx, sz.y * 0.58, z_face + side_z * 0.02)
			win_group.add_child(frame)

			var glass := _make_box(Vector3(0.92, 0.96, 0.16), accent_col.lerp(Color("#fef3c7"), 0.35), true, 0.25, 0.0, 0.42)
			glass.name = "Glass_%s_%d" % [side_lbl, wi + 1]
			glass.position = Vector3(wx, sz.y * 0.58, z_face + side_z * 0.04)
			win_group.add_child(glass)

			# Window cross muntins + sill
			var sill := _make_box(Vector3(1.32, 0.10, 0.22), Color("#fef3c7"), false, 0.80)
			sill.name = "Sill_%s_%d" % [side_lbl, wi + 1]
			sill.position = Vector3(wx, sz.y * 0.58 - 0.62, z_face + side_z * 0.08)
			win_group.add_child(sill)

			# Side shutters on rumah / balai
			if style == "rumah" or style == "balai":
				for sh_x in [-0.70, 0.70]:
					var shutter := _make_box(Vector3(0.24, 1.16, 0.08), roof_col.lightened(0.08), false, 0.80)
					shutter.name = "Shutter_%s_%d_%s" % [side_lbl, wi + 1, "R" if sh_x > 0.0 else "L"]
					shutter.position = Vector3(wx + sh_x, sz.y * 0.58, z_face + side_z * 0.06)
					win_group.add_child(shutter)

	# Doorway on front face (+Z)
	if style == "rumah" or style == "balai" or style == "surau" or style == "masjid":
		var door_col := Color("#5c2d0e") if style == "rumah" else roof_col.darkened(0.15)
		var door := _make_box(Vector3(1.12, 1.85, 0.14), door_col, false, 0.78)
		door.name = "FrontDoor"
		door.position = Vector3(0.0, 1.05, sz.z * 0.5 + 0.03)
		bnode.add_child(door)

	var sign_y: float = sz.y + 1.95
	var details := _make_group(bnode, "Architecture")

	match style:
		"rumah":
			# Traditional Malay stilt house: veranda deck, wooden stairs, stilts, louvered fascia & steep bumbung panjang
			var deck := _make_box(Vector3(sz.x + 0.55, 0.18, sz.z + 0.95), Color("#78350f"), false, 0.84)
			deck.name = "VerandaDeck"
			deck.position = Vector3(0.0, 0.56, 0.18)
			details.add_child(deck)
			# Veranda railing
			for rx in [-sz.x * 0.32, sz.x * 0.32]:
				var vrail := _make_box(Vector3(sz.x * 0.34, 0.10, 0.10), Color("#b45309"), false, 0.82)
				vrail.name = "VerandaRail_%s" % ("R" if rx > 0.0 else "L")
				vrail.position = Vector3(rx, 1.18, sz.z * 0.5 + 0.60)
				details.add_child(vrail)
			# Wooden front steps
			for st in 3:
				var step := _make_box(Vector3(1.56, 0.16, 0.34), Color("#92400e"), false, 0.84)
				step.name = "Step_%d" % (st + 1)
				step.position = Vector3(0.0, 0.10 + float(st) * 0.16, sz.z * 0.5 + 0.92 - float(st) * 0.24)
				details.add_child(step)
			# Stilts
			for sx in [-sz.x * 0.44, 0.0, sz.x * 0.44]:
				for sz_off in [-sz.z * 0.42, sz.z * 0.46]:
					var stilt := _make_cylinder(0.15, 0.18, 0.72, Color("#451a03"), false, 0.86)
					stilt.name = "Stilt_%d_%d" % [int(sx * 10), int(sz_off * 10)]
					stilt.position = Vector3(sx, 0.36, sz_off)
					details.add_child(stilt)
			# Horizontal wood plank accent band
			var band := _make_box(Vector3(sz.x + 0.12, 0.18, sz.z + 0.12), Color("#92400e"), false, 0.84)
			band.name = "TimberBand"
			band.position = Vector3(0.0, sz.y * 0.32, 0.0)
			details.add_child(band)
			# Steep bumbung panjang roof + ridge beam + decorative finials
			var gable := MeshInstance3D.new()
			gable.name = "PitchedRoof"
			var pm := PrismMesh.new()
			pm.size = Vector3(sz.x + 0.72, 1.85, sz.z + 0.72)
			gable.mesh = pm
			gable.material_override = _make_mat(roof_col.lightened(0.06), false, 0.74)
			gable.position = Vector3(0.0, sz.y + 1.20, 0.0)
			details.add_child(gable)
			var ridge := _make_box(Vector3(sz.x + 0.95, 0.18, 0.22), Color("#f59e0b"), false, 0.55, 0.25)
			ridge.name = "RoofRidge"
			ridge.position = Vector3(0.0, sz.y + 2.12, 0.0)
			details.add_child(ridge)
			sign_y = sz.y + 2.85

		"surau", "masjid":
			# Decorative emerald/gold Islamic frieze & portico columns
			var band := _make_box(Vector3(sz.x + 0.18, 0.38, sz.z + 0.18), Color("#059669"), false, 0.68)
			band.name = "EmeraldFrieze"
			band.position = Vector3(0.0, sz.y - 0.45, 0.0)
			details.add_child(band)
			var gold_frieze := _make_box(Vector3(sz.x + 0.24, 0.12, sz.z + 0.24), Color("#eab308"), false, 0.38, 0.42)
			gold_frieze.name = "GoldFrieze"
			gold_frieze.position = Vector3(0.0, sz.y - 0.18, 0.0)
			details.add_child(gold_frieze)
			for px in [-sz.x * 0.38, -sz.x * 0.16, sz.x * 0.16, sz.x * 0.38]:
				var col := _make_cylinder(0.16, 0.19, sz.y, Color("#f8fafc"), false, 0.72)
				col.name = "Column_%d" % int(px * 10)
				col.position = Vector3(px, sz.y * 0.5, sz.z * 0.5 + 0.22)
				details.add_child(col)
			# Drum base + green dome + gold spire
			var dome_r: float = 2.25 if style == "masjid" else 1.80
			var drum := _make_cylinder(dome_r * 0.94, dome_r * 0.98, 0.58, Color("#ecfdf5"), false, 0.72)
			drum.name = "DomeDrum"
			drum.position = Vector3(0.0, sz.y + 0.48, 0.0)
			details.add_child(drum)
			var dome := _make_sphere(dome_r, Color("#059669"), false, 0.42, 0.18)
			dome.name = "MainDome"
			dome.scale = Vector3(1.0, 0.88, 1.0)
			dome.position = Vector3(0.0, sz.y + 0.76, 0.0)
			details.add_child(dome)
			var spire := _make_cylinder(0.06, 0.16, 1.35, Color("#facc15"), true, 0.28, 0.55, 0.55)
			spire.name = "GoldenSpire"
			spire.position = Vector3(0.0, sz.y + dome_r * 0.88 + 1.15, 0.0)
			details.add_child(spire)
			var orb := _make_sphere(0.22, Color("#fde047"), true, 0.25, 0.55, 0.75)
			orb.name = "SpireOrb"
			orb.position = Vector3(0.0, sz.y + dome_r * 0.88 + 1.82, 0.0)
			details.add_child(orb)
			# Ornate minarets with balconies
			var minaret_count: int = 2 if style == "masjid" else 1
			for mi in minaret_count:
				var mx: float = (sz.x * 0.5 - 0.82) * (1.0 if mi == 0 else -1.0)
				var mz: float = -sz.z * 0.5 + 0.82
				var mh: float = sz.y + 2.85
				var tower := _make_cylinder(0.44, 0.56, mh, Color("#f0fdf4"), false, 0.74)
				tower.name = "Minaret_%d" % (mi + 1)
				tower.position = Vector3(mx, mh * 0.5, mz)
				details.add_child(tower)
				var balc := _make_cylinder(0.68, 0.62, 0.24, Color("#059669"), false, 0.68)
				balc.name = "MinaretBalcony_%d" % (mi + 1)
				balc.position = Vector3(mx, mh - 0.72, mz)
				details.add_child(balc)
				var m_dome := _make_sphere(0.54, Color("#facc15"), true, 0.30, 0.45, 0.45)
				m_dome.name = "MinaretDome_%d" % (mi + 1)
				m_dome.position = Vector3(mx, mh + 0.28, mz)
				details.add_child(m_dome)
			sign_y = sz.y + dome_r + 2.15

		"warung", "stall":
			# Village warung / pasar stall: serving counter, colorful food trays, striped slanted awning & hanging warm lanterns
			for side_z in [-1.0, 1.0]:
				var s_lbl := "Front" if side_z > 0.0 else "Back"
				var counter := _make_box(Vector3(sz.x * 0.82, 0.90, 0.52), Color("#92400e"), false, 0.82)
				counter.name = "Counter_%s" % s_lbl
				counter.position = Vector3(0.0, 0.45, side_z * (sz.z * 0.5 + 0.30))
				details.add_child(counter)
				var ctop := _make_box(Vector3(sz.x * 0.86, 0.09, 0.60), Color("#fef3c7"), false, 0.65)
				ctop.name = "CounterTop_%s" % s_lbl
				ctop.position = Vector3(0.0, 0.94, side_z * (sz.z * 0.5 + 0.30))
				details.add_child(ctop)
				var tray_cols := [Color("#fde047"), Color("#4ade80"), Color("#fb923c")]
				for ti in 3:
					var tray := _make_box(Vector3(0.62, 0.16, 0.34), tray_cols[ti], true, 0.45, 0.0, 0.22)
					tray.name = "FoodTray_%s_%d" % [s_lbl, ti + 1]
					tray.position = Vector3((float(ti) - 1.0) * 1.4, 1.05, side_z * (sz.z * 0.5 + 0.30))
					details.add_child(tray)
				for ai in 6:
					var aw_col := roof_col.lightened(0.08) if ai % 2 == 0 else Color("#fef9f0")
					var aw := _make_box(Vector3(sz.x / 6.1, 0.16, 1.15), aw_col, false, 0.78)
					aw.name = "Awning_%s_%d" % [s_lbl, ai + 1]
					aw.position = Vector3((float(ai) - 2.5) * (sz.x / 6.0), 2.38, side_z * (sz.z * 0.5 + 0.48))
					aw.rotation_degrees.x = -19.0 * side_z
					details.add_child(aw)
				# Hanging warm stall bulb
				for lx in [-sz.x * 0.28, sz.x * 0.28]:
					var bulb := _make_sphere(0.11, Color("#fef08a"), true, 0.25, 0.0, 0.90)
					bulb.name = "StallBulb_%s_%d" % [s_lbl, 1 if lx < 0.0 else 2]
					bulb.position = Vector3(lx, 2.08, side_z * (sz.z * 0.5 + 0.75))
					details.add_child(bulb)
			var wroof := MeshInstance3D.new()
			wroof.name = "StallGable"
			var wpm := PrismMesh.new()
			wpm.size = Vector3(sz.x + 0.55, 1.05, sz.z + 0.55)
			wroof.mesh = wpm
			wroof.material_override = _make_mat(roof_col.lightened(0.06), false, 0.76)
			wroof.position = Vector3(0.0, sz.y + 0.78, 0.0)
			details.add_child(wroof)
			sign_y = sz.y + 2.05

		"canopy":
			# Festive Kenduri / Ramadan canopy tent with colorful bunting & glowing fairy lights
			var peak := MeshInstance3D.new()
			peak.name = "CanopyPeak"
			var pm := PrismMesh.new()
			pm.size = Vector3(sz.x + 0.75, 1.65, sz.z + 0.75)
			peak.mesh = pm
			peak.material_override = _make_mat(roof_col.lightened(0.08), false, 0.72)
			peak.position = Vector3(0.0, sz.y + 1.10, 0.0)
			details.add_child(peak)
			var bunt_cols := [Color("#fde047"), Color("#38bdf8"), Color("#4ade80"), Color("#f472b6"), Color("#fb923c")]
			for bi in 8:
				var flag := _make_box(Vector3(0.42, 0.28, 0.08), bunt_cols[bi % bunt_cols.size()], true, 0.55, 0.0, 0.35)
				flag.name = "Bunting_%d" % (bi + 1)
				flag.position = Vector3((float(bi) - 3.5) * 0.88, sz.y - 0.12, sz.z * 0.5 + 0.36)
				flag.rotation_degrees.z = 8.0 if bi % 2 == 0 else -8.0
				details.add_child(flag)
			sign_y = sz.y + 2.60

		_:
			# Balai Raya / Community Hall: colonnade entrance, hip/gable roof with trim & shrubs
			var gable_b := MeshInstance3D.new()
			gable_b.name = "HallRoof"
			var pmb := PrismMesh.new()
			pmb.size = Vector3(sz.x + 0.55, 1.40, sz.z + 0.55)
			gable_b.mesh = pmb
			gable_b.material_override = _make_mat(roof_col.lightened(0.08), false, 0.74)
			gable_b.position = Vector3(0.0, sz.y + 0.98, 0.0)
			details.add_child(gable_b)
			var porch := _make_box(Vector3(3.2, 0.16, 1.1), roof_col, false, 0.76)
			porch.name = "EntryPorch"
			porch.position = Vector3(0.0, 2.38, sz.z * 0.5 + 0.52)
			details.add_child(porch)
			for px in [-1.35, 1.35]:
				var post := _make_cylinder(0.12, 0.14, 2.32, Color("#f8fafc"), false, 0.75)
				post.name = "PorchPost_%s" % ("R" if px > 0.0 else "L")
				post.position = Vector3(px, 1.16, sz.z * 0.5 + 0.92)
				details.add_child(post)
			sign_y = sz.y + 2.35

	var sign_lbl := Label3D.new()
	sign_lbl.name = "Signboard"
	sign_lbl.text = str(b["name"])
	sign_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign_lbl.font_size = 54
	sign_lbl.outline_size = 12
	sign_lbl.pixel_size = 0.014
	sign_lbl.modulate = Color("#fffbeb")
	sign_lbl.outline_modulate = roof_col.darkened(0.45)
	sign_lbl.position = Vector3(0.0, sign_y, 0.0)
	bnode.add_child(sign_lbl)

	_add_box_collider(colliders, "Building_%s" % bname, Vector3(pos.x, sz.y * 0.5, pos.z), sz)


# ------------------------------------------------------------------------------
# 7. TREES, COCONUT PALMS & FIREFLIES
# ------------------------------------------------------------------------------
func _build_trees_and_palms(parent: Node3D, cfg: Dictionary) -> void:
	var trees: Array = cfg.get("trees", [])
	var fireflies_group := _make_group(parent, "Fireflies")

	for ti in trees.size():
		var tpos: Vector3 = trees[ti]
		_build_stylized_tree(parent, tpos, ti + 1)
		var ff := _make_sphere(0.09, Color("#fde047"), true, 0.25, 0.0, 1.45)
		ff.name = "Firefly_%d" % (ti + 1)
		ff.position = tpos + Vector3(0.48, 1.95, 0.45)
		ff.visible = false
		fireflies_group.add_child(ff)

	var palms: Array = cfg.get("palm_trees", [])
	for pi in palms.size():
		_build_coconut_palm(parent, palms[pi], pi + 1)


func _build_stylized_tree(parent: Node3D, tpos: Vector3, idx: int) -> void:
	var tnode := _make_group(parent, "Tree_%d" % idx)
	tnode.position = tpos
	tnode.rotation_degrees.y = _rng.randf_range(0.0, 360.0)

	var shadow := _make_cylinder(1.38, 1.38, 0.02, Color(0.04, 0.13, 0.06, 0.32), false, 0.95)
	shadow.name = "GroundShadow"
	shadow.position = Vector3(0.0, 0.02, 0.0)
	tnode.add_child(shadow)

	var root_flare := _make_cylinder(0.28, 0.46, 0.42, Color("#6b3818"), false, 0.90)
	root_flare.name = "RootFlare"
	root_flare.position = Vector3(0.0, 0.21, 0.0)
	tnode.add_child(root_flare)

	var trunk := _make_cylinder(0.20, 0.30, 1.75, Color("#7c401b"), false, 0.88)
	trunk.name = "Trunk"
	trunk.position = Vector3(0.0, 0.96, 0.0)
	tnode.add_child(trunk)

	var clusters := [
		{"name": "CanopyMain", "r": 1.14, "pos": Vector3(0.0, 2.32, 0.0), "col": Color("#1d7c3f")},
		{"name": "CanopyWest", "r": 0.86, "pos": Vector3(-0.46, 2.55, 0.26), "col": Color("#279849")},
		{"name": "CanopyEast", "r": 0.78, "pos": Vector3(0.44, 2.48, -0.24), "col": Color("#166b38")},
		{"name": "CanopyTop", "r": 0.72, "pos": Vector3(0.14, 3.00, 0.08), "col": Color("#4cc75c")},
		{"name": "CanopyBack", "r": 0.68, "pos": Vector3(-0.18, 2.25, -0.52), "col": Color("#1f8743")},
	]
	for cl in clusters:
		var leaf := _make_sphere(float(cl["r"]), cl["col"], false, 0.84)
		leaf.name = cl["name"]
		leaf.scale = Vector3(1.06, 0.90, 1.04)
		leaf.position = cl["pos"]
		tnode.add_child(leaf)


func _build_coconut_palm(parent: Node3D, ppos: Vector3, idx: int) -> void:
	var palm := _make_group(parent, "CoconutPalm_%d" % idx)
	palm.position = ppos
	palm.rotation_degrees.y = _rng.randf_range(0.0, 360.0)

	var shadow := _make_cylinder(1.25, 1.25, 0.02, Color(0.04, 0.13, 0.06, 0.28), false, 0.95)
	shadow.name = "GroundShadow"
	shadow.position = Vector3(0.0, 0.02, 0.0)
	palm.add_child(shadow)

	# Segmented curved coconut trunk
	var seg_positions := [
		{"pos": Vector3(0.0, 0.55, 0.0), "rot": 4.0, "tr": 0.22, "br": 0.29},
		{"pos": Vector3(-0.08, 1.62, 0.0), "rot": 7.0, "tr": 0.18, "br": 0.23},
		{"pos": Vector3(-0.22, 2.68, 0.0), "rot": 9.0, "tr": 0.14, "br": 0.19},
	]
	for si in seg_positions.size():
		var sp: Dictionary = seg_positions[si]
		var seg := _make_cylinder(float(sp["tr"]), float(sp["br"]), 1.15, Color("#9a5320") if si % 2 == 0 else Color("#85451a"), false, 0.88)
		seg.name = "TrunkSeg_%d" % (si + 1)
		seg.position = sp["pos"]
		seg.rotation_degrees.z = float(sp["rot"])
		palm.add_child(seg)

	var top_pos := Vector3(-0.34, 3.24, 0.0)
	# 8 gracefully arching palm fronds (inner + outer angled segments)
	for i in 8:
		var ang: float = float(i) * TAU / 8.0
		var col := Color("#2fb350") if i % 2 == 0 else Color("#1e9141")
		var frond := _make_group(palm, "Frond_%d" % (i + 1))
		frond.position = top_pos
		frond.rotation.y = ang

		var inner_f := _make_box(Vector3(0.48, 0.07, 1.05), col, false, 0.80)
		inner_f.name = "Inner"
		inner_f.position = Vector3(0.0, 0.12, 0.55)
		inner_f.rotation_degrees.x = -14.0
		frond.add_child(inner_f)

		var outer_f := _make_box(Vector3(0.36, 0.06, 1.05), col.lightened(0.08), false, 0.80)
		outer_f.name = "Tip"
		outer_f.position = Vector3(0.0, -0.08, 1.48)
		outer_f.rotation_degrees.x = 24.0
		frond.add_child(outer_f)

	for ci in 3:
		var ca: float = float(ci) * TAU / 3.0
		var nut := _make_sphere(0.15, Color("#78350f"), false, 0.72)
		nut.name = "Coconut_%d" % (ci + 1)
		nut.position = top_pos + Vector3(cos(ca) * 0.22, -0.18, sin(ca) * 0.22)
		palm.add_child(nut)


# ------------------------------------------------------------------------------
# 8. STREETLAMPS / PELITA
# ------------------------------------------------------------------------------
func _build_lamps(parent: Node3D, cfg: Dictionary) -> void:
	var pal: Dictionary = LevelData.get_mood_palette(str(cfg.get("mood", "morning")))
	var lamp_e: float = float(pal["lamp_energy"])
	var lamps: Array = cfg.get("lamps", [])

	for li in lamps.size():
		var pos: Vector3 = lamps[li]
		var lamp := _make_group(parent, "Lamp_%d" % (li + 1))
		lamp.position = pos

		var ped := _make_cylinder(0.18, 0.26, 0.42, Color("#334155"), false, 0.72, 0.25)
		ped.name = "Pedestal"
		ped.position = Vector3(0.0, 0.21, 0.0)
		lamp.add_child(ped)

		var pole := _make_cylinder(0.065, 0.095, 2.95, Color("#1e293b"), false, 0.55, 0.45)
		pole.name = "Pole"
		pole.position = Vector3(0.0, 1.78, 0.0)
		lamp.add_child(pole)

		var collar := _make_cylinder(0.24, 0.14, 0.14, Color("#b45309"), false, 0.48, 0.40)
		collar.name = "LanternBase"
		collar.position = Vector3(0.0, 3.22, 0.0)
		lamp.add_child(collar)

		var bulb := MeshInstance3D.new()
		bulb.name = "LanternGlass"
		var bmesh := CylinderMesh.new()
		bmesh.top_radius = 0.20
		bmesh.bottom_radius = 0.17
		bmesh.height = 0.36
		bulb.mesh = bmesh
		var bmat := StandardMaterial3D.new()
		bmat.albedo_color = Color("#fef3c7")
		bmat.roughness = 0.22
		bmat.emission_enabled = true
		bmat.emission = Color("#fde047")
		bmat.emission_energy_multiplier = 0.40 + lamp_e * 0.90
		bulb.material_override = bmat
		bulb.position = Vector3(0.0, 3.44, 0.0)
		lamp.add_child(bulb)

		var cap := _make_cylinder(0.04, 0.32, 0.24, Color("#1e293b"), false, 0.52, 0.45)
		cap.name = "LanternCap"
		cap.position = Vector3(0.0, 3.74, 0.0)
		lamp.add_child(cap)

		var light := OmniLight3D.new()
		light.name = "OmniLight"
		light.light_color = Color("#fde68a")
		light.light_energy = lamp_e
		light.omni_range = 9.5
		light.omni_attenuation = 1.6
		light.position = Vector3(0.0, 3.35, 0.0)
		light.visible = lamp_e > 0.05
		lamp.add_child(light)


# ------------------------------------------------------------------------------
# 10 & 11. SYNERGY BEAM & PLAYERS
# ------------------------------------------------------------------------------
func _build_synergy_beam(parent: Node3D) -> void:
	var beam := MeshInstance3D.new()
	beam.name = "SynergyBeam"
	var cm := CylinderMesh.new()
	cm.top_radius = 0.09
	cm.bottom_radius = 0.09
	cm.height = 1.0
	beam.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("#facc15")
	beam.material_override = mat
	beam.visible = false
	parent.add_child(beam)


func _build_players(parent: Node3D, cfg: Dictionary) -> void:
	var player_scene: PackedScene = load(PLAYER_SCENE_PATH)
	var outfit_id := str(cfg.get("outfit", "casual_kampung"))

	var p1: Node3D = player_scene.instantiate()
	p1.name = "Player1"
	p1.position = cfg.get("p1_spawn", Vector3(-2.6, 0.0, 1.2))
	p1.set("player_id", 1)
	p1.set("current_outfit", outfit_id)
	parent.add_child(p1)

	var p2: Node3D = player_scene.instantiate()
	p2.name = "Player2"
	p2.position = cfg.get("p2_spawn", Vector3(2.6, 0.0, 1.2))
	p2.set("player_id", 2)
	p2.set("current_outfit", outfit_id)
	parent.add_child(p2)


# ------------------------------------------------------------------------------
# MESH & MATERIAL HELPERS
# ------------------------------------------------------------------------------
func _make_ground_shader_mat(col_a: Color, col_b: Color, col_c: Color, scale_val: float, speck: float, rough: float) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = load(GROUND_SHADER_PATH)
	sm.set_shader_parameter("color_a", col_a)
	sm.set_shader_parameter("color_b", col_b)
	sm.set_shader_parameter("color_c", col_c)
	sm.set_shader_parameter("noise_scale", scale_val)
	sm.set_shader_parameter("speckle_amount", speck)
	sm.set_shader_parameter("roughness_value", rough)
	return sm


func _make_water_shader_mat() -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = load(WATER_SHADER_PATH)
	sm.set_shader_parameter("deep_color", Color("#0369a1"))
	sm.set_shader_parameter("shallow_color", Color("#38bdf8"))
	sm.set_shader_parameter("sparkle_color", Color("#f0f9ff"))
	sm.set_shader_parameter("wave_height", 0.022)
	sm.set_shader_parameter("flow_speed", 0.34)
	sm.set_shader_parameter("flow_dir", Vector2(0.18, 1.0))
	return sm


func _add_box_collider(parent: Node, col_name: String, center: Vector3, sz: Vector3) -> void:
	var cs := CollisionShape3D.new()
	cs.name = col_name
	var box := BoxShape3D.new()
	box.size = sz
	cs.shape = box
	cs.position = center
	parent.add_child(cs)


func _make_box(sz: Vector3, color: Color, emissive: bool = false, rough: float = 0.76, metal: float = 0.0, em_energy: float = 0.35) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = _make_mat(color, emissive, rough, metal, em_energy)
	return mi


func _make_cylinder(top_r: float, bot_r: float, h: float, color: Color, emissive: bool = false, rough: float = 0.76, metal: float = 0.0, em_energy: float = 0.35) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = top_r
	cm.bottom_radius = bot_r
	cm.height = h
	cm.radial_segments = 18
	mi.mesh = cm
	mi.material_override = _make_mat(color, emissive, rough, metal, em_energy)
	return mi


func _make_sphere(r: float, color: Color, emissive: bool = false, rough: float = 0.76, metal: float = 0.0, em_energy: float = 0.35) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 18
	sm.rings = 10
	mi.mesh = sm
	mi.material_override = _make_mat(color, emissive, rough, metal, em_energy)
	return mi


func _make_mat(color: Color, emissive: bool = false, rough: float = 0.76, metal: float = 0.0, em_energy: float = 0.35) -> StandardMaterial3D:
	var key := "%s_%s_%.2f_%.2f_%.2f" % [color.to_html(true), str(emissive), rough, metal, em_energy]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = rough
	mat.metallic = metal
	if color.a < 0.99:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emissive:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = em_energy
	_mat_cache[key] = mat
	return mat
