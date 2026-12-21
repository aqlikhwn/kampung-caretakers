extends Control

var maruf_panel: PanelContainer
var mungkar_panel: PanelContainer
var maruf_header: Label
var mungkar_header: Label
var maruf_list: VBoxContainer
var mungkar_list: VBoxContainer
var maruf_empty_label: Label
var mungkar_empty_label: Label

var _cards: Dictionary = {}
var _built: bool = false
var _pulse_time: float = 0.0
var _panel_style_maruf: StyleBoxFlat
var _panel_style_mungkar: StyleBoxFlat
var _card_style_maruf: StyleBoxFlat
var _card_style_mungkar: StyleBoxFlat
var _card_style_urgent: StyleBoxFlat
var _bar_bg_style: StyleBoxFlat


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ensure_built()
	sync_cards()


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_pulse_time += delta
	if GameManager.state == GameManager.State.PLAYING or not _cards.is_empty():
		sync_cards()


func _ensure_built() -> void:
	if _built:
		return
	_built = true

	_panel_style_maruf = _make_panel_style(Color(0.20, 0.82, 0.48, 0.72), Color(0.051, 0.106, 0.157, 0.89), 12, 8)
	_panel_style_mungkar = _make_panel_style(Color(0.95, 0.34, 0.34, 0.74), Color(0.068, 0.090, 0.145, 0.89), 12, 8)
	_card_style_maruf = _make_panel_style(Color(0.20, 0.82, 0.48, 0.40), Color(0.082, 0.153, 0.235, 0.92), 8, 2)
	_card_style_mungkar = _make_panel_style(Color(0.95, 0.34, 0.34, 0.40), Color(0.118, 0.102, 0.184, 0.92), 8, 2)
	_card_style_urgent = _make_panel_style(Color(0.98, 0.56, 0.14, 0.92), Color(0.195, 0.098, 0.125, 0.95), 8, 4)

	_bar_bg_style = StyleBoxFlat.new()
	_bar_bg_style.bg_color = Color(0.118, 0.161, 0.231, 0.95)
	_bar_bg_style.set_corner_radius_all(3)

	# Top-Left: Amar Ma'ruf unfinished tasks
	maruf_panel = PanelContainer.new()
	maruf_panel.name = "MarufPanel"
	maruf_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	maruf_panel.custom_minimum_size = Vector2(292.0, 0.0)
	maruf_panel.anchor_left = 0.0
	maruf_panel.anchor_top = 0.0
	maruf_panel.anchor_right = 0.0
	maruf_panel.anchor_bottom = 0.0
	maruf_panel.offset_left = 12.0
	maruf_panel.offset_top = 10.0
	maruf_panel.offset_right = 304.0
	maruf_panel.offset_bottom = 0.0
	maruf_panel.add_theme_stylebox_override("panel", _panel_style_maruf)
	add_child(maruf_panel)

	var maruf_margin := _make_margin()
	maruf_panel.add_child(maruf_margin)

	var maruf_root := _make_vbox(5)
	maruf_margin.add_child(maruf_root)

	maruf_header = _make_header("AMAR MA'RUF (0)", Color("#4ade80"))
	maruf_root.add_child(maruf_header)

	maruf_list = _make_vbox(5)
	maruf_list.name = "MarufList"
	maruf_root.add_child(maruf_list)

	maruf_empty_label = _make_empty_label("All clear!")
	maruf_root.add_child(maruf_empty_label)

	# Top-Right: Nahi Mungkar unfinished tasks
	mungkar_panel = PanelContainer.new()
	mungkar_panel.name = "MungkarPanel"
	mungkar_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mungkar_panel.custom_minimum_size = Vector2(292.0, 0.0)
	mungkar_panel.anchor_left = 1.0
	mungkar_panel.anchor_top = 0.0
	mungkar_panel.anchor_right = 1.0
	mungkar_panel.anchor_bottom = 0.0
	mungkar_panel.offset_left = -304.0
	mungkar_panel.offset_top = 10.0
	mungkar_panel.offset_right = -12.0
	mungkar_panel.offset_bottom = 0.0
	mungkar_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	mungkar_panel.add_theme_stylebox_override("panel", _panel_style_mungkar)
	add_child(mungkar_panel)

	var mungkar_margin := _make_margin()
	mungkar_panel.add_child(mungkar_margin)

	var mungkar_root := _make_vbox(5)
	mungkar_margin.add_child(mungkar_root)

	mungkar_header = _make_header("NAHI MUNGKAR (0)", Color("#f87171"))
	mungkar_root.add_child(mungkar_header)

	mungkar_list = _make_vbox(5)
	mungkar_list.name = "MungkarList"
	mungkar_root.add_child(mungkar_list)

	mungkar_empty_label = _make_empty_label("All clear!")
	mungkar_root.add_child(mungkar_empty_label)


func sync_cards() -> void:
	_ensure_built()

	var live_ids: Dictionary = {}
	var maruf_tasks: Array = []
	var mungkar_tasks: Array = []

	for task in GameManager.active_tasks:
		if task == null or not is_instance_valid(task) or task.is_queued_for_deletion():
			continue
		if bool(task.get("_completed")):
			continue
		var tid: int = int(task.get_instance_id())
		live_ids[tid] = true
		if int(task.theme_type) == CampusTask.ThemeType.AMAR_MARUF:
			maruf_tasks.append(task)
		else:
			mungkar_tasks.append(task)

	# Remove completed or expired task cards immediately
	for tid in _cards.keys():
		if not live_ids.has(tid):
			var info: Dictionary = _cards[tid]
			var panel: PanelContainer = info["panel"]
			if is_instance_valid(panel):
				var parent_node := panel.get_parent()
				if parent_node != null:
					parent_node.remove_child(panel)
				panel.queue_free()
			_cards.erase(tid)

	for t in maruf_tasks:
		_upsert_card(t, maruf_list, CampusTask.ThemeType.AMAR_MARUF)
	for t in mungkar_tasks:
		_upsert_card(t, mungkar_list, CampusTask.ThemeType.NAHI_MUNGKAR)

	maruf_header.text = "AMAR MA'RUF (%d)" % maruf_tasks.size()
	mungkar_header.text = "NAHI MUNGKAR (%d)" % mungkar_tasks.size()
	maruf_empty_label.visible = maruf_tasks.is_empty()
	mungkar_empty_label.visible = mungkar_tasks.is_empty()


func get_displayed_card_count() -> int:
	return _cards.size()


func _upsert_card(task: CampusTask, target_list: VBoxContainer, theme_val: int) -> void:
	var tid: int = int(task.get_instance_id())
	var info: Dictionary
	if _cards.has(tid):
		info = _cards[tid]
		var card_panel: PanelContainer = info["panel"]
		if card_panel.get_parent() != target_list:
			if card_panel.get_parent() != null:
				card_panel.get_parent().remove_child(card_panel)
			target_list.add_child(card_panel)
	else:
		info = _create_card(theme_val)
		target_list.add_child(info["panel"])
		_cards[tid] = info

	var title_lbl: Label = info["title"]
	var badge_lbl: Label = info["badge"]
	var timer_lbl: Label = info["timer"]
	var status_lbl: Label = info["status"]
	var bar: ProgressBar = info["bar"]
	var panel: PanelContainer = info["panel"]
	var fill_style: StyleBoxFlat = info["fill_style"]

	title_lbl.text = task.title
	badge_lbl.text = "[%s]" % task.get_mode_badge()
	status_lbl.text = task.get_hud_status_line()

	var ratio: float = task.get_progress_ratio()
	bar.value = ratio * 100.0
	var accent: Color = task.get_accent_color()
	fill_style.bg_color = accent

	if task.urgency_time > 0.0:
		var secs: int = maxi(0, int(ceil(task.urgency_left)))
		timer_lbl.visible = true
		timer_lbl.text = "[%ds!]" % secs
		if task.urgency_left <= 8.0:
			var blink := 0.5 + 0.5 * sin(_pulse_time * 10.0)
			timer_lbl.add_theme_color_override("font_color", Color("#ef4444").lerp(Color("#fde047"), blink))
			panel.add_theme_stylebox_override("panel", _card_style_urgent)
		else:
			timer_lbl.add_theme_color_override("font_color", Color("#fb923c"))
			panel.add_theme_stylebox_override("panel", _card_style_maruf if theme_val == CampusTask.ThemeType.AMAR_MARUF else _card_style_mungkar)
	else:
		timer_lbl.visible = false
		panel.add_theme_stylebox_override("panel", _card_style_maruf if theme_val == CampusTask.ThemeType.AMAR_MARUF else _card_style_mungkar)


func _create_card(theme_val: int) -> Dictionary:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _card_style_maruf if theme_val == CampusTask.ThemeType.AMAR_MARUF else _card_style_mungkar)

	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 5)
	margin.add_theme_constant_override("margin_bottom", 5)
	panel.add_child(margin)

	var vbox := _make_vbox(3)
	margin.add_child(vbox)

	var top_row := HBoxContainer.new()
	top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.add_theme_constant_override("separation", 5)
	vbox.add_child(top_row)

	var title_lbl := Label.new()
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.clip_text = true
	title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_lbl.add_theme_font_size_override("font_size", 12)
	title_lbl.add_theme_color_override("font_color", Color("#f8fafc"))
	top_row.add_child(title_lbl)

	var badge_lbl := Label.new()
	badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_lbl.add_theme_font_size_override("font_size", 10)
	badge_lbl.add_theme_color_override("font_color", Color("#38bdf8"))
	top_row.add_child(badge_lbl)

	var timer_lbl := Label.new()
	timer_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	timer_lbl.add_theme_font_size_override("font_size", 11)
	timer_lbl.add_theme_color_override("font_color", Color("#fb923c"))
	timer_lbl.visible = false
	top_row.add_child(timer_lbl)

	var status_lbl := Label.new()
	status_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_lbl.add_theme_font_size_override("font_size", 10)
	status_lbl.add_theme_color_override("font_color", Color("#cbd5e1"))
	vbox.add_child(status_lbl)

	var bar := ProgressBar.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.custom_minimum_size = Vector2(0.0, 5.0)
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background", _bar_bg_style)

	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = Color("#22c55e")
	fill_style.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("fill", fill_style)
	vbox.add_child(bar)

	return {
		"panel": panel,
		"title": title_lbl,
		"badge": badge_lbl,
		"timer": timer_lbl,
		"status": status_lbl,
		"bar": bar,
		"fill_style": fill_style,
		"theme": theme_val,
	}


func _make_panel_style(border_col: Color, bg_col: Color, radius: int, shadow: int = 0) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg_col
	st.border_color = border_col
	st.set_border_width_all(2)
	st.set_corner_radius_all(radius)
	if shadow > 0:
		st.shadow_color = Color(0.0, 0.0, 0.0, 0.36)
		st.shadow_size = shadow
		st.shadow_offset = Vector2(0.0, 3.0)
	return st


func _make_margin() -> MarginContainer:
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_constant_override("margin_left", 8)
	m.add_theme_constant_override("margin_right", 8)
	m.add_theme_constant_override("margin_top", 6)
	m.add_theme_constant_override("margin_bottom", 6)
	return m


func _make_vbox(sep: int) -> VBoxContainer:
	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_theme_constant_override("separation", sep)
	return vb


func _make_header(text_str: String, col: Color) -> Label:
	var lbl := Label.new()
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.text = text_str
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", col)
	return lbl


func _make_empty_label(text_str: String) -> Label:
	var lbl := Label.new()
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.text = text_str
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", Color("#94a3b8"))
	return lbl
