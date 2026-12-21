extends Control

var camera: Camera3D
var player: CaretakerPlayer
var _pulse: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_pulse += delta
	queue_redraw()


func _draw() -> void:
	if camera == null or not is_instance_valid(camera):
		return
	if GameManager.state != GameManager.State.PLAYING:
		return

	var view_size := size
	if view_size.x <= 10.0 or view_size.y <= 10.0:
		view_size = get_viewport_rect().size * Vector2(0.5, 1.0)
		if view_size.x <= 10.0 or view_size.y <= 10.0:
			return

	# Special co-op indicator: point toward partner for relay/chain PASS or CATCH
	if player != null and is_instance_valid(player) and player.partner != null and is_instance_valid(player.partner):
		var partner := player.partner
		if player.carried_task != null and is_instance_valid(player.carried_task):
			var ct := player.carried_task
			if (ct.mode == CampusTask.Mode.COOP_RELAY or ct.mode == CampusTask.Mode.COOP_OVERCOOKED_CHAIN) and not ct.has_been_passed:
				_draw_edge_marker(partner.global_position + Vector3(0.0, 1.0, 0.0), view_size, Color("#38bdf8"), "PASS", false)
		elif partner.carried_task != null and is_instance_valid(partner.carried_task):
			var pct := partner.carried_task
			if (pct.mode == CampusTask.Mode.COOP_RELAY or pct.mode == CampusTask.Mode.COOP_OVERCOOKED_CHAIN) and not pct.has_been_passed:
				_draw_edge_marker(partner.global_position + Vector3(0.0, 1.0, 0.0), view_size, Color("#facc15"), "CATCH", false)

	for item in GameManager.active_tasks:
		if not is_instance_valid(item):
			continue
		var task := item as CampusTask
		if task == null:
			continue

		if (task.mode == CampusTask.Mode.DELIVERY or task.mode == CampusTask.Mode.COOP_RELAY or task.mode == CampusTask.Mode.COOP_OVERCOOKED_CHAIN) and task.is_carried:
			if player == null or task.carrier_id != player.player_id:
				continue
			if (task.mode == CampusTask.Mode.COOP_RELAY or task.mode == CampusTask.Mode.COOP_OVERCOOKED_CHAIN) and not task.has_been_passed:
				continue

		var color := task.get_accent_color()
		var badge := "!"
		if (task.mode == CampusTask.Mode.DELIVERY or task.mode == CampusTask.Mode.COOP_RELAY or task.mode == CampusTask.Mode.COOP_OVERCOOKED_CHAIN) and task.is_carried:
			badge = "D"
		elif task.mode == CampusTask.Mode.COOP_OVERCOOKED_CHAIN and not task.is_prepped:
			badge = "PREP"
		elif task.mode == CampusTask.Mode.MULTI_TOOL_CRISIS:
			badge = "TOOL"
		elif task.mode == CampusTask.Mode.MINIGAME:
			badge = "PLAY"
		elif task.mode == CampusTask.Mode.COOP_KEY_SEQUENCE:
			badge = "KEY"
		elif task.is_coop_required():
			badge = "2P"
		elif task.theme_type == CampusTask.ThemeType.AMAR_MARUF:
			badge = "+"

		var is_urgent := task.urgency_time > 0.0
		for pos in task.get_active_station_positions():
			_draw_edge_marker(pos + Vector3(0.0, 1.0, 0.0), view_size, color, badge, is_urgent)


func _draw_edge_marker(world_pos: Vector3, view_size: Vector2, color: Color, badge: String, is_urgent: bool) -> void:
	var screen_pos := _project_world_point(world_pos, view_size)
	if screen_pos.x >= 24.0 and screen_pos.x <= view_size.x - 24.0 and screen_pos.y >= 24.0 and screen_pos.y <= view_size.y - 24.0:
		return

	var margin := 34.0
	var clamped := Vector2(
		clampf(screen_pos.x, margin, view_size.x - margin),
		clampf(screen_pos.y, margin + 96.0, view_size.y - margin - 52.0)
	)
	var dir := (screen_pos - clamped).normalized()
	if dir.length_squared() < 0.01:
		dir = Vector2.UP

	var tip := clamped + dir * 20.0
	var perp := Vector2(-dir.y, dir.x) * 8.0
	var base_pt := clamped + dir * 8.0
	draw_colored_polygon(PackedVector2Array([tip, base_pt + perp, base_pt - perp]), color)

	var r := 16.0 if badge.length() > 2 else 13.5
	if is_urgent:
		var pulse_r := r + 3.5 + sin(_pulse * 8.0) * 1.8
		draw_arc(clamped, pulse_r, 0.0, TAU, 22, Color("#fde047"), 2.0)
	draw_circle(clamped, r, Color(0.06, 0.09, 0.16, 0.92))
	draw_arc(clamped, r, 0.0, TAU, 22, color, 2.5)
	var font := ThemeDB.fallback_font
	var fsize := 10 if badge.length() > 2 else 13
	draw_string(font, clamped + Vector2(-r, 4.5), badge, HORIZONTAL_ALIGNMENT_CENTER, r * 2.0, fsize, color)


func _project_world_point(world_pos: Vector3, view_size: Vector2) -> Vector2:
	if camera.is_position_behind(world_pos):
		var local := camera.global_transform.affine_inverse() * world_pos
		var dir2d := Vector2(local.x, maxf(-local.y, 0.35)).normalized()
		if dir2d.length_squared() < 0.01:
			dir2d = Vector2.DOWN
		return view_size * 0.5 + dir2d * maxf(view_size.x, view_size.y)
	var projected := camera.unproject_position(world_pos)
	var cam_vp := camera.get_viewport()
	if cam_vp != null:
		var cam_size := cam_vp.get_visible_rect().size
		if cam_size.x > 1.0 and cam_size.y > 1.0:
			projected = Vector2(projected.x * (view_size.x / cam_size.x), projected.y * (view_size.y / cam_size.y))
	return projected
