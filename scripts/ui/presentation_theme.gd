extends RefCounted

const MINT := Color("#51d9e8")
const INK := Color("#e3edf5")


static func style(fill: Color, stroke: Color, radius: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = stroke
	box.set_border_width_all(1)
	box.set_corner_radius_all(radius)
	box.content_margin_left = 11
	box.content_margin_right = 11
	box.content_margin_top = 5
	box.content_margin_bottom = 5
	return box


static func create() -> Theme:
	var colors := Theme.new()
	colors.default_font_size = 16
	colors.set_stylebox("panel", "PanelContainer", style(Color("#18232f"), Color("#334858"), 9))
	colors.set_stylebox("normal", "Button", style(Color("#233445"), Color("#486075"), 7))
	colors.set_stylebox("hover", "Button", style(Color("#314e63"), MINT, 7))
	colors.set_stylebox("pressed", "Button", style(Color("#1e5564"), MINT, 7))
	colors.set_stylebox("disabled", "Button", style(Color("#1a2533"), Color("#354657"), 7))
	var focus := style(Color.TRANSPARENT, Color("#ffc36b"), 7)
	focus.set_border_width_all(2)
	colors.set_stylebox("focus", "Button", focus)
	colors.set_color("font_color", "Button", INK)
	colors.set_color("font_disabled_color", "Button", Color("#829896"))
	return colors
