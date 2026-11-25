extends SceneTree

const Screen := preload("res://scenes/main.tscn")
var screen: LexifoldPracticeScreen
var checks := 0
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1280, 720)
	screen = Screen.instantiate()
	var prefix := "user://platform-test-%d" % OS.get_process_id()
	screen.settings_path = prefix + ".cfg"
	screen.practice_checkpoint_path = prefix + ".json"
	root.add_child(screen)
	screen.start_practice(71089728, -1, true)
	await process_frame
	await process_frame
	var before := screen.session.state.draw_rng.state
	var rack_point := screen.rack_buttons[4].get_global_rect().get_center()
	var target := screen.view.get_global_transform_with_canvas() * screen.view.screen_at(Vector3i.ZERO)
	var finger := target + Vector2(0, 52)
	_touch(rack_point, true)
	_drag(finger)
	_expect(screen.view._drop_cell == Vector3i.ZERO, "Touch footprint uses offset picking")
	_touch(finger, false)
	_expect(screen.session.provisional_at(Vector3i.ZERO) != null, "Touch drag places at the previewed cell")
	_expect(screen.session.state.board.size() == 0, "Touch placement remains provisional")
	screen.dispatch(LexifoldPracticeScreen.Action.CLEAR)
	_touch(rack_point, true)
	_drag(finger)
	_touch(target, true, 1)
	_touch(finger, false)
	_touch(target, false, 1)
	_expect(screen.session.draft.placements.is_empty(), "A second finger cancels a tile drop")
	_touch(rack_point, true)
	_drag(finger)
	screen._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	_touch(finger, false)
	_expect(screen._touch_preview == null and screen.session.draft.placements.is_empty(), "Suspending cancels a partial gesture")
	screen._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	screen.dispatch(LexifoldPracticeScreen.Action.SELECT_CELL, Vector3i.ZERO)
	_expect(screen.session.cursor_selected, "Shared gameplay actions resume after foregrounding")
	screen._resume_practice()
	_expect(screen.session.state.seed == 71089728 and screen.session.state.draw_rng.state == before, "Practice checkpoint preserves the run and draws")
	_expect(screen.session.draft.placements.is_empty(), "Practice resume starts with no unfinished draft")
	_pad(JOY_BUTTON_BACK)
	_expect(screen.input_device == "controller" and screen._visibility_buttons[screen._visibility_mode].has_focus(),
		"Controller can enter HUD focus")
	_pad(JOY_BUTTON_B)
	_expect(screen.view.has_focus(), "Controller can return from HUD to the board")
	_pad(JOY_BUTTON_LEFT_STICK)
	var order := screen.session.rack_order.duplicate()
	_pad(JOY_BUTTON_DPAD_UP)
	_expect(screen.session.rack_order != order and screen.session.state.draw_rng.state == before,
		"Controller rack rearrangement keeps the draw stream")
	var key := InputEventKey.new()
	key.keycode = KEY_RIGHT
	key.pressed = true
	screen._input(key)
	_expect(screen.input_device == "keyboard" and screen._focus_zone == 0,
		"Keyboard switches input back to construction")
	for dimensions in [Vector2i(1280, 800), Vector2i(1280, 720), Vector2i(1024, 768), Vector2i(896, 414)]:
		root.size = dimensions
		await process_frame
		await process_frame
		_expect(screen.view.size.x > 0.0 and screen.view.size.y > 0.0 and screen.confirm_button.is_visible_in_tree(), "Placement controls remain visible at %s" % dimensions)
		if "--capture" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			var image := root.get_texture().get_image()
			var filename := "res://builds/m4/layout-%dx%d.png" % [dimensions.x, dimensions.y]
			_expect(image.save_png(filename) == OK, "Capture %s" % filename)
	for path in [screen.practice_checkpoint_path, screen.practice_checkpoint_path + ".backup", screen.settings_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	print("Platform interaction: %d passed, %d failed" % [checks - failures, failures])
	quit(1 if failures else 0)


func _pad(button: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = true
	screen._input(event)


func _touch(point: Vector2, pressed: bool, index := 0) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = point
	event.pressed = pressed
	screen._input(event)


func _drag(point: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.position = point
	screen._input(event)


func _expect(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: ", description)
