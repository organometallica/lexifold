class_name LexifoldSpatialView
extends Control

signal cell_chosen(cell: Vector3i)
signal transition_finished
signal camera_changed
signal tile_dropped(data: Dictionary, cell: Vector3i)

enum Visibility { ACTIVE_ONLY, GHOST_OTHERS, SHOW_ALL }

const TILE_SIZE := 0.88
const OFFSET := 32.0
const RIGHT_AXES := [Vector3i(1, 0, 0), Vector3i(1, 0, 0), Vector3i(0, 1, 0)]
const UP_AXES := [Vector3i(0, 1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, 1)]
const FACES := [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN,
	Vector3.BACK, Vector3.FORWARD]
const COLORS := [Color("#f4dec0"), Color("#f4dec0"), Color("#f6c079"), Color("#afe0cc")]

var overview := false
var _free_orbit := false
var _orbit_basis := Basis.IDENTITY
var rotation_from := Basis.IDENTITY
var rotation_to := Basis.IDENTITY
var _hover_cube: Variant
var visibility_mode: Visibility = Visibility.SHOW_ALL
var angled := false
var minimap := false
var next_slice := false
var allow_anchor_pick := false
var show_values := true
var _drop_cell: Variant
var _drop_allowed := false
var _target_caption: Label
var _footprint: MeshInstance3D
var _hover_cell: Variant
var _materials: Dictionary[Color, StandardMaterial3D] = {}
var _gizmo: LexifoldAxisGizmo
var _cursor_overlay: Control
var coordinate_labels := false
var reduced_motion := false
var busy := false
var session: LexifoldPlaySession
var camera: Camera3D
var committed: Node3D
var provisional: Node3D
var _hint_layer: Node3D

var _viewport: SubViewport
var _grid: MeshInstance3D
var _box := BoxMesh.new()
var _finder_mesh: ArrayMesh
var _finder_material: StandardMaterial3D
var _finder_letter := ""
var _snapshot: LexifoldBoard
var _plane := -1
var _slice := 0
var _orientation := Basis.IDENTITY
var _target := Vector3.ZERO
var _fit_center := Vector3.ZERO
var _fit_size := 9.0
var _pan := Vector2.ZERO
var _zoom := 1.0
var _yaw := 0.72
var _pitch := 0.60
var _motion: Tween
var _pointer_start := Vector2.ZERO
var _dragging := false
var _pressed := false
var _touches: Dictionary[int, Vector2] = {}


func _ready() -> void:
	var container := SubViewportContainer.new()
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.stretch = true
	add_child(container)
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	_viewport = SubViewport.new()
	_viewport.own_world_3d = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#111b2a")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#eaf6ff")
	environment.ambient_light_energy = 0.76
	world.environment = environment
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-34, -29, 0)
	light.light_energy = 0.49
	_viewport.add_child(light)
	_viewport.add_child(world)
	container.add_child(_viewport)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.far = 1024.0
	_viewport.add_child(camera)
	camera.make_current()
	_box.size = Vector3.ONE * TILE_SIZE
	_grid = MeshInstance3D.new()
	_viewport.add_child(_grid)
	committed = Node3D.new()
	provisional = Node3D.new()
	_viewport.add_child(committed)
	_viewport.add_child(provisional)
	_hint_layer = Node3D.new()
	_viewport.add_child(_hint_layer)
	_footprint = MeshInstance3D.new()
	_viewport.add_child(_footprint)
	_target_caption = Label.new()
	_target_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_target_caption.add_theme_color_override("font_color", Color("#fff0c9"))
	_target_caption.add_theme_color_override("font_shadow_color", Color("#101719"))
	_target_caption.add_theme_constant_override("shadow_offset_x", 1)
	_target_caption.add_theme_constant_override("shadow_offset_y", 2)
	_target_caption.hide()
	add_child(_target_caption)
	_gizmo = LexifoldAxisGizmo.new()
	_gizmo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gizmo.custom_minimum_size = Vector2(77, 85)
	add_child(_gizmo)
	_gizmo.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_gizmo.position = Vector2(6, 6)
	if minimap:
		_gizmo.scale = Vector2.ONE * 0.74
	resized.connect(_resize)

	if not minimap:
		_cursor_overlay = Control.new()
		_cursor_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cursor_overlay.z_index = 3
		add_child(_cursor_overlay)
		_cursor_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_cursor_overlay.draw.connect(_paint_entry_arrow)


func _paint_entry_arrow() -> void:
	if session == null or busy:
		return
	var current := screen_at(session.cursor)
	var step: Vector3i = LexifoldGrid.POSITIVE_STEPS[session.entry_axis()] * session.entry_sign
	var projected := screen_at(session.cursor + step) - current
	if projected.length() < 4.0:
		return
	var direction := projected.normalized()
	var tip := current + direction * clampf(projected.length() * 0.76, 23.0, 48.0)
	var tail := tip - direction * 18.0
	var left := tip - direction * 8.0 + direction.orthogonal() * 5.0
	var right := tip - direction * 8.0 - direction.orthogonal() * 5.0
	for width in [6.0, 2.5]:
		var color := Color("#101c29") if width == 6.0 else Color("#fff1c2")
		_cursor_overlay.draw_line(tail, tip, color, width, true)
		_cursor_overlay.draw_line(left, tip, color, width, true)
		_cursor_overlay.draw_line(right, tip, color, width, true)


func present(value: LexifoldPlaySession, animate := false) -> void:
	session = value
	if session.selected_id == 0:
		_hover_cell = null
	var plane_changed := _plane != session.plane()
	var slice_changed := _slice != session.draft.slice
	var board_changed := _snapshot != session.state.board
	_plane = session.plane()
	_slice = session.draft.slice
	_snapshot = session.state.board
	if plane_changed and not minimap:
		_free_orbit = false
		overview = false
	if board_changed or (not minimap and (plane_changed or slice_changed)):
		_rebuild_committed()
	if plane_changed or board_changed:
		recenter(animate and not minimap)
	elif slice_changed and not minimap:
		var old_size := camera.size
		_measure()
		_zoom = old_size / _fit_size
		_move_camera(false)
	if not minimap:
		_rebuild_overlay()
	else:
		_draw_grid()


func preset_index() -> int:
	return -1 if _free_orbit else (2 if overview else (1 if angled else 0))


func select_preset(preset: int) -> void:
	if session == null or minimap:
		return
	_free_orbit = false
	overview = preset == 2
	if not overview:
		angled = preset == 1
	_yaw = 0.72
	_pitch = 0.60
	recenter()
	_rebuild_overlay()
	camera_changed.emit()


func toggle_overview() -> void:
	select_preset((1 if angled else 0) if overview else 2)


func toggle_angle() -> void:
	select_preset(0 if angled and not overview else 1)


func can_pick_plane() -> bool:
	return _plane >= 0 and absf(_orientation.z[LexifoldGrid.SLICE_NORMALS[_plane]]) >= 0.18


func set_visibility_mode(value: Visibility) -> void:
	visibility_mode = value
	if session != null and not minimap:
		_rebuild_committed()


func show_slices(value: bool) -> void:
	set_visibility_mode(Visibility.GHOST_OTHERS if value else Visibility.ACTIVE_ONLY)


func set_tile_values(value: bool) -> void:
	show_values = value
	if session != null and not minimap:
		_rebuild_committed()
		_rebuild_overlay()


func show_next_slice(value: bool) -> void:
	next_slice = value
	_draw_grid()


func show_coordinates(value: bool) -> void:
	coordinate_labels = value
	if session != null:
		_rebuild_committed()
		_rebuild_overlay()


func recenter(animate := false) -> void:
	if session == null or not is_instance_valid(camera):
		return
	_pan = Vector2.ZERO
	_zoom = 1.0
	_measure()
	_move_camera(animate and not reduced_motion)


func screen_at(cell: Vector3i) -> Vector2:
	return camera.unproject_position(Vector3(cell))


func grid_step(cell: Vector3i, screen_direction: Vector2) -> Vector3i:
	var origin := screen_at(cell)
	var best := -INF
	var selected := Vector3i.ZERO
	for axis in LexifoldGrid.legal_axes(_plane):
		for sign in [-1, 1]:
			if not LexifoldGrid.can_step(cell, axis, sign):
				continue
			var step: Vector3i = LexifoldGrid.POSITIVE_STEPS[axis] * sign
			var alignment := (screen_at(cell + step) - origin).normalized().dot(screen_direction)
			if alignment > best:
				best = alignment
				selected = step
	return selected


func cell_at(point: Vector2) -> Variant:
	if session == null or busy or not Rect2(Vector2.ZERO, size).has_point(point):
		return null
	var origin := camera.project_ray_origin(point)
	var direction := camera.project_ray_normal(point)
	if not can_pick_plane():
		return null
	var normal: int = LexifoldGrid.SLICE_NORMALS[_plane]
	if absf(direction[normal]) < 0.0001:
		return null
	var distance := (_slice - origin[normal]) / direction[normal]
	var position := origin + direction * distance
	if distance < 0:
		return null
	var cell := Vector3i(roundi(position.x), roundi(position.y), roundi(position.z))
	cell[normal] = _slice
	return cell


func cube_at(point: Vector2) -> Variant:
	if session == null or busy or not Rect2(Vector2.ZERO, size).has_point(point):
		return null
	var origin := camera.project_ray_origin(point)
	var ray := camera.project_ray_normal(point)
	var nearest := INF
	var best: Variant
	for node: MeshInstance3D in committed.get_children():
		var half := node.scale * TILE_SIZE * 0.5
		var hit: Variant = AABB(node.position - half, half * 2.0).intersects_ray(origin, ray)
		if hit is Vector3:
			var distance := origin.distance_squared_to(hit)
			if distance < nearest:
				nearest = distance
				best = Vector3i(node.position)
	return best


func _gui_input(event: InputEvent) -> void:
	if session == null or busy or get_viewport().gui_is_dragging():
		return
	if event is InputEventMouseButton and event.device != InputEvent.DEVICE_ID_EMULATION:
		if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			zoom_by(0.87 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.15)
			accept_event()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				grab_focus()
				_pointer_start = event.position
				_pressed = true
				_dragging = false
			elif _pressed:
				_pressed = false
				if not _dragging and event.position.distance_to(_pointer_start) <= 6.0:
					_pick(event.position)
			accept_event()
	elif event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION:
		if _pressed and event.button_mask & MOUSE_BUTTON_MASK_LEFT and (_dragging or _can_orbit_from_start()):
			if _dragging or event.position.distance_to(_pointer_start) > 6.0:
				_dragging = true
				orbit(event.relative)
				accept_event()
		elif event.button_mask & (MOUSE_BUTTON_MASK_MIDDLE | MOUSE_BUTTON_MASK_RIGHT):
			pan_by(event.relative)
			accept_event()
		elif not minimap:
			var cube: Variant = cube_at(event.position)
			var off_slice: Variant = cube if cube is Vector3i and cube[LexifoldGrid.SLICE_NORMALS[_plane]] != _slice else null
			if _hover_cube != off_slice:
				_hover_cube = off_slice
				_emphasize_hover()
			var cell: Variant = cell_at(event.position)
			var hover: Variant = cell if session.selected_id != 0 and off_slice == null and cell is Vector3i and session.can_drop(session.selected_id, cell, null) else null
			if hover != _hover_cell:
				_hover_cell = hover
				_draw_grid()

	elif route_touch_camera(event):
		accept_event()
	elif event is InputEventMagnifyGesture:
		zoom_by(1.0 / event.factor)
		accept_event()


func seed_touch_camera(first: int, first_point: Vector2, second: int, second_point: Vector2) -> void:
	cancel_pointer()
	_touches[first] = first_point
	_touches[second] = second_point
	_dragging = true


func route_touch_camera(event: InputEvent) -> bool:
	if event is InputEventScreenTouch:
		if event.pressed:
			if _touches.is_empty():
				_pointer_start = event.position
				_dragging = false
			else:
				_dragging = true
			_touches[event.index] = event.position
		elif _touches.erase(event.index) and not event.canceled and not _dragging:
			_pick(event.position)
		return true
	if event is InputEventScreenDrag and _touches.has(event.index):
		var previous := _touches[event.index]
		_touches[event.index] = event.position
		if _touches.size() == 2:
			for id in _touches:
				if id != event.index:
					var other := _touches[id]
					var old_distance := maxf(previous.distance_to(other), 1.0)
					var new_distance := maxf(event.position.distance_to(other), 1.0)
					zoom_by(old_distance / new_distance)
					pan_by(event.relative * 0.5)
					break
		elif _touches.size() == 1 and (_dragging or _can_orbit_from_start()) and \
				(_dragging or event.position.distance_to(_pointer_start) > 10.0):
			_dragging = true
			orbit(event.relative)
		return true
	return false


func _can_orbit_from_start() -> bool:
	if minimap:
		return true
	if not can_pick_plane():
		return cube_at(_pointer_start) == null
	var cell: Variant = cell_at(_pointer_start)
	return cube_at(_pointer_start) == null and (not cell is Vector3i or session.provisional_at(cell) == null)


func orbit(delta: Vector2) -> void:
	if busy:
		return
	if minimap:
		_yaw = fposmod(_yaw - delta.x * 0.009, TAU)
		_pitch = clampf(_pitch + delta.y * 0.007, -1.35, 1.35)
	else:
		_free_orbit = true
		_orbit_basis = (_orientation * Basis(Vector3.UP, -delta.x * 0.009) *
			Basis(Vector3.RIGHT, delta.y * 0.007)).orthonormalized()
	_move_camera(false)
	_draw_grid()
	if not minimap:
		camera_changed.emit()


func pan_by(delta: Vector2) -> void:
	if busy:
		return
	var units := camera.size / maxf(size.y, 1)
	var limit := _fit_size * 0.45
	_pan += Vector2(-delta.x, delta.y) * units
	_pan = _pan.clamp(Vector2.ONE * -limit, Vector2.ONE * limit)
	_move_camera(false)
	_draw_grid()


func zoom_by(factor: float) -> void:
	if busy:
		return
	_zoom = clampf(_zoom * factor, 0.40, 2.0)
	_move_camera(false)
	_draw_grid()


func _pick(point: Vector2) -> void:
	if minimap and not allow_anchor_pick:
		return
	var cell: Variant = cube_at(point)
	if cell == null and not minimap:
		cell = cell_at(point)
	if cell is Vector3i:
		cell_chosen.emit(cell)


func _measure() -> void:
	var cells := session.state.board.sorted_cells() if overview else \
		session.state.board.cells_in_slice(session.plane(), session.draft.slice)
	var low := Vector3(session.anchor)
	var high := low
	for cell in cells:
		low = low.min(Vector3(cell))
		high = high.max(Vector3(cell))
	_fit_center = (low + high) * 0.5
	var span := high - low
	var aspect := maxf(size.x / maxf(size.y, 1), 0.35)
	if overview:
		_fit_size = maxf(8.5, (span.length() + 3.0) * maxf(1.0, 1.0 / aspect))
	else:
		var width := span.dot(Vector3(RIGHT_AXES[_plane]))
		var height := span.dot(Vector3(UP_AXES[_plane]))
		_fit_size = maxf(7.6, maxf(height + 3.5, (width + 4.5) / aspect))


static func construction_basis(plane: int, oblique: bool) -> Basis:
	var right := Vector3(RIGHT_AXES[plane])
	var up := Vector3(UP_AXES[plane])
	var basis := Basis(right, up, right.cross(up))
	return basis * Basis(Vector3.UP, 0.20) * Basis(Vector3.RIGHT, -0.23) if oblique else basis


func _move_camera(animated: bool) -> void:
	if _motion != null and _motion.is_running():
		_motion.kill()
	busy = false
	var next_basis := construction_basis(_plane, angled)
	if _free_orbit:
		next_basis = _orbit_basis
	elif overview:
		var normal := Vector3(sin(_yaw) * cos(_pitch), sin(_pitch), cos(_yaw) * cos(_pitch))
		next_basis = Basis.looking_at(-normal)
	var next_target := _fit_center + next_basis.x * _pan.x + next_basis.y * _pan.y
	var next_size := _fit_size * _zoom
	if not animated:
		_apply_camera(next_basis, next_target, next_size)
		_update_ghost_labels()
		return
	busy = true
	_touches.clear()
	_pressed = false
	var old_basis := _orientation
	var old_target := _target
	var old_size := camera.size
	_motion = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_motion.tween_method(func(weight: float) -> void:
		_apply_camera(old_basis.slerp(next_basis, weight), old_target.lerp(next_target, weight),
			lerpf(old_size, next_size, weight)), 0.0, 1.0, 0.28)
	_motion.finished.connect(func() -> void:
		busy = false
		_resize()
		transition_finished.emit())


func _apply_camera(basis: Basis, target: Vector3, height: float) -> void:
	_orientation = basis
	_target = target
	camera.transform = Transform3D(basis, target + basis.z * maxf(OFFSET, _fit_size * 1.5))
	camera.size = height
	if _cursor_overlay != null:
		_cursor_overlay.queue_redraw()
	_gizmo.present(basis, _display_plane())


func _resize() -> void:
	if session != null and not busy:
		_measure()
		_move_camera(false)
		_draw_grid()


func set_finder_letter(letter: String) -> void:
	if letter == _finder_letter:
		return
	_finder_letter = letter
	_update_finder_markers()


func update_finder_pulse(time: float) -> void:
	if _finder_material != null and not _finder_letter.is_empty():
		var strength := 1.0 if reduced_motion else 0.72 + 0.28 * (0.5 + 0.5 * sin(time * 3.0))
		_finder_material.albedo_color = Color(1.0, 0.86 * strength, 0.40 * strength)


func _update_finder_markers() -> void:
	for cube: MeshInstance3D in committed.get_children():
		var existing := cube.get_node_or_null("LetterFinder") as MeshInstance3D
		var matches: bool = not _finder_letter.is_empty() and cube.get_meta("face") == _finder_letter
		if existing != null:
			existing.visible = matches
		elif matches:
			if _finder_mesh == null:
				_finder_material = StandardMaterial3D.new()
				_finder_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				_finder_material.albedo_color = Color("#ffdb68")
				var tool := SurfaceTool.new()
				tool.begin(Mesh.PRIMITIVE_TRIANGLES)
				tool.set_material(_finder_material)
				for radius: float in [TILE_SIZE * 0.5 + 0.025, TILE_SIZE * 0.5 + 0.063]:
					for axis in 3:
						var edge := BoxMesh.new()
						var dimensions := Vector3.ONE * (0.018 if radius < TILE_SIZE * 0.5 + 0.05 else 0.008)
						dimensions[axis] = radius * 2.0
						edge.size = dimensions
						for a in [-1.0, 1.0]:
							for b in [-1.0, 1.0]:
								var origin := Vector3.ZERO
								origin[(axis + 1) % 3] = a * radius
								origin[(axis + 2) % 3] = b * radius
								tool.append_from(edge, 0, Transform3D(Basis.IDENTITY, origin))
				_finder_mesh = tool.commit()
			var outline := MeshInstance3D.new()
			outline.name = "LetterFinder"
			outline.mesh = _finder_mesh
			cube.add_child(outline)


func _rebuild_committed() -> void:
	_clear_nodes(committed)
	for cell in session.state.board.sorted_cells():
		var inside: bool = cell[LexifoldGrid.SLICE_NORMALS[_plane]] == _slice
		if not minimap and not inside and visibility_mode == Visibility.ACTIVE_ONLY:
			continue
		var tile := session.state.board.tile_at(cell)
		var axes := session.state.board.axis_count(cell)
		var muted := not inside and not minimap and visibility_mode == Visibility.GHOST_OTHERS
		_add_cube(committed, cell, tile.letter, tile.current_value(), axes, COLORS[axes], muted, false, tile.enchantment_id)
	_update_ghost_labels()
	_update_finder_markers()


func show_hint(draft: LexifoldPlacementDraft) -> void:
	_clear_nodes(_hint_layer)
	if draft == null or session == null or draft.slice != _slice or minimap or not session.draft.placements.is_empty():
		return
	for placement in draft.placements:
		var tile := session.state.rack.tile_by_id(placement.tile_id)
		if tile != null:
			var face := placement.blank_letter if tile.is_blank else tile.letter
			_add_cube(_hint_layer, placement.cell, face, tile.current_value(),
				1, Color("#c5a9fa"), false, true, tile.enchantment_id)


func _rebuild_overlay() -> void:
	_clear_nodes(provisional)
	if not minimap:
		var valid := session.preview.valid()
		for placement in session.draft.placements:
			var tile := session.state.rack.tile_by_id(placement.tile_id)
			var face := placement.blank_letter if tile.is_blank else tile.letter
			var next_mask: int = session.preview.milestone_masks.get(placement.cell, 0)
			var axes := 3 if next_mask & 2 else (2 if next_mask & 1 else 1)
			_add_cube(provisional, placement.cell, face, tile.current_value(), axes,
				Color("#a0dbc8") if valid else Color("#e9c495"), false, true, tile.enchantment_id)
	_draw_grid()


func _add_cube(parent: Node3D, cell: Vector3i, face: String, value: int, axes: int, color: Color,
		muted: bool, ghost: bool, enchantment: StringName = &"") -> void:
	var cube := MeshInstance3D.new()
	parent.add_child(cube)
	cube.position = Vector3(cell)
	cube.mesh = _box
	cube.scale = Vector3.ONE * (0.88 if muted else (0.88 if ghost else 1.0))
	if muted:
		color.a = 0.30
	var material: StandardMaterial3D = _materials.get(color)
	if material == null:
		material = StandardMaterial3D.new()
		material.roughness = 1.0
		if color.a < 1.0:
			material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.albedo_color = color
		_materials[color] = material
	cube.material_override = material
	cube.set_meta("face", face)
	cube.set_meta("enchantment", enchantment)
	cube.set_meta("ghosted", muted)
	cube.set_meta("glyph_alpha", 0.76 if muted else 1.0)
	var marks := "◇◇◇" if axes == 3 else ("◇◇" if axes == 2 else ("+" if ghost else ""))
	if coordinate_labels:
		marks = "%d,%d,%d" % [cell.x, cell.y, cell.z]
	for normal: Vector3 in FACES:
		if _occludes_annotation(parent, cell + Vector3i(normal), muted):
			continue
		var basis := _face_basis(normal)
		_label(cube, face, basis, Vector2(0, 0.03), 92, 0.0061, 0.76 if muted else 1.0)
		if show_values and not minimap:
			_label(cube, str(value), basis, Vector2(0.29, 0.27), 38, 0.006, 0.57 if muted else 1.0)
		if not enchantment.is_empty():
			_label(cube, "✦", basis, Vector2(-0.28, 0.27), 36, 0.006, 0.74 if muted else 1.0)
		if not marks.is_empty():
			_label(cube, marks, basis, Vector2(0, -0.27), 34, 0.006, 0.68 if muted else 1.0)


func _occludes_annotation(parent: Node3D, neighbor: Vector3i, muted: bool) -> bool:
	if not session.state.board.occupied(neighbor):
		return false
	if overview:
		return true
	# A center-face label between opaque cubes cannot be seen. Keep labels next to
	# translucent/hidden slices and leave tentative and hint annotations alone.
	return parent == committed and not muted and (visibility_mode == Visibility.SHOW_ALL or
		neighbor[LexifoldGrid.SLICE_NORMALS[_plane]] == _slice)


func _face_basis(normal: Vector3) -> Basis:
	if not overview:
		var right := Vector3(RIGHT_AXES[_plane])
		var up := Vector3(UP_AXES[_plane])
		if normal == right.cross(up):
			return Basis(right, up, normal)
	var up := Vector3.BACK if absf(normal.y) > 0.9 else Vector3.UP
	return Basis(up.cross(normal), up, normal)


func _label(parent: Node3D, text: String, basis: Basis, offset: Vector2, font_size: int,
		pixel_size: float, alpha: float) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = font_size
	label.pixel_size = pixel_size
	label.outline_size = 0
	label.double_sided = false
	label.modulate = Color(0.90, 0.97, 0.93, alpha) if alpha < 1.0 else Color("#18282b")
	label.set_meta("rest_alpha", alpha)
	label.render_priority = 2 if alpha < 1.0 else 0
	if alpha < 1.0:
		label.outline_size = 3
		label.outline_modulate = Color(0.07, 0.12, 0.13, 0.62)
	parent.add_child(label)
	label.transform = Transform3D(basis, basis.z * (TILE_SIZE / 2.0 + 0.005) + basis.x * offset.x + basis.y * offset.y)


func _display_plane() -> int:
	if session != null and minimap and next_slice:
		return session.state.turn.next_plane(session.rules)
	return _plane


func _draw_grid() -> void:
	if _cursor_overlay != null:
		_cursor_overlay.queue_redraw()
	if session == null:
		return
	var displayed_plane := _plane
	_gizmo.present(_orientation, _display_plane())
	var right := Vector3(RIGHT_AXES[displayed_plane])
	var up := Vector3(UP_AXES[displayed_plane])
	var normal := right.cross(up)
	var center := Vector3(session.anchor)
	var radius := clampi(ceili(_fit_size * 0.42), 3, 12) if overview else clampi(ceili(_fit_size * maxf(1.0, size.x / maxf(size.y, 1))), 8, 45)
	if not minimap:
		center = _target.round()
		center[LexifoldGrid.SLICE_NORMALS[_plane]] = _slice
	var grid_color := Color("#45656a") if overview else Color("#31485d")
	var mesh := ImmediateMesh.new()
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	mesh.surface_begin(Mesh.PRIMITIVE_LINES, material)
	var grid_center := center - normal * 0.47
	for index in range(-radius, radius + 2):
		var offset := index - 0.5
		_line(mesh, grid_center + right * offset - up * (radius + 0.5),
			grid_center + right * offset + up * (radius + 0.5), grid_color)
		_line(mesh, grid_center + up * offset - right * (radius + 0.5),
			grid_center + up * offset + right * (radius + 0.5), grid_color)
	if overview or not minimap:
		_outline(mesh, grid_center, right, up, radius + 0.5,
			Color("#51d9e8"))
	if not minimap:
		var target: Variant = _hover_cell
		if target is Vector3i:
			_outline(mesh, Vector3(target) + normal * 0.50, right, up, 0.39, Color("#ffe7a9"))
		_outline(mesh, Vector3(session.anchor) + normal * 0.47, right, up, 0.45, Color("#51d9e8"))
		_outline(mesh, Vector3(session.cursor) + normal * 0.48, right, up, 0.49, Color("#ffffff"))
		if _hover_cube is Vector3i:
			_outline(mesh, Vector3(_hover_cube) + _orientation.z * 0.51,
				_orientation.x, _orientation.y, 0.55, Color("#dcebe6"))
		if _hover_cube is Vector3i:
			var projected := Vector3(_hover_cube)
			projected[LexifoldGrid.SLICE_NORMALS[_plane]] = _slice
			_line(mesh, Vector3(_hover_cube), projected, Color("#b2ccca"))
			_outline(mesh, projected + normal * 0.48, right, up, 0.28, Color("#b2ccca"))
		var primary := session.preview.primary
		if primary != null:
			var cells := primary.cells()
			for index in cells.size():
				var cell := cells[index]
				var center_cell := Vector3(cell) + normal * 0.51
				if session.state.board.occupied(cell):
					_outline(mesh, center_cell, right, up, 0.39, Color("#a8ecd6"))
				if index > 0:
					var step := Vector3(cell - cells[index - 1])
					_line(mesh, center_cell - step * 0.47, center_cell - step * 0.33, Color("#a8ecd6"))
		for issue in session.preview.errors:
			if issue.code == LexifoldMoveEvaluation.ErrorCode.PRIMARY_TOO_SHORT:
				continue
			for cell in issue.cells:
				if cell[LexifoldGrid.SLICE_NORMALS[_plane]] == _slice:
					_outline(mesh, Vector3(cell) + normal * 0.49, right, up, 0.42, Color("#ff9f78"))
	else:
		_outline(mesh, Vector3(session.anchor) + normal * 0.49, right, up, 0.47, Color("#51d9e8"))
	if minimap:
		_draw_next_rotation(mesh)
	mesh.surface_end()
	_grid.mesh = mesh


func _draw_next_rotation(mesh: ImmediateMesh) -> void:
	var upcoming := rotation_to
	var current := rotation_from
	var center := Vector3(session.state.turn.last_anchor)
	var color := Color("#ffd6a0") if next_slice else Color("#e8b77d")
	for offset in range(-3, 4):
		for segment in range(-3, 3):
			_line(mesh, center + upcoming.x * offset + upcoming.y * segment,
				center + upcoming.x * offset + upcoming.y * (segment + 0.58), color)
			_line(mesh, center + upcoming.y * offset + upcoming.x * segment,
				center + upcoming.y * offset + upcoming.x * (segment + 0.58), color)
	var turn_radius := maxf(2.7, _fit_size * 0.26)
	var arc_center := _target + _orientation.z * (_fit_size * 0.7)
	var previous := arc_center + current.z * turn_radius
	var before_tip := previous
	var start := previous
	for step in range(1, 13):
		var point := arc_center + current.slerp(upcoming, float(step) / 12.0).z * turn_radius
		_line(mesh, previous, point, color)
		before_tip = previous
		previous = point
	if camera.unproject_position(start).distance_to(camera.unproject_position(previous)) < 12.0:
		var fallback := _target + _orientation.z * (_fit_size * 0.8) - _orientation.y * 2.4
		var prior := fallback - _orientation.x
		for index in range(1, 9):
			var t := float(index) / 8.0
			var point := fallback + _orientation.x * (2.0 * t - 1.0) + _orientation.y * sin(t * PI) * 0.65
			_line(mesh, prior, point, color)
			before_tip = prior
			prior = point
		previous = prior
	var tangent := (previous - before_tip).normalized()
	var wing := _orientation.z.cross(tangent).normalized() * 0.20
	_line(mesh, previous, previous - tangent * 0.40 + wing, color)
	_line(mesh, previous, previous - tangent * 0.40 - wing, color)


func _outline(mesh: ImmediateMesh, center: Vector3, right: Vector3, up: Vector3,
		radius: float, color: Color) -> void:
	var x := right * radius
	var y := up * radius
	_line(mesh, center - x - y, center + x - y, color)
	_line(mesh, center + x - y, center + x + y, color)
	_line(mesh, center + x + y, center - x + y, color)
	_line(mesh, center - x + y, center - x - y, color)


func _line(mesh: ImmediateMesh, first: Vector3, second: Vector3, color: Color) -> void:
	mesh.surface_set_color(color)
	mesh.surface_add_vertex(first)
	mesh.surface_set_color(color)
	mesh.surface_add_vertex(second)


func _get_tooltip(position: Vector2) -> String:
	var cell: Variant = cube_at(position)
	if not cell is Vector3i:
		return ""
	var tile := session.state.board.tile_at(cell)
	if tile == null:
		return ""
	var classes := ["", "Linear", "Junction", "Nexus"]
	var description := "%s · %s" % [tile.letter, classes[session.state.board.axis_count(cell)]]
	if show_values and not minimap:
		description += " · %d points" % (tile.current_value())
		if tile.growth_count > 0:
			description += " (%d base + %d Growth)" % [tile.printed_value, tile.growth_count]
	if not tile.enchantment_id.is_empty():
		var key := String(tile.enchantment_id)
		description += "\n%s · %s" % [key.capitalize(), session.rules.roguelike.enchantments.get(key, "")]
	if cell[LexifoldGrid.SLICE_NORMALS[_plane]] != _slice and not minimap:
		description += " ? Click to select its slice"
	return description


func _get_drag_data(position: Vector2) -> Variant:
	if session == null or minimap:
		return null
	var cell: Variant = cell_at(position)
	if not cell is Vector3i:
		return null
	var placement := session.provisional_at(cell)
	if placement == null:
		return null
	_pressed = false
	var tile := session.state.rack.tile_by_id(placement.tile_id)
	var face := placement.blank_letter if tile.is_blank else tile.letter
	set_drag_preview(LexifoldLetterTileButton.drag_label(face, tile.printed_value, show_values))
	return {"lexifold_tile": placement.tile_id, "source": cell}


func _can_drop_data(position: Vector2, data: Variant) -> bool:
	if minimap or session == null or not data is Dictionary or not data.get("lexifold_tile") is int:
		return false
	_drop_cell = cell_at(position)
	_drop_allowed = _drop_cell is Vector3i and session.can_drop(data.lexifold_tile, _drop_cell, data.get("source"))
	_show_footprint(position)
	return _drop_allowed


func _show_footprint(position: Vector2) -> void:
	_target_caption.text = "Edge-on view. Choose face-on to target."
	var mesh := ImmediateMesh.new()
	if _drop_cell is Vector3i:
		var status := "Place" if _drop_allowed else ("Occupied" if session.state.board.occupied(_drop_cell) else "Unavailable")
		_target_caption.text = "%s  %s" % [status, str(_drop_cell)]
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.vertex_color_use_as_albedo = true
		material.no_depth_test = true
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		material.render_priority = 6
		mesh.surface_begin(Mesh.PRIMITIVE_LINES, material)
		var right := Vector3(RIGHT_AXES[_plane])
		var up := Vector3(UP_AXES[_plane])
		var center := Vector3(_drop_cell)
		var ink := Color("#fff0ab") if _drop_allowed else Color("#ff9f78")
		_outline(mesh, center, right, up, 0.48, ink)
		if not _drop_allowed:
			_line(mesh, center - (right + up) * 0.37, center + (right + up) * 0.37, ink)
			_line(mesh, center - (right - up) * 0.37, center + (right - up) * 0.37, ink)
		mesh.surface_end()
	_footprint.mesh = mesh
	_target_caption.reset_size()
	_target_caption.position = (position + Vector2(12, 16)).clamp(Vector2.ZERO, (size - _target_caption.size).max(Vector2.ZERO))
	_target_caption.show()


func _drop_data(position: Vector2, data: Variant) -> void:
	var cell: Variant = cell_at(position)
	var match_preview: bool = _drop_allowed and cell is Vector3i and cell == _drop_cell
	_drop_cell = null
	_drop_allowed = false
	_pressed = false
	_target_caption.hide()
	_footprint.mesh = null
	if match_preview and session.can_drop(data.lexifold_tile, cell, data.get("source")):
		tile_dropped.emit(data, cell)


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END or what == NOTIFICATION_MOUSE_EXIT:
		if is_instance_valid(_target_caption):
			_target_caption.hide()
			_footprint.mesh = null
			_drop_allowed = false
		if _drop_cell != null or _hover_cell != null or _hover_cube != null:
			_hover_cube = null
			_emphasize_hover()
			_drop_cell = null
			_hover_cell = null
			_draw_grid()


func _emphasize_hover() -> void:
	_update_ghost_labels()
	_draw_grid()


func _update_ghost_labels() -> void:
	if minimap or not is_instance_valid(camera) or not camera.is_inside_tree():
		return
	var ghosts: Array[MeshInstance3D] = []
	var occupied: Array[Vector2] = []
	var view_normal := _orientation.z
	for cube: MeshInstance3D in committed.get_children():
		if cube.get_meta("ghosted", false):
			ghosts.append(cube)
		else:
			occupied.append(camera.unproject_position(cube.position))
	if ghosts.is_empty():
		return
	ghosts.sort_custom(func(a: MeshInstance3D, b: MeshInstance3D) -> bool:
		return a.position.dot(view_normal) > b.position.dot(view_normal))
	var face := Vector3.ZERO
	var face_axis := view_normal.abs().max_axis_index()
	face[face_axis] = signf(view_normal[face_axis])
	var clearance := maxf(8.0, size.y / maxf(camera.size, 0.1) * 0.55)
	for cube in ghosts:
		var hovered: bool = _hover_cube == Vector3i(cube.position)
		cube.scale = Vector3.ONE * (0.97 if hovered else 0.88)
		var center := camera.unproject_position(cube.position + face * TILE_SIZE * 0.44)
		var obscured := false
		for used in occupied:
			if center.distance_squared_to(used) < clearance * clearance:
				obscured = true
				break
		if not obscured:
			occupied.append(center)
		for glyph: Label3D in cube.get_children():
			glyph.visible = glyph.basis.z.is_equal_approx(face) and (hovered or not obscured)
			glyph.modulate.a = 1.0 if hovered else glyph.get_meta("rest_alpha", 0.76)


func _clear_nodes(parent: Node3D) -> void:
	for node in parent.get_children():
		parent.remove_child(node)
		node.queue_free()


func cancel_pointer() -> void:
	_touches.clear()
	_pressed = false
	_dragging = false
	_hover_cell = null
	_drop_cell = null
	_drop_allowed = false
	if _target_caption != null:
		_target_caption.hide()
	if _footprint != null:
		_footprint.mesh = null
	if session != null:
		_draw_grid()


func settle_tiles(cells: Array[Vector3i]) -> void:
	if reduced_motion or DisplayServer.get_name() == "headless":
		return
	for cube: MeshInstance3D in committed.get_children():
		if Vector3i(cube.position) in cells:
			var resting := cube.scale
			cube.scale *= 0.88
			cube.create_tween().tween_property(cube, "scale", resting, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
