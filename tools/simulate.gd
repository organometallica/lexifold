extends SceneTree

const DEMO_SEED := 71089728


func _initialize() -> void:
	var rules := LexifoldRulesContent.load_bundled()
	var lexicon := LexifoldLexicon.load_bundled()
	if rules == null or lexicon == null:
		quit(1)
		return
	var controller := LexifoldRunController.start(DEMO_SEED, rules, lexicon)
	var initial := controller.read_state()
	var illegal := LexifoldPlacementDraft.new(LexifoldGrid.Axis.Z, 0)
	illegal.place(Vector3i.ZERO, initial.rack.tiles[0].instance_id, "A")
	var before := controller.save_bytes()
	var rejection := controller.confirm(illegal, initial.revision)
	var unchanged := controller.save_bytes() == before
	if rejection.valid() or not unchanged:
		_fail("Invalid draft mutated the run")
		return
	print("Seed ", DEMO_SEED, ". Rejected ", _issues(rejection), "; state unchanged: ", unchanged)
	if not _play(controller, "CAT", "CAT", LexifoldGrid.Axis.X, -1):
		return
	var after_cat := controller.read_state()
	var collision := LexifoldPlacementDraft.new(LexifoldGrid.Axis.Z, 0)
	collision.place(Vector3i.ZERO, after_cat.rack.tiles[0].instance_id, "B")
	before = controller.save_bytes()
	rejection = controller.confirm(collision, after_cat.revision)
	unchanged = controller.save_bytes() == before
	print("Rejected ", _issues(rejection), "; state unchanged: ", unchanged)
	if rejection.valid() or not unchanged:
		_fail("Overlapping draft mutated the run")
		return
	if not _play(controller, "BAT", "BT", LexifoldGrid.Axis.Z, 0) or \
			not _play(controller, "MAP", "MP", LexifoldGrid.Axis.Y, 0):
		return
	if controller.read_state().total_score != 33:
		_fail("Unexpected final total for the seeded demo")
		return
	quit(0)


func _play(controller: LexifoldRunController, word: String, new_letters: String,
		axis: LexifoldGrid.Axis, start: int) -> bool:
	var state := controller.read_state()
	var rack_labels := PackedStringArray()
	for tile in state.rack.tiles:
		rack_labels.append("%s#%d" % ["?" if tile.is_blank else tile.letter, tile.instance_id])
	var plane_name: String = LexifoldGrid.PlacementPlane.keys()[state.turn.active_plane()]
	print("\nTurn ", state.turn.index + 1, " · ", plane_name, " · rack ", " ".join(rack_labels))
	var draft := LexifoldPlacementDraft.new(axis, 0)
	var cells: Array[Vector3i] = []
	var available := state.rack.tiles.duplicate()
	for index in new_letters.length():
		var tile := _take_tile(available, new_letters[index])
		if tile == null:
			return _fail("Seeded rack lacks " + new_letters[index])
		var offset: int = start + index if new_letters.length() == 3 else [-1, 1][index]
		var cell: Vector3i = LexifoldGrid.POSITIVE_STEPS[axis] * offset
		cells.append(cell)
		draft.place(cell, tile.instance_id, new_letters[index] if tile.is_blank else "")
	print("Proposed ", word, " at ", cells)
	var preview := controller.preview(draft)
	if not preview.valid():
		return _fail("Unexpected rejection: " + _issues(preview))
	var committed := controller.confirm(draft, preview.revision)
	if not committed.valid() or committed.score_events != preview.score_events:
		return _fail("Preview and commit disagree")
	for run in committed.changed_runs:
		print("Changed word ", run.spelling, " ", run.start_cell, " → ", run.end_cell)
	print("Score events ", committed.score_events)
	state = controller.read_state()
	print("Total ", state.total_score, " · board ", _board_labels(state.board))
	return true


func _take_tile(available: Array[LexifoldTile], letter: String) -> LexifoldTile:
	for face in [letter, ""]:
		for index in available.size():
			if available[index].letter == face:
				var tile := available[index]
				available.remove_at(index)
				return tile
	return null


func _board_labels(board: LexifoldBoard) -> PackedStringArray:
	var labels := PackedStringArray()
	for cell in board.sorted_cells():
		var tile := board.tile_at(cell)
		labels.append("%s:%s (axes %d, mask %d)" % [
			str(cell), tile.letter, board.axis_count(cell), tile.milestone_mask])
	return labels


func _issues(result: LexifoldMoveEvaluation) -> String:
	var labels := PackedStringArray()
	for issue in result.errors:
		labels.append(LexifoldMoveEvaluation.ErrorCode.keys()[issue.code])
	return ", ".join(labels)


func _fail(message: String) -> bool:
	printerr(message)
	quit(1)
	return false
