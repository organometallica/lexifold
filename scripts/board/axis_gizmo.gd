class_name LexifoldAxisGizmo
extends Control

var orientation := Basis.IDENTITY
var plane := -1
const PALETTE := [Color("#ffbc95"), Color("#9be3c9"), Color("#b4cef6")]


func present(basis: Basis, active: int) -> void:
	orientation = basis
	plane = active
	queue_redraw()


func _draw() -> void:
	var center := Vector2(37, 39)
	draw_circle(center, 32, Color("#172c31e8"))
	var font := get_theme_default_font()
	for axis in 3:
		var direction := orientation.transposed() * Vector3(LexifoldGrid.POSITIVE_STEPS[axis])
		var projected := Vector2(direction.x, -direction.y)
		var color: Color = PALETTE[axis]
		var endpoint := center + projected * 23.0
		var text_point := endpoint + projected.normalized() * 5.0 + Vector2(-4, 4)
		if projected.length() < 0.12:
			draw_circle(center, 2.5, color)
			text_point = center + Vector2(-13, 14)
		else:
			draw_line(center, endpoint, color, 1.5, true)
			draw_circle(endpoint, 1.7, color)
		draw_string(font, text_point, LexifoldGrid.Axis.keys()[axis],
			HORIZONTAL_ALIGNMENT_LEFT, -1, 12, color)
	if plane >= 0:
		draw_string(font, Vector2(28, 76), LexifoldGrid.PlacementPlane.keys()[plane],
			HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#dcebe6"))
