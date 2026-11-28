extends SceneTree

func _initialize() -> void:
	var arguments := OS.get_cmdline_user_args()
	if arguments.size() not in [1, 2]:
		quit(1)
		return
	var output := FileAccess.open(arguments[0], FileAccess.WRITE)
	if output == null:
		quit(1)
		return
	output.store_string("LEXIFOLD CLOSED ALPHA — THIRD-PARTY NOTICES\n\n")
	output.store_string("Godot Engine " + Engine.get_version_info().string + "\n\n")
	output.store_string(Engine.get_license_text() + "\n\n")
	for component in Engine.get_copyright_info():
		output.store_string(String(component.name) + "\n")
		for part in component.parts:
			for notice in part.copyright:
				output.store_string(String(notice) + "\n")
			output.store_string("License: " + String(part.license) + "\n")
		output.store_string("\n")
	for name in Engine.get_license_info():
		output.store_string(String(name) + "\n" + String(Engine.get_license_info()[name]) + "\n\n")
	output.store_string("SCOWL 2020.12.07 dictionary and component notices\n\n")
	output.store_string(FileAccess.get_file_as_string("res://data/licenses/SCOWL.txt"))
	if arguments.size() == 2 and arguments[1] == "--presentation":
		output.store_string("\n\nMusic: \"Lost Spaceship's Signal\" by DavidKBD, from Pink Bloom Synthwave Music Pack.\nSource: https://davidkbd.itch.io/pink-bloom-synthwave-music-pack\nLicense: Creative Commons Attribution 4.0 International\nhttps://creativecommons.org/licenses/by/4.0/\nAudio is unmodified; looping is controlled by the game.\n")
	output.flush()
	quit(0 if output.get_error() == OK else 1)
