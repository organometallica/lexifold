extends SceneTree

const Main := preload("res://scenes/main.tscn")
const Economy := preload("res://scripts/systems/xp_economy.gd")
const Score := preload("res://scripts/core/score_number.gd")
var screen: LexifoldPracticeScreen
var checks := 0
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1280, 720)
	screen = Main.instantiate()
	screen.mobile_short_edge_override = 390
	var temp := "user://handheld-test-%d" % OS.get_process_id()
	screen.settings_path = temp + ".cfg"
	screen.standard_checkpoint_path = temp + ".dat"
	root.add_child(screen)
	screen._guidance_status = "skipped"
	screen.start_standard(68, LexifoldRunState.Difficulty.NORMAL, false, "infinite", true)
	await process_frame
	await process_frame
	var initial := screen.session.run.save_bytes()
	var cursor := screen.session.cursor
	var target: Vector2 = screen.view.get_global_transform_with_canvas() * screen.view.screen_at(cursor)
	_touch(target, true)
	screen._advance_direction_hold(0.39)
	_check(not screen._direction_wheel.visible, "A short press does not open direction")
	screen._advance_direction_hold(0.02)
	_check(screen._direction_wheel.visible and screen._direction_steps.size() == 4, "Stationary hold opens four signed directions")
	_check(screen.view.get_global_rect().encloses(screen._direction_wheel.get_global_rect()), "Wheel fits inside the safe construction area")
	await _capture("direction-wheel")
	_touch(target, false)
	var chosen := screen._direction_steps[1]
	screen._direction_buttons[1].pressed.emit()
	_check(not screen._direction_wheel.visible and screen.session.cursor == cursor and screen.session.entry_sign == -1,
		"Selection preserves the cursor and closes the wheel")
	_check(chosen == -Vector3i.RIGHT and screen.session.run.save_bytes() == initial, "Face-on left chooses negative X without modifying the run")
	_touch(target, true)
	var drag := InputEventScreenDrag.new()
	drag.position = target + Vector2(25, 0)
	screen._input(drag)
	screen._advance_direction_hold(0.5)
	_check(not screen._direction_wheel.visible, "Movement cancels the direction hold")
	_touch(target, false)
	_touch(target, true)
	_touch(target + Vector2(30, 15), true, 1)
	screen._advance_direction_hold(0.5)
	_touch(target, false)
	_touch(target, false, 1)
	_check(not screen._direction_wheel.visible, "Two fingers cancel the direction hold")
	var rack := screen.rack_buttons[3].get_global_rect().get_center()
	_touch(rack, true)
	screen._advance_direction_hold(0.5)
	_check(not screen._direction_wheel.visible, "Holding a rack tile does not open direction")
	_touch(rack, false)
	screen.session.select_tile(0)
	screen._focus_board()
	var prior_cursor := screen.session.cursor
	screen._pad_cursor(Vector2(0.25, 0), 0.01)
	_check(screen.session.cursor == prior_cursor, "Sub-deadzone stick does not move the cursor")
	screen._pad_cursor(Vector2(0.9, 0), 0.01)
	var moved := screen.session.cursor
	screen._pad_cursor(Vector2(0.9, 0), 0.1)
	_check(moved != prior_cursor and screen.session.cursor == moved, "Initial cursor repeat is delayed")
	screen._pad_cursor(Vector2(0.9, 0), 0.24)
	_check(screen.session.cursor != moved, "Held stick repeats after the delay")
	_pad(JOY_BUTTON_BACK)
	_check(screen._focus_zone == 2 and screen._board_tools_drawer.visible, "View opens phone Board tools and HUD focus")
	_pad(JOY_BUTTON_B)
	_pad(JOY_BUTTON_LEFT_STICK)
	_check(screen._focus_zone == 1 and screen.rack_buttons[screen._pad_slot].has_focus(), "L3 establishes visible rack focus")
	_pad(JOY_BUTTON_LEFT_STICK)
	screen._open_direction()
	_pad(JOY_BUTTON_DPAD_DOWN)
	_check(not screen._direction_wheel.visible and screen.view.has_focus(), "D-pad direction closes wheel and restores board focus")
	var before_dialog := screen.session.cursor
	screen._settings_dialog.popup_centered()
	_pad(JOY_BUTTON_DPAD_RIGHT)
	_pad(JOY_BUTTON_A)
	_check(screen.session.cursor == before_dialog and screen.session.draft.placements.is_empty(), "Settings isolates gameplay input")
	screen._settings_dialog.hide()
	screen._joy_connection_changed(0, false)
	_check(screen._pad_device == -1 and not screen._pad_primary_held, "Disconnect clears the held controller state")
	_touch(target, true)
	_touch(target, false)
	_check(screen.input_device == "touch" and screen.session.run.save_bytes() == initial, "Switching to touch preserves the authoritative run")

	var state := screen.session.run.read_state()
	var cat := _cat(state)
	var slot := state.rack.tiles.find(state.rack.tile_by_id(cat.placements[0].tile_id))
	screen.session.focus_cell(Vector3i.ZERO)
	screen.session.select_tile(state.rack.tiles[slot].instance_id)
	_pad(JOY_BUTTON_A)
	_check(screen.session.draft.placements.size() == 1, "Controller places a tile through the shared draft")
	screen._open_direction()
	_pad(JOY_BUTTON_DPAD_RIGHT)
	_check(screen.session.draft.placements.size() == 1, "Direction selection preserves a compatible draft")
	_pad(JOY_BUTTON_X)
	_check(screen.session.draft.placements.is_empty(), "Controller undoes a draft tile")
	screen.session.clear()
	_check(screen.session.deliver_hint(cat, state.revision), "Fixture purchases a valid Revelation")
	screen._hint_visible = true
	screen._refresh()
	var paid := screen.session.state.insight
	_check(screen.confirm_button.visible and screen.confirm_button.text == "Adopt Word" and not screen._board_tools_drawer.visible,
		"Adopt is the primary button with Board tools closed")
	await _capture("adopt-word")
	screen._clear()
	_check(screen.confirm_button.text.begins_with("Confirm") and screen.session.state.insight == paid, "Dismiss returns to construction")
	screen._hint_visible = true
	screen._refresh()
	_pad(JOY_BUTTON_Y, true, false)
	_check(screen.session.draft.placements.size() == 3 and screen.session.state.board.size() == 0 and screen.confirm_button.text.begins_with("Confirm"),
		"First controller primary action adopts without committing")
	_pad(JOY_BUTTON_Y, true, false)
	_check(screen.session.state.board.size() == 0 and screen.session.state.insight == paid, "Repeated press event cannot commit or charge again")
	_pad(JOY_BUTTON_Y, false)
	_pad(JOY_BUTTON_Y)
	_check(screen.session.state.board.size() == 3 and screen.session.state.turn.index == 1 and screen.session.state.insight == paid,
		"A deliberate second press commits once")
	_check(screen._active_hint() == null, "Committed turn invalidates the previous preview")
	await _controller_intermission()
	_balance()
	for path in [temp + ".cfg", temp + ".dat", temp + ".dat.backup"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	print("Handheld refinement: %d passed, %d failed" % [checks - failures, failures])
	quit(int(failures > 0))


func _controller_intermission() -> void:
	var run := screen.session.run
	var rules := run.content()
	var lexicon := LexifoldLexicon.load_bundled()
	var state := run.read_state()
	state.phase = LexifoldRunState.Phase.REWARD
	state.turn.index = 6
	state.turn.scheduled_plane = rules.plane_for_turn(6)
	state.economy.earned = 180
	state.economy.letter = "B"
	state.economy.catalyst = "H"
	state.pending_offers.assign([{"id": "burnout", "kind": "boon", "category": "placement",
		"rarity": "rare", "level": 1, "targets": []}])
	screen._begin_session(LexifoldRunController.new(state, rules, lexicon))
	await process_frame
	var row := screen._reward_scroll.get_child(0)
	var rare_card := row.get_child(0) as Button
	_check(rare_card.text.contains("Rare"), "Reward UI identifies the new rarity")
	rare_card.grab_focus()
	await _feed_pad(JOY_BUTTON_A)
	_check(screen._selected_reward.get("id") == "burnout", "Controller activates the focused reward card")
	var entrance := _find_button(screen._progress_box, "Go to Shop")
	entrance.grab_focus()
	await _feed_pad(JOY_BUTTON_A)
	_check(screen._exchange_page, "Controller enters the Exchange")
	var purchase := _find_button(screen._progress_box, "Letter pack")
	_check(purchase != null, "Exchange shows letter pack action")
	if purchase == null:
		return
	purchase.grab_focus()
	await _feed_pad(JOY_BUTTON_A)
	_check(screen._modal.visible, "Controller purchase opens an explicit confirmation")
	screen._modal.get_ok_button().grab_focus()
	await _feed_pad(JOY_BUTTON_A)
	_check(screen.session.state.economy.spent == 25, "Controller confirms purchase")
	await _feed_pad(JOY_BUTTON_B)
	_check(not screen._exchange_page and screen._selected_reward.get("id") == "burnout", "Controller Back restores reward selection")


func _find_button(parent: Node, phrase: String) -> Button:
	for child in parent.get_children():
		if child is Button and child.text.contains(phrase):
			return child
		var candidate := _find_button(child, phrase)
		if candidate != null:
			return candidate
	return null


func _feed_pad(button: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	var release := event.duplicate() as InputEventJoypadButton
	release.pressed = false
	Input.parse_input_event(release)
	await process_frame


func _capture(name: String) -> void:
	if "--capture" not in OS.get_cmdline_user_args() or DisplayServer.get_name() == "headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_png("res://builds/m4a1/" + name + ".png") == OK, "Capture " + name)


func _cat(state: LexifoldRunState) -> LexifoldPlacementDraft:
	var draft := LexifoldPlacementDraft.new(LexifoldGrid.Axis.X, 0)
	for index in 3:
		for tile in state.rack.tiles:
			if tile.letter == "CAT"[index]:
				draft.place(Vector3i(index, 0, 0), tile.instance_id)
				break
	return draft


func _balance() -> void:
	var rules := LexifoldRulesContent.load_bundled().formatted("infinite")
	var lexicon := LexifoldLexicon.load_bundled()
	var run := LexifoldRunController.start(68, rules, lexicon, LexifoldRunState.Mode.STANDARD,
		LexifoldRunState.Difficulty.NORMAL, true, true, true, true)
	_check(rules.boon_rarity("burnout") == "rare" and rules.boon_level_cap("burnout") == 2,
		"Burnout is Rare with both existing levels")
	var state := run.read_state()
	_check("burnout" in run._economy_candidates("placement") and run._offer_rarity("burnout") == "rare",
		"Reward generator places Burnout in the Rare pool")
	state.boons.append("burnout")
	state.boon_state.burnout = {"stage": 0}
	for trial in [[0, 1, 80], [1, 1, 70], [8, 1, 0], [8, 2, 40], [12, 2, 0]]:
		state.stage_index = trial[0]
		state.boon_levels.burnout = trial[1]
		var score := LexifoldRunController.new(state, rules, lexicon).preview(_cat(state))
		var amount := 0
		for event in score.score_events:
			if event.get("source") == "burnout":
				amount += int(event.points)
		_check(score.valid() and amount == trial[2], "Burnout placement bonus %s" % str(trial))
	state.stage_index = 0
	state.boon_levels.burnout = 2
	var flat: Variant = LexifoldRunController.new(state, rules, lexicon).preview(_cat(state)).total
	state.used_blessings.append("amplification")
	var multiplied: Variant = LexifoldRunController.new(state, rules, lexicon).preview(_cat(state)).total
	_check(multiplied == Score.multiply(flat, rules.effect("amplification_factor")),
		"Amplification multiplies the placement subtotal after Burnout")
	state.used_blessings.clear()
	state.phase = LexifoldRunState.Phase.REWARD
	state.boons.clear()
	state.boon_state.clear()
	state.boon_levels.clear()
	state.pending_offers.append({"id": "burnout", "kind": "boon", "level": 1, "rarity": "uncommon", "targets": []})
	var snapshot := LexifoldRunCodec.snapshot(state, rules, lexicon)
	snapshot.powers.hash = LexifoldRunCodec.PRE_BURNOUT_RARITY_HASH
	var migrated := LexifoldRunCodec.restore(snapshot, rules, lexicon)
	_check(migrated != null and migrated.pending_offers == state.pending_offers and migrated.reward_rng.state == state.reward_rng.state,
		"Previous Infinite checkpoint retains the sealed offer and reward RNG")
	for stage_index in [1, 7, 19]:
		var stage_target: Variant = rules.stage_target(stage_index, 1)
		var bonus := 6 * 70
		var original: Variant = Economy.award(stage_target, stage_target)
		var improved: Variant = Economy.award(Score.add(stage_target, bonus), stage_target)
		var substantial := 0
		for elapsed in range(1, 9):
			var target: Variant = rules.stage_target(stage_index + elapsed - 1, 1)
			if 6 * maxi(0, 80 - 10 * elapsed) >= float(target) * 0.05:
				substantial += 1
		print("Burnout target-matched baseline fixture ", JSON.stringify({
			"stage": stage_index + 1, "target": stage_target, "bonus": bonus,
			"bonus_percent": 100.0 * bonus / float(stage_target), "stages_at_least_5_percent": substantial, "baseline_xp": original, "xp_with_burnout": improved,
			"weights_before": Economy.weights(original), "weights_after": Economy.weights(improved)}))


func _pad(button: JoyButton, pressed := true, release := true) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = pressed
	screen._input(event)
	if pressed and release:
		_pad(button, false)


func _touch(point: Vector2, pressed: bool, index := 0) -> void:
	var event := InputEventScreenTouch.new()
	event.position = point
	event.pressed = pressed
	event.index = index
	screen._input(event)


func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: ", description)
