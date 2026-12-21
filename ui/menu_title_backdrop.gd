class_name MenuTitleBackdrop
extends Control

var _t: float = 0.0
var _stars: Array[Dictionary] = []
var _clouds: Array[Dictionary] = []
var _fireflies: Array[Dictionary] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260419

	_stars.clear()
	for i in 24:
		_stars.append({
			"x": rng.randf_range(0.03, 0.97),
			"y": rng.randf_range(0.03, 0.34),
			"r": rng.randf_range(1.1, 2.4),
			"phase": rng.randf_range(0.0, TAU),
			"spd": rng.randf_range(1.2, 2.8),
		})

	_clouds.clear()
	for i in 5:
		_clouds.append({
			"x": rng.randf_range(0.05, 0.95),
			"y": rng.randf_range(0.14, 0.39),
			"w": rng.randf_range(0.11, 0.19),
			"h": rng.randf_range(0.036, 0.056),
			"spd": rng.randf_range(0.004, 0.010),
		})

	_fireflies.clear()
	for i in 26:
		_fireflies.append({
			"x": rng.randf_range(0.28, 0.98),
			"y": rng.randf_range(0.56, 0.94),
			"r": rng.randf_range(1.8, 3.2),
			"phase": rng.randf_range(0.0, TAU),
			"spd": rng.randf_range(0.7, 1.8),
			"amp_x": rng.randf_range(0.008, 0.022),
			"amp_y": rng.randf_range(0.010, 0.026),
		})


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_t += delta
	for c in _clouds:
		var nx: float = float(c["x"]) + float(c["spd"]) * delta
		if nx > 1.18:
			nx = -0.18
		c["x"] = nx
	queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 10.0 or h < 10.0:
		return

	_draw_sky(w, h)
	_draw_stars(w, h)
	_draw_moon(w, h)
	_draw_sun_glow(w, h)
	_draw_clouds(w, h)
	_draw_hills(w, h)
	_draw_river(w, h)
	_draw_surau(w, h)
	_draw_kampung_house(w, h)
	_draw_sampan(w, h)
	_draw_jetty_and_caretakers(w, h)
	_draw_palms(w, h)
	_draw_pelita_garland(w, h)
	_draw_fireflies(w, h)
	_draw_left_vignette(w, h)


func _draw_sky(w: float, h: float) -> void:
	var stops := [
		Color("#0e213f"),
		Color("#2f3b6e"),
		Color("#c96953"),
		Color("#f5b254"),
		Color("#fde68a"),
	]
	var bands: int = 24
	var horizon_y: float = h * 0.72
	var band_h: float = horizon_y / float(bands) + 1.0
	for i in bands:
		var u: float = float(i) / float(bands - 1)
		var seg_f: float = u * float(stops.size() - 1)
		var idx: int = mini(int(floor(seg_f)), stops.size() - 2)
		var local_t: float = seg_f - float(idx)
		var col: Color = (stops[idx] as Color).lerp(stops[idx + 1] as Color, local_t)
		draw_rect(Rect2(0.0, float(i) * (horizon_y / float(bands)), w, band_h), col, true)


func _draw_stars(w: float, h: float) -> void:
	for s in _stars:
		var pulse: float = 0.45 + 0.55 * (0.5 + 0.5 * sin(_t * float(s["spd"]) + float(s["phase"])))
		var pos := Vector2(float(s["x"]) * w, float(s["y"]) * h)
		var rad: float = float(s["r"])
		draw_circle(pos, rad * 1.9, Color(1.0, 0.96, 0.80, 0.16 * pulse))
		draw_circle(pos, rad, Color(1.0, 0.98, 0.88, 0.85 * pulse))


func _draw_moon(w: float, h: float) -> void:
	var center := Vector2(w * 0.86, h * 0.14)
	var base_r: float = minf(w, h) * 0.044
	var sky_cut := Color("#273563")
	draw_circle(center, base_r * 2.5, Color(1.0, 0.90, 0.55, 0.08))
	draw_circle(center, base_r * 1.65, Color(1.0, 0.92, 0.62, 0.16))
	draw_circle(center, base_r, Color("#fef08a"))
	draw_circle(center + Vector2(-base_r * 0.34, -base_r * 0.22), base_r * 0.88, sky_cut)


func _draw_sun_glow(w: float, h: float) -> void:
	var sun_c := Vector2(w * 0.68, h * 0.60)
	var max_r: float = minf(w, h) * 0.34
	for i in 6:
		var f: float = 1.0 - float(i) / 6.0
		var alpha: float = 0.055 + float(i) * 0.025
		draw_circle(sun_c, max_r * f, Color(1.0, 0.82, 0.42, alpha))
	draw_circle(sun_c, minf(w, h) * 0.075, Color(1.0, 0.95, 0.72, 0.78))


func _draw_clouds(w: float, h: float) -> void:
	for c in _clouds:
		var cx: float = float(c["x"]) * w
		var cy: float = float(c["y"]) * h
		var cw: float = float(c["w"]) * w
		var ch: float = float(c["h"]) * h
		var under_col := Color(0.76, 0.38, 0.34, 0.42)
		var top_col := Color(1.0, 0.81, 0.62, 0.52)
		_draw_oval(Vector2(cx, cy + ch * 0.25), cw * 0.50, ch * 0.55, under_col)
		_draw_oval(Vector2(cx - cw * 0.24, cy), cw * 0.28, ch * 0.62, top_col)
		_draw_oval(Vector2(cx, cy - ch * 0.16), cw * 0.34, ch * 0.78, top_col)
		_draw_oval(Vector2(cx + cw * 0.26, cy + ch * 0.04), cw * 0.26, ch * 0.58, top_col)


func _draw_hills(w: float, h: float) -> void:
	# Far misty blue-violet mountain ridge
	var far_pts := PackedVector2Array([
		Vector2(0.0, h * 0.72),
		Vector2(0.0, h * 0.58),
		Vector2(w * 0.16, h * 0.50),
		Vector2(w * 0.34, h * 0.57),
		Vector2(w * 0.52, h * 0.47),
		Vector2(w * 0.71, h * 0.55),
		Vector2(w * 0.86, h * 0.46),
		Vector2(w, h * 0.53),
		Vector2(w, h * 0.72),
	])
	draw_colored_polygon(far_pts, Color("#3a3963"))

	# Midground deep teal-emerald kampung hills
	var mid_pts := PackedVector2Array([
		Vector2(0.0, h * 0.74),
		Vector2(0.0, h * 0.63),
		Vector2(w * 0.20, h * 0.57),
		Vector2(w * 0.40, h * 0.64),
		Vector2(w * 0.58, h * 0.58),
		Vector2(w * 0.78, h * 0.62),
		Vector2(w, h * 0.58),
		Vector2(w, h * 0.74),
	])
	draw_colored_polygon(mid_pts, Color("#17474c"))

	# Foreground lush riverbanks left & right
	var bank_l := PackedVector2Array([
		Vector2(0.0, h),
		Vector2(0.0, h * 0.68),
		Vector2(w * 0.18, h * 0.70),
		Vector2(w * 0.32, h * 0.75),
		Vector2(w * 0.16, h * 0.82),
		Vector2(w * 0.08, h * 0.90),
		Vector2(w * 0.12, h),
	])
	draw_colored_polygon(bank_l, Color("#0c2e31"))

	var bank_r := PackedVector2Array([
		Vector2(w * 0.42, h * 0.72),
		Vector2(w * 0.62, h * 0.69),
		Vector2(w * 0.84, h * 0.70),
		Vector2(w, h * 0.68),
		Vector2(w, h * 0.79),
		Vector2(w * 0.78, h * 0.78),
		Vector2(w * 0.56, h * 0.76),
	])
	draw_colored_polygon(bank_r, Color("#0f3a3a"))


func _draw_river(w: float, h: float) -> void:
	var river_top: float = h * 0.72
	var river_h: float = h - river_top
	var bands: int = 12
	var bh: float = river_h / float(bands) + 1.0
	var top_col := Color("#c47c48")
	var mid_col := Color("#235d6a")
	var bot_col := Color("#0a2030")
	for i in bands:
		var u: float = float(i) / float(bands - 1)
		var col: Color = top_col.lerp(mid_col, u * 1.4) if u < 0.5 else mid_col.lerp(bot_col, (u - 0.5) * 2.0)
		draw_rect(Rect2(0.0, river_top + float(i) * (river_h / float(bands)), w, bh), col, true)

	# Soft warm sun reflection pillar on water
	var sun_rx: float = w * 0.68
	for i in 12:
		var u: float = float(i) / 11.0
		var ry: float = river_top + 6.0 + u * river_h * 0.84
		var rw: float = lerpf(w * 0.14, w * 0.04, u) * (0.85 + 0.15 * sin(_t * 2.2 + float(i) * 1.3))
		var rx_off: float = sin(_t * 1.5 + float(i) * 0.9) * 8.0
		var alpha: float = (1.0 - u * 0.65) * 0.34
		draw_rect(Rect2(sun_rx - rw * 0.5 + rx_off, ry, rw, 3.0 + u * 2.0), Color(1.0, 0.87, 0.48, alpha), true)

	# Gentle horizontal golden ripple streaks across the river
	for i in 16:
		var row_f: float = float(i) / 15.0
		var ry: float = river_top + 10.0 + row_f * (river_h - 18.0)
		var drift: float = fmod(float(i) * 0.21 + _t * (0.012 + float(i % 3) * 0.005), 1.0)
		var rx: float = drift * w - 60.0
		var rw: float = 34.0 + float(i % 4) * 18.0
		var a: float = 0.10 + 0.12 * (0.5 + 0.5 * sin(_t * 2.6 + float(i)))
		draw_line(Vector2(rx, ry), Vector2(rx + rw, ry), Color(1.0, 0.90, 0.58, a), 2.0)


func _draw_surau(w: float, h: float) -> void:
	var bx: float = w * 0.63
	var base_y: float = h * 0.705
	var s: float = minf(w, h) / 720.0

	# Grounded base plinth
	draw_rect(Rect2(bx - 56.0 * s, base_y - 8.0 * s, 112.0 * s, 12.0 * s), Color("#0d2c2f"), true)
	# Cream-emerald shaded main walls
	draw_rect(Rect2(bx - 48.0 * s, base_y - 54.0 * s, 96.0 * s, 46.0 * s), Color("#264f52"), true)
	# Decorative gold cornice
	draw_rect(Rect2(bx - 53.0 * s, base_y - 58.0 * s, 106.0 * s, 6.0 * s), Color("#d9a441"), true)

	# Onion dome drum + glowing emerald dome
	draw_rect(Rect2(bx - 28.0 * s, base_y - 72.0 * s, 56.0 * s, 14.0 * s), Color("#1e4447"), true)
	draw_circle(Vector2(bx, base_y - 74.0 * s), 28.0 * s, Color("#136f63"))
	_draw_oval(Vector2(bx, base_y - 86.0 * s), 18.0 * s, 20.0 * s, Color("#136f63"))
	# Spire & golden crescent finial
	draw_line(Vector2(bx, base_y - 104.0 * s), Vector2(bx, base_y - 122.0 * s), Color("#fde047"), 2.6 * s)
	draw_circle(Vector2(bx, base_y - 124.0 * s), 5.5 * s, Color("#fde047"))
	draw_circle(Vector2(bx - 2.0 * s, base_y - 125.0 * s), 4.2 * s, Color("#c96953"))

	# Minaret on right
	var mx: float = bx + 54.0 * s
	draw_rect(Rect2(mx - 11.0 * s, base_y - 104.0 * s, 22.0 * s, 100.0 * s), Color("#20494c"), true)
	draw_rect(Rect2(mx - 16.0 * s, base_y - 86.0 * s, 32.0 * s, 7.0 * s), Color("#d9a441"), true)
	draw_circle(Vector2(mx, base_y - 108.0 * s), 12.0 * s, Color("#136f63"))
	draw_line(Vector2(mx, base_y - 120.0 * s), Vector2(mx, base_y - 130.0 * s), Color("#fde047"), 2.2 * s)
	draw_circle(Vector2(mx, base_y - 76.0 * s), 10.0 * s, Color(1.0, 0.88, 0.45, 0.18))
	draw_rect(Rect2(mx - 4.0 * s, base_y - 80.0 * s, 8.0 * s, 10.0 * s), Color("#fef08a"), true)

	# Glowing arched golden windows + entrance
	for wx_off in [-28.0, 0.0, 28.0]:
		var wx: float = bx + wx_off * s
		var is_door: bool = absf(wx_off) < 1.0
		var wh: float = (26.0 if is_door else 18.0) * s
		var ww: float = (18.0 if is_door else 12.0) * s
		var wy: float = base_y - (8.0 * s) - wh * 0.5
		draw_circle(Vector2(wx, wy), ww * 1.45, Color(1.0, 0.86, 0.42, 0.18))
		draw_rect(Rect2(wx - ww * 0.5, base_y - 8.0 * s - wh, ww, wh), Color("#fde047"), true)
		draw_circle(Vector2(wx, base_y - 8.0 * s - wh), ww * 0.5, Color("#fde047"))


func _draw_kampung_house(w: float, h: float) -> void:
	var hx: float = w * 0.84
	var ground_y: float = h * 0.75
	var s: float = minf(w, h) / 720.0

	# Timber stilts
	for sx in [-46.0, -18.0, 18.0, 46.0]:
		draw_rect(Rect2(hx + sx * s - 3.5 * s, ground_y - 26.0 * s, 7.0 * s, 28.0 * s), Color("#2a1d17"), true)

	# Veranda floor beam & railing
	draw_rect(Rect2(hx - 58.0 * s, ground_y - 29.0 * s, 116.0 * s, 7.0 * s), Color("#5c3a21"), true)
	draw_line(Vector2(hx - 54.0 * s, ground_y - 40.0 * s), Vector2(hx + 54.0 * s, ground_y - 40.0 * s), Color("#6e4628"), 3.0 * s)

	# Main house wall
	draw_rect(Rect2(hx - 48.0 * s, ground_y - 72.0 * s, 96.0 * s, 44.0 * s), Color("#3b2e2a"), true)

	# Pitched traditional Malay roof
	var roof_pts := PackedVector2Array([
		Vector2(hx - 64.0 * s, ground_y - 70.0 * s),
		Vector2(hx, ground_y - 108.0 * s),
		Vector2(hx + 64.0 * s, ground_y - 70.0 * s),
	])
	draw_colored_polygon(roof_pts, Color("#6d2e24"))
	draw_line(Vector2(hx - 64.0 * s, ground_y - 70.0 * s), Vector2(hx, ground_y - 108.0 * s), Color("#c26a3b"), 3.0 * s)
	draw_line(Vector2(hx, ground_y - 108.0 * s), Vector2(hx + 64.0 * s, ground_y - 70.0 * s), Color("#9a4c2d"), 3.0 * s)

	# Front wooden steps
	for step_i in 3:
		var sy: float = ground_y - 22.0 * s + float(step_i) * 8.0 * s
		draw_rect(Rect2(hx - 12.0 * s, sy, 24.0 * s, 4.0 * s), Color("#5c3a21"), true)

	# Two bright warm amber windows with glow halos
	for wx_off in [-24.0, 24.0]:
		var wx: float = hx + wx_off * s
		var wy: float = ground_y - 52.0 * s
		draw_circle(Vector2(wx, wy), 24.0 * s, Color(1.0, 0.84, 0.36, 0.22))
		draw_rect(Rect2(wx - 10.0 * s, wy - 10.0 * s, 20.0 * s, 20.0 * s), Color("#fef08a"), true)
		draw_line(Vector2(wx, wy - 10.0 * s), Vector2(wx, wy + 10.0 * s), Color("#6e4628"), 2.0 * s)
		draw_line(Vector2(wx - 10.0 * s, wy), Vector2(wx + 10.0 * s, wy), Color("#6e4628"), 2.0 * s)


func _draw_sampan(w: float, h: float) -> void:
	var s: float = minf(w, h) / 720.0
	var bob: float = sin(_t * 2.0) * 4.5 * s
	var tilt: float = sin(_t * 1.4) * 0.04
	var cx: float = w * 0.54
	var cy: float = h * 0.84 + bob

	var hull_local := [
		Vector2(-46.0 * s, -6.0 * s),
		Vector2(46.0 * s, -6.0 * s),
		Vector2(30.0 * s, 10.0 * s),
		Vector2(-30.0 * s, 10.0 * s),
	]
	var hull_pts := PackedVector2Array()
	for p in hull_local:
		hull_pts.append(Vector2(cx, cy) + p.rotated(tilt))
	draw_colored_polygon(hull_pts, Color("#3a2216"))

	# Boat canopy arch
	var canopy_pos := Vector2(cx, cy) + Vector2(-4.0 * s, -12.0 * s).rotated(tilt)
	_draw_oval(canopy_pos, 22.0 * s, 9.0 * s, Color("#0f5257"))

	# Glowing bow lantern + soft reflection
	var lantern_pos := Vector2(cx, cy) + Vector2(36.0 * s, -18.0 * s).rotated(tilt)
	var pulse: float = 0.85 + 0.15 * sin(_t * 4.8)
	draw_circle(lantern_pos, 18.0 * s * pulse, Color(1.0, 0.85, 0.35, 0.24))
	draw_circle(lantern_pos, 4.8 * s, Color("#fef08a"))
	draw_line(Vector2(cx + 36.0 * s, cy + 16.0 * s), Vector2(cx + 36.0 * s, cy + 32.0 * s), Color(1.0, 0.86, 0.42, 0.32 * pulse), 5.0 * s)


func _draw_jetty_and_caretakers(w: float, h: float) -> void:
	var s: float = minf(w, h) / 720.0
	var jx: float = w * 0.70
	var jy: float = h * 0.83

	# Wooden jetty deck & pilings
	for px_off in [-36.0, 0.0, 36.0]:
		draw_rect(Rect2(jx + px_off * s - 4.0 * s, jy, 8.0 * s, 44.0 * s), Color("#261912"), true)
	draw_rect(Rect2(jx - 48.0 * s, jy - 6.0 * s, 96.0 * s, 9.0 * s), Color("#593a24"), true)
	draw_line(Vector2(jx - 48.0 * s, jy - 6.0 * s), Vector2(jx + 48.0 * s, jy - 6.0 * s), Color("#8c6239"), 2.0 * s)

	# Player 1 (Left): Teal baju & songkok
	var wave_p1: float = sin(_t * 3.8) * 14.0 * s
	_draw_chibi_caretaker(Vector2(jx - 18.0 * s, jy - 6.0 * s), s, Color("#0d9488"), Color("#0f172a"), false, -1.0, wave_p1)
	# Player 2 (Right): Royal blue baju & cream tudung
	var wave_p2: float = sin(_t * 3.8 + 1.2) * 14.0 * s
	_draw_chibi_caretaker(Vector2(jx + 18.0 * s, jy - 6.0 * s), s, Color("#2563eb"), Color("#fef3c7"), true, 1.0, wave_p2)


func _draw_chibi_caretaker(feet_pos: Vector2, s: float, tunic_col: Color, hat_col: Color, is_tudung: bool, wave_side: float, wave_offset: float) -> void:
	# Shadow ellipse on jetty
	_draw_oval(feet_pos + Vector2(0.0, 1.0 * s), 11.0 * s, 3.0 * s, Color(0.0, 0.0, 0.0, 0.35))
	# Body / tunic
	_draw_oval(feet_pos + Vector2(0.0, -18.0 * s), 10.5 * s, 14.0 * s, tunic_col)
	# Waving outer arm
	var shoulder := feet_pos + Vector2(wave_side * 9.0 * s, -22.0 * s)
	var hand := shoulder + Vector2(wave_side * 12.0 * s, -16.0 * s + wave_offset * 0.45)
	draw_line(shoulder, hand, tunic_col.lightened(0.15), 5.0 * s)
	draw_circle(hand, 3.2 * s, Color("#f0bc88"))
	# Head
	var head_c := feet_pos + Vector2(0.0, -37.0 * s)
	if is_tudung:
		_draw_oval(head_c + Vector2(0.0, 5.0 * s), 13.0 * s, 14.0 * s, hat_col)
	draw_circle(head_c, 10.5 * s, Color("#f0bc88"))
	if not is_tudung:
		draw_rect(Rect2(head_c.x - 9.0 * s, head_c.y - 16.0 * s, 18.0 * s, 8.5 * s), hat_col, true)
		draw_rect(Rect2(head_c.x - 9.0 * s, head_c.y - 9.0 * s, 18.0 * s, 2.0 * s), Color("#fde047"), true)
	else:
		draw_arc(head_c, 10.8 * s, PI * 0.92, TAU + 0.25, 16, hat_col, 3.2 * s)
	# Cheerful eyes
	draw_circle(head_c + Vector2(-3.5 * s, -1.0 * s), 1.6 * s, Color("#0f172a"))
	draw_circle(head_c + Vector2(3.5 * s, -1.0 * s), 1.6 * s, Color("#0f172a"))


func _draw_palms(w: float, h: float) -> void:
	var s: float = minf(w, h) / 720.0
	_draw_single_palm(Vector2(w * 0.04, h * 0.88), 195.0 * s, 32.0 * s, s, 0.2, Color("#092123"))
	_draw_single_palm(Vector2(w * 0.48, h * 0.74), 132.0 * s, -22.0 * s, s, 1.3, Color("#0c2e2f"))
	_draw_single_palm(Vector2(w * 0.76, h * 0.74), 146.0 * s, 20.0 * s, s, 2.5, Color("#0a2829"))
	_draw_single_palm(Vector2(w * 0.95, h * 0.84), 210.0 * s, -36.0 * s, s, 3.4, Color("#081e21"))


func _draw_single_palm(base: Vector2, trunk_h: float, lean_x: float, s: float, phase: float, col: Color) -> void:
	var sway: float = sin(_t * 1.45 + phase) * 8.0 * s
	var segs: int = 8
	var prev := base
	var crown := base
	for i in range(1, segs + 1):
		var u: float = float(i) / float(segs)
		var cur := Vector2(base.x + (lean_x + sway * 0.4) * u * u, base.y - trunk_h * u)
		draw_line(prev, cur, col, lerpf(15.0 * s, 6.0 * s, u))
		prev = cur
		crown = cur

	# 6 arching swaying fronds
	for fi in 6:
		var ang_base: float = lerpf(-PI * 0.92, -0.08, float(fi) / 5.0)
		if fi == 2:
			ang_base = -PI * 0.62
		elif fi == 3:
			ang_base = -PI * 0.36
		var f_sway: float = sin(_t * 1.8 + phase + float(fi) * 0.8) * 0.08
		var flen: float = (62.0 + float(fi % 2) * 14.0) * s
		var f_prev := crown
		for step_i in range(1, 5):
			var fu: float = float(step_i) / 4.0
			var dir_ang: float = ang_base + f_sway + fu * (0.55 if cos(ang_base) >= 0.0 else -0.55)
			var f_cur := f_prev + Vector2(cos(dir_ang), sin(dir_ang)) * (flen * 0.27)
			draw_line(f_prev, f_cur, col, lerpf(10.0 * s, 2.5 * s, fu))
			f_prev = f_cur

	# Coconuts
	draw_circle(crown + Vector2(-4.0 * s, 5.0 * s), 4.0 * s, Color("#2a1b12"))
	draw_circle(crown + Vector2(4.0 * s, 6.0 * s), 4.0 * s, Color("#2a1b12"))


func _draw_pelita_garland(w: float, h: float) -> void:
	var s: float = minf(w, h) / 720.0
	var start_p := Vector2(w * 0.52, -4.0)
	var end_p := Vector2(w * 1.02, h * 0.14)
	var sag: float = h * 0.14
	var segs: int = 16
	var prev := start_p
	for i in range(1, segs + 1):
		var u: float = float(i) / float(segs)
		var cur := start_p.lerp(end_p, u) + Vector2(0.0, sin(u * PI) * sag)
		draw_line(prev, cur, Color(0.18, 0.14, 0.12, 0.85), 2.2 * s)
		prev = cur

	var orb_cols := [Color("#fde047"), Color("#fb923c"), Color("#fef08a"), Color("#34d399"), Color("#fde047"), Color("#fb923c"), Color("#fef08a")]
	for i in 7:
		var u: float = (float(i) + 0.5) / 7.5
		var anchor := start_p.lerp(end_p, u) + Vector2(0.0, sin(u * PI) * sag)
		var sway_x: float = sin(_t * 2.1 + float(i) * 1.1) * 3.5 * s
		var bulb := anchor + Vector2(sway_x, 12.0 * s)
		var bcol: Color = orb_cols[i % orb_cols.size()]
		var pulse: float = 0.80 + 0.20 * sin(_t * 3.6 + float(i) * 1.7)
		draw_line(anchor, bulb, Color(0.24, 0.20, 0.16, 0.8), 1.4 * s)
		draw_circle(bulb, 20.0 * s * pulse, Color(bcol.r, bcol.g, bcol.b, 0.16))
		draw_circle(bulb, 11.0 * s * pulse, Color(bcol.r, bcol.g, bcol.b, 0.34))
		draw_circle(bulb, 5.6 * s, bcol)


func _draw_fireflies(w: float, h: float) -> void:
	for ff in _fireflies:
		var ph: float = float(ff["phase"])
		var spd: float = float(ff["spd"])
		var px: float = (float(ff["x"]) + sin(_t * spd + ph) * float(ff["amp_x"])) * w
		var py: float = (float(ff["y"]) + cos(_t * spd * 1.3 + ph) * float(ff["amp_y"])) * h
		var glow: float = 0.35 + 0.65 * (0.5 + 0.5 * sin(_t * (spd * 2.6) + ph))
		var rad: float = float(ff["r"])
		draw_circle(Vector2(px, py), rad * 2.8, Color(1.0, 0.90, 0.40, 0.20 * glow))
		draw_circle(Vector2(px, py), rad, Color(1.0, 0.97, 0.72, 0.92 * glow))


func _draw_left_vignette(w: float, h: float) -> void:
	var strips: int = 18
	var max_x: float = w * 0.44
	var sw: float = max_x / float(strips) + 1.0
	for i in strips:
		var u: float = float(i) / float(strips - 1)
		var alpha: float = (1.0 - u) * (1.0 - u) * 0.52
		draw_rect(Rect2(float(i) * (max_x / float(strips)), 0.0, sw, h), Color(0.02, 0.06, 0.11, alpha), true)


func _draw_oval(center: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	var count: int = 20
	for i in count:
		var a: float = float(i) * TAU / float(count)
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)
