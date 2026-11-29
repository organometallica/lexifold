extends Control

const DIMENSIONS := Vector2(76, 76)
const COPY := preload("res://data/mascot_lines.tres")
var normalized := Vector2(0.91, 0.20)
var settings_path: String
var commentary := true
var mood := 0
var _pressed := false
var _touch := -1
var _caption: Label
var _pose_rng := RandomNumberGenerator.new()
var _pose_time := 0.0
var _idle_left := 25.0
var _comment_until := 0.0
var _focus_delay := 0.0
var _reaction_left := 0.0
var _motion := true
var _variant := 0
var _art: Texture2D


func _ready() -> void:
	_pose_rng.randomize()
	_art = load("res://assets/branding/nexi.svg")
	size = DIMENSIONS
	accessibility_name = COPY.character_name + " · Construction companion"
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
	return (viewport.size - DIMENSIONS - Vector2(28, 184)).max(Vector2.ONE)


func reposition() -> void:
	position = Vector2(14, 62) + normalized.clamp(Vector2.ZERO, Vector2.ONE) * _travel()
	if _caption != null:
		_place_caption()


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
	_place_caption()
	queue_redraw()


func _place_caption() -> void:
	_caption.reset_size()
	var viewport: Control = get_parent()
	_caption.position = Vector2(clampf(DIMENSIONS.x - _caption.size.x, 8 - position.x,
		maxf(8 - position.x, viewport.size.x - position.x - _caption.size.x - 8)), DIMENSIONS.y + 2)


func focused_action() -> void:
	_focus_delay = 3.5


func placement_reaction(excellent: bool) -> void:
	_reaction_left = 2.5 if excellent else 1.2


func tick(delta: float, construction: bool, reduced: bool) -> void:
	_motion = not reduced
	_reaction_left = maxf(0.0, _reaction_left - delta)
	if not visible or not construction or _pressed or _touch >= 0:
		return
	_pose_time += delta
	_focus_delay = maxf(0.0, _focus_delay - delta)
	if mood == 0 and _focus_delay <= 0.0:
		_idle_left -= delta
		if _idle_left <= 0.0:
			_idle_left = _pose_rng.randf_range(COPY.idle_min, COPY.idle_max)
			_variant = _pose_rng.randi_range(0, 2)
			if commentary:
				_caption.text = COPY.idle_lines[_pose_rng.randi_range(0, COPY.idle_lines.size() - 1)]
				_comment_until = _pose_time + 5.0
				_place_caption()
		elif _comment_until > 0.0 and _pose_time >= _comment_until:
			_comment_until = 0.0
			_caption.text = ""
	queue_redraw()


func _draw() -> void:
	if _art == null:
		return
	var pulse := 0.0 if not _motion else sin(_pose_time * (4.2 if mood == 2 else 1.8))
	var sway := 0.0 if not _motion else sin(_pose_time * 0.8) * float(_variant - 1) * 2.5
	var bob := Vector2(sway, pulse * (3.0 if mood == 2 else 1.4))
	draw_texture_rect(_art, Rect2(bob, DIMENSIONS), false)
	var closed := _motion and fposmod(_pose_time + 0.42, 4.1 + _variant) < 0.13
	var expression := Color("#eb7f8b") if mood in [1, 2, 5] else Color("#57efed")
	for x in [35.0, 62.0]:
		var eye := bob + Vector2(x, 45.0) * DIMENSIONS / 96.0
		if closed:
			draw_line(eye - Vector2(4, 0), eye + Vector2(4, 0), Color("#28213e"), 2, true)
		else:
			draw_circle(eye, 5.2 if mood == 2 else 4.6, Color("#262246"), true, -1, true)
			draw_circle(eye + Vector2(0, 0.8), 3.0, expression, true, -1, true)
			draw_circle(eye + Vector2(-1.3, -1.3), 1.4, Color.WHITE, true, -1, true)
	var mouth := bob + Vector2(39, 47)
	if mood in [3, 4] or _reaction_left > 0.0:
		draw_polyline(PackedVector2Array([mouth + Vector2(-4, -1), mouth + Vector2(0, 2), mouth + Vector2(4, -1)]), Color("#9c536d"), 1.6, true)
	elif mood in [1, 2, 5]:
		draw_circle(mouth, 2.5 if mood == 2 else 1.7, Color("#9c536d"), false, 1.4, true)
	else:
		draw_line(mouth - Vector2(2, 0), mouth + Vector2(2, 0), Color("#bb668b"), 1.6, true)
