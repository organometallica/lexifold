extends SceneTree

const Economy := preload("res://scripts/systems/xp_economy.gd")
const Solver := preload("res://scripts/core/placement_solver.gd")
const Records := preload("res://scripts/systems/local_records.gd")
const Main := preload("res://scenes/main.tscn")
var checks := 0
var failures := 0
var rules: LexifoldRulesContent
var lexicon: LexifoldLexicon


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	rules = LexifoldRulesContent.load_bundled().formatted("standard")
	lexicon = LexifoldLexicon.load_bundled()
	_crosswords()
	var run := _revised_shop()
	_records()
	if "--capture" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		await _capture(run)
	print("Alpha.5: %d passed, %d failed" % [checks - failures, failures])
	quit(1 if failures else 0)


func _crosswords() -> void:
	var run := LexifoldRunController.start(44, rules, lexicon, LexifoldRunState.Mode.STANDARD,
		LexifoldRunState.Difficulty.NORMAL, true, true, true, true)
	var state := run.read_state()
	state.board.add_tile(Vector3i.ZERO, LexifoldTile.new(1001, "R", 1))
	state.board.add_tile(Vector3i(-1, -1, 0), LexifoldTile.new(1002, "R", 1))
	state.board.add_tile(Vector3i(1, 0, -1), LexifoldTile.new(1003, "E", 1))
	state.rack.tiles.assign([LexifoldTile.new(1004, "E", 1), LexifoldTile.new(1005, "R", 1)])
	state.next_tile_id = 1006
	state.boons.append("monogram")
	state.economy.monogram = "R"
	run = LexifoldRunController.new(state, rules, lexicon)
	var draft := LexifoldPlacementDraft.new(LexifoldGrid.Axis.X, 0)
	draft.place(Vector3i(-1, 0, 0), 1004)
	var short := run.preview(draft)
	_expect(not short.valid(), "Dictionary-valid two-letter primary still fails")
	draft.place(Vector3i(1, 0, 0), 1005)
	var result := run.preview(draft)
	_expect(result.valid() and result.primary.spelling == "ERR" and result.changed_runs.size() == 3,
		"ERR with simultaneous two-letter in-plane and out-of-plane crosses")
	if result.valid():
		var bonuses := result.score_events.filter(func(event: Dictionary) -> bool: return event.get("label") == "Monogram")
		_expect(bonuses.size() == 1 and bonuses[0].points == 2 and bonuses[0].units == 1, "Only new matching R scores Monogram")
		var words := result.score_events.filter(func(event: Dictionary) -> bool: return event.kind == &"word")
		_expect(words.size() == 3, "Crossword both readable directions scored once")
	_expect(run.blessing_cost("amplification") == 4 and not run.reveal(LexifoldPlacementDraft.new(LexifoldGrid.Axis.X, 0), state.revision), "Initial price and invalid reveal")
	_expect(run.reveal(draft, state.revision) and run.blessing_cost("revelation") == 3 and run.blessing_cost("amplification") == 4,
		"Only delivered hint increments Revelation")
	_expect(run.activate_blessing("amplification", run.read_state().revision) and run.blessing_cost("amplification") == 5, "Paid Amplification increments its own price")
	var restored := LexifoldRunController.resume(run.save_bytes(), rules, lexicon)
	_expect(restored != null and restored.blessing_cost("revelation") == 3 and restored.blessing_cost("amplification") == 5,
		"Cost counters and pending powers survive reload")
	var solved := Solver.search(state, rules, lexicon, Solver.Mode.AGENT, 100000, 80)
	_expect(solved.complete and solved.moves.any(func(move: Dictionary) -> bool: return move.evaluation.primary.spelling == "ERR"),
		"Bounded small-board search exhausts the fixture and finds ERR")
	var committed := run.confirm(draft, run.read_state().revision)
	_expect(committed.valid() and committed.total == result.total * 2, "Commit preserves cross scoring and applies armed power")
	state.board.tile_at(Vector3i(1, 0, -1)).letter = "Q"
	state.board.tile_at(Vector3i(1, 0, -1)).printed_value = rules.letter_value("Q")
	_expect(not LexifoldRunController.new(state, rules, lexicon).preview(draft).valid(), "Invalid out-of-plane two-letter cross rejects")


func _revised_shop() -> LexifoldRunController:
	var run := LexifoldRunController.start(58, rules, lexicon, LexifoldRunState.Mode.STANDARD,
		LexifoldRunState.Difficulty.NORMAL, true, true, true, true)
	var state := run.read_state()
	state.turn.index = run.stage_allowance() - 1
	state.turn.scheduled_plane = rules.plane_for_turn(state.turn.index)
	state.stage_score = run.stage_target() * 10
	state.total_score = state.stage_score
	run = LexifoldRunController.new(state, rules, lexicon)
	run.pass_turn(state.revision)
	run.advance_stage_result(run.read_state().revision)
	state = run.read_state()
	_expect(Economy.price(state.economy, "letter_pack") == 25 and Economy.price(state.economy, "catalyst_pack") == 65 and Economy.price(state.economy, "slots") == 60, "Alpha.5 prices")
	var before := state.pending_offers.duplicate(true)
	_expect(run.buy_exchange_item("slots", state.revision), "Buy permanent upgrade")
	state = run.read_state()
	_expect(state.pending_offers.size() == 4 and state.pending_offers.slice(0, 3) == before, "Preserve cards while appending a slot")
	var resumed := LexifoldRunController.resume(run.save_bytes(), rules, lexicon)
	_expect(resumed != null and not resumed.buy_exchange_item("reservoir", state.revision), "Reload cannot bypass cross-category cap")
	_expect(run.buy_exchange_item("letter_pack", state.revision), "Tile stock unaffected by cap")
	state = run.read_state()
	_expect(run.buy_exchange_item("reroll", state.revision) and Economy.price(run.read_state().economy, "reroll") == 45, "Rerolls unaffected by cap")
	state = run.read_state()
	var offer := state.pending_offers[0]
	_expect(run.choose_reward(0, offer.targets[0] if offer.kind == "enchantment" else 0, state.revision), "Lock reward")
	state = run.read_state()
	_expect(state.economy.reward_locked and not run.buy_exchange_item("reroll", state.revision), "Locked reward cannot be reopened")
	_expect(run.start_next_stage(state.revision) and run.read_state().stage_index == 1, "Advance explicitly")
	return LexifoldRunController.new(_card_fixture(state), rules, lexicon)


func _card_fixture(state: LexifoldRunState) -> LexifoldRunState:
	state.economy.reward_locked = false
	state.pending_offers = [
		{"id": "monogram", "kind": "boon", "category": "placement", "rarity": "rare", "consonant": "M", "targets": [], "level": 1},
		{"id": "reserve_rack", "kind": "boon", "category": "rack", "rarity": "common", "targets": [], "level": 1},
		{"id": "catalyst", "kind": "enchantment", "category": "enchantment", "rarity": "", "targets": [state.rack.tiles[0].instance_id], "level": 1},
		{"id": "frontier", "kind": "boon", "category": "placement", "rarity": "uncommon", "targets": [], "level": 1}
	]
	return state


func _records() -> void:
	var records := Records.new()
	records.path = "user://alpha5-records-%d.dat" % OS.get_process_id()
	var row := {"id": "first", "score": 123, "category": "Easy", "won": true}
	_expect(records.append(row) and not records.append(row), "Record and reject duplicate run ID")
	var reopened := Records.new()
	reopened.path = records.path
	_expect(reopened.load_state().runs.size() == 1, "Record persists across store instances")
	_expect(reopened.clear() and not reopened.append(row) and reopened.load_state().runs.is_empty(), "Clear keeps duplicate tombstones")
	DirAccess.remove_absolute(records.path)


func _capture(run: LexifoldRunController) -> void:
	root.size = Vector2i(1280, 720)
	var screen: LexifoldPracticeScreen = Main.instantiate()
	var prefix := "user://alpha5-ui-%d" % OS.get_process_id()
	screen.settings_path = prefix + ".cfg"
	screen._records.path = prefix + ".dat"
	root.add_child(screen)
	var source := run.read_state()
	var offers := source.pending_offers.duplicate(true)
	offers.append({"id": "architect", "kind": "boon", "category": "placement", "rarity": "uncommon", "targets": [], "level": 1})
	offers.append({"id": "steward", "kind": "boon", "category": "rack", "rarity": "common", "targets": [], "level": 1})
	for count in range(3, 7):
		var state := run.read_state()
		state.pending_offers.assign(offers.slice(0, count))
		screen._begin_session(LexifoldRunController.new(state, rules, lexicon))
		var strip: ScrollContainer
		for child in screen._progress_box.get_children():
			if child is ScrollContainer:
				strip = child
		if strip != null:
			for card: Button in strip.get_child(0).get_children():
				if card.text.contains("Monogram"):
					card.pressed.emit()
					break
			_expect(screen._selected_reward.id == "monogram" and screen.session.state.revision == state.revision,
				"Inspecting a card does not consume the reward")
		await _png("reward-cards-%d" % count)
	screen._switch_exchange(true)
	await _png("revised-shop")
	var state := run.read_state()
	state.phase = LexifoldRunState.Phase.WON
	state.economy.run_id = "graphical-fixture"
	screen._begin_session(LexifoldRunController.new(state, rules, lexicon))
	await _png("personal-best")
	screen._progress_overlay.hide()
	screen._menu_from_game()
	screen._show_records()
	await _png("records")
	var mascot := run.read_state()
	mascot.phase = LexifoldRunState.Phase.PLAYING
	mascot.turn.index = rules.stage_start_turn(0) + int(rules.stages[0].turns) - 1
	mascot.turn.scheduled_plane = rules.plane_for_turn(mascot.turn.index)
	mascot.stage_score = 13
	screen._records_dialog.hide()
	screen._begin_session(LexifoldRunController.new(mascot, rules, lexicon))
	await _png("nexi-final-turn")
	for path in [screen.settings_path, screen._records.path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	screen.queue_free()
	await process_frame


func _png(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	_expect(root.get_texture().get_image().save_png("res://builds/%s/%s.png" % ["m59" if "--closeout" in OS.get_cmdline_user_args() else "m58", name]) == OK, "Capture " + name)


func _expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)
