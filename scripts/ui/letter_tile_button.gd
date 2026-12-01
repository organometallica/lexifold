class_name LexifoldLetterTileButton
extends Button

signal tile_returned(cell: Vector3i, id: int)
signal tile_reordered(point: Vector2, id: int)

var tile_id: int = 0
var face: String = ""
var points: int = 0
var show_value := true
var selected := false
var reserved := false
var insertion := false
var enchanted := false
var controller_focused := false
var _focus_size := Vector2.ZERO
var _focus_tween: Tween


func set_controller_focus(value: bool, normal_size: Vector2, reduced_motion: bool) -> void:
	var target := normal_size + (Vector2(10, 9) if value else Vector2.ZERO)
	var changed := controller_focused != value
	if not changed and target == _focus_size and not (reduced_motion and custom_minimum_size != target):
		return
	controller_focused = value
	_focus_size = target
	if _focus_tween != null:
		_focus_tween.kill()
	if changed and not reduced_motion:
		_focus_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_focus_tween.tween_property(self, "custom_minimum_size", target, 0.12)
	else:
		custom_minimum_size = target
	queue_redraw()


func _draw() -> void:
	var font := get_theme_default_font()
	var ink := Color("#aabdbc") if disabled else Color("#172b2c")
	var center := size * 0.5
	var face_width := font.get_string_size(face, HORIZONTAL_ALIGNMENT_LEFT, -1, 29).x
	draw_string(font, Vector2(center.x - face_width * 0.5, center.y + 10), face,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 29, ink)
	if show_value:
		var caption := str(points)
		var width := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		draw_string(font, Vector2(size.x - width - 10, 16), caption,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 13, ink)
	if reserved:
		draw_string(font, Vector2(8, size.y - 7), "↗", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, ink)
	if enchanted:
		draw_string(font, Vector2(6, 15), "✦", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, ink)
	if insertion:
		draw_rect(Rect2(Vector2(2, 2), size - Vector2(4, 4)), Color("#ffcb70"), false, 3.0)
	if selected:
		var lower := size.y - 8
		draw_line(Vector2(center.x - 7, lower), Vector2(center.x + 7, lower), ink, 2.0)
	if controller_focused:
		draw_rect(Rect2(Vector2(3, 3), size - Vector2(6, 6)), Color("#10212e"), false, 5.0)
		draw_rect(Rect2(Vector2(3, 3), size - Vector2(6, 6)), Color("#79f9f4"), false, 2.0)


func _get_drag_data(_position: Vector2) -> Variant:
	if disabled or tile_id == 0:
		return null
	set_drag_preview(drag_label(face, points, show_value))
	return {"lexifold_tile": tile_id}


func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	return LexifoldRackDropZone.is_return(data) or LexifoldRackDropZone.is_rack_drag(data)


func _drop_data(point: Vector2, data: Variant) -> void:
	if LexifoldRackDropZone.is_return(data):
		tile_returned.emit(data.source, data.lexifold_tile)
	elif LexifoldRackDropZone.is_rack_drag(data):
		tile_reordered.emit(get_global_transform_with_canvas() * point, data.lexifold_tile)


static func drag_label(letter: String, value: int, annotate: bool) -> Control:
	var panel := PanelContainer.new()
	panel.modulate.a = 0.9
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#f4dec0")
	style.border_color = Color("#446963")
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	panel.add_theme_stylebox_override("panel", style)
	panel.custom_minimum_size = Vector2(48, 48)
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 23)
	label.add_theme_color_override("font_color", Color("#172b2c"))
	label.text = "%s %d" % [letter, value] if annotate else letter
	panel.add_child(label)
	return panel
