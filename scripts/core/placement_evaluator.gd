class_name LexifoldPlacementEvaluator
extends RefCounted

const Error := LexifoldMoveEvaluation.ErrorCode


static func evaluate(state: LexifoldRunState, draft: LexifoldPlacementDraft,
		rules: LexifoldRulesContent, lexicon: LexifoldLexicon) -> LexifoldMoveEvaluation:
	var result := LexifoldMoveEvaluation.new(state.revision)
	if state.phase != LexifoldRunState.Phase.PLAYING:
		result.reject(Error.NOT_PLAYING)
		return result
	if draft == null or draft.placements.is_empty():
		result.reject(Error.EMPTY_DRAFT)
		return result
	var plane := state.turn.active_plane()
	if draft.axis not in LexifoldGrid.legal_axes(plane):
		result.reject(Error.WRONG_AXIS)
		return result
	if draft.slice not in state.board.occupied_slices(plane):
		result.reject(Error.INVALID_SLICE)
		return result

	var origin := draft.placements[0].cell
	var normal := LexifoldGrid.SLICE_NORMALS[plane]
	var ids: Dictionary[int, bool] = {}
	var cells: Dictionary[Vector3i, bool] = {}
	for placement in draft.placements:
		var cell := placement.cell
		if cell[normal] != draft.slice:
			result.reject(Error.OUTSIDE_SLICE, [cell])
		elif not _collinear(origin, cell, draft.axis):
			result.reject(Error.NON_COLLINEAR, [origin, cell])
		if state.board.occupied(cell):
			result.reject(Error.OCCUPIED_CELL, [cell])
		if cells.has(cell):
			result.reject(Error.DUPLICATE_CELL, [cell])
		cells[cell] = true
		if ids.has(placement.tile_id):
			result.reject(Error.DUPLICATE_TILE, [cell])
		ids[placement.tile_id] = true
		var tile := state.rack.tile_by_id(placement.tile_id)
		if tile == null or state.board.has_tile_id(placement.tile_id):
			result.reject(Error.TILE_NOT_IN_RACK, [cell])
			continue
		var assignment := placement.blank_letter
		if (tile.is_blank and (assignment.length() != 1 or
				not LexifoldLexicon.ascii_letters(assignment))) or \
				(not tile.is_blank and not assignment.is_empty()):
			result.reject(Error.INVALID_BLANK, [cell])
			continue
		var copy := LexifoldTile.restore(tile.snapshot())
		if copy.is_blank:
			copy.letter = assignment.to_upper()
		result.new_tiles[cell] = copy
	if not result.valid():
		return result

	result.primary = state.board.run_at(origin, draft.axis, result.new_tiles)
	var primary_cells := result.primary.cells()
	for cell in result.new_tiles:
		if cell not in primary_cells:
			result.reject(Error.GAP, [cell], result.primary)
			break

	var anchored := false
	for cell in primary_cells:
		if state.board.occupied(cell):
			anchored = true
	if state.board.size() == 0:
		if Vector3i.ZERO not in primary_cells:
			result.reject(Error.ORIGIN_REQUIRED, [Vector3i.ZERO])
	elif not anchored:
		result.reject(Error.ANCHOR_REQUIRED, primary_cells, result.primary)
	if primary_cells.size() < rules.number("primary_min_length"):
		result.reject(Error.PRIMARY_TOO_SHORT, primary_cells, result.primary)

	_collect_runs(state.board, result, rules.number("secondary_min_length"))
	for word in result.changed_runs:
		if word == result.primary and primary_cells.size() < rules.number("primary_min_length"):
			continue
		var preferred := draft.reading_sign if word == result.primary else 0
		if not word.resolve_reading(lexicon, rules.number("secondary_min_length"), preferred):
			result.reject(Error.INVALID_WORD, word.cells(), word)
	if result.valid():
		LexifoldScoreEngine.score_placement(state, result, rules)
	return result


static func _collinear(first: Vector3i, second: Vector3i, axis: int) -> bool:
	for dimension in LexifoldGrid.POSITIVE_STEPS.size():
		if dimension != axis and first[dimension] != second[dimension]:
			return false
	return true


static func _collect_runs(board: LexifoldBoard, result: LexifoldMoveEvaluation,
		minimum: int) -> void:
	var keys: Dictionary = {}
	var primary := result.primary
	if primary.spelling.length() >= minimum:
		result.changed_runs.append(primary)
		keys[primary.canonical_key()] = true
	var ordered: Array[Vector3i] = result.new_tiles.keys()
	ordered.sort_custom(LexifoldGrid.coordinate_less)
	for cell in ordered:
		for axis in LexifoldGrid.POSITIVE_STEPS.size():
			var word := board.run_at(cell, axis, result.new_tiles)
			if word.spelling.length() < minimum:
				continue
			var key := word.canonical_key()
			if not keys.has(key):
				keys[key] = true
				result.changed_runs.append(word)
