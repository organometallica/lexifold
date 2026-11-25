extends RefCounted

const Axis := LexifoldGrid.Axis
const Planes := LexifoldGrid.PlacementPlane
const Phase := LexifoldRunState.Phase
const Mode := LexifoldRunState.Mode
const Error := LexifoldMoveEvaluation.ErrorCode
const X := Vector3i(1, 0, 0)
const Y := Vector3i(0, 1, 0)
const Z := Vector3i(0, 0, 1)
const CENTER := Vector3i.ZERO

var _check: Callable
var _rules: LexifoldRulesContent
var _lexicon: LexifoldLexicon


func run(check: Callable) -> bool:
	_check = check
	_rules = LexifoldRulesContent.load_bundled()
	_lexicon = LexifoldLexicon.from_words(PackedStringArray([
		"CAT", "BAT", "MAP", "CATS", "AT", "TRAINER", "PLANET", "PLANE", "CATALOGS"]))
	_check.call(_rules != null, "Load versioned rules")
	if _rules == null:
		return false
	_test_lexicon()
	_test_supply()
	_test_spatial_queries()
	_test_invalid_moves()
	_test_intersections()
	_test_crosswords()
	_test_scoring()
	_test_replay()
	_test_progression()
	_test_scale()
	return true


func _test_lexicon() -> void:
	var production := LexifoldLexicon.load_bundled()
	_check.call(production != null, "Bundled lexicon matches manifest")
	if production == null:
		return
	_check.call(production.size() == 77058, "Pinned production word count")
	_check.call(production.contains("cAt") and production.contains("CATS"), "Case and inflection")
	_check.call(production.contains("AT") and not production.contains("AT", 3),
		"Secondary and primary lengths differ")
	_check.call(not production.contains("A") and not production.contains("CÄT") and
		not production.contains("CAT!") and not production.contains("ZZQZX"),
		"Reject one-letter, non-ASCII and unknown input")
	_check.call(FileAccess.file_exists("res://data/licenses/SCOWL.txt"), "SCOWL notice bundled")


func _test_supply() -> void:
	var supply := _rules.supply()
	var counts: Dictionary[String, int] = {}
	for recipe in supply:
		counts[recipe] = counts.get(recipe, 0) + 1
	var expected := [9, 2, 2, 4, 12, 2, 3, 2, 9, 1, 1, 4, 2, 6, 8, 2, 1, 6, 4, 6, 4, 2, 2, 1, 2, 1]
	var actual: Array[int] = []
	for letter in "ABCDEFGHIJKLMNOPQRSTUVWXYZ".split(""):
		actual.append(counts.get(letter, 0))
	_check.call(supply.size() == 100 and counts[""] == 2 and actual == expected,
		"Complete 100-recipe GDD distribution")
	var run := LexifoldRunController.start(123, _rules, _lexicon)
	var state := run.read_state()
	_check.call(_rack_faces(state) == ["A", "D", "E", "N", "M", "O", "E"] and
		state.draw_rng.state == 778115792 and state.bag.remaining_recipes.size() == 93,
		"Golden seed 123 opening rack and draw state")
	var bag := LexifoldTileBag.new()
	var draw := LexifoldStableRng.new(123)
	var consumed: Array[String] = []
	for index in 100:
		consumed.append(bag.draw(_rules, draw))
	consumed.sort()
	supply.sort()
	_check.call(consumed == supply and bag.remaining_recipes.is_empty(),
		"First full shuffled cycle consumes each recipe once")
	bag.draw(_rules, draw)
	_check.call(bag.remaining_recipes.size() == 99, "Supply refills immediately on next draw")
	var initial := run.save_bytes()
	_check.call(not run.exchange([1, 1], state.revision) and run.save_bytes() == initial,
		"Duplicate exchange IDs are rejected atomically")
	_check.call(run.exchange([2, 1], state.revision), "Exchange valid selected rack instances")
	var after := run.read_state()
	_check.call(after.rack.tile_by_id(1) == null and after.rack.tile_by_id(2) == null and
		after.rack.tiles.size() == 7 and after.bag.remaining_recipes.size() == 93 and
		after.turn.index == 0 and after.revision == state.revision + 1,
		"Exchange retires IDs, replenishes and does not spend a turn")
	_check.call(after.reward_rng.state == state.reward_rng.state and
		after.draw_rng.state != state.draw_rng.state, "Reward and draw streams are independent")
	_check.call(not run.exchange([3], after.revision), "Free exchange is once per stage")
	var reversed := LexifoldRunController.start(123, _rules, _lexicon)
	reversed.exchange([1, 2], 0)
	_check.call(reversed.save_bytes() == run.save_bytes(), "Exchange order is canonical")
	var depleted := _fixture("ADE")
	depleted.bag.remaining_recipes.assign(["Z"])
	var exchange := _controller(depleted)
	_check.call(exchange.exchange([2, 1], 0), "Exchange across supply exhaustion")
	var drawn := exchange.read_state()
	_check.call(drawn.rack.tiles[1].letter == "Z" and drawn.bag.remaining_recipes.size() == 97,
		"Draw from previous cycle before refill and reinsertion")


func _test_spatial_queries() -> void:
	var state := _fixture("")
	_board_tile(state, -X, "C")
	_board_tile(state, CENTER, "A")
	_board_tile(state, X, "T")
	_board_tile(state, X + Y + Z, "E")
	_check.call(state.board.bounds() == [-X, Vector3i.ONE], "Inclusive expanding bounds")
	_check.call(state.board.occupied_slices(Planes.XY) == [0, 1] and
		state.board.anchors(Planes.XZ, 1) == [Vector3i.ONE],
		"Occupied slices and anchor coordinates")
	_check.call(state.board.run_at(X, Axis.X).spelling == "CAT" and
		state.board.neighbors(CENTER) == [-X, X], "Maximal run and axial neighbors")
	var restored := LexifoldBoard.restore(state.board.snapshot())
	_check.call(restored != null and restored.snapshot() == state.board.snapshot(),
		"Board reconstructs from ordered tile data")
	var boundary := _fixture("")
	_board_tile(boundary, Vector3i(LexifoldGrid.CELL_MIN, 0, 0), "C")
	_board_tile(boundary, Vector3i(LexifoldGrid.CELL_MAX, 0, 0), "T")
	_check.call(boundary.board.neighbors(Vector3i(LexifoldGrid.CELL_MAX, 0, 0)).is_empty(),
		"Opposite integer bounds cannot wrap into neighbors")


func _test_invalid_moves() -> void:
	var state := _fixture("CATS?")
	var run := _controller(state)
	_reject(run, _draft(state, Axis.Z, "CAT", [-Z, CENTER, Z]), Error.WRONG_AXIS)
	var wrong_slice := LexifoldPlacementDraft.new(Axis.X, 1)
	wrong_slice.place(Z, 1)
	_reject(run, wrong_slice, Error.INVALID_SLICE)
	_reject(run, _draft(state, Axis.X, "CAT", [-X, CENTER, Z + X]), Error.OUTSIDE_SLICE)
	_reject(run, _draft(state, Axis.X, "CAT", [-X, CENTER, X + Y]), Error.NON_COLLINEAR)
	_reject(run, _draft(state, Axis.X, "CAT", [-X, CENTER, 2 * X]), Error.GAP)
	_reject(run, _draft(state, Axis.X, "CAT", [X, 2 * X, 3 * X]), Error.ORIGIN_REQUIRED)
	_reject(run, _draft(state, Axis.X, "AT", [CENTER, X]), Error.PRIMARY_TOO_SHORT)
	_reject(run, _draft(state, Axis.X, "CTA", [-X, CENTER, X]), Error.INVALID_WORD)
	var wrong_tile := _draft(state, Axis.X, "CAT", [-X, CENTER, X])
	wrong_tile.placements[1].tile_id = 999
	_reject(run, wrong_tile, Error.TILE_NOT_IN_RACK)
	wrong_tile.placements[1].tile_id = wrong_tile.placements[0].tile_id
	_reject(run, wrong_tile, Error.DUPLICATE_TILE)
	wrong_tile.placements[1].cell = wrong_tile.placements[0].cell
	_reject(run, wrong_tile, Error.DUPLICATE_CELL)
	var blank := _draft(state, Axis.X, "CA?", [-X, CENTER, X])
	_reject(run, blank, Error.INVALID_BLANK)
	blank.placements[2].blank_letter = "t"
	var result := run.confirm(blank, 0)
	var after := run.read_state()
	_check.call(result.valid() and result.total == 4 and after.board.tile_at(X).letter == "T" and
		after.board.tile_at(X).is_blank and after.board.tile_at(X).printed_value == 0,
		"Blank is fixed to uppercase on commit and worth zero")
	_reject(run, _draft(after, Axis.X, "S", [CENTER]), Error.OCCUPIED_CELL)

	var disconnected := _fixture("CAT")
	_board_tile(disconnected, -Y, "A")
	var independent := _controller(disconnected)
	_reject(independent, _draft(disconnected, Axis.X, "CAT", [-X, CENTER, X]),
		Error.ANCHOR_REQUIRED)
	var empty := _controller(_fixture("CAT"))
	_check.call(empty.pass_turn(0), "Pass can precede the opening move")
	var passed := empty.read_state()
	_reject(empty, _draft(passed, Axis.X, "CAT", [X, 2 * X, 3 * X]), Error.ORIGIN_REQUIRED)
	_check.call(passed.turn.default_slice() == 0 and passed.turn.active_plane() == Planes.XZ,
		"Opening after pass retains zero slice and rotates")


func _test_intersections() -> void:
	var state := _fixture("CATBTMP")
	# Supply those scripted letters in distinct rack slots, then control the replacement queue.
	state.bag.remaining_recipes.assign(["S", "E", "E", "E", "E", "E", "E"])
	var run := _controller(state)
	var cat := _draft(state, Axis.X, "CAT", [-X, CENTER, X])
	var before := run.save_bytes()
	var preview := run.preview(cat)
	_check.call(preview.valid() and preview.total == 5 and preview.changed_runs.size() == 1 and
		run.save_bytes() == before, "CAT preview is pure and scores 5")
	var played := run.confirm(cat, preview.revision)
	_check.call(played.valid() and played.score_events == preview.score_events,
		"CAT commit matches preview and deduplicates the run")
	var after_cat := run.read_state()
	_check.call(after_cat.board.size() == 3 and after_cat.rack.tiles.size() == 7 and
		after_cat.rack.tile_by_id(1) == null and after_cat.turn.active_plane() == Planes.XZ and
		after_cat.turn.next_plane(_rules) == Planes.YZ, "Commit consumes, replenishes and rotates")
	var saved := run.save_bytes()
	_check.call(not run.confirm(cat, preview.revision).valid() and run.save_bytes() == saved,
		"Repeated Confirm cannot apply twice")
	var bat := run.confirm(_draft(after_cat, Axis.Z, "BT", [-Z, Z]), after_cat.revision)
	var after_bat := run.read_state()
	_check.call(bat.valid() and bat.total == 10 and after_bat.board.axis_count(CENTER) == 2 and
		after_bat.board.tile_at(CENTER).milestone_mask == 1, "BAT awards one Junction")
	var map := run.confirm(_draft(after_bat, Axis.Y, "MP", [-Y, Y]), after_bat.revision)
	var after_map := run.read_state()
	_check.call(map.valid() and map.total == 22 and after_map.board.axis_count(CENTER) == 3 and
		after_map.board.tile_at(CENTER).milestone_mask == 3 and after_map.total_score == 37 and
		after_map.turn.active_plane() == Planes.XY, "MAP awards one Nexus and totals 37")
	var cats := run.confirm(_draft(after_map, Axis.X, "S", [2 * X]), after_map.revision)
	_check.call(cats.valid() and cats.total == 6 and cats.changed_runs.size() == 1 and
		cats.changed_runs[0].spelling == "CATS" and cats.score_events.size() == 1 and
		run.read_state().board.tile_at(CENTER).milestone_mask == 3,
		"Extension scores only CATS and keeps milestone flags without re-awarding")


func _test_crosswords() -> void:
	var state := _fixture("A")
	_board_tile(state, -X, "C")
	_board_tile(state, X, "T")
	_board_tile(state, -Y, "M")
	_board_tile(state, Y, "P")
	_board_tile(state, -Z, "B")
	_board_tile(state, Z, "T")
	var run := _controller(state)
	var draft := _draft(state, Axis.X, "A", [CENTER])
	var result := run.confirm(draft, 0)
	_check.call(result.valid() and result.changed_runs.size() == 3 and result.total == 37 and
		result.milestone_masks.get(CENTER) == 3 and result.score_events.size() == 5,
		"One new cube creates a direct Nexus and earns both milestones")
	var bad := _controller(_state_from_cross_fixture())
	var bad_state := bad.read_state()
	var out_of_plane := _draft(bad_state, Axis.X, "S", [2 * X])
	var invalid := bad.preview(out_of_plane)
	_check.call(invalid.changed_runs.size() == 2 and _has_issue(invalid, Error.INVALID_WORD) and
		invalid.errors[0].word.axis == Axis.Y and invalid.errors[0].word.spelling == "SQ",
		"An inactive-plane secondary word carries structured coordinates and axis")
	_reject(bad, out_of_plane, Error.INVALID_WORD)

	var two_letter := _fixture("CT")
	_board_tile(two_letter, CENTER, "A")
	_board_tile(two_letter, X - Y, "A")
	var short_run := _controller(two_letter)
	var secondary := short_run.preview(_draft(two_letter, Axis.X, "CT", [-X, X]))
	_check.call(secondary.valid() and secondary.changed_runs.size() == 2 and
		secondary.changed_runs[1].spelling == "AT" and secondary.total == 12,
		"Two-letter secondary word scores alongside primary and Junction")


func _state_from_cross_fixture() -> LexifoldRunState:
	var state := _fixture("S")
	state.turn.advance(_rules)
	_board_tile(state, -X, "C")
	_board_tile(state, CENTER, "A")
	_board_tile(state, X, "T")
	_board_tile(state, 2 * X + Y, "Q")
	return state


func _test_scoring() -> void:
	for entry in [["PLANE", 10], ["PLANET", 14], ["TRAINER", 42]]:
		var word: String = entry[0]
		var state := _fixture(word)
		var draft := LexifoldPlacementDraft.new(Axis.X, 0)
		for index in word.length():
			draft.place((index - 1) * X, state.rack.tiles[index].instance_id)
		var result := _controller(state).preview(draft)
		_check.call(result.valid() and result.total == entry[1], "%s baseline length/rack score" % word)
	var long_run := _fixture("CATLOGS")
	_board_tile(long_run, 2 * X, "A")
	var draft := _draft(long_run, Axis.X, "CATLOGS", [-X, CENTER, X, 3 * X, 4 * X, 5 * X, 6 * X])
	var result := _controller(long_run).preview(draft)
	_check.call(result.valid() and result.total == 46 and result.primary.spelling == "CATALOGS",
		"Length bonus caps at 7+ and clearance applies when an eight-letter run uses seven new tiles")


func _test_replay() -> void:
	var a := LexifoldRunController.start(71089728, _rules, _lexicon)
	var b := LexifoldRunController.start(71089728, _rules, _lexicon)
	var cat := _draft(a.read_state(), Axis.X, "CAT", [-X, CENTER, X])
	a.confirm(cat, 0)
	b.confirm(cat, 0)
	_check.call(a.save_bytes() == b.save_bytes(), "Identical seed and action produce identical bytes")
	var checkpoint := a.save_bytes()
	var restored := LexifoldRunController.resume(checkpoint, _rules, _lexicon)
	_check.call(restored != null and restored.save_bytes() == checkpoint, "Lossless save round trip")
	if restored == null:
		return
	var corrupted := checkpoint.duplicate()
	corrupted[corrupted.size() - 1] ^= 1
	_check.call(LexifoldRunController.resume(corrupted, _rules, _lexicon) == null and
		LexifoldRunController.resume(checkpoint.slice(0, 15), _rules, _lexicon) == null,
		"Corrupt and truncated checkpoints are rejected")
	var other_dict := LexifoldLexicon.from_words(PackedStringArray(["CAT"]))
	_check.call(LexifoldRunController.resume(checkpoint, _rules, other_dict) == null,
		"Reject a checkpoint from a different dictionary")
	var state := a.read_state()
	var bat := _draft(state, Axis.Z, "??", [-Z, Z])
	bat.placements[0].blank_letter = "B"
	bat.placements[1].blank_letter = "T"
	_check.call(a.confirm(bat, state.revision).valid() and
		restored.confirm(bat, state.revision).valid() and
		a.save_bytes() == restored.save_bytes(), "Resumed draws, scores and RNG match original")
	var path := "user://lexifold-checkpoint-test-%d.save" % OS.get_process_id()
	_check.call(b.write_checkpoint(path) == OK and restored.write_checkpoint(path) == OK,
		"Write and atomically replace a checkpoint file")
	var loaded := LexifoldRunController.read_checkpoint(path, _rules, _lexicon)
	_check.call(loaded != null and loaded.save_bytes() == restored.save_bytes(),
		"Disk checkpoint preserves the exact post-move state")
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	var view := a.read_state()
	view.board.tile_at(CENTER).letter = "Z"
	_check.call(a.read_state().board.tile_at(CENTER).letter == "A", "Read state is detached")


func _test_progression() -> void:
	var standard := LexifoldRunController.start(123, _rules, _lexicon)
	for turn in 6:
		standard.pass_turn(standard.read_state().revision)
	var stage := standard.read_state()
	_check.call(stage.phase == Phase.STAGE_RESULT and stage.stage_index == 0 and stage.turn.index == 6 and
		stage.turn.active_plane() == Planes.XY and standard.stage_target() == 40,
		"Standard stage ends after six turns and rotation continues")
	_check.call(standard.advance_stage_result(stage.revision) and
		standard.read_state().phase == Phase.LOST, "Missing Standard target loses the run")
	var successful := _fixture("CAT")
	successful.stage_score = 40
	successful.total_score = 40
	successful.exchange_used = true
	_board_tile(successful, CENTER, "A")
	var qualified := _controller(successful)
	for turn in 6:
		qualified.pass_turn(qualified.read_state().revision)
	var result_revision := qualified.read_state().revision
	_check.call(qualified.advance_stage_result(result_revision) and
		qualified.read_state().phase == Phase.REWARD and
		not qualified.advance_stage_result(result_revision), "Target qualifies exactly once")
	var pending := LexifoldRunController.resume(qualified.save_bytes(), _rules, _lexicon)
	_check.call(pending != null and pending.read_state().phase == Phase.REWARD,
		"Save and restore the reward boundary")
	qualified.continue_after_reward(qualified.read_state().revision)
	var next_stage := qualified.read_state()
	_check.call(next_stage.stage_index == 1 and next_stage.stage_score == 0 and
		next_stage.total_score == 40 and next_stage.board.occupied(CENTER) and
		not next_stage.exchange_used and qualified.stage_target() == 65,
		"Next stage preserves board and total, and resets stage score and exchange")
	var practice := LexifoldRunController.start(123, _rules, _lexicon, Mode.PRACTICE)
	var reached_rewards := 0
	for index in 5:
		for turn in 6:
			practice.pass_turn(practice.read_state().revision)
		practice.advance_stage_result(practice.read_state().revision)
		if practice.read_state().phase == Phase.REWARD:
			reached_rewards += 1
			practice.continue_after_reward(practice.read_state().revision)
	var end := practice.read_state()
	_check.call(end.phase == Phase.WON and end.turn.index == 30 and end.stage_index == 4 and
		reached_rewards == 4 and practice.stage_target() == 0, "Practice caps at 30 turns")
	var overridden := _fixture("")
	overridden.turn.has_plane_override = true
	overridden.turn.override_plane = Planes.YZ
	var run := _controller(overridden)
	var restored := LexifoldRunController.resume(run.save_bytes(), _rules, _lexicon)
	_check.call(restored != null and restored.read_state().turn.active_plane() == Planes.YZ and
		restored.read_state().turn.next_plane(_rules) == Planes.XZ,
		"Checkpoint preserves override and next scheduled plane")
	run.pass_turn(0)
	_check.call(run.read_state().turn.active_plane() == Planes.XZ and
		not run.read_state().turn.has_plane_override, "Pass expires one-turn plane override")


func _test_scale() -> void:
	var state := _fixture("S")
	_board_tile(state, -X, "C")
	_board_tile(state, CENTER, "A")
	_board_tile(state, X, "T")
	for index in range(207, 0, -1):
		_board_tile(state, Vector3i(index + 10, -4, 3), "E")
	var before := state.board.snapshot()
	var run := _controller(state)
	var preview := run.preview(_draft(state, Axis.X, "S", [2 * X]))
	_check.call(before.size() == 210 and state.board.bounds() == [Vector3i(-1, -4, 0),
		Vector3i(217, 0, 3)] and before[0].cell == -X, "210-cube sparse board and deterministic order")
	_check.call(preview.valid() and preview.total == 6 and
		run.read_state().board.snapshot() == before, "Valid preview preserves 210-cube board")


func _fixture(letters: String) -> LexifoldRunState:
	var state := LexifoldRunState.new(123)
	for letter in letters:
		var recipe: String = "" if letter == "?" else letter
		state.rack.tiles.append(LexifoldTile.new(state.next_tile_id, recipe,
			_rules.letter_value(recipe), recipe.is_empty()))
		state.next_tile_id += 1
	return state


func _board_tile(state: LexifoldRunState, cell: Vector3i, letter: String) -> void:
	state.board.add_tile(cell, LexifoldTile.new(state.next_tile_id, letter, _rules.letter_value(letter)))
	state.next_tile_id += 1


func _rack_faces(state: LexifoldRunState) -> Array[String]:
	var faces: Array[String] = []
	for tile in state.rack.tiles:
		faces.append(tile.letter)
	return faces


func _controller(state: LexifoldRunState) -> LexifoldRunController:
	return LexifoldRunController.new(state, _rules, _lexicon)


func _draft(state: LexifoldRunState, axis: LexifoldGrid.Axis, letters: String,
		cells: Array[Vector3i]) -> LexifoldPlacementDraft:
	var draft := LexifoldPlacementDraft.new(axis, 0)
	var used: Dictionary[int, bool] = {}
	for index in letters.length():
		var face: String = "" if letters[index] == "?" else letters[index]
		var id := -1
		for tile in state.rack.tiles:
			if tile.letter == face and not used.has(tile.instance_id):
				id = tile.instance_id
				break
		draft.place(cells[index], id)
		used[id] = true
	return draft


func _has_issue(result: LexifoldMoveEvaluation, code: LexifoldMoveEvaluation.ErrorCode) -> bool:
	for issue in result.errors:
		if issue.code == code:
			return true
	return false


func _reject(run: LexifoldRunController, draft: LexifoldPlacementDraft,
		code: LexifoldMoveEvaluation.ErrorCode) -> void:
	var saved := run.save_bytes()
	var result := run.confirm(draft, run.read_state().revision)
	_check.call(not result.valid() and _has_issue(result, code) and run.save_bytes() == saved,
		"Reject %s without mutation" % Error.keys()[code])
