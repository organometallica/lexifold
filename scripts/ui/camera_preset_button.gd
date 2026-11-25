class_name LexifoldCameraButton
extends Button

var preset: int
var highlighted := false


func _draw() -> void:
	var center := size * 0.5
	var ink := Color("#b9f0df") if highlighted else Color("#d9e6e0")
	if highlighted:
		draw_line(center + Vector2(-9, 15), center + Vector2(9, 15), ink, 2.0, true)
	if preset == 3:
		for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var point: Vector2 = center + corner * 10
			draw_line(point, point - Vector2(corner.x * 6, 0), ink, 1.5, true)
			draw_line(point, point - Vector2(0, corner.y * 6), ink, 1.5, true)
		return
	var basis := LexifoldSpatialView.construction_basis(0, preset == 1)
	if preset == 2:
		basis = Basis.looking_at(-Vector3(0.62, 0.66, 0.76))
	var cells: Array[Vector3] = [Vector3.ZERO, Vector3.LEFT, Vector3.RIGHT,
		Vector3.UP, Vector3.DOWN, Vector3.FORWARD, Vector3.BACK]
	cells.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.dot(basis.z) < b.dot(basis.z))
	for cell in cells:
		_draw_cube(cell, basis, center, ink)


func _draw_cube(cell: Vector3, basis: Basis, center: Vector2, ink: Color) -> void:
	for axis in 3:
		var normal := Vector3.ZERO
		normal[axis] = signf(basis.z[axis])
		if absf(basis.z[axis]) < 0.03:
			continue
		var horizontal := Vector3.ZERO
		var vertical := Vector3.ZERO
		horizontal[(axis + 1) % 3] = 0.42
		vertical[(axis + 2) % 3] = 0.42
		var face := cell + normal * 0.42
		var polygon := PackedVector2Array()
		for point in [face - horizontal - vertical, face + horizontal - vertical,
				face + horizontal + vertical, face - horizontal + vertical]:
			var local: Vector3 = basis.transposed() * point
			polygon.append(center + Vector2(local.x, -local.y) * 8.1)
		var fill := (Color("#5a8c83") if cell == Vector3.ZERO else Color("#32494c")).lerp(ink, 0.13 * axis)
		draw_colored_polygon(polygon, fill)
		polygon.append(polygon[0])
		draw_polyline(polygon, ink, 0.85, true)
