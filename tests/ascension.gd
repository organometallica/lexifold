extends SceneTree

const Score := preload("res://scripts/core/score_number.gd")
const Economy := preload("res://scripts/systems/xp_economy.gd")
const Main := preload("res://scenes/main.tscn")
const Phase := LexifoldRunState.Phase
var checks := 0
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var large := "1000000000000000000000000000000"
	_check(Score.add(Score.NATIVE_MAX, 1) == "9223372036854775808", "Addition promotes at the exact boundary")
	_check(Score.subtract("9223372036854775808", 1) == Score.NATIVE_MAX, "Subtraction demotes at the exact boundary")
	_check(Score.multiply(large, 0) == 0 and Score.multiply(large, 11) == "11000000000000000000000000000000", "Exact multiplication and zero")
	_check(Score.multiply("12345678901234567890", "98765432109876543210") == "1219326311370217952237463801111263526900", "Wide products carry across digits")
	_check(Score.divide(large, 3) == "333333333333333333333333333333" and
		Score.divide(large, 3, true) == "333333333333333333333333333334", "Wide floor and ceiling division")
	_check(Score.divide(Score.add(large, 3), large, true) == 2, "Wide divisor and remainder")
	_check(Score.compare(large, "999999999999999999999999999999") == 1, "Wide comparison uses exact digits")
	_check(not Score.is_canonical("00000000000000000001") and not Score.is_canonical("9223372036854775807"), "Save validation rejects malformed or noncanonical representations")
	_check(Score.format(1248) == "1,248" and Score.format(8420000000) == "8.42 × 10⁹" and
		Score.format("999999999999999999999999999999") == "1.00 × 10³⁰", "Display formatting and exponent carry")
	_check(Economy.award(Score.multiply(large, 7), Score.multiply(large, 4)) == 75, "XP floor uses exact source scores")
	_check(Economy.award(Score.add(large, 1), 1) == Score.multiply(large, 100), "XP can promote without saturating")

	var base := LexifoldRulesContent.load_bundled()
	var rules := base.formatted("infinite")
	var lexicon := LexifoldLexicon.load_bundled()
	_check(rules != null and rules.is_infinite() and not base.formatted("extended").is_infinite(), "Infinite is a separate rules format")
	var legacy := base.formatted("infinite", "ascension-v1")
	_check(legacy.stage_target(7, 1) == 195 and legacy.stage_target(8, 0) == 254 and
		legacy.stage_target(8, 1) == 264 and legacy.stage_target(8, 2) == 273, "Released alpha.7 target recurrence remains reproducible")
	_check(rules.stage_target(3, 1) == 125 and rules.stage_target(4, 1) == 170 and
		rules.stage_target(8, 0) == 351 and rules.stage_target(8, 1) == 364 and
		rules.stage_target(8, 2) == 377, "Calibration preserves the first four targets and steepens later targets")
	_check(rules.stage_hash != legacy.stage_hash and rules.draw_policy.hash == legacy.draw_policy.hash and
		rules.roguelike_hash == legacy.roguelike_hash, "Only the stage manifest changes between released Infinite rulesets")
	var old := LexifoldRunController.start(334, legacy, lexicon, LexifoldRunState.Mode.STANDARD,
		LexifoldRunState.Difficulty.NORMAL, true, true, true, true)
	var old_bytes := old.save_bytes()
	var old_resumed := LexifoldRunController.resume(old_bytes, base.formatted("infinite", "ascension-v1"), lexicon)
	_check(old_resumed != null and old_resumed.save_bytes() == old_bytes and
		LexifoldRunController.resume(old_bytes, rules, lexicon) == null, "Existing Infinite saves keep the original targets")
	_check(rules.stage_target(100, 1) == base.formatted("infinite").stage_target(100, 1) and
		rules.stage_target(100, 1) is String and rules.stage_start_turn(100) == 600, "Generated Stage 101 is exact and reproducible")
	_check(rules.infinite_milestone(5) and rules.infinite_milestone(40) and not rules.infinite_milestone(41), "Milestone cadence")
	var run := LexifoldRunController.start(334, rules, lexicon, LexifoldRunState.Mode.STANDARD,
		LexifoldRunState.Difficulty.NORMAL, true, true, true, true)
	var state := run.read_state()
	state.stage_index = 100
	state.turn.index = 605
	state.turn.scheduled_plane = rules.plane_for_turn(605)
	state.stage_score = Score.multiply(rules.stage_target(100, 1), 2)
	state.total_score = state.stage_score
	run = LexifoldRunController.new(state, rules, lexicon)
	var saved := run.save_bytes()
	var restored := LexifoldRunController.resume(saved, rules, lexicon)
	_check(restored != null and restored.save_bytes() == saved and LexifoldRunController.resume(saved, base.formatted("extended"), lexicon) == null, "Wide checkpoint round trip and format isolation")
	var revision := state.revision
	_check(run.pass_turn(revision) and restored.pass_turn(revision) and
		run.save_bytes() == restored.save_bytes(), "Stage boundary deterministic after resume")
	state = run.read_state()
	_check(state.phase == Phase.STAGE_RESULT and state.economy.award == 100 and state.pending_offers.size() == 3, "Stage 101 earns ordinary rewards and exact XP")
	_check(run.advance_stage_result(state.revision) and run.read_state().phase == Phase.REWARD, "Infinite result transitions into rewards")
	var offer: Dictionary = run.read_state().pending_offers[0]
	_check(run.choose_reward(0, 0, run.read_state().revision) and offer.kind == "boon" and
		run.start_next_stage(run.read_state().revision) and run.read_state().stage_index == 101, "Run advances to Stage 102 without finite victory")
	_check(run.abandon(run.read_state().revision) and run.read_state().phase == Phase.RETIRED and not run.pass_turn(run.read_state().revision), "Retirement preserves terminal state")
	_test_effects(rules)
	_test_capacity_and_failsafe(rules, lexicon)
	_test_exhausted_categories(rules, lexicon)
	_test_records()

	var screen := Main.instantiate() as LexifoldPracticeScreen
	root.add_child(screen)
	await process_frame
	_check(screen._format_picker.get_selected_metadata() == "infinite", "Default new-run format")
	screen.standard_checkpoint_path = "user://legacy-calibration-test-%d.dat" % OS.get_process_id()
	_check(old.write_checkpoint(screen.standard_checkpoint_path) == OK and
		screen._read_standard_checkpoint().content().progression_id == "ascension-v1", "Menu can resume an alpha.7 Infinite checkpoint")
	DirAccess.remove_absolute(screen.standard_checkpoint_path)
	root.remove_child(screen)
	screen.free()
	if "--capture" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		await _capture(rules, lexicon)
	print("Ascension: %d passed, %d failed." % [checks - failures, failures])
	quit(int(failures > 0))


func _test_effects(rules: LexifoldRulesContent) -> void:
	var lexicon := LexifoldLexicon.from_words(["CAT", "CATS", "AT"])
	var run := _fresh(rules, lexicon, "CATSAZE")
	var opening := _draft("CAT")
	var saved := run.save_bytes()
	for id in rules.ascension.boons:
		var state := run.read_state()
		state.boons.append(id)
		var cap := rules.boon_level_cap(id)
		if cap > 1:
			state.boon_levels[id] = 2
		var with_boon := LexifoldRunController.new(state, rules, lexicon)
		var before := with_boon.save_bytes()
		var evaluation := with_boon.preview(opening)
		_check(evaluation.valid() and Score.is_canonical(evaluation.total) and with_boon.save_bytes() == before
			and not rules.boon_description(id).contains("{value}"), "Catalog entry %s evaluates without mutation" % id)
	_check(run.save_bytes() == saved, "Independent reward fixtures preserve the base checkpoint")
	for enchantment in rules.ascension.enchantments:
		var state := run.read_state()
		state.rack.tiles[0].enchantment_id = StringName(enchantment)
		var with_enchantment := LexifoldRunController.new(state, rules, lexicon)
		_check(with_enchantment.preview(opening).valid() and
			LexifoldRunController.resume(with_enchantment.save_bytes(), rules, lexicon) != null,
			"Enchantment %s validates and restores" % enchantment)
	var state := run.read_state()
	state.boons.assign(["overclock", "vocalist", "echo_chamber", "mirror", "assimilation",
		"work_hardening", "efficiency_core", "arcane_circuit", "perpetual_recycling", "replicator"])
	state.boon_state.arcane_circuit = {"factor": "100000000000000000000000000", "last_stage": 0}
	state.boon_state.perpetual_recycling = {"factor": "1000000000000000000000000", "last_stage": 0}
	run = LexifoldRunController.new(state, rules, lexicon)
	_check(run.target_boon("mirror", "overclock", 0) and not run.target_boon("mirror", "mirror", 1),
		"Mirror targets only eligible owned numerical effects")
	_check(not run.target_boon("assimilation", "overclock", 1) and run.target_boon("assimilation", "vocalist", 1)
		and not run.target_boon("assimilation", "overclock", 2), "Sacrifice protects Mirror dependencies and is limited per stage")
	saved = run.save_bytes()
	var preview := run.preview(opening)
	_check(preview.valid() and preview.total is String and Score.compare(preview.total, Score.NATIVE_MAX) > 0
		and run.save_bytes() == saved, "Stacked growth factors produce exact extreme scoring without preview mutation")
	var copies := 0
	var repeated := 0
	for event in preview.score_events:
		copies += int(event.get("copied") == "overclock")
		repeated += int(event.get("source") == "efficiency_core")
	_check(copies == 2 and repeated == 2, "Mirror and Echo copy numbers and eligible tiles repeat separately")
	var confirmed := run.confirm(opening, 2)
	_check(confirmed.valid() and confirmed.total == preview.total and confirmed.score_events == preview.score_events and
		run.read_state().total_score == preview.total and not run.confirm(opening, 2).valid(),
		"Preview, commit and transaction replay agree at wide magnitudes")
	var loaded := LexifoldRunController.resume(run.save_bytes(), rules, lexicon)
	_check(loaded != null and loaded.save_bytes() == run.save_bytes(), "Wide score ledger, sacrifice and copy survive save")
	state = run.read_state()
	var extension := LexifoldPlacementDraft.new(LexifoldGrid.Axis.X, 0)
	extension.place(Vector3i(3, 0, 0), 4)
	preview = run.preview(extension)
	_check(preview.valid() and preview.hardened_cells.size() == 3 and state.board.tile_at(Vector3i.ZERO).hardening == 0,
		"Work Hardening plans exactly one future increment per reused cube")
	_check(run.confirm(extension, state.revision).valid() and run.read_state().board.tile_at(Vector3i.ZERO).hardening == 1
		and run.read_state().generated_recipes == 1, "One-cube extension commits hardening and recipe generation")
	run = _fresh(rules, lexicon, "ATEZCAT")
	var short := _draft("AT")
	_check(not run.preview(short).valid(), "Ordinary primary word minimum is unchanged")
	state = run.read_state()
	state.boons.append("abbreviation")
	run = LexifoldRunController.new(state, rules, lexicon)
	var solver := LexifoldPlacementSolver.search(state, rules, LexifoldLexicon.from_words(["AT"]),
		LexifoldPlacementSolver.Mode.MULTIPLE, 10000, 0)
	_check(run.preview(short).valid() and solver.complete and not solver.moves.is_empty() and
		solver.moves.all(func(move: Dictionary) -> bool: return move.evaluation.primary.spelling == "AT"),
		"Abbreviation reduces the minimum in both validator and exhaustive solver")


func _test_capacity_and_failsafe(rules: LexifoldRulesContent, lexicon: LexifoldLexicon) -> void:
	var run := _fresh(rules, lexicon, "CATSAZE")
	var state := run.read_state()
	state.boons.assign(["expansion_tank", "second_chance", "failsafe", "dividend", "commission"])
	state.boon_state.expansion_tank = {"stage": 0}
	var target: Variant = run.stage_target()
	state.stage_score = Score.divide(Score.multiply(target, 80), 100, true)
	state.turn.index = 5
	state.turn.scheduled_plane = rules.plane_for_turn(5)
	run = LexifoldRunController.new(state, rules, lexicon)
	_check(run.exchanges_left() == 2 and run.exchange([1], 0) and run.exchange([2], 1)
		and run.exchanges_left() == 0 and not run.exchange([3], 2), "Second Chance grants exactly one extra exchange")
	_check(run.pass_turn(2) and run.read_state().stage_saved and run.read_state().economy.award == 0
		and run.read_state().economy.earned == 0, "Failsafe grants no ordinary or Boon XP")
	_check(run.advance_stage_result(3) and run.choose_reward(0, 0, 4) and run.start_next_stage(5),
		"Failsafe reaches ordinary intermission once")
	state = run.read_state()
	_check(state.rack.tiles.size() == 9 and rules.rack_capacity(state) == 9 and state.generated_recipes == 1,
		"Stage entry fills temporary rack capacity and generates one Commission recipe")
	state.stage_index = 2
	state.turn.index = 17
	state.turn.scheduled_plane = rules.plane_for_turn(17)
	state.stage_score = Score.divide(Score.multiply(rules.stage_target(2, 1), 80), 100, true)
	run = LexifoldRunController.new(state, rules, lexicon)
	_check(rules.rack_capacity(state) == 8 and run.read_state().rack.tiles.size() == 9,
		"Expiration keeps overflow tiles and save accepts the held rack")
	_check(run.pass_turn(state.revision) and not run.read_state().stage_saved and
		run.advance_stage_result(run.read_state().revision) and run.read_state().phase == Phase.LOST,
		"Failsafe stays spent across later boundaries")


func _fresh(rules: LexifoldRulesContent, lexicon: LexifoldLexicon, rack: String) -> LexifoldRunController:
	var run := LexifoldRunController.start(334, rules, lexicon, LexifoldRunState.Mode.STANDARD,
		LexifoldRunState.Difficulty.NORMAL, true, true, true, true)
	var state := run.read_state()
	state.rack.tiles.clear()
	for index in rack.length():
		state.rack.tiles.append(LexifoldTile.new(index + 1, rack[index], rules.letter_value(rack[index])))
	return LexifoldRunController.new(state, rules, lexicon)


func _test_exhausted_categories(rules: LexifoldRulesContent, lexicon: LexifoldLexicon) -> void:
	var run := _fresh(rules, lexicon, "CATSAZE")
	var state := run.read_state()
	for id in rules.roguelike.boons.keys() + ["monogram"]:
		if id not in ["supply_reserve", "steady_climb"]:
			state.boons.append(id)
			var max_level := rules.boon_level_cap(id)
			if max_level > 1:
				state.boon_levels[id] = max_level
	state.economy.monogram = "Z"
	state.stage_index = 19
	state.turn.index = 119
	state.turn.scheduled_plane = rules.plane_for_turn(119)
	state.stage_score = rules.stage_target(19, 1)
	run = LexifoldRunController.new(state, rules, lexicon)
	_check(run.pass_turn(0), "End Stage 20 with all ordinary reward upgrades owned")
	state = run.read_state()
	_check(state.pending_offers.size() == 3 and state.pending_offers[0].id == "steady_climb" and
		state.pending_offers[1].id == "supply_reserve" and state.pending_offers[2].kind == "enchantment",
		"Exhausted categories keep deterministic offers alongside the individual enchantment")
	_check(LexifoldRunController.resume(run.save_bytes(), rules, lexicon) != null,
		"Fallback offers survive save and resume")


func _test_records() -> void:
	var records := LexifoldLocalRecords.new()
	records.path = "user://ascension-records-%d.dat" % OS.get_process_id()
	var shallow := {"id": "a", "format": "infinite", "category": "Infinite", "stage": 19, "cleared": 18,
		"score": "9999999999999999999999999999999"}
	var deeper := {"id": "b", "format": "infinite", "category": "Infinite", "stage": 20, "cleared": 19,
		"score": "10000000000000000000", "outcome": "RETIRED"}
	var better := deeper.duplicate()
	better.id = "c"
	better.score = "10000000000000000001"
	_check(records.append(shallow) and records.append(deeper) and records.append(better) and
		not records.append(better) and records.load_state().runs[2].score == better.score,
		"Records prioritize depth, then exact score, and deduplicate runs")
	DirAccess.remove_absolute(records.path)


func _draft(spelling: String) -> LexifoldPlacementDraft:
	var result := LexifoldPlacementDraft.new(LexifoldGrid.Axis.X, 0)
	for index in spelling.length():
		result.place(Vector3i(index, 0, 0), index + 1)
	return result


func _capture(rules: LexifoldRulesContent, lexicon: LexifoldLexicon) -> void:
	root.size = Vector2i(1920, 1080)
	var screen := Main.instantiate() as LexifoldPracticeScreen
	var prefix := "user://ascension-fixture-%d" % OS.get_process_id()
	screen.settings_path = prefix + ".cfg"
	screen._records.path = prefix + ".dat"
	root.add_child(screen)
	await process_frame
	await _screenshot("default-format")
	var run := _fresh(rules, lexicon, "CATSAZE")
	screen._begin_session(run)
	await _screenshot("opening")
	var state := run.read_state()
	state.boons.assign(["overclock", "echo_chamber", "vocalist", "arcane_circuit",
		"perpetual_recycling", "stockpile", "grand_finale", "efficiency_core", "work_hardening", "mirror"])
	state.boon_state.mirror = {"target": "overclock"}
	state.boon_state.arcane_circuit = {"factor": "1000000000000000000000000", "last_stage": 49}
	state.boon_state.perpetual_recycling = {"factor": "100000000000000000000", "last_stage": 49}
	state.stage_index = 49
	state.turn.index = rules.stage_start_turn(49) + 4
	state.turn.scheduled_plane = rules.plane_for_turn(state.turn.index)
	state.stage_score = rules.stage_target(49, 1)
	state.total_score = Score.multiply(state.stage_score, 50)
	var fixture := {"words": [], "volume": [9, 9, 9], "recipe": "CAT"}
	state.board = LexifoldBoardFixtures.start(fixture, 334, LexifoldRulesContent.load_bundled(), lexicon).read_state().board
	# Geometry is synthetic. CAT at y=12 is isolated from the dense test volume.
	var chamber := Vector3i(1, 12, 0)
	state.next_tile_id = 5000
	state.board.add_tile(chamber, LexifoldTile.new(4999, "A", 1))
	state.rack.tiles[1].enchantment_id = &"keystone"
	run = LexifoldRunController.new(state, rules, lexicon)
	var start := Time.get_ticks_usec()
	screen._guidance_status = "skipped"
	screen._begin_session(run)
	var ui_us := Time.get_ticks_usec() - start
	var late_draft := LexifoldPlacementDraft.new(LexifoldGrid.Axis.X, 12)
	late_draft.place(Vector3i(0, 12, 0), 1)
	late_draft.place(Vector3i(2, 12, 0), 3)
	start = Time.get_ticks_usec()
	var preview := run.preview(late_draft)
	var preview_us := Time.get_ticks_usec() - start
	_check(preview.valid() and preview.total is String, "Synthetic Stage 50 scores beyond int64")
	screen.session.select_anchor(chamber)
	screen.session.draft = late_draft
	screen.session._update_preview()
	screen._refresh()
	await _screenshot("late-preview")
	var frame_times: Array[int] = []
	for frame in 20:
		start = Time.get_ticks_usec()
		screen.view.orbit(Vector2(0.3, 0.15))
		screen.minimap.orbit(Vector2(0.12, 0.06))
		await process_frame
		frame_times.append(Time.get_ticks_usec() - start)
	frame_times.sort()
	print(JSON.stringify({"synthetic_stage": 50, "board_cubes": state.board.size(), "preview_us": preview_us,
		"initial_ui_us": ui_us, "frame_median_us": frame_times[10], "frame_p95_us": frame_times[18],
		"save_bytes": run.save_bytes().size(), "peak_bytes": OS.get_static_memory_peak_usage(),
		"placement_score": preview.total}))
	# Confirm at the correct fixed Y slice in XZ, then resolve the stage.
	_check(run.confirm(late_draft, state.revision).valid(), "Late fixture confirmation")
	while run.read_state().phase == Phase.PLAYING:
		run.pass_turn(run.read_state().revision)
	run.advance_stage_result(run.read_state().revision)
	screen._begin_session(run)
	await _screenshot("infinite-rewards")
	_check(run.abandon(run.read_state().revision), "Retirement from reward state")
	state = run.read_state()
	state.economy.run_id = "ascension-render-fixture"
	screen._begin_session(LexifoldRunController.new(state, rules, lexicon))
	await _screenshot("retired-summary")
	var stats := preload("res://scripts/ui/run_statistics.gd").build(state)
	var status := Label.new()
	screen.add_child(status)
	var image_path: String = await screen._save_share_image(screen._share_lines(state, "RETIRED", "Normal · Infinite", stats), status)
	_check(not image_path.is_empty() and FileAccess.file_exists(image_path), "Render actual share image")
	if not image_path.is_empty():
		var image := Image.load_from_file(ProjectSettings.globalize_path(image_path))
		_check(image != null and image.save_png("res://builds/m510/share-image.png") == OK, "Copy share image to verification artifacts")
	screen._progress_overlay.hide()
	screen._show_records()
	await _screenshot("infinite-records")
	root.remove_child(screen)
	screen.free()


func _screenshot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_png("res://builds/m510/" + name + ".png") == OK, "Capture " + name)


func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: ", message)
