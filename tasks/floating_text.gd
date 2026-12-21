extends Node3D

var _label: Label3D
var _elapsed: float = 0.0
var _lifetime: float = 1.25
var _base_color: Color = Color.WHITE


func setup(text: String, color: Color) -> void:
	_base_color = color
	_label = Label3D.new()
	_label.text = text
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.no_depth_test = true
	_label.font_size = 44
	_label.outline_size = 10
	_label.pixel_size = 0.012
	_label.modulate = color
	_label.outline_modulate = Color(0.04, 0.06, 0.12, 1.0)
	add_child(_label)


func _process(delta: float) -> void:
	_elapsed += delta
	position.y += 1.55 * delta
	var alpha := clampf(1.0 - (_elapsed / _lifetime), 0.0, 1.0)
	if _label != null:
		_label.modulate = Color(_base_color.r, _base_color.g, _base_color.b, alpha)
		_label.outline_modulate = Color(0.04, 0.06, 0.12, alpha)
	if _elapsed >= _lifetime:
		queue_free()
