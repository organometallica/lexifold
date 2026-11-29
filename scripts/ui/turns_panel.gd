extends PanelContainer

const STYLE := preload("res://data/turn_display.tres")
var _value: Label
var _border: StyleBoxFlat


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	offset_left = 12
	offset_bottom = -52
	offset_top = -142
	_border = StyleBoxFlat.new()
	_border.bg_color = Color("#122132")
	_border.content_margin_left = 12
	_border.content_margin_right = 12
	_border.set_border_width_all(2)
	_border.set_corner_radius_all(9)
	add_theme_stylebox_override("panel", _border)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 0)
	add_child(box)
	var heading := Label.new()
	heading.text = "TURNS REMAINING"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 12)
	heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(heading)
	_value = Label.new()
	_value.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_value.add_theme_font_size_override("font_size", 44)
	box.add_child(_value)


func present(remaining: int, allowance: int, reduced: bool) -> void:
	if _value.text != str(remaining):
		_value.text = str(remaining)
	var color: Color = STYLE.full.lerp(STYLE.transition,
		clampf(float(allowance - remaining) / maxf(1.0, allowance - 3), 0.0, 1.0))
	if remaining <= 2:
		color = STYLE.final if remaining == 1 else STYLE.penultimate
	_value.add_theme_color_override("font_color", color)
	_border.border_color = color
	var amplitude: float = 0.0 if reduced or remaining > 2 else (STYLE.final_scale if remaining == 1 else STYLE.penultimate_scale)
	var wave := (sin(Time.get_ticks_msec() * 0.001 * TAU / STYLE.period) + 1.0) * 0.5
	_value.pivot_offset = _value.size * 0.5
	_value.scale = Vector2.ONE * (1.0 + wave * amplitude)
