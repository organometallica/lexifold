class_name LexifoldPlacementSolver
extends RefCounted

enum Mode { ANY, USEFUL, MULTIPLE, HIGH_SCORE, EXHAUSTIVE, AGENT }
enum Status { FOUND, EXHAUSTIVE_NONE, INCOMPLETE, CANCELLED, INVALIDATED }

var _state: LexifoldRunState
var _rules: LexifoldRulesContent
var _lexicon: LexifoldLexicon
var _words: PackedStringArray
var _rack: Array[LexifoldTile]
var _limit: int
var _mode: Mode
var _budget: int
var _visited := 0
var _verified := 0
var _count := 0
var _halt := false
var _cancelled := false
var _cancel: Callable
var _moves: Array[Dictionary] = []
var _placements: Array[LexifoldPlacementDraft.TilePlacement] = []
var _starts: Dictionary[Vector3i, bool] = {}
var _cross: Dictionary = {}


static func search(state: LexifoldRunState, rules: LexifoldRulesContent, lexicon: LexifoldLexicon,
		mode: Mode = Mode.ANY, budget := 100000, limit := 12, cancel := Callable()) -> Dictionary:
	var solver := LexifoldPlacementSolver.new()
	solver._state = state
	solver._rules = rules
	solver._lexicon = lexicon
	solver._words = lexicon.search_index
	solver._rack = state.rack.tiles.duplicate()
	solver._rack.sort_custom(func(a: LexifoldTile, b: LexifoldTile) -> bool: return a.instance_id < b.instance_id)
	solver._mode = mode
	solver._budget = maxi(0, budget)
	solver._limit = limit
	solver._cancel = cancel
	return solver._run()


func _run() -> Dictionary:
	var started := Time.get_ticks_usec()
	if _state.phase == LexifoldRunState.Phase.PLAYING and not _rack.is_empty() and not _words.is_empty():
		var opening := _state.board.size() == 0
		var anchors := [Vector3i.ZERO] if opening else _state.board.sorted_cells()
		for axis in LexifoldGrid.legal_axes(_state.turn.active_plane()):
			_starts.clear()
			_cross.clear()
			for anchor: Vector3i in anchors:
				if _halt:
					break
				var start := anchor
				var holes := 0
				for offset in _lexicon.search_max_length:
					if not _step():
						break
					if not _state.board.occupied(start):
						holes += 1
					if holes > _rack.size():
						break
					var previous_is_free := not LexifoldGrid.can_step(start, axis, -1) or \
						not _state.board.occupied(start - LexifoldGrid.POSITIVE_STEPS[axis])
					if previous_is_free and not _starts.has(start):
						_starts[start] = true
						_walk(start, axis, 0, 0, _words.size(), 0, false)
					if _halt or not LexifoldGrid.can_step(start, axis, -1):
						break
					start -= LexifoldGrid.POSITIVE_STEPS[axis]
	var complete := not _halt
	var status := Status.INCOMPLETE
	if _cancelled:
		status = Status.CANCELLED
	elif not _moves.is_empty():
		status = Status.FOUND
	elif complete:
		status = Status.EXHAUSTIVE_NONE
	return {"status": status, "complete": complete, "moves": _moves, "nodes": _visited,
		"validated": _verified, "count": _count, "revision": _state.revision,
		"elapsed_us": Time.get_ticks_usec() - started}


func _step() -> bool:
	if _halt:
		return false
	if _visited % 64 == 0 and _cancel.is_valid() and _cancel.call():
		_cancelled = true
		_halt = true
		return false
	if _visited >= _budget:
		_halt = true
		return false
	_visited += 1
	return true


func _walk(cell: Vector3i, axis: int, depth: int, first: int, last: int, used: int,
		anchored: bool, has_next := true) -> void:
	if not _step():
		return
	var fixed := _state.board.tile_at(cell) if has_next else null
	if fixed == null and anchored and used != 0 and depth >= _rules.primary_minimum(_state) \
			and _words[first].length() == depth:
		_emit(axis)
	if _halt or not has_next or depth >= _lexicon.search_max_length:
		return
	var can_step := LexifoldGrid.can_step(cell, axis, 1)
	var next := cell + LexifoldGrid.POSITIVE_STEPS[axis] if can_step else cell
	if fixed != null:
		var letter := fixed.letter.unicode_at(0)
		var lower := _lower(first, last, depth, letter)
		var upper := _lower(lower, last, depth, letter + 1)
		if lower < upper:
			_walk(next, axis, depth + 1, lower, upper, used, true, can_step)
		return
	for index in _rack.size():
		if _halt:
			break
		var bit := 1 << index
		if used & bit:
			continue
		var tile := _rack[index]
		var lo_code := 65 if tile.is_blank else tile.letter.unicode_at(0)
		var hi_code := 90 if tile.is_blank else lo_code
		for code in range(lo_code, hi_code + 1):
			if _halt:
				break
			var lower := _lower(first, last, depth, code)
			var upper := _lower(lower, last, depth, code + 1)
			if lower == upper:
				continue
			var face := String.chr(code)
			if not _cross_valid(cell, axis, face):
				continue
			_placements.append(LexifoldPlacementDraft.TilePlacement.new(cell, tile.instance_id,
				face if tile.is_blank else ""))
			_walk(next, axis, depth + 1, lower, upper, used | bit,
				anchored or (_state.board.size() == 0 and cell == Vector3i.ZERO), can_step)
			_placements.pop_back()


func _lower(first: int, last: int, depth: int, code: int) -> int:
	while first < last:
		var middle := (first + last) >> 1
		var word := _words[middle]
		var value := word.unicode_at(depth) if word.length() > depth else -1
		if value < code:
			first = middle + 1
		else:
			last = middle
	return first


func _cross_valid(cell: Vector3i, main_axis: int, face: String) -> bool:
	var key := [cell, face]
	if _cross.has(key):
		return _cross[key]
	var overlay: Dictionary[Vector3i, LexifoldTile] = {cell: LexifoldTile.new(1, face, 0)}
	for axis in 3:
		if axis == main_axis:
			continue
		var run := _state.board.run_at(cell, axis, overlay)
		if run.spelling.length() >= _rules.number("secondary_min_length") and not run.resolve_reading(
				_lexicon, _rules.number("secondary_min_length")):
			_cross[key] = false
			return false
	_cross[key] = true
	return true


func _emit(axis: int) -> void:
	var normal := LexifoldGrid.SLICE_NORMALS[_state.turn.active_plane()]
	var draft := LexifoldPlacementDraft.new(axis, _placements[0].cell[normal])
	draft.placements = _placements.duplicate()
	_verified += 1
	var result := LexifoldPlacementEvaluator.evaluate(_state, draft, _rules, _lexicon)
	if not result.valid():
		return
	_count += 1
	var move := {"draft": draft, "evaluation": result, "ordinal": _count}
	if _mode in [Mode.USEFUL, Mode.HIGH_SCORE]:
		_moves.append(move)
		_moves.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			var by_score := LexifoldScoreNumber.compare(a.evaluation.total, b.evaluation.total)
			return by_score > 0 if by_score != 0 \
				else a.ordinal < b.ordinal)
		if _limit > 0 and _moves.size() > _limit:
			_moves.pop_back()
	elif _limit <= 0 or _moves.size() < _limit:
		_moves.append(move)
	if _mode == Mode.ANY or (_mode in [Mode.MULTIPLE, Mode.AGENT, Mode.USEFUL] and _limit > 0 and _count >= _limit):
		_halt = true
