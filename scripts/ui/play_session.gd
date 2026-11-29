class_name LexifoldPlaySession
extends RefCounted

signal updated

var run: LexifoldRunController
var rules: LexifoldRulesContent
var state: LexifoldRunState
var draft: LexifoldPlacementDraft
var preview: LexifoldMoveEvaluation
var rack_order: Array[int] = []
var selected_id: int = 0
var cursor := Vector3i.ZERO
var cursor_armed := false
var anchor := Vector3i.ZERO
var _undo: Array[Array] = []
var direction: LexifoldGrid.Axis
var entry_sign := 1
var word_error := ""
var cursor_selected := false
var _rack_shuffle := RandomNumberGenerator.new()


func _init(controller: LexifoldRunController, content: LexifoldRulesContent) -> void:
	run = controller
	rules = content
	_rack_shuffle.randomize()
	_refresh_turn()


func plane() -> LexifoldGrid.PlacementPlane:
	return state.turn.active_plane()


func reserved(id: int) -> bool:
	for placement in draft.placements:
		if placement.tile_id == id:
			return true
	return false


func provisional_at(cell: Vector3i) -> LexifoldPlacementDraft.TilePlacement:
	for placement in draft.placements:
		if placement.cell == cell:
			return placement
	return null


func step_slice(direction: int) -> void:
	if not draft.placements.is_empty():
		return
	var slices := state.board.occupied_slices(plane())
	var next := clampi(slices.find(draft.slice) + direction, 0, slices.size() - 1)
	if slices[next] != draft.slice:
		var cells := state.board.anchors(plane(), slices[next])
		select_anchor(cells[0])


func select_anchor(cell: Vector3i) -> bool:
	if not state.board.occupied(cell):
		return false
	var normal := LexifoldGrid.SLICE_NORMALS[plane()]
	if cell[normal] != draft.slice and not draft.placements.is_empty():
		return false
	if draft.slice != cell[normal]:
		_undo.clear()
	draft.slice = cell[normal]
	anchor = cell
	cursor = cell
	cursor_selected = true
	cursor_armed = false
	_recheck()
	return true


func choose_direction(step: Vector3i) -> bool:
	for axis in LexifoldGrid.legal_axes(plane()):
		var sign := step[axis]
		if absi(sign) != 1 or step != LexifoldGrid.POSITIVE_STEPS[axis] * sign:
			continue
		if not draft.placements.is_empty() and not _shares_line(cursor, axis):
			return false
		direction = axis
		entry_sign = sign
		_recheck()
		return true
	return false


func shuffle_rack() -> void:
	var slots: Array[int] = []
	for index in rack_order.size():
		if not reserved(rack_order[index]):
			slots.append(index)
	for index in range(slots.size() - 1, 0, -1):
		var other := _rack_shuffle.randi_range(0, index)
		var saved := rack_order[slots[index]]
		rack_order[slots[index]] = rack_order[slots[other]]
		rack_order[slots[other]] = saved
	updated.emit()


func summary() -> Dictionary:
	var stats := {"score": state.total_score, "turns": state.turn.index, "words": 0,
		"best": 0, "longest": "", "stages": state.stage_index + int(state.phase == LexifoldRunState.Phase.WON), "cubes": state.board.size(), "junctions": 0, "nexuses": 0, "seed": state.seed}
	if run.content().is_infinite():
		stats.stages = 0
		for event in state.diagnostics:
			if event.action == &"stage_result" and event.detail.qualified:
				stats.stages += 1
	for turn in state.score_history:
		if LexifoldScoreNumber.compare(turn.points, stats.best) > 0:
			stats.best = turn.points
		for event in turn.events:
			if event.kind == &"word":
				stats.words += 1
				if event.word.length() > stats.longest.length():
					stats.longest = event.word
			elif state.mode == LexifoldRunState.Mode.STANDARD and event.kind == &"junction":
				stats.junctions += 1
			elif state.mode == LexifoldRunState.Mode.STANDARD and event.kind == &"nexus":
				stats.nexuses += 1
	if state.mode == LexifoldRunState.Mode.STANDARD:
		return stats
	for cell in state.board.sorted_cells():
		var axes := state.board.axis_count(cell)
		if axes == 2:
			stats.junctions += 1
		elif axes == 3:
			stats.nexuses += 1
	return stats


func choose_axis() -> void:
	var axes := LexifoldGrid.legal_axes(plane())
	if draft.placements.size() >= 2:
		direction = draft.axis
		entry_sign *= -1
	else:
		direction = axes[1] if direction == axes[0] else axes[0]
		if direction == axes[0]:
			entry_sign *= -1
	_recheck()


func entry_axis() -> LexifoldGrid.Axis:
	return draft.axis if draft.placements.size() >= 2 else direction


func focus_cell(cell: Vector3i, armed: bool = false) -> void:
	cursor = cell
	cursor_selected = true
	word_error = ""
	cursor_armed = armed and not state.board.occupied(cell) and provisional_at(cell) == null
	updated.emit()


func select_tile(id: int) -> void:
	selected_id = id if id != selected_id and state.rack.tile_by_id(id) != null and not reserved(id) else 0
	updated.emit()


func reorder_selected(offset: int) -> void:
	var index := rack_order.find(selected_id)
	move_rack_tile(selected_id, index + offset)


func rack_insertion(id: int, destination: int) -> Array[int]:
	var order := rack_order.duplicate()
	var index := order.find(id)
	if index < 0 or destination < 0 or destination >= order.size() or reserved(id):
		return order
	order.remove_at(index)
	order.insert(destination, id)
	return order


func move_rack_tile(id: int, destination: int) -> bool:
	var order := rack_insertion(id, destination)
	if order == rack_order:
		return false
	rack_order = order
	updated.emit()
	return true


func sort_rack() -> void:
	var slots: Array[int] = []
	var ids: Array[int] = []
	for index in rack_order.size():
		if not reserved(rack_order[index]):
			slots.append(index)
			ids.append(rack_order[index])
	ids.sort_custom(func(a: int, b: int) -> bool:
		var left := state.rack.tile_by_id(a).letter
		var right := state.rack.tile_by_id(b).letter
		return a < b if left == right else (not left.is_empty() and (right.is_empty() or left < right)))
	for index in slots.size():
		rack_order[slots[index]] = ids[index]
	updated.emit()


func place(id: int, cell: Vector3i, blank := "") -> bool:
	if state.phase != LexifoldRunState.Phase.PLAYING or reserved(id) or \
			state.rack.tile_by_id(id) == null or state.board.occupied(cell) or provisional_at(cell) != null:
		return false
	_remember()
	word_error = ""
	draft.place(cell, id, blank)
	_update_preview()
	selected_id = 0
	cursor = cell
	var step := LexifoldGrid.POSITIVE_STEPS[draft.axis] * entry_sign
	while LexifoldGrid.can_step(cursor, draft.axis, entry_sign):
		cursor += step
		if not state.board.occupied(cursor) and provisional_at(cursor) == null:
			break
	cursor_armed = not state.board.occupied(cursor) and provisional_at(cursor) == null
	updated.emit()
	return true


func remove_at(cell: Vector3i) -> void:
	var placement := provisional_at(cell)
	if placement == null:
		return
	_remember()
	draft.placements.erase(placement)
	cursor = cell
	cursor_armed = true
	_recheck()


func can_undo() -> bool:
	return not _undo.is_empty() or not word_error.is_empty()


func undo() -> void:
	if _undo.is_empty():
		word_error = ""
		updated.emit()
		return
	var prior: Array = _undo.pop_back()
	draft.placements.assign(prior[0])
	cursor = prior[1]
	cursor_selected = true
	cursor_armed = prior[2]
	direction = prior[3]
	entry_sign = prior[4]
	draft.reading_sign = prior[5]
	selected_id = 0
	_recheck()


func clear() -> void:
	if not draft.placements.is_empty():
		_remember()
		draft.placements.clear()
	draft.reading_sign = 0
	cursor = anchor
	cursor_armed = false
	selected_id = 0
	_recheck()


func finish_editing() -> void:
	_undo.clear()
	cursor_selected = false
	updated.emit()


func confirm() -> LexifoldMoveEvaluation:
	if not word_error.is_empty() or preview == null or preview.revision != state.revision or not preview.valid():
		return null
	var result := run.confirm(draft, preview.revision)
	if result.valid():
		_finish_stage_boundary()
		_refresh_turn()
	else:
		_recheck()
	return result


func pass_turn() -> bool:
	if not draft.placements.is_empty() or not run.pass_turn(state.revision):
		return false
	_finish_stage_boundary()
	_refresh_turn()
	return true


func exchange(ids: Array[int]) -> bool:
	if not draft.placements.is_empty() or not run.exchange(ids, state.revision):
		return false
	state = run.read_state()
	_sync_rack()
	selected_id = 0
	_recheck()
	return true


func _finish_stage_boundary() -> void:
	var after := run.read_state()
	# Practice continues across the M1 reward boundary without M3 upgrade content.
	if after.mode == LexifoldRunState.Mode.PRACTICE and after.phase == LexifoldRunState.Phase.STAGE_RESULT:
		run.advance_stage_result(after.revision)
		after = run.read_state()
		if after.phase == LexifoldRunState.Phase.REWARD:
			run.continue_after_reward(after.revision)


func deliver_hint(hint: LexifoldPlacementDraft, revision: int) -> bool:
	if not draft.placements.is_empty() or not run.reveal(hint, revision):
		return false
	state = run.read_state()
	_recheck()
	return true


func adopt_hint(hint: LexifoldPlacementDraft) -> bool:
	if hint == null or not draft.placements.is_empty() or not run.preview(hint).valid():
		return false
	_undo.clear()
	_remember()
	draft = hint
	direction = hint.axis
	entry_sign = hint.reading_sign
	cursor = hint.placements[0].cell
	cursor_selected = true
	cursor_armed = false
	selected_id = 0
	_recheck()
	return true


func target_boon(action: String, target: String, revision: int) -> bool:
	if not draft.placements.is_empty() or not run.target_boon(action, target, revision):
		return false
	state = run.read_state()
	_recheck()
	return true


func activate_blessing(id: String, revision: int, ids: Array[int], letter: String, plane: int, slice: int) -> bool:
	if not draft.placements.is_empty() or not run.activate_blessing(id, revision, ids, letter, plane, slice):
		return false
	if id == "freedom":
		_refresh_turn()
	else:
		state = run.read_state()
		_sync_rack()
		selected_id = 0
		_recheck()
	return true


func buy_exchange_item(item: String, revision: int) -> bool:
	if not run.buy_exchange_item(item, revision):
		return false
	state = run.read_state()
	updated.emit()
	return true


func start_next_stage() -> bool:
	if not run.start_next_stage(state.revision):
		return false
	_refresh_turn()
	updated.emit()
	return true


func choose_reward(index: int, tile_id: int, revision: int) -> bool:
	if not run.choose_reward(index, tile_id, revision):
		return false
	_refresh_turn()
	return true


func abandon() -> bool:
	if not run.abandon(state.revision):
		return false
	_refresh_turn()
	return true


func continue_stage() -> bool:
	if not run.advance_stage_result(state.revision):
		return false
	_refresh_turn()
	return true


func _refresh_turn() -> void:
	word_error = ""
	entry_sign = 1
	cursor_selected = false
	state = run.read_state()
	_sync_rack()
	selected_id = 0
	anchor = state.turn.last_anchor
	cursor = anchor
	cursor_armed = false
	_undo.clear()
	var axes := LexifoldGrid.legal_axes(plane())
	direction = axes[0]
	var slice := state.override_slice if state.roguelike and state.turn.has_plane_override else state.turn.default_slice()
	draft = LexifoldPlacementDraft.new(direction, slice)
	if state.roguelike and state.turn.has_plane_override:
		var cells := state.board.anchors(plane(), slice)
		cursor = cells[0] if not cells.is_empty() else Vector3i.ZERO
		anchor = cursor
	_recheck()


func _sync_rack() -> void:
	var previous := rack_order.duplicate()
	rack_order.clear()
	for id in previous:
		if state.rack.tile_by_id(id) != null:
			rack_order.append(id)
	for tile in state.rack.tiles:
		if tile.instance_id not in rack_order:
			rack_order.append(tile.instance_id)


func can_drop(id: int, cell: Vector3i, source: Variant) -> bool:
	if state.phase != LexifoldRunState.Phase.PLAYING or \
			cell[LexifoldGrid.SLICE_NORMALS[plane()]] != draft.slice or \
			state.board.occupied(cell) or provisional_at(cell) != null:
		return false
	if source is Vector3i:
		var original := provisional_at(source)
		return original != null and original.tile_id == id
	return not reserved(id) and state.rack.tile_by_id(id) != null


func relocate(id: int, source: Vector3i, cell: Vector3i) -> bool:
	if not can_drop(id, cell, source):
		return false
	_remember()
	var original := provisional_at(source)
	draft.placements.erase(original)
	draft.place(cell, id, original.blank_letter)
	cursor = cell
	cursor_selected = true
	cursor_armed = false
	_recheck()
	return true


func type_letter(letter: String) -> bool:
	if not cursor_selected or not LexifoldLexicon.ascii_letters(letter) or letter.length() != 1:
		return false
	letter = letter.to_upper()
	var axis := entry_axis()
	var existing := state.board.tile_at(cursor)
	var provisional := provisional_at(cursor)
	var face := existing.letter if existing != null else ""
	if provisional != null:
		var reserved_tile := state.rack.tile_by_id(provisional.tile_id)
		face = provisional.blank_letter if reserved_tile.is_blank else reserved_tile.letter
	var tile: LexifoldTile
	if not face.is_empty() and face != letter:
		return _entry_error("This cell has %s. You typed %s." % [face, letter])
	if face.is_empty():
		var used: Dictionary[int, bool] = {}
		for placement in draft.placements:
			used[placement.tile_id] = true
		tile = _tile_for_letter(letter, used)
		if tile == null:
			return _entry_error("The rack is missing %s." % letter)
		if not draft.placements.is_empty() and not _shares_line(cursor, axis):
			return _entry_error("Continue the draft on its current line.")
	if not LexifoldGrid.can_step(cursor, axis, entry_sign):
		return _entry_error("The cursor is at the edge of the board.")
	_remember()
	if tile != null:
		draft.place(cursor, tile.instance_id, letter if tile.is_blank else "")
	direction = axis
	draft.reading_sign = entry_sign
	cursor += LexifoldGrid.POSITIVE_STEPS[axis] * entry_sign
	cursor_armed = not state.board.occupied(cursor) and provisional_at(cursor) == null
	selected_id = 0
	_recheck()
	return true


func _shares_line(cell: Vector3i, axis: int) -> bool:
	for placement in draft.placements:
		for component in 3:
			if component != axis and placement.cell[component] != cell[component]:
				return false
	return true


func _entry_error(message: String) -> bool:
	word_error = message
	updated.emit()
	return false


func _tile_for_letter(letter: String, used: Dictionary[int, bool]) -> LexifoldTile:
	var blank: LexifoldTile
	for tile in state.rack.tiles:
		if used.has(tile.instance_id):
			continue
		if not tile.is_blank and tile.letter == letter:
			return tile
		if tile.is_blank and blank == null:
			blank = tile
	return blank


func _remember() -> void:
	_undo.append([draft.placements.duplicate(), cursor, cursor_armed, direction, entry_sign, draft.reading_sign])


func _update_preview() -> void:
	draft.axis = direction
	if draft.placements.is_empty():
		preview = run.preview(draft)
		return
	var axes := LexifoldGrid.legal_axes(plane())
	if draft.placements.size() == 1:
		preview = run.preview(draft)
		if preview.valid():
			return
		draft.axis = axes[1] if direction == axes[0] else axes[0]
		var alternate := run.preview(draft)
		if alternate.valid():
			preview = alternate
		else:
			draft.axis = direction
		return

	var first := draft.placements[0].cell
	for axis in axes:
		var aligned := true
		for placement in draft.placements:
			for component in 3:
				if component != axis and placement.cell[component] != first[component]:
					aligned = false
		if aligned:
			draft.axis = axis
			break
	preview = run.preview(draft)


func _recheck() -> void:
	word_error = ""
	_update_preview()
	updated.emit()
