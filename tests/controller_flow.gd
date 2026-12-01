extends SceneTree

const Screen := preload("res://scenes/main.tscn")

var screen: LexifoldPracticeScreen
var checks := 0
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1280, 720)
	var prefix := "user://controller-flow-%d" % OS.get_process_id()
	screen = Screen.instantiate()
	screen.mobile_short_edge_override = 390
	screen.settings_path = prefix + ".cfg"
	screen.standard_checkpoint_path = prefix + ".dat"
	root.add_child(screen)
	await process_frame
	await process_frame
	var help := _button_named(screen._main_menu_panel, "How to play")
	var settings := _button_named(screen._main_menu_panel, "Settings")
	help.grab_focus()
	await _press(root, JOY_BUTTON_DPAD_RIGHT)
	_check(settings.has_focus(), "Title D-pad moves from How to play to Settings")
	_motion(root, JOY_AXIS_LEFT_X, -0.85)
	await process_frame
	_check(help.has_focus(), "Title left stick moves from Settings to How to play")
	_motion(root, JOY_AXIS_LEFT_X, 0.0)
	await _press(root, JOY_BUTTON_A)
	var help_dialog := screen.get_child(-1) as AcceptDialog
	_check(help_dialog != null and help_dialog.visible, "Controller opens How to play")
	if help_dialog != null and help_dialog.visible:
		await _press(help_dialog, JOY_BUTTON_B)
		_check(not is_instance_valid(help_dialog) or not help_dialog.visible, "B closes How to play")
	screen._menu_new_run_button.grab_focus()
	await _press(root, JOY_BUTTON_A)
	_check(screen._new_run_panel.visible, "Controller opens New Run")
	await _press(root, JOY_BUTTON_B)
	_check(screen._main_menu_panel.visible and screen._menu_new_run_button.has_focus(), "B returns to title and restores focus")

	screen.start_standard(68, LexifoldRunState.Difficulty.NORMAL, false, "infinite", true)
	screen._set_guidance("skipped")
	await process_frame
	await process_frame
	screen._focus_board()
	var origin := screen.session.cursor
	var before := screen.session.run.save_bytes()
	await _press(root, JOY_BUTTON_DPAD_LEFT)
	_check(screen.session.cursor == origin and screen.session.entry_sign == -1, "Board D-pad sets signed direction without moving the cell")
	await _press(root, JOY_BUTTON_DPAD_RIGHT)
	screen._pad_cursor(Vector2(0.85, 0), 0.01)
	_check(screen.session.cursor != origin, "Left stick moves the board cursor")
	screen._pad_cursor(Vector2.ZERO, 0.01)
	screen.session.focus_cell(origin)
	var old_width := screen.rack_buttons[0].size.x
	var old_neighbor := screen.rack_buttons[1].position.x
	await _press(root, JOY_BUTTON_A)
	_check(screen._focus_zone == 1 and screen.rack_buttons[0].has_focus(), "A on an empty cell opens the rack at that target")
	await create_timer(0.16).timeout
	_check(screen.rack_buttons[0].controller_focused and screen.rack_buttons[0].size.x > old_width
		and screen.rack_buttons[1].position.x > old_neighbor, "Focused tile grows and the neighboring tile makes room")
	await _capture("rack-focus")
	var id := screen.rack_buttons[0].tile_id
	await _press(root, JOY_BUTTON_A)
	var placed := screen.session.provisional_at(origin)
	_check(placed != null and placed.tile_id == id and screen.view.has_focus(), "A on a rack tile creates one draft cube and restores board focus")
	_check(screen.session.cursor == origin + Vector3i.RIGHT and screen.session.run.save_bytes() == before,
		"Draft advances the cursor without committing gameplay")
	_check(screen.confirm_button.icon != null, "Y glyph is available with a controller")
	await _press(root, JOY_BUTTON_A)
	_check(screen._focus_zone == 1 and screen._pad_slot == 1, "Another A opens the next available rack tile")
	var pointer := InputEventMouseButton.new()
	pointer.button_index = MOUSE_BUTTON_LEFT
	pointer.pressed = true
	pointer.position = Vector2(2, 2)
	root.push_input(pointer)
	_check(screen.confirm_button.icon == null and not screen.rack_buttons[1].controller_focused,
		"Mouse input removes controller glyphs and rack focus styling")
	screen.session.clear()

	var state := screen.session.run.read_state()
	state.rack.tiles[0] = LexifoldTile.new(state.rack.tiles[0].instance_id, "", 0, true)
	var rules := screen.session.run.content()
	screen._begin_session(LexifoldRunController.new(state, rules, LexifoldLexicon.load_bundled()))
	await process_frame
	screen.session.focus_cell(Vector3i.ZERO)
	await _press(root, JOY_BUTTON_A)
	await _press(root, JOY_BUTTON_A)
	_check(screen._assign.visible and screen._blank_choice.has_focus(), "Blank opens with focus on its letter picker")
	await _press(screen._assign, JOY_BUTTON_DPAD_DOWN)
	_check(screen._assign.get_ok_button().has_focus(), "D-pad can reach the blank OK button")
	await _press(screen._assign, JOY_BUTTON_DPAD_LEFT)
	_check(screen._assign.get_cancel_button().has_focus(), "D-pad can reach the blank Cancel button")
	await _press(screen._assign, JOY_BUTTON_A)
	_check(not screen._assign.visible and screen.session.draft.placements.is_empty(), "Cancel closes the blank picker and returns its tile")
	if screen._assign.visible:
		screen._assign.hide()
		screen._assign.canceled.emit()
		await process_frame
	await _press(root, JOY_BUTTON_A)
	_check(screen._assign.visible, "The canceled blank can be selected again")
	screen._blank_choice.select(2)
	screen._blank_choice.item_selected.emit(2)
	await _press(screen._assign, JOY_BUTTON_DPAD_DOWN)
	await _press(screen._assign, JOY_BUTTON_A)
	var blank := screen.session.provisional_at(Vector3i.ZERO)
	_check(blank != null and blank.blank_letter == "C" and screen.view.has_focus(), "Controller confirms the selected blank and returns to the board")
	if screen._assign.visible:
		screen._assign.hide()
	screen.session.clear()
	screen._show_powers()
	await process_frame
	await process_frame
	var first := screen._powers_dialog.gui_get_focus_owner()
	_check(first is Button and screen._powers_box.is_ancestor_of(first), "Blessings opens with an available blessing focused")
	await _press(screen._powers_dialog, JOY_BUTTON_DPAD_DOWN)
	var second := screen._powers_dialog.gui_get_focus_owner()
	_check(second is Button and second != first, "Blessings D-pad moves the active item")
	_motion(screen._powers_dialog, JOY_AXIS_LEFT_Y, -0.90)
	await process_frame
	_check(screen._powers_dialog.gui_get_focus_owner() == first, "Blessings left stick navigates back")
	_motion(screen._powers_dialog, JOY_AXIS_LEFT_Y, 0.0)
	await _press(screen._powers_dialog, JOY_BUTTON_B)
	_check(not screen._powers_dialog.visible, "B closes Blessings")
	for path in [prefix + ".cfg", prefix + ".dat", prefix + ".dat.backup"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	print("Controller flow: %d passed, %d failed." % [checks - failures, failures])
	quit(int(failures > 0))


func _press(window: Window, button: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = true
	window.push_input(event)
	await process_frame
	if not is_instance_valid(window):
		return
	event = event.duplicate()
	event.pressed = false
	window.push_input(event)
	await process_frame


func _motion(window: Window, axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	window.push_input(event)


func _capture(name: String) -> void:
	if "--capture" not in OS.get_cmdline_user_args() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_png("res://builds/controller-followup/" + name + ".png") == OK, "Capture " + name)


func _button_named(parent: Node, title: String) -> Button:
	for node in parent.find_children("*", "Button", true, false):
		if node.text == title:
			return node
	return null


func _check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL: ", label)
