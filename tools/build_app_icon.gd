extends SceneTree

const SOURCE := "res://assets/branding/lexifold.svg"
const OUTPUT := "res://assets/branding/lexifold"
const SIZES := [16, 24, 32, 48, 64, 128, 256]


func _initialize() -> void:
	var source := FileAccess.get_file_as_string(SOURCE)
	var images: Array[PackedByteArray] = []
	for edge: int in SIZES:
		var image := Image.new()
		if image.load_svg_from_string(source, edge / 96.0) != OK:
			quit(1)
			return
		image.resize(edge, edge, Image.INTERPOLATE_LANCZOS)
		images.append(image.save_png_to_buffer())
	var png := FileAccess.open(OUTPUT + ".png", FileAccess.WRITE)
	png.store_buffer(images.back())
	var icon := FileAccess.open(OUTPUT + ".ico", FileAccess.WRITE)
	icon.store_16(0)
	icon.store_16(1)
	icon.store_16(SIZES.size())
	var offset := 6 + SIZES.size() * 16
	for index in SIZES.size():
		var edge: int = SIZES[index]
		icon.store_8(edge % 256)
		icon.store_8(edge % 256)
		icon.store_16(0)
		icon.store_16(1)
		icon.store_16(32)
		icon.store_32(images[index].size())
		icon.store_32(offset)
		offset += images[index].size()
	for data in images:
		icon.store_buffer(data)
	quit()
