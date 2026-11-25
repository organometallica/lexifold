extends SceneTree

const X := Vector3i(1, 0, 0)
const Y := Vector3i(0, 1, 0)
const Z := Vector3i(0, 0, 1)
const D := LexifoldRunState.Difficulty
const P := LexifoldRunState.Phase
const M := LexifoldRunState.Mode
var classic: LexifoldRulesContent
var rules: LexifoldRulesContent
var lexicon: LexifoldLexicon
var checks := 0
var failures := 0


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	classic = LexifoldRulesContent.load_bundled()
	rules = classic.formatted("extended")
	lexicon = LexifoldLexicon.load_bundled()
	test_shapes()
	test_words()
	test_resource()
	test_rewards()
	test_progression()
	await test_desktop()
	print("Lexifold expansion: %d passed, %d failed (%d checks)." % [checks - failures, failures, checks])
	quit(1 if failures else 0)


func check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + description)


func fresh(content: LexifoldRulesContent = null) -> LexifoldRunController:
	return LexifoldRunController.start(68, content if content != null else rules, lexicon, M.STANDARD, D.NORMAL)


func tiles(state: LexifoldRunState, faces: String) -> void:
	state.rack.tiles.clear()
	for index in faces.length():
		state.rack.tiles.append(LexifoldTile.new(index + 1, faces[index], rules.letter_value(faces[index])))


func put(state: LexifoldRunState, cell: Vector3i, face: String) -> void:
	state.board.add_tile(cell, LexifoldTile.new(state.next_tile_id, face, rules.letter_value(face)))
	state.next_tile_id += 1


func effect(result: LexifoldMoveEvaluation, label: String) -> int:
	for event in result.score_events:
		if event.get("label") == label:
			return event.points
	return 0


func test_shapes() -> void:
	var state := fresh().read_state()
	state.boons.assign(["high_rise", "frontier"])
	tiles(state, "CT")
	put(state, Vector3i.ZERO, "A")
	var draft := LexifoldPlacementDraft.new(LexifoldGrid.Axis.Y, 0)
	draft.place(-Y, 1)
	draft.place(Y, 2)
	var run := LexifoldRunController.new(state, rules, lexicon)
	var before := run.save_bytes()
	var result := run.preview(draft)
	check(result.valid() and effect(result, "High Rise") == 6 and effect(result, "Frontier") == 6
		and before == run.save_bytes(), "High Rise rewards only upward growth once and stacks with Frontier")
	state.boon_levels.high_rise = 2
	result = run.preview(draft)
	check(effect(result, "High Rise") == 9 and run.confirm(draft, 0).score_events == result.score_events,
		"High Rise L2 replaces L1; commit matches preview")
	state = fresh().read_state()
	state.boons.assign(["frontier"])
	tiles(state, "CAT")
	put(state, Vector3i(2, 2, 2), "S")
	put(state, Vector3i.ZERO, "S")
	# An X-axis extension on y=2,z=2 counts a cube once even if the board is also expanding elsewhere.
	var geom := LexifoldPlacementDraft.new(LexifoldGrid.Axis.X, 2)
	geom.place(Vector3i(3, 2, 2), 1)
	geom.place(Vector3i(4, 2, 2), 2)
	geom.place(Vector3i(5, 2, 2), 3)
	# A legal word spanning the anchor helps verify stable scoring with two separated bound anchors.
	result = LexifoldPlacementEvaluator.evaluate(state, geom, rules, LexifoldLexicon.from_words(["SCAT"]))
	check(result.valid() and effect(result, "Frontier") == 9, "Frontier scores each distinct outer cube once")
	state = fresh().read_state()
	state.boons.assign(["gravity_well"])
	tiles(state, "S")
	for pair in [[-X,"C"], [Vector3i.ZERO,"A"], [X,"T"], [-Y,"M"], [Y,"P"], [-Z,"B"], [Z,"T"]]:
		put(state, pair[0], pair[1])
	state.board.tile_at(Vector3i.ZERO).milestone_mask = 3
	draft = LexifoldPlacementDraft.new(LexifoldGrid.Axis.X, 0)
	draft.place(2 * X, 1)
	run = LexifoldRunController.new(state, rules, lexicon)
	check(run.preview(draft).valid() and effect(run.preview(draft), "Gravity Well") == 2,
		"Gravity Well uses pre-existing Nexuses at distance two")
	state.boon_levels.gravity_well = 2
	check(effect(run.preview(draft), "Gravity Well") == 3, "Gravity Well L2 changes per-cube value")
	state = fresh().read_state()
	state.boons.assign(["crossroads", "architect"])
	tiles(state, "AT")
	for index in 3:
		put(state, X * index, "ETA"[index])
	put(state, Y, "E")
	draft = LexifoldPlacementDraft.new(LexifoldGrid.Axis.X, 0)
	draft.place(X + Y, 1)
	draft.place(2 * X + Y, 2)
	run = LexifoldRunController.new(state, rules, lexicon)
	result = run.preview(draft)
	check(result.valid() and effect(result, "Crossroads") == 7, "Multiple newly scored Junctions trigger one Crossroads bonus")
	state.boon_levels.crossroads = 2
	check(effect(run.preview(draft), "Crossroads") == 10, "Crossroads L2 replaces the original flat bonus")


func test_words() -> void:
	for fixture in [["AUDIO", "Vowel Harmony", 5], ["LEVEL", "Palindrome", 10], ["STOP", "Double Take", 6]]:
		var state := fresh().read_state()
		state.boons.assign(["vowel_harmony", "palindrome", "double_take"])
		tiles(state, fixture[0])
		var draft := LexifoldPlacementDraft.new(LexifoldGrid.Axis.X, 0)
		for index in state.rack.tiles.size():
			draft.place(X * index, index + 1)
		state.rack.tiles[0].enchantment_id = &"gilded"
		var run := LexifoldRunController.new(state, rules, lexicon)
		var result := run.preview(draft)
		check(result.valid() and effect(result, fixture[1]) == fixture[2], "%s word trigger with Gilded" % fixture[1])
		if fixture[0] == "LEVEL":
			check(effect(result, "Double Take") == 0, "One palindromic reading never double-scores")
		var searched := LexifoldPlacementSolver.search(state, rules, lexicon,
			LexifoldPlacementSolver.Mode.ANY, 15000, 1)
		check(searched.status == LexifoldPlacementSolver.Status.FOUND and run.preview(searched.moves[0].draft).valid(),
			"Solver continues to use the shared evaluator")


func test_resource() -> void:
	var state := fresh().read_state()
	state.boons.assign(["providence", "steward"])
	var run := LexifoldRunController.new(state, rules, lexicon)
	check(run.blessing_cost("renewal") == 1 and run.blessing_cost("amplification") == 3,
		"Providence composes with Steward and floors at one")
	check(not run.activate_blessing("renewal", 0, []) and run.blessing_cost("amplification") == 3,
		"Invalid activation leaves Providence available")
	check(run.activate_blessing("amplification", 0) and run.read_state().insight == 3
		and run.blessing_cost("revelation") == 2, "Only the first success receives Providence")
	var restored := LexifoldRunController.resume(run.save_bytes(), rules, lexicon)
	check(restored != null and restored.read_state().stage_blessing_used, "Providence survives load")
	var revealed := fresh().read_state()
	revealed.boons.assign(["providence"])
	run = LexifoldRunController.new(revealed, rules, lexicon)
	var move := LexifoldPlacementSolver.search(revealed, rules, lexicon, LexifoldPlacementSolver.Mode.ANY, 10000, 1)
	check(run.reveal(move.moves[0].draft, 0) and run.read_state().insight == 5,
		"Providence discounts Revelation delivery")


func test_rewards() -> void:
	var state := fresh().read_state()
	state.boons.assign(["high_rise"])
	state.turn.index = 5
	state.turn.scheduled_plane = rules.plane_for_turn(5)
	state.stage_score = 40
	var run := LexifoldRunController.new(state, rules, lexicon)
	var copy := LexifoldRunController.resume(run.save_bytes(), rules, lexicon)
	check(run.pass_turn(0) and copy.pass_turn(0) and copy.save_bytes() == run.save_bytes(), "Rarity offers are seeded")
	var result := run.read_state()
	check(result.pending_offers.size() == 3 and result.pending_offers[0].kind == "boon"
		and result.pending_offers[0].rarity in ["common", "uncommon", "rare"]
		and result.pending_offers[1].kind == "upgrade" and result.pending_offers[1].id == "high_rise"
		and result.pending_offers[2].kind == "enchantment", "New, upgrade and tile choices are distinct")
	check(run.advance_stage_result(result.revision) and run.choose_reward(1, 0, result.revision + 1)
		and not run.choose_reward(1, 0, result.revision + 1) and run.read_state().boon_level("high_rise") == 2,
		"Upgrade changes level once without duplicating ownership")
	state = run.read_state()
	state.phase = P.REWARD
	state.pending_offers.assign([{"id": "deep_reserves", "kind": "boon", "targets": [], "level": 1, "rarity": "common"}])
	run = LexifoldRunController.new(state, rules, lexicon)
	var balance := state.insight
	check(run.choose_reward(0, 0, state.revision) and run.read_state().insight_capacity == 12
		and run.read_state().insight == balance and not run.read_state().stage_blessing_used,
		"Deep Reserves adds empty capacity, and new stage resets Providence")
	var test_pool := ["minimalist", "high_rise", "palindrome"]
	var frequencies := {"minimalist": 0, "high_rise": 0, "palindrome": 0}
	var draw_state := run.read_state().draw_rng.state
	var snapshot := LexifoldRunController.resume(run.save_bytes(), rules, lexicon)
	check(snapshot != null and snapshot.read_state().boon_level("high_rise") == 2, "Upgrade and capacity checkpoint")
	for sample in 300:
		var id := run._draw_rarity(test_pool.duplicate())
		frequencies[id] += 1
	check(frequencies.minimalist > frequencies.high_rise and frequencies.high_rise > frequencies.palindrome
		and frequencies.palindrome > 0 and run.read_state().draw_rng.state == draw_state,
		"Eligible seeded rarity follows relative weights without consuming draw RNG")
	run._seal_offers()
	check(run.read_state().pending_offers.all(func(offer: Dictionary) -> bool:
		return offer.id != "high_rise" or offer.kind != "upgrade"), "A capped Boon is ineligible for later upgrades")


func test_progression() -> void:
	check(classic.stages.size() == 5 and classic.roguelike.boons.size() == 11
		and classic.formatted("standard").stages.size() == 5 and rules.stages.size() == 8,
		"Classic baseline and two expanded configurations")
	for schedule in rules.draw_policy.strength:
		check(schedule.size() == 8 and schedule.slice(4).all(func(value: Variant) -> bool: return int(value) == 0), "Assistance stays unmodified throughout late stages")
	var original := rules.stages.duplicate(true)
	for stage in rules.stages:
		stage.target = 0
	var run := fresh()
	var initial := run.read_state()
	var move := LexifoldPlacementSolver.search(initial, rules, lexicon, LexifoldPlacementSolver.Mode.ANY, 10000, 1)
	check(run.confirm(move.moves[0].draft, initial.revision).valid(), "Extended run starts on the ordinary board")
	var board_size := run.read_state().board.size()
	var offers := 0
	for stage in 8:
		while run.read_state().phase == P.PLAYING:
			if not run.pass_turn(run.read_state().revision):
				check(false, "Pass advances fixture")
				break
		var result := run.read_state()
		check(result.phase == P.STAGE_RESULT and result.turn.index == (stage + 1) * 6
			and result.board.size() == board_size, "Stage boundary preserves geometry through Stage %d" % (stage + 1))
		check(run.advance_stage_result(result.revision), "Acknowledge stage")
		if stage < 7:
			var bytes := run.save_bytes()
			check(LexifoldRunController.resume(bytes, classic, lexicon) == null, "Classic rejects Extended checkpoint")
			run = LexifoldRunController.resume(bytes, rules, lexicon)
			check(run != null and run.read_state().phase == P.REWARD, "Resume exact pending reward")
			var choice := run.read_state()
			var offer := choice.pending_offers[0]
			check(run.choose_reward(0, offer.targets[0] if offer.kind == "enchantment" else 0, choice.revision),
				"Acquire next-stage reward")
			offers += 1
	check(run.read_state().phase == P.WON and run.read_state().turn.index == 48
		and run.read_state().pending_offers.is_empty() and offers == 7, "Extended victory at 48 with seven reward opportunities")
	var session := LexifoldPlaySession.new(run, rules)
	check(session.summary().turns == 48 and session.summary().stages == 8, "Extended summary is authoritative")
	rules.stages = original


func test_desktop() -> void:
	var screen := preload("res://scenes/main.tscn").instantiate() as LexifoldPracticeScreen
	var path := "user://lexifold_m34_%d.dat" % OS.get_process_id()
	screen.standard_checkpoint_path = path
	root.add_child(screen)
	await process_frame
	screen._format_picker.select(1)
	screen._standard_seed.text = "68"
	screen._start_standard_from_menu()
	check(screen.session.run.stage_count() == 8 and screen.session.state.seed == 68, "Select Extended from the menu")
	await capture("extended")
	screen._menu_from_game()
	screen._resume_standard()
	check(screen.session.run.stage_count() == 8, "Resume discovers Extended rules")
	var contents := screen.session.run.content()
	var state := synthetic(contents)
	var started := Time.get_ticks_usec()
	screen._begin_session(LexifoldRunController.new(state, contents, lexicon))
	var initial_us := Time.get_ticks_usec() - started
	var opaque_labels := 0
	for cube in screen.view.committed.get_children():
		for child in cube.get_children():
			opaque_labels += int(child is Label3D)
	check(opaque_labels < 1200 and opaque_labels > 100, "Dense opaque interior labels are culled")
	started = Time.get_ticks_usec()
	screen.view.orbit(Vector2(64, 18))
	screen._set_finder_letter("A")
	var update_us := Time.get_ticks_usec() - started
	check(screen.session.state.board.size() == 336 and screen._finder_cells.has("A"), "336 occupied cubes remain navigable")
	check(screen._hud.text.contains("6/8") and screen._boon_strip.get_child(0).text.contains("L2"),
		"Stage six and advanced Boon feedback fit existing HUD")
	var frame_times: Array[int] = []
	for frame in 20:
		started = Time.get_ticks_usec()
		screen.view.orbit(Vector2(0.3, 0.15))
		screen.minimap.orbit(Vector2(0.12, 0.06))
		await process_frame
		frame_times.append(Time.get_ticks_usec() - started)
	frame_times.sort()
	var profile := screen.session.run.read_state()
	put(profile, Vector3i(1, 12, 0), "A")
	tiles(profile, "CT")
	var draft := LexifoldPlacementDraft.new(LexifoldGrid.Axis.X, 0)
	draft.place(Vector3i(0, 12, 0), 1)
	draft.place(Vector3i(2, 12, 0), 2)
	var profile_run := LexifoldRunController.new(profile, contents, lexicon)
	started = Time.get_ticks_usec()
	var preview := profile_run.preview(draft)
	var preview_us := Time.get_ticks_usec() - started
	check(preview.valid(), "Large synthetic preview is legal")
	var limits := {"initial_ui_us": initial_us, "orbit_finder_us": update_us,
		"frame_median_us": frame_times[10], "frame_p95_us": frame_times[18],
		"preview_us": preview_us, "opaque_labels": opaque_labels, "save_bytes": screen.session.run.save_bytes().size(),
		"process_peak_bytes": OS.get_static_memory_peak_usage()}
	print(JSON.stringify(limits))
	await capture("large")
	state.stage_score = int(contents.stages[state.stage_index].target)
	state.turn.index = contents.stage_start_turn(6) - 1
	state.turn.scheduled_plane = contents.plane_for_turn(state.turn.index)
	var late_run := LexifoldRunController.new(state, contents, lexicon)
	screen._begin_session(late_run)
	check(screen.session.pass_turn(), "Resolve the sixth stage on a large board")
	await capture("stage-six")
	for node in screen._progress_box.get_children():
		if node is Button:
			node.pressed.emit()
			break
	check(screen.session.state.phase == P.REWARD, "Stage six offers a reward")
	await capture("rarity-upgrade")
	for node in screen._progress_box.get_children():
		if node is Button and node.text.begins_with("Take"):
			node.pressed.emit()
			break
	check(screen.session.state.stage_index == 6 and screen.session.state.board.size() == 336, "Reward continues to Stage 7")
	var final_state := screen.session.run.read_state()
	final_state.stage_index = 7
	final_state.turn.index = 47
	final_state.turn.scheduled_plane = contents.plane_for_turn(47)
	final_state.stage_score = int(contents.stages[7].target)
	screen._begin_session(LexifoldRunController.new(final_state, contents, lexicon))
	check(screen.session.pass_turn(), "Resolve the eighth stage")
	for node in screen._progress_box.get_children():
		if node is Button:
			node.pressed.emit()
			break
	check(screen._status.text == "Victory" and screen.session.summary().turns == 48,
		"Extended terminal UI presents the full run")
	await capture("extended-victory")
	final_state.phase = P.PLAYING
	final_state.turn.index = 47
	final_state.turn.scheduled_plane = contents.plane_for_turn(47)
	final_state.stage_score = int(contents.stages[7].target) - 1
	screen._begin_session(LexifoldRunController.new(final_state, contents, lexicon))
	check(screen.session.pass_turn(), "Resolve extended shortfall")
	for node in screen._progress_box.get_children():
		if node is Button:
			node.pressed.emit()
			break
	check(screen._status.text == "Defeat", "Extended defeat is explicit")
	await capture("extended-defeat")
	screen.queue_free()
	await process_frame
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path + ".backup")


func synthetic(contents: LexifoldRulesContent) -> LexifoldRunState:
	var spec := {"words": [], "volume": [8, 7, 6], "recipe": "CAT", "rack": "AETRSL?"}
	var state := LexifoldBoardFixtures.start(spec, 68, classic, lexicon).read_state()
	state.mode = M.STANDARD
	state.difficulty = D.NORMAL
	state.roguelike = true
	state.solver_rules = true
	state.bag.cycle = 2
	state.turn.index = contents.stage_start_turn(5)
	state.turn.scheduled_plane = contents.plane_for_turn(state.turn.index)
	state.stage_index = 5
	state.insight = 6
	state.insight_capacity = 12
	state.boons.assign(["high_rise", "crossroads", "double_take", "providence", "deep_reserves"])
	state.boon_levels.high_rise = 2
	return state


func capture(id: String) -> void:
	if "--capture" not in OS.get_cmdline_user_args() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://.local/m34-" + id + ".png") == OK, "Capture " + id)
