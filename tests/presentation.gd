extends SceneTree

const Screen := preload("res://scenes/main.tscn")
var checks := 0
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1280, 720)
	var screen: LexifoldPracticeScreen = Screen.instantiate()
	var prefix := "user://presentation-test-%d" % OS.get_process_id()
	screen.settings_path = prefix + ".cfg"
	screen.standard_checkpoint_path = prefix + ".dat"
	_add_screen(screen)
	await process_frame
	_expect(screen.theme.get_stylebox("focus", "Button") is StyleBoxFlat, "Shared visible focus style")
	_expect(screen._resume_standard_button.disabled, "Continue requires a saved Standard run")
	_expect(screen._audio.music.stream != null, "Bundled music loads")
	screen._audio.set_level("Music", 0.0)
	_expect(AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), "Volume zero mutes only the music bus")
	_expect(not AudioServer.is_bus_mute(AudioServer.get_bus_index("Gameplay")), "Gameplay bus is independent")
	var config := ConfigFile.new()
	config.load(screen.settings_path)
	_expect(float(config.get_value("audio", "Music")) == 0.0, "Audio gain is persistent")
	await _capture("title")
	screen._show_new_run(true)
	_expect(screen._new_run_panel.is_visible_in_tree() and not screen._menu_new_run_button.is_visible_in_tree(),
		"New Run is a distinct screen")
	screen._show_new_run(false)
	_expect(screen._menu_new_run_button.is_visible_in_tree() and not FileAccess.file_exists(screen.standard_checkpoint_path),
		"Back restores menu without creating a save")
	screen._show_new_run(true)
	await _capture("new-run")
	screen._settings_dialog.popup_centered()
	await _capture("settings")
	screen._settings_dialog.hide()
	screen.start_standard(71089728, LexifoldRunState.Difficulty.NORMAL, false, "standard")
	_expect(screen.session.cursor_selected and screen.session.cursor == Vector3i.ZERO,
		"New Standard run preselects the opening origin")
	var key := InputEventKey.new()
	key.keycode = KEY_A
	key.unicode = 65
	key.pressed = true
	screen._input(key)
	_expect(screen.session.draft.placements.size() == 1 and screen.session.state.board.size() == 0,
		"Opening input drafts a tile without a preceding click or automatic commit")
	screen.session.clear()
	var draw := screen.session.state.draw_rng.state
	var rewards := screen.session.state.reward_rng.state
	screen._update_guidance()
	_expect(screen._guide_panel.visible, "First Standard run shows guidance")
	_expect(screen._guide.text.contains("centre"), "Opening guidance describes the centre")
	await _capture("guided-gameplay")
	if "--capture" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		for dimensions in [Vector2i(1920, 1080), Vector2i(1280, 800), Vector2i(1024, 768), Vector2i(896, 414)]:
			root.size = dimensions
			await _capture("gameplay-%dx%d" % [dimensions.x, dimensions.y])
		root.size = Vector2i(1280, 720)
	screen._set_guidance("skipped")
	_expect(not screen._guide_panel.visible, "Skip immediately hides guidance")
	screen._resume_standard()
	_expect(not screen._guide_panel.visible, "Skip survives resume")
	screen._set_guidance("pending")
	_expect(screen._guide_panel.visible, "Replaying guidance restores callouts")
	_expect(draw == screen.session.state.draw_rng.state and rewards == screen.session.state.reward_rng.state,
		"Presentation leaves both RNG streams unchanged")
	if "--capture" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		screen.start_practice(71089728, 2)
		screen.set_visibility(LexifoldSpatialView.Visibility.GHOST_OTHERS, false)
		screen.view.select_preset(1)
		await _capture("dense-ghosted")
		screen.start_practice(71089728, 1)
		screen.view.select_preset(2)
		await _capture("junction-nexus")
	screen.start_standard(12345, LexifoldRunState.Difficulty.NORMAL, false, "extended")
	var first_run := screen.session.run
	_expect(screen._turns_panel._value.text == "6", "Opening countdown uses stage allowance")
	screen.input_device = "controller"
	screen._update_guidance()
	_expect(screen._guide.text.contains("press A"), "Controller wording uses actual action")
	screen.input_device = "touch"
	screen._update_guidance()
	_expect(screen._guide.text.contains("Tap"), "Touch wording uses actual action")
	screen.input_device = "keyboard"
	screen._update_guidance()
	screen._dismiss_guidance()
	_expect(not screen._guide_panel.visible, "Acknowledgment dismisses the current instruction")
	screen._set_guidance("pending")
	if "--capture" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		for remaining in range(6, 0, -1):
			var turn_state := first_run.read_state()
			turn_state.turn.index = first_run.stage_allowance() - remaining
			turn_state.turn.scheduled_plane = first_run.content().plane_for_turn(turn_state.turn.index)
			screen._begin_session(LexifoldRunController.new(turn_state, first_run.content(), LexifoldLexicon.load_bundled()))
			_expect(screen._turns_panel._value.text == str(remaining), "Countdown state " + str(remaining))
			await _capture("turns-%d" % remaining)
		var anchor := first_run.read_state()
		anchor.board.add_tile(Vector3i.ZERO, LexifoldTile.new(701, "R", 1))
		anchor.next_tile_id = 702
		anchor.turn.index = 1
		anchor.turn.scheduled_plane = first_run.content().plane_for_turn(1)
		screen._begin_session(LexifoldRunController.new(anchor, first_run.content(), LexifoldLexicon.load_bundled()))
		await _capture("guide-anchor")
		screen._begin_session(first_run)
	var fixture := screen.session.run.read_state()
	var content := screen.session.rules
	var lexicon := LexifoldLexicon.load_bundled()
	fixture.turn.index = screen.session.run.stage_allowance() - 2
	fixture.turn.scheduled_plane = content.plane_for_turn(fixture.turn.index)
	screen._begin_session(LexifoldRunController.new(fixture, content, lexicon))
	screen._update_stage_meter(false, false)
	_expect(screen._urgency_rank == 1 and screen._stage_event.text.contains("Stage at Risk"), "Two-turn urgency")
	await _capture("stage-at-risk")
	fixture.turn.index += 1
	fixture.turn.scheduled_plane = content.plane_for_turn(fixture.turn.index)
	screen._begin_session(LexifoldRunController.new(fixture, content, lexicon))
	screen._update_stage_meter(false, false)
	_expect(screen._urgency_rank == 2 and screen._stage_event.text.contains("Final Turn"), "Final-turn urgency")
	_expect(screen._turns_panel._value.text == "1", "Viewport shows authoritative final turn")
	await _capture("final-turn")
	fixture.stage_score = screen.session.run.stage_target()
	screen._begin_session(LexifoldRunController.new(fixture, content, lexicon))
	screen._update_stage_meter(false, false)
	_expect(screen._urgency_rank == 0, "Confirmed target clears urgency")
	_expect(screen._turns_panel._value.text == "1", "Confirmed target does not hide turns remaining")
	_expect(screen.view.get_children().all(func(child: Node) -> bool:
		return child.get_script() != preload("res://scripts/ui/viewport_mascot.gd")), "Mascot is not instantiated")
	screen._turns_panel.present(1, 6, true)
	_expect(screen._turns_panel._value.scale == Vector2.ONE, "Reduced-motion countdown is static")
	screen._audio.set_level("Sound Effects", 0.5)
	screen._audio.set_muted("Sound Effects", true)
	_expect(AudioServer.is_bus_mute(AudioServer.get_bus_index("Gameplay")) and AudioServer.is_bus_mute(AudioServer.get_bus_index("Interface")), "Both effect buses mute")
	screen._audio.set_muted("Sound Effects", false)
	_expect(is_equal_approx(screen._audio.level("Sound Effects"), 0.5), "Unmute retains selected gain")
	if screen._display_preferences.supported():
		var revision := screen.session.state.revision
		screen._set_fullscreen(true)
		await process_frame
		_expect(screen._display_preferences.fullscreen(), "Enters borderless fullscreen")
		screen._set_fullscreen(false)
		await process_frame
		_expect(not screen._display_preferences.fullscreen() and revision == screen.session.state.revision,
			"Leaving fullscreen preserves gameplay state")
	for path in [screen.settings_path, screen.standard_checkpoint_path, screen.standard_checkpoint_path + ".backup"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	screen.queue_free()
	await process_frame
	print("Presentation: %d passed, %d failed" % [checks - failures, failures])
	quit(1 if failures > 0 else 0)


func _add_screen(screen: Control) -> void:
	var initial := ConfigFile.new()
	initial.set_value("mascot", "visible", true)
	initial.save(screen.settings_path)
	root.add_child(screen)
	current_scene = screen


func _capture(name: String) -> void:
	if "--capture" not in OS.get_cmdline_user_args() or DisplayServer.get_name() == "headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	_expect(image.save_png("res://builds/m59/%s.png" % name) == OK, "Capture " + name)


func _expect(value: bool, description: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL: ", description)
