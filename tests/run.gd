extends SceneTree

var _checks: int = 0
var _failures: int = 0


func _initialize() -> void:
	_test_board()
	_test_supply_and_rack()
	_test_word_and_turn()
	_test_run_state()
	var suite := load("res://tests/engine_suite.gd") as Script
	if suite != null and suite.can_instantiate():
		_expect(suite.new().run(_expect), "Engine suite reached completion")
	else:
		_expect(false, "Load engine test suite")
	if "--self-test-failure" in OS.get_cmdline_user_args():
		_expect(false, "Intentional assertion failure")
	print("Lexifold tests: %d passed, %d failed (%d checks)." % [
		_checks - _failures, _failures, _checks])
	quit(1 if _failures else 0)


func _expect(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		printerr("FAIL: " + description)


func _test_board() -> void:
	var board := LexifoldBoard.new()
	var first := LexifoldTile.new(1, "C", 3)
	var second := LexifoldTile.new(2, "A", 1)
	var negative := Vector3i(-1, 2, -3)
	_expect(board.add_tile(Vector3i.ZERO, first), "Store origin tile")
	_expect(board.add_tile(negative, second), "Store negative coordinate")
	_expect(board.tile_at(negative) == second, "Look up negative coordinate")
	_expect(board.tile_at(Vector3i.ONE) == null, "Lookup of empty cell")
	_expect(not board.add_tile(negative, first), "Reject coordinate collision")
	_expect(not board.add_tile(Vector3i.ONE, LexifoldTile.new(1, "T", 1)),
		"Reject duplicate tile ID at a new cell")
	_expect(board.tile_at(negative) == second and board.size() == 2,
		"Rejections preserve previous state")
	_expect(board.sorted_cells() == [negative, Vector3i.ZERO], "Canonical coordinate order")


func _test_supply_and_rack() -> void:
	var rack := LexifoldRack.new()
	var bag := LexifoldTileBag.new()
	var blank := LexifoldTile.new(3, "", 0, true)
	rack.tiles.assign([LexifoldTile.new(1, "A", 1), LexifoldTile.new(2, "A", 1), blank])
	bag.remaining_recipes.assign(["A", "", "A"])
	_expect(rack.tile_by_id(1) != rack.tile_by_id(2), "Same letter keeps separate identities")
	_expect(rack.tile_by_id(3) == blank and blank.is_blank and blank.letter.is_empty(),
		"Rack represents an unassigned blank")
	_expect(rack.tile_by_id(4) == null, "Unknown rack ID")
	_expect(bag.remaining_recipes == ["A", "", "A"], "Supply preserves recipe order")


func _test_word_and_turn() -> void:
	var word := LexifoldWordRun.new(LexifoldGrid.Axis.X, Vector3i(-1, 0, 0),
		Vector3i(1, 0, 0), "CAT")
	_expect(word.canonical_key() == [LexifoldGrid.Axis.X, Vector3i(-1, 0, 0), Vector3i(1, 0, 0)],
		"Word identity uses axis and endpoints")
	var turn := LexifoldTurnState.new()
	_expect(turn.active_plane() == LexifoldGrid.PlacementPlane.XY, "Initial plane")
	turn.has_plane_override = true
	turn.override_plane = LexifoldGrid.PlacementPlane.YZ
	_expect(turn.active_plane() == LexifoldGrid.PlacementPlane.YZ and
		turn.scheduled_plane == LexifoldGrid.PlacementPlane.XY, "Override preserves schedule")


func _test_run_state() -> void:
	var run := LexifoldRunState.new(123)
	var other := LexifoldRunState.new()
	run.total_score = 5_000_000_000
	run.board.add_tile(Vector3i.ZERO, LexifoldTile.new(1, "A", 1))
	_expect(run.seed == 123 and run.total_score == 5_000_000_000 and run.stage_score == 0,
		"Seed and independent 64-bit score fields")
	_expect(other.board.size() == 0 and run.rack != other.rack and
		run.bag != other.bag and run.turn != other.turn, "Runs own separate state")
