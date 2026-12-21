extends Control

@export var detailed_mode: bool = false

var campus_world: Node3D
var player_1: CaretakerPlayer
var player_2: CaretakerPlayer

var _pulse_time: float = 0.0

const MAP_WIDTH := 63.0
const MAP_DEPTH := 43.4


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_pulse_time += delta
	if is_visible_in_tree():
		queue_redraw()


func _compute_map_rect() -> Rect2:
	var pad := 16.0 if detailed_mode else 6.0
	var avail := Vector2(maxf(20.0, size.x - pad * 2.0), maxf(20.0, size.y - pad * 2.0))
	var aspect := MAP_WIDTH / MAP_DEPTH
	var w := avail.x
	var h := w / aspect
	if h > avail.y:
		h = avail.y
		w = h * aspect
	var top_left := (size - Vector2(w, h)) * 0.5
	return Rect2(top_left, Vector2(w, h))


func _world_to_map(world_pos: Vector3, map_rect: Rect2) -> Vector2:
	var nx := (world_pos.x + MAP_WIDTH * 0.5) / MAP_WIDTH
	var nz := (world_pos.z + MAP_DEPTH * 0.5) / MAP_DEPTH
	return Vector2(
		map_rect.position.x + clampf(nx, 0.0, 1.0) * map_rect.size.x,
		map_rect.position.y + clampf(nz, 0.0, 1.0) * map_rect.size.y
	)


func _world_rect_to_map(cx: float, cz: float, wx: float, wz: float, map_rect: Rect2) -> Rect2:
	var tl := _world_to_map(Vector3(cx - wx * 0.5, 0.0, cz - wz * 0.5), map_rect)
	var br := _world_to_map(Vector3(cx + wx * 0.5, 0.0, cz + wz * 0.5), map_rect)
	return Rect2(tl, br - tl)


func _draw_rect2_mapped(wr: Rect2, col: Color, map_rect: Rect2) -> void:
	var r := _world_rect_to_map(wr.position.x + wr.size.x * 0.5, wr.position.y + wr.size.y * 0.5, wr.size.x, wr.size.y, map_rect)
	draw_rect(r, col, true)


func _draw() -> void:
	if size.x < 24.0 or size.y < 24.0:
		return

	var map_rect := _compute_map_rect()
	var scale_px := map_rect.size.x / MAP_WIDTH
	var font := ThemeDB.fallback_font
	var cfg: Dictionary = campus_world.current_map_cfg if (campus_world != null) else LevelData.get_level(1)

	# Lawn background + hedge border
	draw_rect(map_rect, Color("#3a7441"), true)

	# Sandy beach zones
	for sr in cfg.get("sand_zones", []):
		_draw_rect2_mapped(sr, Color("#fde68a"), map_rect)

	# Paddy terraces
	for pr in cfg.get("paddy_zones", []):
		_draw_rect2_mapped(pr, Color("#65a30d"), map_rect)
		var r := _world_rect_to_map(pr.position.x + pr.size.x * 0.5, pr.position.y + pr.size.y * 0.5, pr.size.x, pr.size.y, map_rect)
		draw_rect(r, Color("#eab308"), false, 1.4)

	# Walkways
	for wr in cfg.get("walkways", []):
		_draw_rect2_mapped(wr, Color("#cbd5e1"), map_rect)

	# Water rivers / canals / sea
	for wv in cfg.get("water_visuals", []):
		_draw_rect2_mapped(wv, Color("#0284c7"), map_rect)

	# Wooden bridges / jetties
	for br in cfg.get("bridges", []):
		_draw_rect2_mapped(br, Color("#d97706"), map_rect)
		var r := _world_rect_to_map(br.position.x + br.size.x * 0.5, br.position.y + br.size.y * 0.5, br.size.x, br.size.y, map_rect)
		draw_rect(r, Color("#fef3c7"), false, 1.2)

	# Hedge border
	draw_rect(map_rect, Color("#14532d"), false, 2.5 if detailed_mode else 1.5)

	# Optional Central Well / Fountain
	if cfg.get("has_fountain", false):
		var fpos: Vector3 = cfg.get("fountain_pos", Vector3.ZERO)
		var quad_center := _world_to_map(fpos, map_rect)
		draw_circle(quad_center, 5.0 * LevelData.MAP_SCALE * scale_px, Color("#e2e8f0"))
		draw_circle(quad_center, 1.65 * scale_px, Color("#38bdf8"))

	if detailed_mode:
		draw_string(font, Vector2(map_rect.get_center().x - 10.0, map_rect.position.y + 13.0), "N", HORIZONTAL_ALIGNMENT_CENTER, 20.0, 12, Color.WHITE)
		draw_string(font, Vector2(map_rect.get_center().x - 10.0, map_rect.end.y - 4.0), "S", HORIZONTAL_ALIGNMENT_CENTER, 20.0, 12, Color.WHITE)
		draw_string(font, Vector2(map_rect.position.x + 5.0, map_rect.get_center().y + 4.0), "W", HORIZONTAL_ALIGNMENT_LEFT, 20.0, 12, Color.WHITE)
		draw_string(font, Vector2(map_rect.end.x - 16.0, map_rect.get_center().y + 4.0), "E", HORIZONTAL_ALIGNMENT_RIGHT, 14.0, 12, Color.WHITE)

	# Buildings
	for b in cfg.get("buildings", []):
		var pos: Vector3 = b["pos"]
		var sz: Vector3 = b["size"]
		var roof: Color = b["roof"]
		var accent: Color = b["accent"]
		var bname: String = str(b["name"])
		var b_rect := _world_rect_to_map(pos.x, pos.z, sz.x, sz.z, map_rect)
		draw_rect(b_rect, roof, true)
		draw_rect(b_rect, accent, false, 1.8 if detailed_mode else 1.2)

		var label_txt := bname if detailed_mode else bname.substr(0, mini(8, bname.length()))
		var fsize := 10 if detailed_mode else 7
		draw_string(font, Vector2(b_rect.position.x, b_rect.get_center().y + 3.0), label_txt, HORIZONTAL_ALIGNMENT_CENTER, b_rect.size.x, fsize, Color.WHITE)

	# Task spots in detailed mode
	if detailed_mode:
		for spot in cfg.get("spots", []):
			var sp := _world_to_map(spot["pos"], map_rect)
			draw_circle(sp, 3.2, Color(1.0, 1.0, 1.0, 0.35))
			draw_arc(sp, 4.4, 0.0, TAU, 12, Color(0.95, 0.98, 1.0, 0.55), 1.0)

	# Active Tasks
	var pulse := 0.5 + 0.5 * sin(_pulse_time * 5.0)
	for item in GameManager.active_tasks:
		if not is_instance_valid(item):
			continue
		var task := item as CampusTask
		if task == null:
			continue

		var accent := task.get_accent_color()
		var p_a := _world_to_map(task.global_position, map_rect)

		if task.mode == CampusTask.Mode.COOP_DUAL_SWITCH:
			var p_b := _world_to_map(task.secondary_pos, map_rect)
			draw_line(p_a, p_b, Color(accent.r, accent.g, accent.b, 0.85), 2.5 if detailed_mode else 1.8)
			_draw_task_marker(p_b, accent, pulse, detailed_mode, false, task.urgency_time > 0.0)

		var is_dropoff := (task.mode == CampusTask.Mode.DELIVERY or task.mode == CampusTask.Mode.COOP_RELAY or task.mode == CampusTask.Mode.COOP_OVERCOOKED_CHAIN) and task.is_carried
		_draw_task_marker(p_a, accent, pulse, detailed_mode, is_dropoff, task.urgency_time > 0.0)

		if detailed_mode:
			var tag := task.dropoff_label if is_dropoff else task.title
			draw_string(font, p_a + Vector2(-70.0, -10.0), tag, HORIZONTAL_ALIGNMENT_CENTER, 140.0, 10, accent)

	# Players
	if player_1 != null and is_instance_valid(player_1):
		_draw_player_marker(_world_to_map(player_1.global_position, map_rect), Color("#14b8a6"), "1", font, player_1.get_forward_dir())
	if player_2 != null and is_instance_valid(player_2):
		_draw_player_marker(_world_to_map(player_2.global_position, map_rect), Color("#3b82f6"), "2", font, player_2.get_forward_dir())

	if not detailed_mode:
		draw_string(font, Vector2(map_rect.position.x + 4.0, map_rect.end.y - 4.0), "[M] Full Map", HORIZONTAL_ALIGNMENT_LEFT, 100.0, 9, Color("#f8fafc"))


func _draw_task_marker(pt: Vector2, color: Color, pulse: float, detailed: bool, is_diamond: bool, is_urgent: bool) -> void:
	var base_r := (6.5 if detailed else 4.2) + pulse * (2.0 if detailed else 1.2)
	if is_urgent:
		draw_arc(pt, base_r + 3.5 + pulse * 2.0, 0.0, TAU, 18, Color("#fde047"), 1.6)
	if is_diamond:
		var pts := PackedVector2Array([
			pt + Vector2(0, -base_r),
			pt + Vector2(base_r, 0),
			pt + Vector2(0, base_r),
			pt + Vector2(-base_r, 0),
		])
		draw_colored_polygon(pts, color)
	else:
		draw_circle(pt, base_r, color)
		draw_arc(pt, base_r + 1.5, 0.0, TAU, 16, Color(1, 1, 1, 0.8), 1.2)


func _draw_player_marker(pt: Vector2, color: Color, num: String, font: Font, fwd_3d: Vector3 = Vector3(0.0, 0.0, -1.0)) -> void:
	var r := 7.0 if detailed_mode else 5.5
	var dir2d := Vector2(fwd_3d.x, fwd_3d.z)
	if dir2d.length_squared() > 0.01:
		dir2d = dir2d.normalized()
		var cone_len := 22.0 if detailed_mode else 15.0
		var cone_pts := PackedVector2Array([
			pt,
			pt + dir2d.rotated(-0.48) * cone_len,
			pt + dir2d.rotated(0.48) * cone_len,
		])
		draw_colored_polygon(cone_pts, Color(color.r, color.g, color.b, 0.34))
		var tip := pt + dir2d * (r + 4.5)
		var perp := Vector2(-dir2d.y, dir2d.x) * 3.0
		var base_p := pt + dir2d * (r - 0.5)
		draw_colored_polygon(PackedVector2Array([tip, base_p + perp, base_p - perp]), Color.WHITE)
	draw_circle(pt, r + 1.8, Color("#0f172a"))
	draw_circle(pt, r, color)
	draw_arc(pt, r, 0.0, TAU, 16, Color.WHITE, 1.5)
	draw_string(font, pt + Vector2(-r, 3.8), num, HORIZONTAL_ALIGNMENT_CENTER, r * 2.0, 10 if detailed_mode else 9, Color.WHITE)
