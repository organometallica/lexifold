extends Control

const DIMENSIONS := Vector2(54, 54)
const COPY := preload("res://data/mascot_lines.tres")
var normalized := Vector2(0.91, 0.20)
var settings_path: String
var commentary := true
var mood := 0
var _pressed := false
var _touch := -1
var _caption: Label


func _ready() -> void:
	size = DIMENSIONS
	accessibility_name = "Construction companion"
	mouse_filter = Control.MOUSE_FILTER_STOP
	_caption = Label.new()
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_caption)
	get_parent().resized.connect(reposition)
	reposition()


func configure(path: String) -> void:
	settings_path = path
	var config := ConfigFile.new()
	config.load(path)
	normalized = config.get_value("mascot", "position", normalized)
	visible = config.get_value("mascot", "visible", true)
	commentary = config.get_value("mascot", "commentary", true)
	reposition()


func persist() -> void:
	var config := ConfigFile.new()
	config.load(settings_path)
	config.set_value("mascot", "position", normalized)
	config.set_value("mascot", "visible", visible)
	config.set_value("mascot", "commentary", commentary)
	config.save(settings_path)


func reset_position() -> void:
	normalized = Vector2(0.91, 0.20)
	reposition()
	persist()


func _travel() -> Vector2:
	var viewport: Control = get_parent()
	return (viewport.size - DIMENSIONS - Vector2(28, 154)).max(Vector2.ONE)


func reposition() -> void:
	position = Vector2(14, 62) + normalized.clamp(Vector2.ZERO, Vector2.ONE) * _travel()


func _move_by(delta: Vector2) -> void:
	normalized = (normalized + delta / _travel()).clamp(Vector2.ZERO, Vector2.ONE)
	reposition()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.device != InputEvent.DEVICE_ID_EMULATION and event.button_index == MOUSE_BUTTON_LEFT:
		_pressed = event.pressed
		if not _pressed:
			persist()
		accept_event()
	elif event is InputEventMouseMotion and _pressed and event.device != InputEvent.DEVICE_ID_EMULATION:
		_move_by(event.relative)
		accept_event()
	elif event is InputEventScreenTouch:
		if event.pressed and _touch < 0:
			_touch = event.index
		elif not event.pressed and event.index == _touch:
			_touch = -1
			persist()
		accept_event()
	elif event is InputEventScreenDrag and event.index == _touch:
		_move_by(event.relative)
		accept_event()


func react(rank: int, points: int, satisfied: bool, outcome: int) -> void:
	mood = 2 if rank == 2 else (1 if rank == 1 else outcome)
	if mood == 0 and satisfied:
		mood = 3
	var message := ""
	if rank > 0:
		message = COPY.final_turn % points if rank == 2 else COPY.concern % points
	elif mood == 3:
		message = COPY.relief
	elif mood == 4:
		message = COPY.victory
	elif mood == 5:
		message = COPY.defeat
	if not commentary:
		message = ""
	_caption.text = message
	_caption.reset_size()
	_caption.position = Vector2(-maxf(0, _caption.size.x - DIMENSIONS.x), 56)
	queue_redraw()


func _draw() -> void:
	var color := Color("#ff9f83") if mood in [1, 2, 5] else Color("#51d9e8")
	var hull := PackedVector2Array([Vector2(27, 1), Vector2(51, 15), Vector2(51, 39), Vector2(27, 53), Vector2(3, 39), Vector2(3, 15)])
	draw_colored_polygon(hull, Color("#131c2b"))
	var border := hull.duplicate()
	border.append(hull[0])
	draw_polyline(border, color, 2, true)
	var radius := 5.0 if mood == 2 else 3.0
	draw_circle(Vector2(18, 25), radius, color)
	draw_circle(Vector2(36, 25), radius, color)
	if mood in [3, 4]:
		draw_polyline(PackedVector2Array([Vector2(21, 34), Vector2(27, 38), Vector2(33, 34)]), color, 2, true)
	elif mood in [1, 2, 5]:
		draw_circle(Vector2(27, 36), 3.0, color, false, 1.5)
	else:
		draw_line(Vector2(23, 36), Vector2(31, 36), color, 2)
