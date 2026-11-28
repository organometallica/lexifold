extends RefCounted

var window: Window
var path: String
var windowed_rect := Rect2i()


func supported() -> bool:
	return not OS.has_feature("mobile") and not OS.has_feature("web") and DisplayServer.get_name() != "headless"


func configure(root: Window, settings_path: String) -> void:
	window = root
	path = settings_path
	if not supported():
		return
	var config := ConfigFile.new()
	config.load(path)
	windowed_rect = config.get_value("display", "windowed_rect", Rect2i(window.position, window.size))
	if bool(config.get_value("display", "fullscreen", false)):
		window.mode = Window.MODE_FULLSCREEN


func fullscreen() -> bool:
	return window != null and window.mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]


func set_fullscreen(value: bool) -> void:
	if not supported() or window == null or fullscreen() == value:
		return
	if value:
		if window.mode == Window.MODE_WINDOWED:
			windowed_rect = Rect2i(window.position, window.size)
		window.mode = Window.MODE_FULLSCREEN
	else:
		window.mode = Window.MODE_WINDOWED
		var usable := DisplayServer.screen_get_usable_rect(window.current_screen)
		if usable.has_area():
			var restored := windowed_rect.size.max(Vector2i(640, 360)).min(usable.size)
			window.size = restored
			window.position = windowed_rect.position.clamp(usable.position, usable.end - restored)
	var config := ConfigFile.new()
	config.load(path)
	config.set_value("display", "fullscreen", fullscreen())
	config.set_value("display", "windowed_rect", windowed_rect)
	config.save(path)
