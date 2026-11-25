extends SceneTree

const Difficulty := LexifoldRunState.Difficulty
const Phase := LexifoldRunState.Phase

var rules: LexifoldRulesContent
var lexicon: LexifoldLexicon
var checks := 0
var failures := 0


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	rules = LexifoldRulesContent.load_bundled()
	lexicon = LexifoldLexicon.load_bundled()
	test_draws()
	test_stages()
	test_configured_allowance()
	test_autosave()
	await test_interface()
	await test_stage_presentation()
	print("Lexifold Standard: %d passed, %d failed (%d checks)." % [checks - failures, failures, checks])
	quit(1 if failures else 0)


func check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + description)


func start(seed_value: int, difficulty := Difficulty.NORMAL) -> LexifoldRunController:
	return LexifoldRunController.start(seed_value, rules, lexicon, LexifoldRunState.Mode.STANDARD, difficulty, false)


func letters(state: LexifoldRunState) -> String:
	var result := ""
	for tile in state.rack.tiles:
		result += "_" if tile.is_blank else tile.letter
	return result


func test_draws() -> void:
	var openings := ["XNSTEVE", "XNSEFVE", "XNSHEVE"]
	var exchanges := ["NTEVEAI", "NEFVEIP", "NHEVEYS"]
	for difficulty in [Difficulty.EASY, Difficulty.NORMAL, Difficulty.HARD]:
		var run := start(1, difficulty)
		var before := run.read_state()
		check(letters(before) == openings[difficulty] and before.bag.cycle == 1
			and before.bag.remaining_recipes.size() == 93, "Versioned opening golden")
		var restored := LexifoldRunController.resume(run.save_bytes(), rules, lexicon)
		check(restored != null and restored.read_state().difficulty == difficulty, "Restore difficulty")
		check(run.exchange([1, 3, 7], before.revision)
			and restored.exchange([7, 1, 3], before.revision), "Exchange accepts equivalent ID sets")
		check(letters(run.read_state()) == exchanges[difficulty]
			and run.read_state().draw_rng.state == 1045878015, "Versioned exchange golden")
		check(run.save_bytes() == restored.save_bytes() and
			run.read_state().reward_rng.state == before.reward_rng.state, "Replay and independent reward stream")
	var rack_letters: Array[String] = ["A", "T", "T", "B", "C", "D"]
	check(LexifoldTileBag.standard_weight("E", rack_letters, 900, rules.draw_policy) == 1024
		and LexifoldTileBag.standard_weight("Q", rack_letters, 900, rules.draw_policy) == 371
		and LexifoldTileBag.standard_weight("T", rack_letters, 900, rules.draw_policy) == 281,
		"Golden vowel and repetition weights")
	var bag := LexifoldTileBag.new()
	var rng := LexifoldStableRng.new(123)
	var remaining := rules.supply()
	for index in remaining.size():
		var recipe := bag.draw_standard(rules, rng, LexifoldRack.new(), Difficulty.HARD, 0)
		check(recipe in remaining and bag.remaining_recipes.size() == 99 - index,
			"Hard removes only an available occurrence")
		remaining.erase(recipe)
	check(remaining.is_empty() and bag.cycle == 1, "Complete Hard first-cycle distribution")
	bag.remaining_recipes.assign(["Z"])
	check(bag.draw_standard(rules, rng, LexifoldRack.new(), Difficulty.EASY, 1) == "Z"
		and bag.cycle == 1, "No manufactured alternative when only rare recipe remains")
	bag.draw_standard(rules, rng, LexifoldRack.new(), Difficulty.EASY, 1)
	check(bag.cycle == 2 and bag.remaining_recipes.size() == 99, "Refill only when needed")
	var state := start(1).read_state()
	state.bag.remaining_recipes.assign(["Z"])
	var exchange := LexifoldRunController.new(state, rules, lexicon)
	check(exchange.exchange([1, 3, 7], state.revision)
		and exchange.read_state().rack.tiles[4].letter == "Z"
		and exchange.read_state().bag.cycle == 2
		and exchange.read_state().bag.remaining_recipes.size() == 101, "Exchange crosses cycle before returns")


func cat_draft() -> LexifoldPlacementDraft:
	var draft := LexifoldPlacementDraft.new(LexifoldGrid.Axis.X, 0)
	draft.place(Vector3i.ZERO, 4)
	draft.place(Vector3i(1, 0, 0), 2)
	draft.place(Vector3i(2, 0, 0), 6)
	return draft


func test_stages() -> void:
	var run := start(68)
	var stages := rules.stages.duplicate(true)
	var placement := run.confirm(cat_draft(), 0)
	check(placement.valid() and placement.total == 5 and run.read_state().stage_score == 5
		and run.read_state().total_score == 5, "Confirmed CAT feeds stage and cumulative scores")
	for turn in range(1, 6):
		check(run.pass_turn(run.read_state().revision), "Pass consumes one turn")
	var result := run.read_state()
	check(result.phase == Phase.STAGE_RESULT and result.turn.index == 6
		and result.turn.scheduled_plane == rules.plane_for_turn(6)
		and not run.pass_turn(result.revision), "Stage result blocks a seventh turn")
	check(run.advance_stage_result(result.revision) and run.read_state().phase == Phase.LOST
		and run.read_state().board.size() == 3, "Missed target ends Standard and preserves board")
	for index in 5:
		rules.stages[index].target = 5 if index == 0 else 0
	run = start(68)
	check(run.confirm(cat_draft(), 0).valid(), "Open full-flow fixture")
	check(run.read_state().phase == Phase.PLAYING and run.read_state().stage_score == run.stage_target(),
		"Reaching target early preserves remaining turns")
	for stage in 5:
		var before := run.read_state()
		check(run.exchange([before.rack.tiles[0].instance_id], before.revision), "One exchange per stage")
		check(not run.exchange([before.rack.tiles[1].instance_id], run.read_state().revision), "No second stage exchange")
		for turn in range(before.turn.index, (stage + 1) * 6):
			check(run.pass_turn(run.read_state().revision), "Complete fixture turn allowance")
		result = run.read_state()
		check(result.phase == Phase.STAGE_RESULT, "Show each stage result")
		var resumed := LexifoldRunController.resume(run.save_bytes(), rules, lexicon)
		check(resumed != null and resumed.save_bytes() == run.save_bytes(), "Resume exactly at stage result")
		check(run.advance_stage_result(result.revision) and not run.advance_stage_result(result.revision),
			"Continue a stage result exactly once")
		if stage < 4:
			var entered := run.read_state()
			check(entered.stage_index == stage + 1 and entered.stage_score == 0 and entered.total_score == 5
				and entered.board.size() == 3 and not entered.exchange_used
				and entered.turn.index == result.turn.index, "Next stage resets only stage fields")
	check(run.read_state().phase == Phase.WON and run.read_state().turn.index == 30, "Five stages end in victory")
	rules.stages = stages


func test_configured_allowance() -> void:
	var stages := rules.stages.duplicate(true)
	rules.stages[0].turns = 2
	rules.stages[0].target = 5
	rules.stages[1].turns = 3
	var run := start(68)
	run.confirm(cat_draft(), 0)
	check(run.stage_turn() == 1 and run.stage_allowance() == 2
		and run.read_state().phase == Phase.PLAYING, "Configured first stage allows the full two turns")
	run.pass_turn(run.read_state().revision)
	check(run.read_state().phase == Phase.STAGE_RESULT and run.advance_stage_result(run.read_state().revision)
		and run.stage_turn() == 0 and run.stage_allowance() == 3 and run.read_state().turn.index == 2,
		"Unequal stage allowances preserve cumulative turns")
	rules.stages = stages


func test_autosave() -> void:
	var path := "user://lexifold_standard_test_%d.dat" % OS.get_process_id()
	var run := start(68)
	check(run.set_autosave(path, true), "Initialize checkpoint")
	var opening := run.save_bytes()
	check(run.confirm(cat_draft(), 0).valid(), "Save placement before reporting success")
	var latest := LexifoldRunController.read_checkpoint(path, rules, lexicon)
	var backup := LexifoldRunController.read_checkpoint(path + ".backup", rules, lexicon)
	check(latest != null and latest.save_bytes() == run.save_bytes(), "Primary stores post-move checkpoint")
	check(backup != null and backup.save_bytes() == opening, "Backup retains last valid checkpoint")
	check(not run.confirm(cat_draft(), 0).valid(), "Repeated confirmation cannot consume another draw")
	check(run.abandon(run.read_state().revision)
		and LexifoldRunController.read_checkpoint(path, rules, lexicon).read_state().phase == Phase.ABANDONED,
		"Abandonment persists separately from defeat")
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path + ".backup")
	var parent := "user://lexifold_standard_rollback_%d" % OS.get_process_id()
	DirAccess.make_dir_absolute(parent)
	check(run.set_autosave(parent + "/run.dat", false), "Bind a subsequent checkpoint path")
	DirAccess.remove_absolute(parent)
	run = start(68)
	run.set_autosave(parent + "/run.dat", false)
	var before := run.save_bytes()
	var failed := run.confirm(cat_draft(), 0)
	check(not failed.valid() and failed.errors[0].code == LexifoldMoveEvaluation.ErrorCode.CHECKPOINT_FAILED
		and run.save_bytes() == before, "Checkpoint failure rolls back board, score, turn and RNG")


func test_interface() -> void:
	var scene := preload("res://scenes/main.tscn").instantiate() as LexifoldPracticeScreen
	scene.enable_roguelike = false
	scene.standard_checkpoint_path = "user://lexifold_standard_ui_%d.dat" % OS.get_process_id()
	scene.settings_path = "user://lexifold_standard_ui_%d.cfg" % OS.get_process_id()
	root.add_child(scene)
	await process_frame
	scene._standard_seed.text = "68"
	scene._difficulty_picker.select(Difficulty.NORMAL)
	scene._start_standard_from_menu()
	await process_frame
	await process_frame
	await capture("standard-opening")
	var session := scene.session
	var before := session.run.save_bytes()
	var initial := session.rack_order.duplicate()
	var from_tile := scene.rack_buttons[0]
	var to_tile := scene.rack_buttons[4]
	if DisplayServer.get_name() == "headless":
		to_tile._drop_data(to_tile.size * 0.5, {"lexifold_tile": from_tile.tile_id})
	else:
		drag(from_tile.get_global_rect().get_center(), to_tile.get_global_rect().get_center())
	check(session.rack_order[4] == initial[0] and session.rack_order.slice(0, 4) == initial.slice(1, 5),
		"Rack drop inserts tile and preserves neighboring order")
	check(before == session.run.save_bytes(), "Rack drop is cosmetic")
	session.sort_rack()
	session.shuffle_rack()
	check(before == session.run.save_bytes(), "Sort and Shuffle are cosmetic")
	session.move_rack_tile(2, 6)
	session.focus_cell(Vector3i.ZERO, true)
	check(session.type_letter("A") and session.draft.placements[0].tile_id == 2,
		"Typing a duplicate face picks the same authoritative ID after reorder")
	session.clear()
	for placement in cat_draft().placements:
		session.place(placement.tile_id, placement.cell)
	check(session.confirm().valid(), "Standard interface confirms a real word")
	for turn in range(1, 6):
		session.pass_turn()
	check(scene._continue_stage_button.visible and session.state.phase == Phase.STAGE_RESULT, "Interface exposes stage result")
	await capture("stage-result")
	scene._continue_standard_stage()
	check(scene._status.text == "Defeat", "Interface distinguishes Standard defeat")
	scene._menu_from_game()
	scene._resume_standard()
	check(scene.session.state.phase == Phase.LOST and scene.session.state.total_score == 5,
		"Resume opens the exact saved result")
	var corrupt := FileAccess.open(scene.standard_checkpoint_path, FileAccess.WRITE)
	corrupt.store_string("Damaged checkpoint")
	corrupt.close()
	scene._menu_from_game()
	scene._resume_standard()
	check(scene.session.state.phase == Phase.STAGE_RESULT and scene.session.state.total_score == 5,
		"Bad primary falls back to the last valid stage result")
	scene._continue_standard_stage()
	check(scene.session.state.phase == Phase.LOST, "Recovered result can write a new primary")
	scene._reduced_motion = true
	scene.start_practice(68, 3)
	await process_frame
	session = scene.session
	var base_board := session.run.save_bytes()
	var first := session.state.board.sorted_cells()[0]
	var face := session.state.board.tile_at(first).letter
	var slice_before := session.draft.slice
	scene._set_finder_letter(face)
	check(session.draft.slice == slice_before and scene._finder_cells[face].has(first),
		"Finder selects without navigating")
	var main_matches := marker_count(scene.view)
	var map_matches := marker_count(scene.minimap)
	check(main_matches == scene._finder_cells[face].size() and map_matches == main_matches,
		"Finder highlights all matches in main and minimap")
	scene.set_visibility(LexifoldSpatialView.Visibility.ACTIVE_ONLY, false)
	check(marker_count(scene.view) < main_matches and marker_count(scene.minimap) == map_matches,
		"Active Only maintains visibility and minimap remains complete")
	check(scene._finder_status.text.contains("other slices"), "Active Only describes hidden matches")
	scene._finder_panel.show()
	await capture("letter-finder")
	scene._go_to_finder_match()
	check(session.cursor == first and base_board == session.run.save_bytes(),
		"Deliberate finder navigation selects an anchor without changing run")
	var other: Variant = null
	var normal := LexifoldGrid.SLICE_NORMALS[session.plane()]
	for cell in session.state.board.sorted_cells():
		if cell[normal] != session.draft.slice:
			other = cell
			break
	check(other is Vector3i, "Fixture has an out-of-slice finder target")
	if other is Vector3i:
		var spot := first + LexifoldGrid.POSITIVE_STEPS[session.draft.axis]
		while session.state.board.occupied(spot):
			spot += LexifoldGrid.POSITIVE_STEPS[session.draft.axis]
		var tile := session.state.rack.tiles[0]
		check(session.place(tile.instance_id, spot, "A" if tile.is_blank else ""), "Draft created before navigation")
		var draft_slice := session.draft.slice
		var other_letter := session.state.board.tile_at(other).letter
		scene._set_finder_letter(other_letter)
		scene._finder_index = scene._finder_cells[other_letter].find(other)
		scene._go_to_finder_match()
		check(session.draft.slice == draft_slice and session.draft.placements.size() == 1,
			"Finder navigation protects draft on another slice")
		session.clear()
	var saved_letter := scene._finder_letter
	var previous_plane := session.plane()
	check(session.pass_turn() and session.plane() != previous_plane and scene._finder_letter == saved_letter
		and marker_count(scene.minimap) == scene._finder_cells[saved_letter].size(), "Finder survives rotation and new view snapshot")
	scene._set_finder_letter("")
	check(marker_count(scene.view) == 0 and marker_count(scene.minimap) == 0, "Clear removes finder outlines")
	scene.queue_free()
	await process_frame
	DirAccess.remove_absolute(scene_path(false))
	DirAccess.remove_absolute(scene_path(true))


func test_stage_presentation() -> void:
	var scene := preload("res://scenes/main.tscn").instantiate() as LexifoldPracticeScreen
	scene.enable_roguelike = false
	scene.standard_checkpoint_path = "user://lexifold_stage_ui_%d.dat" % OS.get_process_id()
	root.add_child(scene)
	await process_frame
	for index in scene._rules.stages.size():
		scene._rules.stages[index].target = 5 if index == 0 else 0
	scene.start_standard(68, Difficulty.NORMAL)
	var session := scene.session
	var opening := session.run.save_bytes()
	check(session.state.diagnostics.size() == 1 and session.state.diagnostics[0].draws.size() == 7,
		"Opening journal records seven drawn IDs")
	var cat := cat_draft()
	session.place(cat.placements[0].tile_id, cat.placements[0].cell)
	check(scene._stage_projected.value == scene._stage_confirmed.value, "Invalid draft gives no projected progress")
	for index in range(1, cat.placements.size()):
		var tile := cat.placements[index]
		session.place(tile.tile_id, tile.cell)
	check(scene._stage_confirmed.value == 0 and scene._stage_projected.value == 5
		and scene._stage_event.text == "Draft reaches target" and opening == session.run.save_bytes(),
		"Valid draft projects a threshold without changing the run or journal")
	await capture("target-preview")
	scene._confirm()
	check(scene._target_crossed and scene._stage_event.text.contains("TARGET ACHIEVED")
		and scene._hud.text.contains("Stage score 5 / 5"),
		"Confirm celebrates first threshold crossing")
	await capture("target-achieved")
	var committed := session.run.save_bytes()
	scene.view.reduced_motion = true
	scene._finish_scoring()
	check(not scene._target_crossed and scene._stage_confirmed.value == 5 and committed == session.run.save_bytes(),
		"Interrupting transfer settles progress without another commit")
	scene._reduced_motion = true
	for name_and_offset in [["J", -1], ["M", 1]]:
		for tile in session.state.rack.tiles:
			if tile.letter == name_and_offset[0]:
				session.place(tile.instance_id, Vector3i(1, 0, name_and_offset[1]))
				break
	session.choose_direction(Vector3i(0, 0, 1))
	check(session.preview.valid(), "Second placement fixture is legal after reaching target")
	scene._confirm()
	check(not scene._target_crossed and scene._stage_event.text == "✓ Target achieved"
		and session.state.total_score > 5, "Later placement does not repeat the threshold celebration")
	scene._finish_scoring()
	for stage in scene._rules.stages.size():
		while session.state.phase == Phase.PLAYING:
			if not session.pass_turn():
				check(false, "Could not advance fixture turn")
				break
		check(session.continue_stage(), "Acknowledge fixture stage result")
		if stage == 0:
			check(scene._stage_confirmed.value == 0 and session.state.stage_index == 1,
				"Successful stage transition resets confirmed stage progress")
			await capture("stage-transition")
	check(scene._status.text == "Victory" and session.summary().stages == 5 and session.summary().turns == 30
		and session.summary().longest == "CAT" and session.summary().words == 2,
		"Victory screen reports completed stages, turns and word statistics")
	var final := session.run.save_bytes()
	check(not session.pass_turn() and not session.exchange([session.state.rack.tiles[0].instance_id])
		and final == session.run.save_bytes(), "Terminal run input is inert")
	await capture("victory")
	var path := scene.standard_checkpoint_path
	scene.queue_free()
	await process_frame
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path + ".backup")


func capture(name: String) -> void:
	if "--capture" not in OS.get_cmdline_user_args() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var code := root.get_texture().get_image().save_png("res://.local/m31-" + name + ".png")
	check(code == OK, "Capture " + name)


func scene_path(backup: bool) -> String:
	return ("user://lexifold_standard_ui_%d.dat" % OS.get_process_id()) + (".backup" if backup else "")


func marker_count(view: LexifoldSpatialView) -> int:
	var result := 0
	for cube in view.committed.get_children():
		var marker := cube.get_node_or_null("LetterFinder") as MeshInstance3D
		if marker != null and marker.visible:
			result += 1
	return result


func drag(first: Vector2, last: Vector2) -> void:
	root.warp_mouse(first)
	var press := InputEventMouseButton.new()
	press.position = first
	press.global_position = first
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	root.push_input(press, true)
	var previous := first
	for fraction in [0.25, 0.5, 0.75, 1.0]:
		var motion := InputEventMouseMotion.new()
		motion.position = first.lerp(last, fraction)
		motion.global_position = motion.position
		motion.relative = motion.position - previous
		motion.button_mask = MOUSE_BUTTON_MASK_LEFT
		root.warp_mouse(motion.position)
		root.push_input(motion, true)
		previous = motion.position
	check(root.gui_is_dragging(), "Native rack rearrangement drag started")
	var release := InputEventMouseButton.new()
	release.position = last
	release.global_position = last
	release.button_index = MOUSE_BUTTON_LEFT
	root.push_input(release, true)
