extends SceneTree

const Phase := LexifoldRunState.Phase
const Mode := LexifoldRunState.Mode
const Difficulty := LexifoldRunState.Difficulty
const X := Vector3i(1, 0, 0)
const Y := Vector3i(0, 1, 0)
const Z := Vector3i(0, 0, 1)
var rules: LexifoldRulesContent
var lexicon: LexifoldLexicon
var checks := 0
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	rules = LexifoldRulesContent.load_bundled()
	lexicon = LexifoldLexicon.load_bundled()
	test_crowns()
	test_blessings()
	test_word_effects()
	test_spatial_effects()
	test_rewards()
	test_complete_run()
	await test_presentation()
	print("Lexifold roguelike: %d passed, %d failed (%d checks)." % [checks - failures, failures, checks])
	quit(1 if failures else 0)


func check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + description)


func fresh() -> LexifoldRunController:
	return LexifoldRunController.start(68, rules, lexicon, Mode.STANDARD, Difficulty.NORMAL, true)


func cat(axis := LexifoldGrid.Axis.X) -> LexifoldPlacementDraft:
	var draft := LexifoldPlacementDraft.new(axis, 0)
	draft.place(Vector3i.ZERO, 4)
	draft.place(LexifoldGrid.POSITIVE_STEPS[axis], 2)
	draft.place(2 * LexifoldGrid.POSITIVE_STEPS[axis], 6)
	return draft


func test_crowns() -> void:
	for fixture in [[99, 100, 0], [100, 100, 1], [119, 100, 1], [120, 100, 2],
			[149, 100, 2], [150, 100, 3], [121, 101, 1], [122, 101, 2],
			[151, 101, 2], [152, 101, 3]]:
		check(rules.mastery(fixture[0], fixture[1]) == fixture[2], "Exact crown threshold %s" % str(fixture))


func test_blessings() -> void:
	var run := fresh()
	check(run.read_state().insight == 6 and run.read_state().insight_capacity == 10, "Run opens with configured Insight")
	var initial := run.save_bytes()
	check(not run.activate_blessing("revelation", 0) and not run.activate_blessing("renewal", 0, [1, 1])
		and not run.activate_blessing("transmutation", 0, [1], "M")
		and not run.activate_blessing("freedom", 0, [], "", 0, 0)
		and not run.activate_blessing("freedom", 0, [], "", 1, 8)
		and run.save_bytes() == initial, "Unavailable and invalid Blessings are pure")
	check(run.activate_blessing("transmutation", 0, [1], "Z"), "Transmutation succeeds with finite recipe")
	var after := run.read_state()
	check(after.rack.tiles[0].letter == "Z" and after.rack.tiles[0].instance_id == 8
		and after.rack.tiles[0].printed_value == 10 and after.insight == 3
		and after.draw_rng.state == fresh().read_state().draw_rng.state, "Transmutation preserves position and uses no draw RNG")
	check(not run.activate_blessing("transmutation", after.revision, [2], "Z")
		and not run.activate_blessing("freedom", after.revision, [], "", 1), "Once per turn and affordability")
	check(run.activate_blessing("renewal", after.revision, [2, 3, 4])
		and not run.read_state().exchange_used and run.read_state().insight == 1, "Renewal draws without spending free exchange")
	var loaded := LexifoldRunController.resume(run.save_bytes(), rules, lexicon)
	check(loaded != null and loaded.save_bytes() == run.save_bytes(), "Activation receipts survive save")
	run = fresh()
	check(run.activate_blessing("freedom", 0, [], "", 2, 0), "Freedom targets occupied slice")
	check(run.read_state().turn.active_plane() == 2 and run.read_state().insight == 2
		and run.confirm(cat(LexifoldGrid.Axis.Y), 1).valid(), "Freedom enables legal alternate placement")
	check(run.read_state().turn.scheduled_plane == 1 and not run.read_state().turn.has_plane_override, "Rotate from scheduled plane")
	run = fresh()
	check(run.activate_blessing("amplification", 0), "Arm Amplification")
	var armed := run.save_bytes()
	var preview := run.preview(cat())
	check(preview.valid() and preview.total == 10 and armed == run.save_bytes(), "Amplification preview is pure")
	check(run.confirm(cat(), 1).total == 10 and "amplification" not in run.read_state().used_blessings,
		"Amplification consumes on commit")
	run = fresh()
	run.activate_blessing("amplification", 0)
	run.pass_turn(1)
	check(run.read_state().insight == 2 and run.read_state().used_blessings.is_empty(), "Pass expires Amplification without refund")
	var state := fresh().read_state()
	state.boons.assign(["steward", "reserve_rack"])
	run = LexifoldRunController.new(state, rules, lexicon)
	check(run.blessing_cost("renewal") == 1 and run.exchange([1, 2, 3, 4], 0)
		and run.read_state().insight == 7, "Steward price and Reserve Rack recovery")


func score_cat(boons: Array[String], enchantment: StringName, growth := 0) -> int:
	var state := fresh().read_state()
	state.boons = boons
	state.rack.tiles[3].enchantment_id = enchantment
	state.rack.tiles[3].growth_count = growth
	var run := LexifoldRunController.new(state, rules, lexicon)
	var before := run.save_bytes()
	var result := run.preview(cat())
	check(result.valid() and before == run.save_bytes(), "Preview purity for " + String(enchantment))
	var sum := 0
	for event in result.score_events:
		sum += event.points
	var committed := run.confirm(cat(), 0)
	check(sum == result.total and committed.score_events == result.score_events, "Ledger and commit agree")
	if enchantment == &"growth":
		check(run.read_state().board.tile_at(Vector3i.ZERO).growth_count == mini(growth + 1, 10), "Growth advances once")
	return result.total


func test_word_effects() -> void:
	check(score_cat(["minimalist", "frontier"], &"") == 13, "Minimalist; Frontier excludes opening")
	check(score_cat([], &"gilded") == 10, "Gilded doubles changed run")
	check(score_cat([], &"growth", 2) == 7, "Growth uses pre-turn value")
	check(score_cat([], &"growth", 10) == 15, "Growth cap is persistent")
	check(score_cat([], &"resonant") == 8, "Resonant uses occupied face neighbors")
	check(score_cat(["enchanter"], &"volatile") == 27, "Enchanter additive precedes Volatile")
	var state := fresh().read_state()
	state.boons.assign(["lexicographer", "heavy_metal"])
	var draft := LexifoldPlacementDraft.new(LexifoldGrid.Axis.X, 0)
	for index in 6:
		var letter := "JAZZES"[index]
		state.rack.tiles[index] = LexifoldTile.new(index + 1, letter, rules.letter_value(letter))
		draft.place(X * index, index + 1)
	state.rack.tiles[0].enchantment_id = &"gilded"
	state.rack.tiles[2].enchantment_id = &"gilded"
	var run := LexifoldRunController.new(state, rules, lexicon)
	var result := run.preview(draft)
	check(result.valid() and result.total == 242, "Lexicographer stacks with one Gilded per run after Heavy Metal")


func test_spatial_effects() -> void:
	var run := fresh()
	run.confirm(cat(), 0)
	var state := run.read_state()
	state.boons.assign(["architect", "frontier", "nexus_scholar", "compaction"])
	state.board.tile_at(X).enchantment_id = &"catalyst"
	run = LexifoldRunController.new(state, rules, lexicon)
	var jam := LexifoldPlacementDraft.new(LexifoldGrid.Axis.Z, 0)
	for tile in state.rack.tiles:
		if tile.letter == "J":
			jam.place(X - Z, tile.instance_id)
		elif tile.letter == "M":
			jam.place(X + Z, tile.instance_id)
	var result := run.confirm(jam, state.revision)
	check(result.valid() and result.total == 38, "Catalyst and Architect stack with Frontier")
	state = run.read_state()
	# Replace two fixture rack faces while retaining their IDs.
	state.rack.tiles[0].letter = "M"
	state.rack.tiles[0].printed_value = 3
	state.rack.tiles[1].letter = "P"
	state.rack.tiles[1].printed_value = 3
	var map := LexifoldPlacementDraft.new(LexifoldGrid.Axis.Y, 1)
	map.place(X - Y, state.rack.tiles[0].instance_id)
	map.place(X + Y, state.rack.tiles[1].instance_id)
	run = LexifoldRunController.new(state, rules, lexicon)
	result = run.confirm(map, state.revision)
	check(result.valid() and result.total == 73 and run.read_state().insight == 7
		and run.read_state().nexus_insight_used, "Nexus Scholar grants once after enhanced Nexus award")
	# Complete CAT on a parallel line next to a committed CAT to form two-letter crosses.
	state = fresh().read_state()
	state.boons.assign(["compaction"])
	state.turn.index = 3
	state.turn.scheduled_plane = LexifoldGrid.PlacementPlane.XY
	for index in 3:
		var letter := "ETA"[index]
		state.board.add_tile(X * index, LexifoldTile.new(20 + index, letter, rules.letter_value(letter)))
	state.next_tile_id = 23
	var draft := LexifoldPlacementDraft.new(LexifoldGrid.Axis.X, 0)
	# Reuse the E anchor so only position 1 forms an out-of-line adjacency.
	state.board.add_tile(Y, LexifoldTile.new(23, "E", 1))
	state.next_tile_id = 24
	for index in 2:
		var letter := "AT"[index]
		state.rack.tiles[index] = LexifoldTile.new(index + 1, letter, rules.letter_value(letter))
		draft.place(Y + X * (index + 1), index + 1)
	run = LexifoldRunController.new(state, rules, lexicon)
	result = run.preview(draft)
	if result.valid():
		var found := false
		for event in result.score_events:
			found = found or event.get("label") == "Compaction" and event.points == 4
		check(found, "Compaction counts only perpendicular new-to-old contacts")
	else:
		check(false, "Compaction fixture must have valid crosswords")


func test_rewards() -> void:
	var run := fresh()
	var state := run.read_state()
	state.stage_score = run.stage_target()
	state.turn.index = 5
	state.turn.scheduled_plane = rules.plane_for_turn(5)
	state.boons.assign(["frugal"])
	run = LexifoldRunController.new(state, rules, lexicon)
	var paired := LexifoldRunController.resume(run.save_bytes(), rules, lexicon)
	check(run.pass_turn(0) and paired.pass_turn(0) and run.save_bytes() == paired.save_bytes(), "Sealed offers deterministic")
	var boundary := run.read_state()
	check(boundary.phase == Phase.STAGE_RESULT and boundary.insight == 9 and boundary.stage_recovery == 3
		and boundary.pending_offers.size() == 3 and boundary.pending_offers[0].id != boundary.pending_offers[1].id,
		"Qualified boundary applies Frugal and seals unique choices")
	check(not run.choose_reward(0, 0, boundary.revision) and run.advance_stage_result(boundary.revision),
		"Reward cannot bypass result acknowledgment")
	paired = LexifoldRunController.resume(run.save_bytes(), rules, lexicon)
	check(paired != null and paired.read_state().phase == Phase.REWARD, "Resume sealed reward selection")
	var reward := paired.read_state()
	var id: int = reward.pending_offers[2].targets[0]
	check(not paired.choose_reward(2, 99, reward.revision) and paired.choose_reward(2, id, reward.revision),
		"Enchantment validates eligible instance")
	check(paired.read_state().rack.tile_by_id(id).enchantment_id == StringName(reward.pending_offers[2].id)
		and paired.read_state().stage_index == 1 and not paired.choose_reward(2, id, reward.revision),
		"Enchantment persists and reward cannot be applied twice")
	check(paired.read_state().draw_rng.state == boundary.draw_rng.state, "Offers use independent RNG")


func test_complete_run() -> void:
	var stages := rules.stages.duplicate(true)
	rules.stages[0].target = 5
	for index in range(1, rules.stages.size()):
		rules.stages[index].target = 0
	var run := fresh()
	run.confirm(cat(), 0)
	for stage in rules.stages.size():
		for turn in range(run.read_state().turn.index, rules.stage_start_turn(stage + 1)):
			check(run.pass_turn(run.read_state().revision), "Advance fixture turn")
		var result := run.read_state()
		check(result.phase == Phase.STAGE_RESULT and result.board.size() == 3, "Result keeps persistent board")
		check(run.advance_stage_result(result.revision), "Acknowledge stage")
		if stage < rules.stages.size() - 1:
			var reward := run.read_state()
			check(reward.phase == Phase.REWARD and run.choose_reward(0, 0, reward.revision),
				"Take one unique Boon at each nonfinal boundary")
	check(run.read_state().phase == Phase.WON and run.read_state().boons.size() == 4
		and run.read_state().insight == 10 and run.read_state().pending_offers.is_empty()
		and run.read_state().stage_recovery == 0, "Victory grants no final recovery or offer")
	rules.stages = stages
	run = fresh()
	for turn in 6:
		run.pass_turn(run.read_state().revision)
	check(run.read_state().pending_offers.is_empty() and run.advance_stage_result(run.read_state().revision)
		and run.read_state().phase == Phase.LOST and run.read_state().insight == 6, "Defeat grants no reward or recovery")
	var state := fresh().read_state()
	state.boons.assign(["frugal"])
	state.insight = 9
	state.stage_score = 37
	state.turn.index = 5
	state.turn.scheduled_plane = rules.plane_for_turn(5)
	run = LexifoldRunController.new(state, rules, lexicon)
	var before := run.save_bytes()
	var result := run.preview(cat(LexifoldGrid.Axis.Y))
	check(result.valid() and result.resource_events.size() == 1 and result.resource_events[0].amount == 1
		and result.resource_events[0].requested == 3 and before == run.save_bytes(), "Boundary Insight projection includes cap and Frugal")
	check(run.confirm(cat(LexifoldGrid.Axis.Y), 0).valid() and run.read_state().stage_recovery == 1
		and run.read_state().insight == 10, "Boundary recovery matches preview")


func test_presentation() -> void:
	var screen := preload("res://scenes/main.tscn").instantiate() as LexifoldPracticeScreen
	screen.standard_checkpoint_path = "user://lexifold_m32_test_%d.dat" % OS.get_process_id()
	root.add_child(screen)
	await process_frame
	for fixture in [[5, "BRONZE", "bronze"], [4, "SILVER", "silver"]]:
		screen._rules.stages[0].target = fixture[0]
		screen.start_standard(68, Difficulty.NORMAL)
		for item in cat().placements:
			screen.session.place(item.tile_id, item.cell)
		screen._confirm()
		check(screen._stage_event.text.contains(fixture[1]), fixture[1] + " celebration presented")
		await capture(fixture[2])
		screen._finish_scoring(false)
	screen._rules.stages[0].target = 3
	screen.start_standard(68, Difficulty.NORMAL)
	var session := screen.session
	var before := session.run.save_bytes()
	screen._show_powers()
	check(screen._powers_dialog.visible, "Powers panel is available in Standard")
	await capture("powers")
	screen._powers_dialog.hide()
	check(session.run.save_bytes() == before, "Closing the powers panel is pure")
	screen._target_blessing("amplification")
	var dialog := screen.get_child(-1) as ConfirmationDialog
	dialog.canceled.emit()
	await process_frame
	check(session.run.save_bytes() == before, "Cancel activation preserves resources")
	screen._target_blessing("amplification")
	dialog = screen.get_child(-1) as ConfirmationDialog
	dialog.confirmed.emit()
	await process_frame
	check(session.state.insight == 2 and screen._powers_button.text.contains("×2"), "Confirmation spends Insight and shows pending effect")
	before = session.run.save_bytes()
	for item in cat().placements:
		session.place(item.tile_id, item.cell)
	check(not session.activate_blessing("renewal", session.state.revision, [1], "", -1, 0)
		and session.run.save_bytes() == before, "A draft prevents activation")
	check(session.preview.mastery == 3 and screen._stage_event.text.contains("Unranked"), "Preview hints Gold while confirmed crown remains Unranked")
	screen._confirm()
	check(screen._stage_event.text.contains("GOLD MASTERY"), "One placement celebrates highest crossed tier")
	await capture("gold")
	screen.view.reduced_motion = true
	screen._finish_scoring()
	for tile in session.state.rack.tiles:
		if tile.letter == "J":
			session.place(tile.instance_id, X - Z)
		elif tile.letter == "M":
			session.place(tile.instance_id, X + Z)
	screen._confirm()
	check(not screen._target_crossed and session.state.turn.index == 2, "Another Gold-scoring move does not repeat celebration")
	screen._finish_scoring()
	for index in range(2, 6):
		session.pass_turn()
	check(screen._progress_overlay.visible and session.state.phase == Phase.STAGE_RESULT, "Stage Complete blocks the board")
	await capture("stage-complete")
	press_first(screen._progress_box)
	check(session.state.phase == Phase.REWARD, "Acknowledge modal to view sealed offers")
	await capture("reward")
	press_first(screen._progress_box)
	check(session.state.stage_index == 1 and session.state.boons.size() == 1
		and not screen._progress_overlay.visible, "Reward button acquires Boon and advances")
	screen.start_practice(68, 3)
	screen._set_finder_letter("C")
	screen._finder_panel.show()
	await capture("finder")
	var path := screen.standard_checkpoint_path
	screen.queue_free()
	await process_frame
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path + ".backup")


func press_first(box: VBoxContainer) -> void:
	for child in box.get_children():
		if child is Button and not child is OptionButton:
			child.pressed.emit()
			return


func capture(name: String) -> void:
	if "--capture" not in OS.get_cmdline_user_args() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://.local/m32-" + name + ".png") == OK, "Capture " + name)
