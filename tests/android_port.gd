extends SceneTree

const Screen := preload("res://scenes/main.tscn")
const Phase := LexifoldRunState.Phase
var screen: LexifoldPracticeScreen
var failures := 0
var checks := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var prefix := "user://android-fixture-%d" % OS.get_process_id()
	root.size = Vector2i(1600, 720)
	screen = Screen.instantiate()
	screen.mobile_short_edge_override = 390
	screen.settings_path = prefix + ".cfg"
	screen.standard_checkpoint_path = prefix + ".dat"
	root.add_child(screen)
	screen.start_standard(68, LexifoldRunState.Difficulty.NORMAL, false, "infinite", true)
	await process_frame
	await process_frame
	_check(screen._phone_layout and screen._touch_dock.is_visible_in_tree(), "Phone shows construction actions")
	_check(screen.confirm_button.get_parent() == screen._touch_dock and screen.confirm_button.is_visible_in_tree(),
		"Confirm stays available with tools closed")
	_check(screen.view.get_global_rect().end.y <= screen._rack_panel.get_global_rect().position.y + 1.0
		and screen._touch_dock.get_global_rect().end.y <= screen.get_global_rect().end.y,
		"Viewport and complete touch rack fit the simulated phone")
	_check(screen._turns_panel.visible and screen._turns_panel.mouse_filter == Control.MOUSE_FILTER_IGNORE,
		"Turn counter remains visible and does not intercept placement")
	_check(LexifoldPracticeScreen._safe_insets(Rect2i(0, 0, 1600, 800), Rect2i(80, 20, 1480, 760), Vector2(1280, 640))
		== Vector4i(64, 16, 32, 16), "Physical cutout and navigation margins convert to canvas units")
	await _capture("phone")

	var before := screen.session.run.save_bytes()
	screen._toggle_board_tools()
	_check(screen._sidebar.is_visible_in_tree() and screen.confirm_button.is_visible_in_tree(), "Phone tools reveal map without hiding Confirm")
	screen._mobile_back()
	_check(not screen._board_tools_drawer.visible and screen.session.run.save_bytes() == before, "System Back closes tools without changing the run")
	var tile_button := screen.rack_buttons[3]
	var point := tile_button.get_global_rect().get_center()
	_touch(point, true)
	_touch(point, false)
	_check(screen.session.selected_id == tile_button.tile_id, "Native touch selects a physical rack instance")
	var cell_point := screen.view.screen_at(Vector3i.ZERO)
	screen.view.route_touch_camera(_touch_event(cell_point, true))
	screen.view.route_touch_camera(_touch_event(cell_point, false))
	_check(screen.session.provisional_at(Vector3i.ZERO) != null and screen.session.state.board.size() == 0,
		"Tap-to-place remains provisional")
	_check(screen.session.run.save_bytes() == before, "Touch drafts do not advance the authoritative checkpoint")
	screen._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	screen._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	_check(screen.session.provisional_at(Vector3i.ZERO) != null, "Ordinary backgrounding keeps a draft in memory")
	screen._mobile_back()
	_check(screen._pause.visible and screen.session.provisional_at(Vector3i.ZERO) != null, "Back pauses instead of discarding the draft")
	screen._mobile_back()
	screen.dispatch(LexifoldPracticeScreen.Action.CLEAR)
	_check(screen.session.draft.placements.is_empty(), "Phone uses shared draft cancellation")

	screen.mobile_short_edge_override = 800
	root.size = Vector2i(1280, 800)
	screen._layout_for_window()
	await process_frame
	await process_frame
	_check(not screen._phone_layout and screen._sidebar.get_parent() == screen._body, "Tablet keeps persistent side tools")
	_check(screen._minimap_panel.is_visible_in_tree() and screen.confirm_button.is_visible_in_tree(), "Tablet map and Confirm remain individually accessible")
	await _capture("tablet")

	screen.mobile_short_edge_override = 390
	root.size = Vector2i(960, 540)
	screen._layout_for_window()
	await process_frame
	await process_frame
	await _check_intermission()

	var payload := "{\"schema\":3}".to_utf8_buffer()
	var document := prefix + ".json"
	_check(LexifoldPracticeScreen._write_document(document, payload) and FileAccess.get_file_as_bytes(document) == payload,
		"Shared document writer preserves bytes")
	_check(not LexifoldPracticeScreen._write_document("user://missing-android-test-folder/report.json", payload),
		"Document writer rejects an inaccessible destination")
	for path in [document, screen.standard_checkpoint_path, screen.standard_checkpoint_path + ".backup", screen.settings_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	print("Android port fixtures: %d passed, %d failed." % [checks - failures, failures])
	quit(1 if failures else 0)


func _check_intermission() -> void:
	var rules := screen.session.rules
	var lexicon := LexifoldLexicon.load_bundled()
	var state := screen.session.run.read_state()
	state.phase = Phase.REWARD
	state.economy.earned = 180
	state.economy.letter = "B"
	state.economy.catalyst = "H"
	var offers: Array[Dictionary] = []
	for id in ["frontier", "capital", "overclock", "mirror", "steward"]:
		offers.append({"id": id, "kind": "boon", "category": rules.boon_category(id),
			"rarity": rules.boon_rarity(id), "level": 1, "targets": []})
	var tile_id := state.rack.tiles[0].instance_id
	offers.insert(0, {"id": "gilded", "kind": "enchantment", "category": "enchantment",
		"rarity": "", "level": 1, "targets": [tile_id]})
	for count in range(3, 7):
		state.pending_offers.assign(offers.slice(0, count))
		screen._begin_session(LexifoldRunController.new(state, rules, lexicon))
		await process_frame
		var row := screen._reward_scroll.get_child(0)
		_check(row.get_child_count() == count and row.get_child(0).size.x < 230,
			"A nonoverlapping horizontal deck retains %d offers" % count)
		for card: Button in row.get_children():
			if card.text.contains("Gilded"):
				card.pressed.emit()
				break
		var target: OptionButton
		for control in screen._progress_box.get_children():
			if control is OptionButton:
				target = control
		_check(target != null and target.visible and screen.session.state.phase == Phase.REWARD,
			"Inspecting an enchantment shows its target without consuming the reward")
		if target == null or target.item_count < 2:
			continue
		target.select(1)
		target.item_selected.emit(1)
		var save := screen.session.run.save_bytes()
		if count == 6:
			await _capture("rewards")
		screen._switch_exchange(true)
		if count == 6:
			await _capture("exchange")
		screen._mobile_back()
		_check(screen.session.run.save_bytes() == save and screen._selected_reward.id == "gilded"
			and screen._reward_target_id == tile_id, "Shop Back retains offer, target and authoritative state")


func _capture(name: String) -> void:
	if "--capture" not in OS.get_cmdline_user_args() or DisplayServer.get_name() == "headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_png("res://builds/m4a/windows-fixture-" + name + ".png") == OK,
		"Capture simulated layout " + name)


func _touch(point: Vector2, pressed: bool) -> void:
	screen._input(_touch_event(point, pressed))


func _touch_event(point: Vector2, pressed: bool) -> InputEventScreenTouch:
	var event := InputEventScreenTouch.new()
	event.position = point
	event.pressed = pressed
	return event


func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: ", description)
