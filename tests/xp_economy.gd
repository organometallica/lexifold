extends SceneTree

const Economy := preload("res://scripts/systems/xp_economy.gd")
const Stats := preload("res://scripts/ui/run_statistics.gd")
const Main := preload("res://scenes/main.tscn")
var checks := 0
var failed := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check(Economy.award(100, 100) == 0 and Economy.award(124, 100) == 24, "Baseline overperformance")
	_check(Economy.award(9, 8) == 12 and Economy.award(250, 100) == 150, "Exact floor and no Gold cap")
	var weights := Economy.weights(35)
	_check(weights.common == 1275 and weights.uncommon == 1125 and weights.rare == 600, "Rarity midpoint")
	var rules := LexifoldRulesContent.load_bundled().formatted("standard")
	var lexicon := LexifoldLexicon.load_bundled()
	var run := LexifoldRunController.start(57, rules, lexicon, LexifoldRunState.Mode.STANDARD,
		LexifoldRunState.Difficulty.NORMAL, true, true, true)
	var state := run.read_state()
	state.turn.index = run.stage_allowance() - 1
	state.turn.scheduled_plane = rules.plane_for_turn(state.turn.index)
	state.stage_score = run.stage_target() * 4
	state.total_score = state.stage_score
	run = LexifoldRunController.new(state, rules, lexicon)
	run.elapsed_turn_ms = 12345
	_check(run.pass_turn(state.revision), "Close successful stage")
	state = run.read_state()
	_check(state.economy.earned == 300 and state.economy.award == 300, "Award XP once")
	var stats := Stats.build(state)
	_check(stats.ms == 12345 and stats.average == -1, "Pass timing does not count as a placement")
	_check(state.pending_offers.size() == 3 and state.pending_offers[0].category == "placement" and
		state.pending_offers[1].category == "rack" and state.pending_offers[2].category == "enchantment", "Guaranteed offer categories")
	_check(run.advance_stage_result(state.revision), "Open intermission")
	state = run.read_state()
	var prior := state.pending_offers.duplicate(true)
	var draws := state.draw_rng.state
	var bag_size := state.bag.remaining_recipes.size()
	var revision := state.revision
	_check(run.buy_exchange_item("slots", revision) and not run.buy_exchange_item("slots", revision), "Reject duplicate revision")
	state = run.read_state()
	_check(state.pending_offers.size() == 4 and state.pending_offers.slice(0, 3) == prior, "Extra slot preserves old offers")
	_check(run.buy_exchange_item("letter_pack", state.revision), "Buy letter pack")
	state = run.read_state()
	_check(state.bag.remaining_recipes.size() == bag_size + 5 and not run.buy_exchange_item("letter_pack", state.revision), "Finite letter stock")
	_check(run.buy_exchange_item("catalyst_pack", state.revision), "Buy Catalyst pack")
	state = run.read_state()
	_check(state.bag.remaining_recipes.count(LexifoldTileBag.CATALYST_PREFIX + state.economy.catalyst) == 2, "Recipes carry Catalyst metadata")
	var copy := LexifoldRunController.resume(run.save_bytes(), rules, lexicon)
	_check(copy != null and copy.save_bytes() == run.save_bytes(), "Save restores exact shop and recipes")
	_check(copy.buy_exchange_item("reroll", state.revision) and run.buy_exchange_item("reroll", state.revision), "Reroll after resume")
	_check(copy.save_bytes() == run.save_bytes(), "Reroll reproduces exact offers")
	state = run.read_state()
	var report := LexifoldPlaytestReport.collect(LexifoldPlaySession.new(run, rules), {})
	var generated: Array = report.run.events.filter(func(event: Dictionary) -> bool: return event.action == &"reward_offer")
	_check(report.schema == 2 and generated.size() == 3 and generated[0].reason == "stage" and
		generated[1].reason == "added_slot" and generated[2].reason == "reroll" and
		generated[2].choices.size() == 4 and generated[2].pools.size() == 4, "Structured report includes stage, slot and reroll offers")
	_check(not generated[2].choices[0].has("targets") and not generated[2].has("rng"),
		"Report excludes target IDs and RNG internals")
	_check(Economy.price(state.economy, "reroll") == 18 and state.draw_rng.state == draws, "Reroll does not advance bag draws")
	_check(run.buy_exchange_item("reservoir", state.revision), "Buy Reservoir")
	var next := run.read_state()
	_check(next.insight_capacity == state.insight_capacity + 1 and next.insight == state.insight, "Reservoir does not fill")
	_check(run.buy_exchange_item("amplifier", next.revision), "Buy Amplifier")
	var last := LexifoldRunController.start(58, rules, lexicon, LexifoldRunState.Mode.STANDARD,
		LexifoldRunState.Difficulty.NORMAL, true, true, true)
	var final := last.read_state()
	final.stage_index = last.stage_count() - 1
	final.turn.index = rules.stage_start_turn(final.stage_index) + int(rules.stages[final.stage_index].turns) - 1
	final.turn.scheduled_plane = rules.plane_for_turn(final.turn.index)
	final.stage_score = int(rules.stages[final.stage_index].target) * 2
	final.total_score = final.stage_score
	last = LexifoldRunController.new(final, rules, lexicon)
	_check(last.pass_turn(final.revision), "Close final stage")
	final = last.read_state()
	_check(final.economy.earned == 100 and final.pending_offers.is_empty(), "Final XP is awarded without creating a shop")
	_check(last.advance_stage_result(final.revision) and last.read_state().phase == LexifoldRunState.Phase.WON,
		"Final stage goes directly to victory")
	_check(not last.buy_exchange_item("blank_pack", last.read_state().revision), "Terminal run cannot buy")
	var bag := LexifoldTileBag.new()
	bag.remaining_recipes.append("catalyst:A")
	var recipe := bag.draw_standard(rules, LexifoldStableRng.new(0, 0), LexifoldRack.new(), 1, 0)
	_check(recipe == "catalyst:A" and LexifoldTileBag.recipe_letter(recipe) == "A" and bag.remaining_recipes.is_empty(),
		"Assisted draw preserves Catalyst recipe")
	if "--capture" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		await _capture(run, rules, lexicon)
	print("XP economy: %d passed, %d failed" % [checks - failed, failed])
	quit(1 if failed else 0)


func _capture(run: LexifoldRunController, rules: LexifoldRulesContent, lexicon: LexifoldLexicon) -> void:
	root.size = Vector2i(1280, 720)
	var screen: LexifoldPracticeScreen = Main.instantiate()
	screen.settings_path = "user://xp-fixture-%d.cfg" % OS.get_process_id()
	root.add_child(screen)
	screen._begin_session(run)
	await _screen("rewards")
	screen._switch_exchange(true)
	await _screen("exchange")
	var final := run.read_state()
	final.phase = LexifoldRunState.Phase.LOST
	screen._begin_session(LexifoldRunController.new(final, rules, lexicon))
	await _screen("defeat")
	var saved := await screen._save_share_image(
		screen._share_lines(final, "DEFEAT", "Normal · Standard", Stats.build(final)), null)
	_check(not saved.is_empty(), "Rendered share image")
	if not saved.is_empty():
		var source := ProjectSettings.globalize_path(saved)
		var image := Image.load_from_file(source)
		_check(image.get_size() == Vector2i(1080, 1350), "Actual 1080x1350 output")
		_check(DirAccess.copy_absolute(source, ProjectSettings.globalize_path("res://builds/%s/sample-share.png" % ("m59" if "--closeout" in OS.get_cmdline_user_args() else "m57"))) == OK, "Copy sample export")
	screen.queue_free()
	await process_frame


func _screen(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_png("res://builds/%s/%s.png" % ["m59" if "--closeout" in OS.get_cmdline_user_args() else "m57", name]) == OK, "Capture " + name)


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL: ", label)
