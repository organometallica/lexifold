extends SceneTree

const Scene := preload("res://scenes/main.tscn")
const X := Vector3i(1, 0, 0)
const Y := Vector3i(0, 1, 0)
const Z := Vector3i(0, 0, 1)
const CENTER := Vector3i.ZERO
const SEED := 71089728

var screen: LexifoldPracticeScreen
var checks := 0
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		root.size = Vector2i(1280, 720)
	screen = Scene.instantiate()
	screen.settings_path = "user://lexifold_m30_test_%d.cfg" % OS.get_process_id()
	root.add_child(screen)
	await _frames()
	var start := _button_named(screen, "Start practice")
	_expect(start != null and start.is_visible_in_tree(), "Main menu has a visible Practice entry")
	var developer := _button_named(screen, "Developer diagnostics")
	_click(developer.get_global_rect().get_center())
	await _frames()
	var demo_seed := _button_named(screen, "Use CAT / BAT / MAP seed")
	_click(demo_seed.get_global_rect().get_center())
	_click(start.get_global_rect().get_center())
	await _frames()
	_expect(screen.session != null and screen.session.state.seed == SEED, "Menu applies the selected seed")
	if screen.session == null:
		quit(1)
		return
	var session := screen.session
	var view := screen.view
	if root.size.x < 1000:
		_expect(screen._details_button.is_visible_in_tree() and not screen._preview.visible and
			screen.confirm_button.is_visible_in_tree(), "Narrow layout collapses details and keeps Confirm")
		_click(screen._details_button.get_global_rect().get_center())
		await _frames()
		_expect(screen._preview.visible, "Narrow layout can reveal preview details")
	_expect(view.visibility_mode == LexifoldSpatialView.Visibility.SHOW_ALL, "New app defaults to Show all")
	var before_visibility := session.run.save_bytes()
	var segments := screen._visibility_buttons
	_expect(segments.size() == 3 and segments.all(func(button: Button) -> bool:
		return button.is_visible_in_tree() and button.size.y >= 44), "Three visible full-height segments")
	_key(KEY_F4)
	_expect(root.gui_get_focus_owner() == segments[2], "F4 reaches visibility without a pointer")
	_click(segments[0].get_global_rect().get_center())
	_expect(segments[0].button_pressed and not segments[1].button_pressed and not segments[2].button_pressed,
		"Mouse activates exactly one segment")
	_key(KEY_RIGHT)
	_expect(segments[1].button_pressed and root.gui_get_focus_owner() == segments[1] and
		session.run.save_bytes() == before_visibility, "Arrow cycles segment focus without mutating run state")
	var reloaded: LexifoldPracticeScreen = Scene.instantiate()
	reloaded.settings_path = screen.settings_path
	root.add_child(reloaded)
	_expect(reloaded.view.visibility_mode == LexifoldSpatialView.Visibility.GHOST_OTHERS,
		"Visibility preference loads into a fresh screen")
	reloaded.queue_free()
	await _frames()
	screen.set_visibility(LexifoldSpatialView.Visibility.SHOW_ALL, false)
	view.grab_focus()
	await _frames()
	await _capture("visibility")
	var opening := session.run.save_bytes()
	_expect(view.committed.get_child_count() == 0 and view.camera.is_current(),
		"Playable slice camera and empty authority agree")
	for cell in [-X, CENTER, X, Y]:
		_expect(view.cell_at(view.screen_at(cell)) == cell, "XY exact screen pick %s" % str(cell))

	_key(KEY_5)
	_expect(session.selected_id == 5, "Keyboard selects a rack instance")
	_key(KEY_DELETE)
	_expect(session.selected_id == 0, "Keyboard deselects the rack tile")
	_key(KEY_5)
	_key(KEY_LEFT, true)
	_expect(session.rack_order[3] == 5 and session.run.save_bytes() == opening,
		"Rearranged rack remains presentation-only")
	_key(KEY_DELETE)
	_click_cell(-X)
	_expect(session.cursor == -X and session.cursor_armed, "Mouse arms negative start cell")
	_click_rack("C")
	_expect(session.reserved(5) and view.provisional.get_child_count() == 1 and
		session.run.save_bytes() == opening, "Mouse places a ghost without consuming its rack tile")
	_key(KEY_ENTER)
	_expect(session.state.turn.index == 0, "Enter cannot confirm an incomplete draft")
	_click_rack("A")
	_click_rack("T")
	_expect(session.preview.valid() and screen.confirm_button.text.contains("+5"),
		"Complete CAT preview and score come from engine")
	_expect(screen._score_tier == 0 and not screen._score_accent.visible, "Ordinary preview has no celebration")
	await _capture("cat-preview")
	_click_cell(CENTER)
	_expect(session.draft.placements.size() == 2 and not session.preview.valid() and
		not session.reserved(6), "Clicking a ghost returns only its rack instance")
	_click_rack("A")
	_expect(session.preview.valid(), "Correcting one gap restores the valid word")
	_key(KEY_C, false, false, 0, true)
	_expect(view.provisional.get_child_count() == 0 and session.run.save_bytes() == opening,
		"Cancel clears visuals without mutating engine")
	_key(KEY_BACKSPACE)
	_expect(session.preview.valid() and view.provisional.get_child_count() == 3,
		"Undo restores a cleared draft and its ghosts")
	_key(KEY_SPACE)
	await create_timer(0.56).timeout
	_expect(view.overview and session.preview.valid(), "Orbit inspection preserves the draft")
	_key(KEY_SPACE)
	_expect(not view.overview and session.preview.valid(), "Return immediately to construction")
	_key(KEY_ENTER)
	_expect(session.state.turn.index == 1 and view.busy and screen.confirm_button.disabled,
		"Confirm commits one turn and temporarily locks placement")
	_key(KEY_ENTER, false, true)
	_click_cell(CENTER)
	_expect(session.state.turn.index == 1 and session.draft.placements.is_empty(),
		"Repeated Enter and clicks cannot place during rotation")
	await create_timer(0.56).timeout
	_expect(not view.busy and view.committed.get_child_count() == 3 and view.provisional.get_child_count() == 0,
		"Camera finishes and visual committed state matches CAT")
	_expect(view.cell_at(view.screen_at(-Z)) == -Z, "XZ projection preserves negative logical Z")

	_key(KEY_TAB)
	_expect(session.draft.axis == LexifoldGrid.Axis.Z, "Tab chooses XZ positive Z")
	_key(KEY_DOWN)
	_key(KEY_F, false, false, 0, true)
	_click_rack("?")
	await _frames()
	_expect(screen._assign.visible and session.draft.placements.is_empty(),
		"Choosing a blank opens assignment without placing a tile")
	screen._assign.get_cancel_button().pressed.emit()
	await _frames()
	_expect(not screen._assign.visible and not session.reserved(1), "Cancel blank releases selection")
	_click_rack("?")
	await _frames()
	screen._blank_input.text = "B"
	screen._blank_input.text_submitted.emit("B")
	await _frames()
	_expect(session.cursor == Z and session.draft.placements.size() == 1,
		"Cursor advances past occupied anchor")
	_click_rack("?")
	await _frames()
	screen._blank_input.text = "T"
	screen._blank_input.text_submitted.emit("T")
	await _frames()
	_expect(session.preview.valid() and session.preview.score_events[1].kind == &"junction",
		"XZ BAT projects a Junction")
	_click(screen.confirm_button.get_global_rect().get_center())
	await create_timer(0.56).timeout
	_expect(session.state.turn.index == 2 and session.state.board.axis_count(CENTER) == 2,
		"Mouse Confirm creates the two-axis Junction")
	_expect(view.cell_at(view.screen_at(-Y)) == -Y, "YZ projection preserves negative logical Y")
	_click_cell(-Y)
	_click_rack("M")
	_click_rack("P")
	_expect(session.preview.valid() and session.preview.score_events[1].kind == &"nexus",
		"YZ MAP projects a Nexus")
	_key(KEY_ENTER)
	await create_timer(0.56).timeout
	_expect(session.state.total_score == 33 and session.state.turn.index == 3 and
		session.state.board.axis_count(CENTER) == 3, "All three planes commit to the authoritative board")

	view.show_slices(false)
	_key(KEY_1)
	_click_cell(CENTER)
	_expect(session.draft.placements.is_empty() and session.anchor == CENTER,
		"Selecting an occupied cube cannot replace it with the selected rack tile")
	_key(KEY_DELETE)
	view.show_slices(false)
	_key(KEY_BRACKETRIGHT)
	_expect(session.draft.slice == 1 and session.anchor == Z and view.committed.get_child_count() == 1,
		"Slice navigation finds positive occupied Z and hides the rest")
	_key(KEY_BRACKETLEFT)
	_key(KEY_BRACKETLEFT)
	_expect(session.draft.slice == -1 and view.cell_at(view.screen_at(-Z)) == -Z,
		"Parallel navigation reaches negative Z")
	view.show_slices(true)
	_expect(view.committed.get_child_count() == 7, "Other-slice toggle de-emphasizes without dropping cubes")
	view.show_slices(false)
	view.show_slices(true)
	_key(KEY_SPACE)
	await create_timer(0.56).timeout
	_expect(view.overview and view.committed.get_child_count() == 7, "Overview shows complete structure")
	var projection := view.camera.transform
	view.orbit(Vector2(90, 45))
	view.pan_by(Vector2(5000, 5000))
	view.zoom_by(0.03)
	_expect(view.camera.transform != projection and view.camera.size > 0, "Orbit, pan and zoom are bounded")
	_key(KEY_R, false, false, 0, true)
	_expect(view.cube_at(view.screen_at(CENTER)) is Vector3i, "After Fit the board is pickable again")
	await _capture("branch-overview")

	_key(KEY_ESCAPE)
	await _frames()
	_expect(screen._pause.visible, "Escape pauses practice")
	var frozen := session.run.save_bytes()
	_key(KEY_ENTER)
	_expect(session.run.save_bytes() == frozen, "Practice is protected while paused")
	var restart := _button_named(screen._pause, "Restart same seed…")
	restart.pressed.emit()
	await _frames()
	_expect(screen._modal.visible, "Restart requires confirmation")
	screen._modal.get_cancel_button().pressed.emit()
	await _frames()
	_expect(screen._pause.visible and session.run.save_bytes() == frozen, "Cancel restart restores pause")
	restart.pressed.emit()
	await _frames()
	screen._modal.get_ok_button().pressed.emit()
	await _frames()
	_expect(screen.session.state.board.size() == 0 and screen.session.state.seed == SEED,
		"Confirmed restart resets the same seed")
	var specs := LexifoldBoardFixtures.load_specs()
	var counts := [3, 7, 28, 210, 5, 15, 0, 1, 6, 0]
	for fixture in specs.size():
		screen.start_practice(SEED, fixture)
		await _frames()
		screen.view.reduced_motion = true
		_key(KEY_SPACE)
		_expect(screen.session.state.board.size() == counts[fixture] and
			screen.view.committed.get_child_count() == counts[fixture],
			"Load and render %s" % specs[fixture].label)
		if fixture == 3:
			await _capture("large-overview")
	# Exercise the shared touch and controller commands with injected events.
	screen.start_practice(SEED)
	await _frames()
	_touch_cell(-X)
	_expect(screen.session.cursor == -X and screen.session.cursor_armed,
		"Touch tap arms the same placement cursor")
	_pad(JOY_BUTTON_LEFT_STICK)
	for index in 4:
		_pad(JOY_BUTTON_DPAD_RIGHT)
	_pad(JOY_BUTTON_A)
	_expect(screen.session.provisional_at(-X) != null,
		"Controller rack focus places through the same draft path")
	_pad(JOY_BUTTON_X)
	_expect(screen.session.draft.placements.is_empty(), "Controller can undo")
	screen.start_practice(SEED)
	await _frames()
	_click_cell(-X)
	_click_rack("C")
	_click_rack("T")
	_click_rack("A")
	var illegal := screen.session.run.save_bytes()
	_expect(not screen.session.preview.valid() and screen.confirm_button.disabled and
		screen._preview.get_parsed_text().contains("CTA"), "Invalid word and reason are visible")
	_key(KEY_ENTER)
	_expect(screen.session.run.save_bytes() == illegal, "Invalid word cannot commit with Enter")
	_key(KEY_C, false, false, 0, true)
	screen.session.finish_editing()
	_key(KEY_X, false, false, 0, true)
	await _frames()
	_expect(screen._exchange_dialog.visible and screen._exchange_dialog.get_ok_button().disabled,
		"Exchange dialog requires at least one tile")
	screen._exchange_options.get_child(0).button_pressed = true
	screen._exchange_options.get_child(1).button_pressed = true
	screen._exchange_dialog.get_ok_button().pressed.emit()
	await _frames()
	_expect(screen.session.state.exchange_used and screen.session.state.turn.index == 0 and
		screen.session.state.rack.tile_by_id(1) == null and screen.session.state.rack.tile_by_id(2) == null,
		"Exchange uses the engine and replaces both selected instances")
	_key(KEY_F2)
	await _frames()
	_expect(screen._inspect.visible and screen._inspect_text.text.contains("Draw RNG"),
		"Developer inspection exposes seed and engine state")
	screen._inspect.get_ok_button().pressed.emit()
	await _frames()
	_key(KEY_ESCAPE)
	await _frames()
	var menu := _button_named(screen._pause, "Return to menu…")
	menu.pressed.emit()
	await _frames()
	screen._modal.get_ok_button().pressed.emit()
	await _frames()
	_expect(start.is_visible_in_tree() and not screen.view.is_visible_in_tree(),
		"Return to menu closes the practice scene")
	await _revision_flow()
	await _direct_flow()
	await _feedback_flow()
	DirAccess.remove_absolute(screen.settings_path)
	print("Lexifold interaction: %d passed, %d failed (%d checks)." % [checks - failures, failures, checks])
	quit(1 if failures else 0)


func _revision_flow() -> void:
	screen.start_practice(SEED, 6)
	await _frames()
	var session := screen.session
	var view := screen.view
	var minimap := screen.minimap
	if not minimap.is_visible_in_tree():
		_click(screen._minimap_toggle.get_global_rect().get_center())
		await _frames()
	_expect(minimap.is_visible_in_tree() and minimap.camera != view.camera and not view.angled, "Independent map and face-on opening defaults")
	var before := session.run.save_bytes()
	var rack_point := screen.rack_buttons[0].get_global_rect().get_center()
	var cell_point := _scene_cell(CENTER)
	_drag(rack_point, cell_point)
	_expect(session.provisional_at(CENTER) != null and session.reserved(session.rack_order[0]),
		"Drag rack tile into the slice and reserve it")
	_drag(_scene_cell(CENTER), _scene_cell(X))
	_expect(session.provisional_at(CENTER) == null and session.provisional_at(X) != null,
		"Drag a draft tile between cells")
	_drag(_scene_cell(X), Vector2(3, 3))
	_expect(session.provisional_at(X) != null, "Dropping outside the board and rack preserves the draft")
	_drag(_scene_cell(X), rack_point)
	_expect(session.draft.placements.is_empty() and session.run.save_bytes() == before,
		"Dropping a ghost on the rack releases it without an engine change")
	_click_cell(CENTER)
	_click_rack("S")
	_type_letters("HOZ")
	await _frames()
	_expect(session.word_error.contains("missing Z"),
		"Typing after a rack click keeps the same draft and identifies the missing letter")
	_type_letters("E")
	await _frames()
	_expect(session.preview.valid() and session.preview.primary.spelling == "SHOE" and
		session.state.turn.index == 0, "Typing the correct available letter clears the error without auto-confirm")
	_key(KEY_ENTER)
	_expect(view.busy and screen._plane_heading.text.contains("XY → XZ"),
		"Rotation explicitly shows old and new planes")
	await create_timer(0.56).timeout
	_expect(view.angled and not view.overview and session.state.turn.index == 1 and
		minimap.committed.get_child_count() == 4,
		"First placement defaults to an angled view and updates the structure map")
	for cell in [-Z, Z, -X, X, CENTER]:
		_expect(view.cell_at(view.screen_at(cell)) == cell, "Angled XZ picks exact cell %s" % str(cell))
	var layout_before := session.run.save_bytes()
	var main_camera := view.camera.transform
	var map_camera := minimap.camera.transform
	minimap.orbit(Vector2(22, 18))
	minimap.zoom_by(0.82)
	minimap.show_next_slice(true)
	_expect(minimap.camera.transform != map_camera and view.camera.transform == main_camera and
		session.draft.slice == 0 and session.run.save_bytes() == layout_before and
		minimap._display_plane() == LexifoldGrid.PlacementPlane.YZ,
		"Minimap orbit, zoom and next-plane preview leave the main view and gameplay unchanged")
	minimap.show_next_slice(false)

	# Repeat the reported clicks with X still selected. The inferred run is Z, read from low to high.
	for item in [["O", -Z], ["A", -2 * Z], ["R", -3 * Z]]:
		_click_cell(item[1])
		_click_rack(item[0])
	_expect(session.draft.axis == LexifoldGrid.Axis.Z and session.preview.primary.spelling == "SOAR" and
		session.preview.valid() and not screen._preview.get_parsed_text().contains("straight"),
		"Screen reproduces SHOE/SOAR coordinates and accepts the reverse reading")
	session.clear()
	_click_cell(CENTER)
	_key(KEY_TAB)
	_type_letters("SOAR")
	await _frames()
	_expect(session.preview.valid() and session.preview.primary.spelling == "SOAR" and
		session.draft.placements.size() == 3 and session.state.board.tile_at(CENTER).letter == "S",
		"Keyboard SOAR reuses S and reserves just O, A and R")
	await _capture("shoe-soar")
	var total: Variant = session.preview.total
	var board_labels := _value_annotations(view, true)
	_expect(board_labels > 0 and screen.rack_buttons[0].show_value, "Point values appear on draft cubes and rack")
	var original_path := screen.settings_path
	screen.settings_path = "user://lexifold_tile_values_test_%d.cfg" % OS.get_process_id()
	screen.set_tile_values(false)
	var settings := ConfigFile.new()
	_expect(settings.load(screen.settings_path) == OK and
		not settings.get_value("board", "show_tile_values", true), "Tile value preference is stored")
	DirAccess.remove_absolute(screen.settings_path)
	screen.settings_path = original_path
	_expect(_value_annotations(view, true) == 0 and not screen.rack_buttons[0].show_value and
		session.preview.total == total, "Value toggle hides annotation without changing scoring")
	screen.set_tile_values(true, false)
	_key(KEY_ESCAPE)
	_expect(session.draft.placements.is_empty() and
		session.run.save_bytes() == layout_before, "Escape cancels typing and returns all provisional reservations")

	_click_cell(X)
	_click_rack("O")
	_click_cell(X + Z)
	_click_rack("A")
	_click_cell(X * 2 - Z)
	_click_rack("R")
	var repeated := LexifoldMoveEvaluation.new(session.state.revision)
	repeated.reject(LexifoldMoveEvaluation.ErrorCode.NON_COLLINEAR, [X, Z])
	repeated.reject(LexifoldMoveEvaluation.ErrorCode.NON_COLLINEAR, [X, -Z])
	_expect(screen.validation_messages(repeated).size() == 1, "Each repeated validation message appears once")
	session.clear()
	_key(KEY_V, false, false, 0, true)
	await create_timer(0.36).timeout
	_expect(not view.angled and not view.overview and session.run.save_bytes() == layout_before,
		"Face-on mode is restored without affecting the engine")
	_key(KEY_SPACE)
	_key(KEY_SPACE)
	_expect(not view.overview and not view.busy, "Free inspection animation can be interrupted immediately")

	screen.start_practice(SEED, 1)
	await _frames()
	session = screen.session
	minimap.recenter()
	var camera_before := view.camera.transform
	var chosen: Variant = null
	for cell in session.state.board.sorted_cells():
		if cell.z != 0 and minimap.cube_at(minimap.screen_at(cell)) == cell:
			chosen = cell
			break
	if chosen is Vector3i and minimap.is_visible_in_tree():
		var point := minimap.get_global_transform_with_canvas() * minimap.screen_at(chosen)
		_click(point)
		_expect(session.draft.slice == 0 and view.camera.transform == camera_before,
			"Ordinary map click does not pick a slice")
		_click(screen._map_pick.get_global_rect().get_center())
		_click(point)
		_expect(session.draft.slice == chosen.z and not minimap.allow_anchor_pick,
			"Armed map click selects exactly one slice")
	else:
		_expect(false, "Branching map exposes a slice to pick")
	var saved := session.run.save_bytes()
	for mode in LexifoldSpatialView.Visibility.size():
		view.set_visibility_mode(mode)
		_expect(session.run.save_bytes() == saved and minimap.committed.get_child_count() == 7,
			"Visibility mode %d affects presentation only" % mode)
	view.set_visibility_mode(LexifoldSpatialView.Visibility.GHOST_OTHERS)
	screen.start_practice(SEED, 5)
	await _frames()
	await _capture("branching-map")
	screen.start_practice(SEED, 2)
	await _frames()
	for _step in 25:
		view.orbit(Vector2(12, 1))
		await process_frame
	view.select_preset(1)
	await _capture("dense-slices")


func _direct_flow() -> void:
	screen.start_practice(SEED, 7)
	await _frames()
	var session := screen.session
	var view := screen.view
	var before := session.run.save_bytes()
	_click(screen._preset_buttons[0].get_global_rect().get_center())
	_expect(view.preset_index() == 0, "Illustrated face-on preset selects construction basis")
	var transform := view.camera.transform
	var start := _scene_cell(3 * X)
	var cursor := session.cursor
	_pointer(start, true)
	var sweep := InputEventMouseMotion.new()
	sweep.position = start + Vector2(66, 30)
	sweep.global_position = sweep.position
	sweep.relative = Vector2(66, 30)
	sweep.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(sweep, true)
	_pointer(sweep.position, false)
	_expect(view.camera.transform != transform and session.cursor == cursor and
		not session.cursor_selected and session.run.save_bytes() == before,
		"Dragging empty viewport space orbits without selecting or mutating gameplay")
	_click(screen._preset_buttons[0].get_global_rect().get_center())
	_click_cell(-2 * Y)
	_key(KEY_TAB)
	_type_letters("RO")
	_expect(session.cursor == CENTER and session.draft.placements.size() == 2,
		"Typing starts directly at the selected cursor")
	_type_letters("S")
	_expect(session.cursor == Y and session.draft.placements.size() == 2,
		"Keyboard traversal does not consume the committed S")
	_key(KEY_BACKSPACE)
	_expect(session.cursor == CENTER and session.state.board.tile_at(CENTER).letter == "S",
		"Backspace reverses traversal without removing a committed cube")
	_type_letters("SE")
	_expect(session.preview.valid() and session.preview.primary.spelling == "ROSE" and
		session.draft.placements.size() == 3 and session.run.save_bytes() == before,
		"ROSE shows three reservations before explicit confirmation")
	await _capture("rose-entry")
	_key(KEY_ESCAPE)
	_expect(session.draft.placements.is_empty() and session.run.save_bytes() == before,
		"Escape returns the ROSE tiles")
	_click_cell(2 * Y)
	_key(KEY_TAB)
	_key(KEY_TAB)
	_type_letters("ROSE")
	_expect(session.entry_sign == -1 and session.preview.valid() and session.preview.primary.spelling == "ROSE",
		"Negative signed keyboard entry spells ROSE")
	_key(KEY_ENTER)
	await create_timer(0.56).timeout
	_expect(session.state.board.size() == 4 and session.state.turn.index == 1,
		"Enter explicitly commits the reverse placement")

	screen.start_practice(SEED, 1)
	await _frames()
	session = screen.session
	view.set_visibility_mode(LexifoldSpatialView.Visibility.GHOST_OTHERS)
	var candidate: Variant
	for node: MeshInstance3D in view.committed.get_children():
		var cell := Vector3i(node.position)
		if node.get_meta("ghosted", false) and view.cube_at(view.screen_at(cell)) == cell:
			candidate = cell
			_expect(node.get_child_count() > 0 and node.get_meta("glyph_alpha") > 0.70,
				"Ghosted cubes keep their glyphs")
			break
	_expect(candidate is Vector3i, "An off-slice cube is reachable by depth-aware picking")
	if candidate is Vector3i:
		var saved := session.run.save_bytes()
		session.place(session.rack_order[1], 3 * X)
		_click_cell(candidate)
		_expect(session.draft.slice == 0 and session.draft.placements.size() == 1 and
			screen._status.text.contains("before changing slices"), "Slice click protects an active draft")
		_key(KEY_ESCAPE)
		var basis := view.camera.basis
		var camera_size := view.camera.size
		_click_cell(candidate)
		_expect(session.draft.slice == candidate.z and session.cursor == candidate and
			view.camera.basis.is_equal_approx(basis) and is_equal_approx(camera_size, view.camera.size)
			and session.run.save_bytes() == saved, "Ghost click navigates to a parallel slice and preserves camera and state")
		await _capture("ghost-navigation")
	var upcoming := session.state.turn.next_plane(session.rules)
	_expect(screen._map_title.text.contains(LexifoldGrid.PlacementPlane.keys()[upcoming]) and
		screen.minimap.rotation_to.is_equal_approx(LexifoldSpatialView.construction_basis(upcoming, false)),
		"Persistent upcoming indicator uses the same target as the turn camera")
	var previous_size := root.size
	root.size = Vector2i(1100, 680)
	await _frames()
	_expect(view.size.y > 0 and screen.confirm_button.is_visible_in_tree(), "Resizing keeps viewport and Confirm visible")
	root.size = previous_size


func _feedback_flow() -> void:
	screen.start_practice(SEED, 9)
	await _frames()
	var play := screen.session
	var view := screen.view
	_click_cell(-2 * X)
	var chosen := play.cursor
	_key(KEY_UP)
	_expect(play.cursor == chosen and play.direction == LexifoldGrid.Axis.Y and play.entry_sign == 1,
		"Arrow chooses the projected direction without moving the selected cursor")
	_key(KEY_RIGHT)
	_type_letters("QUI")
	_key(KEY_UP)
	_expect(play.direction == LexifoldGrid.Axis.X and play.draft.placements.size() == 3,
		"Incompatible arrow cannot bend a draft")
	var before := play.run.save_bytes()
	var fallback_order := play.rack_order.duplicate()
	play.shuffle_rack()
	var same_ids := play.rack_order.duplicate()
	same_ids.sort()
	var sorted_before := fallback_order.duplicate()
	sorted_before.sort()
	_expect(same_ids == sorted_before and play.rack_order.slice(0, 3) == fallback_order.slice(0, 3)
		and play.run.save_bytes() == before, "Shuffle leaves reservations, identifiers, and gameplay RNG unchanged")
	_type_letters("ZZES")
	_expect(play.preview.valid() and play.preview.total >= 60 and screen._score_tier == 4,
		"Actual high score enters the highest feedback tier")
	var boundaries := [0, 14, 15, 24, 25, 39, 40, 59, 60]
	var tiers := [0, 0, 1, 1, 2, 2, 3, 3, 4]
	for index in boundaries.size():
		_expect(screen.score_tier(boundaries[index]) == tiers[index], "Score tier at %d" % boundaries[index])
	await _capture("high-preview")
	_key(KEY_ENTER)
	var awarded: Variant = play.state.total_score
	_expect(screen._scoring and awarded >= 60, "Engine commits before score transfer")
	screen._score_tween.custom_step(0.16)
	var displayed := screen._score_total.text.to_int()
	_expect(displayed > 0 and displayed < awarded and screen._score_total.scale.x > 1.0
		and screen._score_flight.visible, "Transfer counts upward and pulses without mutating committed score")
	await _capture("score-transfer")
	_click(screen._preset_buttons[0].get_global_rect().get_center())
	_expect(not screen._scoring and screen._score_total.text.contains(str(awarded)),
		"Interrupted transfer synchronizes displayed score")
	_key(KEY_ENTER)
	_expect(play.state.total_score == awarded and play.state.turn.index == 1, "Repeated confirmation cannot score twice")
	while play.state.turn.index < 30:
		play.pass_turn()
	var summary := play.summary()
	_expect(play.state.phase != LexifoldRunState.Phase.PLAYING and not play.pass_turn()
		and summary.turns == 30 and summary.words == 1 and summary.best == awarded
		and summary.cubes == 7 and summary.seed == SEED, "Practice ends at 30 and reports committed statistics")
	_expect(screen._result_actions.visible and screen._preview.visible and screen._preview.get_parsed_text().contains("30 turns"),
		"Completion exposes summary and exit actions")
	await _capture("practice-complete")

	screen.start_practice(SEED, 8)
	await _frames()
	play = screen.session
	view.set_visibility_mode(LexifoldSpatialView.Visibility.SHOW_ALL)
	_click(screen._preset_buttons[0].get_global_rect().get_center())
	var camera_from := screen.minimap.rotation_from
	var camera_to := screen.minimap.rotation_to
	_click(screen._preset_buttons[2].get_global_rect().get_center())
	view.orbit(Vector2(49, 19))
	_expect(screen.minimap.rotation_from == camera_from and screen.minimap.rotation_to == camera_to,
		"Minimap rotation is independent of presets and main orbit")
	_click(screen._preset_buttons[0].get_global_rect().get_center())
	var position := view.screen_at(3 * X)
	var data := {"lexifold_tile": play.rack_order[0]}
	_expect(view._can_drop_data(position, data) and view._drop_cell == 3 * X
		and view._target_caption.text.contains("(3, 0, 0)"), "Footprint prioritizes the active plane under an overlapping cube")
	await _capture("projected-target")
	view._drop_data(position, data)
	_expect(play.provisional_at(3 * X) != null and play.provisional_at(3 * X + 2 * Z) == null,
		"Drop uses the exact preview coordinate")
	_expect(play.preview.primary != null and play.preview.primary.cells().size() == 6,
		"Proposed word uses only physically connected cells")


func _value_annotations(view: LexifoldSpatialView, ghosts: bool) -> int:
	var found := 0
	for cube in (view.provisional if ghosts else view.committed).get_children():
		for label in cube.get_children():
			if label is Label3D and label.text.is_valid_int():
				found += 1
	return found


func _scene_cell(cell: Vector3i) -> Vector2:
	return screen.view.get_global_transform_with_canvas() * screen.view.screen_at(cell)


func _type_letters(word: String) -> void:
	for index in word.length():
		_key(word.unicode_at(index), false, false, word.unicode_at(index))


func _drag(first: Vector2, last: Vector2) -> void:
	if DisplayServer.get_name() == "headless":
		_headless_drop(first, last)
		return
	root.warp_mouse(first)
	var initial := InputEventMouseMotion.new()
	initial.position = first
	initial.global_position = first
	root.push_input(initial, true)
	_pointer(first, true)
	var previous := first
	for weight in [0.12, 0.45, 0.80, 1.0]:
		var motion := InputEventMouseMotion.new()
		motion.position = first.lerp(last, weight)
		motion.global_position = motion.position
		motion.relative = motion.position - previous
		previous = motion.position
		motion.button_mask = MOUSE_BUTTON_MASK_LEFT
		root.warp_mouse(motion.position)
		root.push_input(motion, true)
	_expect(root.gui_is_dragging(), "Native Windows drag started")
	_pointer(last, false)


func _headless_drop(first: Vector2, last: Vector2) -> void:
	# Native Godot drag queries the OS pointer; the headless driver reports (0, 0).
	var view := screen.view
	var local := view.get_global_transform_with_canvas().affine_inverse()
	var data := {}
	var source: Variant = view.cell_at(local * first)
	if source is Vector3i:
		var placement := screen.session.provisional_at(source)
		if placement != null:
			data = {"lexifold_tile": placement.tile_id, "source": source}
	else:
		for tile in screen.rack_buttons:
			if tile.get_global_rect().has_point(first):
				data = {"lexifold_tile": tile.tile_id}
				break
	if data.is_empty():
		return
	if view._can_drop_data(local * last, data):
		view._drop_data(local * last, data)
		return
	var parent: Node = screen.rack_buttons[0]
	while parent != null and not parent is LexifoldRackDropZone:
		parent = parent.get_parent()
	if parent != null and parent.get_global_rect().has_point(last) and parent._can_drop_data(last, data):
		parent._drop_data(last, data)


func _pointer(point: Vector2, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.position = point
	event.global_position = point
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	root.push_input(event, true)


func _frames() -> void:
	await process_frame
	await process_frame
	await process_frame


func _expect(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: ", description)


func _capture(name: String) -> void:
	if "--capture" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var result := root.get_texture().get_image().save_png("res://.local/m30-" + name + ".png")
		_expect(result == OK, "Capture " + name)


func _click_cell(cell: Vector3i) -> void:
	_click(screen.view.get_global_transform_with_canvas() * screen.view.screen_at(cell))


func _click_rack(face: String) -> void:
	for slot in screen.session.rack_order.size():
		var id := screen.session.rack_order[slot]
		var tile := screen.session.state.rack.tile_by_id(id)
		if tile.letter == ("" if face == "?" else face) and not screen.session.reserved(id):
			_click(screen.rack_buttons[slot].get_global_rect().get_center())
			return
	_expect(false, "Rack contains requested tile " + face)


func _click(point: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = point
	motion.global_position = point
	root.push_input(motion, true)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.global_position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event, true)
	Input.flush_buffered_events()


func _touch_cell(cell: Vector3i) -> void:
	for down in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = screen.view.get_global_transform_with_canvas() * screen.view.screen_at(cell)
		event.pressed = down
		root.push_input(event, true)
	Input.flush_buffered_events()


func _key(code: Key, shift := false, echo := false, letter := 0, control := false) -> void:
	for down in [true, false]:
		var keyboard := InputEventKey.new()
		keyboard.keycode = code
		keyboard.pressed = down
		keyboard.shift_pressed = shift
		keyboard.echo = echo
		keyboard.unicode = letter
		keyboard.ctrl_pressed = control
		Input.parse_input_event(keyboard)
	Input.flush_buffered_events()


func _pad(code: JoyButton) -> void:
	for down in [true, false]:
		var pad := InputEventJoypadButton.new()
		pad.button_index = code
		pad.pressed = down
		Input.parse_input_event(pad)
	Input.flush_buffered_events()


func _button_named(parent: Node, label: String) -> Button:
	for child in parent.get_children():
		if child is Button and child.text == label:
			return child
		var result := _button_named(child, label)
		if result != null:
			return result
	return null
