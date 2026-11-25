extends SceneTree

const Solver := preload("res://scripts/core/placement_solver.gd")
const Mode := LexifoldRunState.Mode
const Difficulty := LexifoldRunState.Difficulty
var rules: LexifoldRulesContent
var lexicon: LexifoldLexicon
var checks := 0
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	rules = LexifoldRulesContent.load_bundled()
	lexicon = LexifoldLexicon.load_bundled()
	_oracles()
	_word_adjustments()
	_revelation()
	await _worker_and_interface()
	print("Lexifold solver: %d passed, %d failed (%d checks)." % [checks - failures, failures, checks])
	quit(1 if failures else 0)


func check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + description)


func _start() -> LexifoldRunController:
	return LexifoldRunController.start(68, rules, lexicon, Mode.STANDARD, Difficulty.NORMAL)


func _tiles(state: LexifoldRunState, faces: String) -> void:
	state.rack.tiles.clear()
	for index in faces.length():
		var face := faces[index] if faces[index] != "_" else ""
		state.rack.tiles.append(LexifoldTile.new(index + 1, face, rules.letter_value(face), face.is_empty()))


func _put(state: LexifoldRunState, cell: Vector3i, face: String) -> void:
	state.board.add_tile(cell, LexifoldTile.new(state.next_tile_id, face, rules.letter_value(face)))
	state.next_tile_id += 1


func _key(draft: LexifoldPlacementDraft) -> String:
	var placements: Array[String] = []
	for tile in draft.placements:
		placements.append("%s/%d/%s" % [tile.cell, tile.tile_id, tile.blank_letter])
	placements.sort()
	return "%d|%s" % [draft.axis, "|".join(placements)]


# Tiny independent reference: enumerate length-three lattice spans, physical IDs, and blank faces.
func _oracle(state: LexifoldRunState, tiny: LexifoldLexicon) -> Dictionary:
	var expected := {}
	for anchor in state.board.sorted_cells():
		if state.board.tile_at(anchor).letter != "A":
			continue
		for axis in LexifoldGrid.legal_axes(state.turn.active_plane()):
			var step := LexifoldGrid.POSITIVE_STEPS[axis]
			for offset in 3:
				var cells: Array[Vector3i] = []
				for index in 3:
					var cell := anchor + (index - offset) * step
					if not state.board.occupied(cell):
						cells.append(cell)
				if cells.size() != 2:
					continue
				for a in state.rack.tiles:
					for b in state.rack.tiles:
						if a.instance_id == b.instance_id:
							continue
						for face_a in ["A", "C", "T"] if a.is_blank else [""]:
							for face_b in ["A", "C", "T"] if b.is_blank else [""]:
								var normal := LexifoldGrid.SLICE_NORMALS[state.turn.active_plane()]
								var draft := LexifoldPlacementDraft.new(axis, anchor[normal])
								draft.place(cells[0], a.instance_id, face_a)
								draft.place(cells[1], b.instance_id, face_b)
								if LexifoldPlacementEvaluator.evaluate(state, draft, rules, tiny).valid():
									expected[_key(draft)] = true
	return expected


func _oracles() -> void:
	var tiny := LexifoldLexicon.from_words(["Cat", "tac"])
	var opening := _start().read_state()
	_tiles(opening, "CAT")
	var open := Solver.search(opening, rules, tiny, Solver.Mode.EXHAUSTIVE, 10000, 0)
	check(open.complete and open.moves.size() == 12, "Opening uses both axes, both directions, and every origin alignment")
	for plane in 3:
		var state := _start().read_state()
		state.turn.index = plane
		state.turn.scheduled_plane = plane
		_tiles(state, "CCT_")
		state.rack.tiles[1].enchantment_id = &"gilded"
		var anchor := Vector3i(-3, -2, -1)
		var offset := LexifoldGrid.POSITIVE_STEPS[LexifoldGrid.SLICE_NORMALS[plane]] * 3
		_put(state, anchor, "A")
		_put(state, anchor + offset, "A")
		if plane == 0:
			_put(state, anchor + Vector3i(1, 0, 1), "Q")
		var expected := _oracle(state, tiny)
		var results := Solver.search(state, rules, tiny, Solver.Mode.EXHAUSTIVE, 50000, 0)
		var actual := {}
		var totals := {}
		for move in results.moves:
			var verdict := LexifoldPlacementEvaluator.evaluate(state, move.draft, rules, tiny)
			check(verdict.valid() and verdict.total == move.evaluation.total, "Returned move passes authority")
			actual[_key(move.draft)] = true
			totals[verdict.total] = true
		check(results.complete and actual == expected and actual.size() == results.moves.size()
			and totals.size() > 1, "Independent exhaustive oracle, unique identities, and enchantment scores")
		var again := Solver.search(state, rules, tiny, Solver.Mode.EXHAUSTIVE, 50000, 0)
		check(again.moves.map(func(move: Dictionary) -> String: return _key(move.draft)) ==
			results.moves.map(func(move: Dictionary) -> String: return _key(move.draft)), "Ordering is reproducible")
	var dead := _start().read_state()
	_tiles(dead, "QQQ")
	_put(dead, Vector3i.ZERO, "A")
	check(Solver.search(dead, rules, tiny).status == Solver.Status.EXHAUSTIVE_NONE, "Exhaustive stall")
	check(Solver.search(dead, rules, tiny, Solver.Mode.ANY, 0).status == Solver.Status.INCOMPLETE, "Budget is not stall proof")
	check(Solver.search(dead, rules, tiny, Solver.Mode.ANY, 100, 1, func() -> bool: return true).status
		== Solver.Status.CANCELLED, "Cancellation has a distinct terminal status")
	var extension := _start().read_state()
	_tiles(extension, "S")
	_put(extension, Vector3i(-1, 0, 0), "C")
	_put(extension, Vector3i.ZERO, "A")
	_put(extension, Vector3i(1, 0, 0), "T")
	var extend := Solver.search(extension, rules, LexifoldLexicon.from_words(["CAT", "CATS"]),
		Solver.Mode.EXHAUSTIVE, 10000, 0)
	check(extend.complete and extend.moves.size() == 1 and extend.moves[0].evaluation.primary.spelling == "CATS",
		"Extends a word across three existing anchors")


func _word_adjustments() -> void:
	var state := _start().read_state()
	_tiles(state, "SSA")
	var draft := LexifoldPlacementDraft.new(LexifoldGrid.Axis.X, 0)
	for index in 3:
		draft.place(Vector3i(index - 1, 0, 0), index + 1)
	var run := LexifoldRunController.new(state, rules, lexicon)
	var before := run.save_bytes()
	var preview := run.preview(draft)
	check(preview.valid() and preview.total == 4 and preview.primary.spelling == "ASS" and before == run.save_bytes(),
		"Reverse qualifying word floors 4.5 to 4 without mutation")
	var both := LexifoldLexicon.from_words(["ass", "ssa"])
	rules.word_bonus["SSA"] = true
	draft.reading_sign = 1
	check(LexifoldPlacementEvaluator.evaluate(state, draft, rules, both).total == 4,
		"Both accepted readings qualify only once")
	rules.word_bonus.erase("SSA")
	check(LexifoldPlacementEvaluator.evaluate(state, draft, rules, both).total == 4,
		"Only the alternate accepted reading needs to qualify")
	check(not LexifoldPlacementEvaluator.evaluate(state, draft, rules, LexifoldLexicon.from_words(["CAT"])).valid(),
		"Bonus membership never grants dictionary validity")
	state.boons.assign(["minimalist"])
	state.used_blessings.assign(["amplification"])
	state.rack.tiles[0].enchantment_id = &"gilded"
	run = LexifoldRunController.new(state, rules, lexicon)
	preview = run.preview(draft)
	check(preview.total == 34 and run.confirm(draft, state.revision).score_events == preview.score_events,
		"Word factor precedes flat effects and final Amplification")
	state = _start().read_state()
	_tiles(state, "CLASS")
	draft = LexifoldPlacementDraft.new(LexifoldGrid.Axis.X, 0)
	for index in 5:
		draft.place(Vector3i(index, 0, 0), index + 1)
	run = LexifoldRunController.new(state, rules, lexicon)
	check(run.preview(draft).total == 10, "Substring membership does not trigger")
	state = _start().read_state()
	_tiles(state, "AT")
	_put(state, Vector3i.ZERO, "C")
	_put(state, Vector3i(1, 0, 1), "S")
	_put(state, Vector3i(1, 0, 2), "S")
	_put(state, Vector3i(2, 0, -1), "I")
	_put(state, Vector3i(2, 0, -2), "T")
	draft = LexifoldPlacementDraft.new(LexifoldGrid.Axis.X, 0)
	draft.place(Vector3i(1, 0, 0), 1)
	draft.place(Vector3i(2, 0, 0), 2)
	run = LexifoldRunController.new(state, rules, lexicon)
	var result := run.preview(draft)
	check(result.valid() and result.total == 23 and result.changed_runs.size() == 3,
		"Two out-of-plane physical words receive independent bonuses; Junctions unchanged")


func _revelation() -> void:
	var run := _start()
	var initial := run.save_bytes()
	var result := Solver.search(run.read_state(), rules, lexicon, Solver.Mode.USEFUL, 12000, 8)
	check(result.status == Solver.Status.FOUND and initial == run.save_bytes(), "Useful search never consumes gameplay state")
	var draft: LexifoldPlacementDraft = result.moves[0].draft
	check(not run.reveal(draft, -1) and not run.reveal(null, 0) and initial == run.save_bytes(),
		"Stale or invalid hint delivery is free")
	check(run.reveal(draft, 0) and run.read_state().insight == 4 and run.read_state().turn.index == 0,
		"Delivery charges two Insight without spending a turn")
	var bought := run.save_bytes()
	var resumed := LexifoldRunController.resume(bought, rules, lexicon)
	check(resumed != null and _key(resumed.hint_draft()) == _key(draft) and resumed.preview(resumed.hint_draft()).valid(),
		"Paid hint can be restored and revalidated")
	check(not resumed.reveal(draft, resumed.read_state().revision) and resumed.save_bytes() == bought,
		"Repeated delivery cannot charge twice")
	var session := LexifoldPlaySession.new(resumed, rules)
	check(session.adopt_hint(resumed.hint_draft()) and session.preview.valid() and bought == resumed.save_bytes(),
		"Adoption creates a draft without committing")
	check(not session.adopt_hint(draft), "An existing draft is protected")
	check(session.confirm().valid() and resumed.hint_draft() == null, "Committed move invalidates the hint")


func _worker_and_interface() -> void:
	var run := _start()
	var worker := LexifoldSolverWorker.new()
	check(worker.start(run.read_state(), rules, lexicon, Solver.Mode.ANY, 75000, 1), "Start isolated search worker")
	var result := {}
	for frame in 1000:
		result = worker.take(1)
		if not result.is_empty():
			break
		await process_frame
	worker.close()
	check(result.get("status") == Solver.Status.INVALIDATED and result.get("moves", [1]).is_empty(),
		"Worker discards stale result")
	var screen := preload("res://scenes/main.tscn").instantiate() as LexifoldPracticeScreen
	var path := "user://lexifold_m33_%d.dat" % OS.get_process_id()
	screen.standard_checkpoint_path = path
	root.add_child(screen)
	await process_frame
	screen.start_standard(68, Difficulty.NORMAL)
	screen.session.state.boons.assign(["compaction", "frugal"])
	screen._refresh()
	check(screen._boon_strip.visible and screen._boon_strip.get_child_count() == 2
		and screen._boon_strip.get_child(0).tooltip_text.contains("Contacts along your word"), "Persistent Boon strip exposes accurate details")
	await _capture("boons")
	screen._boon_strip.get_child(0).pressed.emit()
	var inspection := screen.get_child(-1) as AcceptDialog
	check(inspection != null and inspection.visible and inspection.dialog_text.contains("earns 4 points"),
		"Clicking a Boon opens the complete plain-language effect")
	inspection.confirmed.emit()
	await process_frame
	screen._show_powers()
	var renewal_found := false
	for child in screen._powers_box.get_children():
		if child is Button and child.text.contains("Renewal") and child.text.contains("Exchange one to three"):
			renewal_found = true
	check(renewal_found, "Blessing button explains its core effect")
	await _capture("blessings")
	screen._powers_dialog.hide()
	screen._request_hint()
	screen._request_hint()
	check(screen.session.state.insight == 6 and not screen._hint_pending, "Cancelled search spends nothing")
	screen._request_hint()
	for frame in 1000:
		if not screen._hint_pending:
			break
		await process_frame
	check(screen.session.state.insight == 4 and screen._hint_details.visible, "Asynchronous delivery displays a paid hint")
	await _capture("revelation")
	screen._adopt_hint()
	check(screen.session.preview.valid() and screen.session.state.board.size() == 0, "Hint adopts via ordinary validation")
	await _spatial_interface(screen)
	screen.queue_free()
	await process_frame
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path + ".backup")


func _spatial_interface(screen: LexifoldPracticeScreen) -> void:
	var state := _start().read_state()
	_put(state, Vector3i(1, 0, 3), "A")
	_put(state, Vector3i.ZERO, "Q")
	var run := LexifoldRunController.new(state, rules, lexicon)
	var draft := LexifoldPlacementDraft.new(LexifoldGrid.Axis.X, 3)
	draft.place(Vector3i(0, 0, 3), 4)
	draft.place(Vector3i(2, 0, 3), 6)
	check(run.reveal(draft, 0), "Off-slice fixture has a paid legal hint")
	screen._begin_session(run)
	screen._request_hint()
	check(screen._hint_go.visible and screen.view._hint_layer.get_child_count() == 0,
		"Off-slice detection offers deliberate navigation")
	screen._go_to_hint()
	check(screen.session.draft.slice == 3 and screen.view._hint_layer.get_child_count() == 2,
		"Navigating parallel slice draws the hint without a draft")
	await _capture("revelation-off-slice")
	var dead := _start().read_state()
	_tiles(dead, "QQQ")
	_put(dead, Vector3i.ZERO, "A")
	run = LexifoldRunController.new(dead, rules, lexicon)
	screen._begin_session(run)
	var before := run.save_bytes()
	for frame in 200:
		if screen._availability_revision == dead.revision:
			break
		await create_timer(0.005).timeout
	check(screen._move_status.text.begins_with("No legal placement") and run.save_bytes() == before,
		"Exhaustive availability shows recovery without spending or ending the run")
	await _capture("no-placement")
	var specs := LexifoldBoardFixtures.load_specs()
	var large := LexifoldBoardFixtures.start(specs[3], 68, rules, lexicon).read_state()
	large.roguelike = true
	large.solver_rules = true
	large.mode = Mode.STANDARD
	large.difficulty = Difficulty.NORMAL
	large.bag.cycle = 1
	large.insight = 6
	large.insight_capacity = 10
	run = LexifoldRunController.new(large, rules, lexicon)
	screen._begin_session(run)
	screen._tick_solver()
	before = run.save_bytes()
	check(screen._solver.busy(), "Dense board search runs on the worker")
	screen.view.orbit(Vector2(32, 10))
	screen.set_visibility(LexifoldSpatialView.Visibility.GHOST_OTHERS, false)
	check(run.save_bytes() == before and screen._search_revision == large.revision,
		"Orbit and visibility respond without invalidating the worker")
	for frame in 400:
		if screen._availability_revision == large.revision:
			break
		await create_timer(0.005).timeout
	check(screen._move_status.text == "Placement search incomplete" and run.save_bytes() == before,
		"Budgeted dense fallback preserves the run")
	await _capture("incomplete")


func _capture(name: String) -> void:
	if "--capture" not in OS.get_cmdline_user_args() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://.local/m33-" + name + ".png") == OK, "Capture " + name)
