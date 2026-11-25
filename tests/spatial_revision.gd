extends SceneTree

const X := Vector3i(1, 0, 0)
const Y := Vector3i(0, 1, 0)
const Z := Vector3i(0, 0, 1)
const ZERO := Vector3i.ZERO

var rules: LexifoldRulesContent
var lexicon: LexifoldLexicon
var checks := 0
var failures := 0


func _initialize() -> void:
	rules = LexifoldRulesContent.load_bundled()
	lexicon = LexifoldLexicon.load_bundled()
	var legacy := "--legacy" in OS.get_cmdline_user_args()
	_reproduce(legacy)
	if not legacy:
		_all_axes()
		_bidirectional()
		_reverse_crosses()
		_reject_july()
		_invalid_geometry()
		_typed_word()
	print("Spatial revision: %d passed, %d failed." % [checks - failures, failures])
	quit(1 if failures else 0)


func _reproduce(legacy: bool) -> void:
	var state := LexifoldRunState.new(42)
	state.mode = LexifoldRunState.Mode.PRACTICE
	for face in "SHOEOAR":
		state.rack.tiles.append(LexifoldTile.new(state.next_tile_id, face, rules.letter_value(face)))
		state.next_tile_id += 1
	var run := LexifoldRunController.new(state, rules, lexicon)
	var session := LexifoldPlaySession.new(run, rules)
	for index in 4:
		session.place(index + 1, X * index)
	var opening := session.confirm()
	_expect(opening != null and opening.valid() and opening.primary.spelling == "SHOE", "Commit SHOE")
	print("SHOE cells: ", opening.primary.cells())
	var after := run.save_bytes()
	for index in 3:
		session.place(index + 5, -Z * (index + 1))
	var cells: Array[Vector3i] = []
	for placement in session.draft.placements:
		cells.append(placement.cell)
	var codes: Array[int] = []
	for issue in session.preview.errors:
		codes.append(issue.code)
	print("XZ y=0, draft cells ", cells, ", axis ", session.draft.axis, ", errors ", codes)
	if legacy:
		_expect(session.draft.axis == LexifoldGrid.Axis.X and codes == [
			LexifoldMoveEvaluation.ErrorCode.NON_COLLINEAR,
			LexifoldMoveEvaluation.ErrorCode.NON_COLLINEAR], "Reproduce stale-axis duplicate errors")
		return
	_expect(session.draft.axis == LexifoldGrid.Axis.Z and session.preview.primary.spelling == "SOAR",
		"Manual draft infers Z and preserves positive-axis reading")
	_expect(session.preview.valid() and run.save_bytes() == after, "Reverse SOAR previews without mutation")
	session.clear()
	for index in 3:
		session.place(index + 5, Z * (index + 1))
	_expect(session.preview.valid() and session.preview.primary.spelling == "SOAR",
		"Above S spells SOAR despite the opening default X direction")


func _all_axes() -> void:
	for plane in LexifoldGrid.PlacementPlane.size():
		for axis in LexifoldGrid.legal_axes(plane):
			var other: int = LexifoldGrid.legal_axes(plane).filter(func(value: int) -> bool: return value != axis)[0]
			var step := LexifoldGrid.POSITIVE_STEPS[axis]
			for anchor_index in 3:
				var state := _state("CAT", plane)
				_cube(state, ZERO, "CAT"[anchor_index])
				var session := _session(state)
				session.direction = other
				for index in range(2, -1, -1):
					if index != anchor_index:
						session.place(index + 1, (index - anchor_index) * step)
				_expect(session.draft.axis == axis and session.preview.valid() and
					session.preview.primary.spelling == "CAT" and session.preview.total == 5,
					"Plane %d axis %d anchor %d scores CAT in positive order" % [plane, axis, anchor_index])
			var state := _state("S", plane)
			_cube(state, -step, "C")
			_cube(state, ZERO, "A")
			_cube(state, step, "T")
			var single := _session(state)
			single.direction = other
			single.place(1, step * 2)
			_expect(single.draft.axis == axis and single.preview.valid() and
				single.preview.primary.spelling == "CATS" and single.preview.total == 6,
				"Single cube extends maximal word on legal axis %d/%d" % [plane, axis])


func _invalid_geometry() -> void:
	var angled := _session(_state("CAT", 0))
	angled.place(1, ZERO)
	angled.place(2, Y)
	angled.place(3, X + Y)
	_expect(not angled.preview.valid() and angled.preview.errors[0].code == LexifoldMoveEvaluation.ErrorCode.NON_COLLINEAR,
		"Bent draft remains invalid")
	var off_plane := _session(_state("CAT", 0))
	off_plane.place(1, ZERO)
	off_plane.place(2, Z)
	off_plane.place(3, Z * 2)
	_expect(not off_plane.preview.valid() and off_plane.preview.errors[0].code == LexifoldMoveEvaluation.ErrorCode.OUTSIDE_SLICE,
		"Out-of-plane coordinates remain invalid")
	_expect(not off_plane.can_drop(1, Z, ZERO), "A drag outside the active slice is unavailable")


func _typed_word() -> void:
	for sign in [-1, 1]:
		var state := _state("ROE", 0)
		_cube(state, ZERO, "S")
		var session := _session(state)
		var before := session.run.save_bytes()
		session.direction = LexifoldGrid.Axis.Y
		session.entry_sign = sign
		session.focus_cell(-2 * Y * sign, true)
		_expect(session.type_letter("R") and session.type_letter("O") and session.type_letter("S"),
			"Direct entry walks across a committed S")
		_expect(session.cursor == Y * sign and session.draft.placements.size() == 2,
			"Committed face advances without reserving a tile")
		session.undo()
		_expect(session.cursor == ZERO and session.state.board.tile_at(ZERO).letter == "S",
			"Undo traversal keeps the anchor")
		_expect(not session.type_letter("Z") and session.cursor == ZERO and session.word_error.contains("has S"),
			"Conflict preserves cursor and reservations")
		_expect(session.type_letter("S") and session.type_letter("E") and session.preview.valid() and
			session.preview.primary.spelling == "ROSE" and session.draft.placements.size() == 3,
			"ROSE previews with three reservations")
		_expect(not session.type_letter("Z") and session.word_error.contains("missing Z") and
			session.confirm() == null and session.run.save_bytes() == before,
			"Missing letter blocks confirmation and preserves draft")
		session.clear()
		_expect(session.draft.placements.is_empty() and session.run.save_bytes() == before,
			"Cancel restores original rack")
		session.focus_cell(-2 * Y * sign)
		for letter in "ROSE":
			session.type_letter(letter)
		_expect(session.confirm().valid() and session.state.board.size() == 4, "ROSE commits in either sign")
	var state := _state("EL?", 0)
	_cube(state, ZERO, "B")
	var session := _session(state)
	session.place(1, X)
	session.focus_cell(ZERO)
	for letter in "BELL":
		session.type_letter(letter)
	_expect(session.preview.valid() and session.preview.total == 5 and session.draft.placements.size() == 3
		and session.draft.placements[2].blank_letter == "L", "Mixed manual and typed entry reuses the draft and allocates distinct IDs")
	_expect(not session.relocate(1, X, ZERO) and session.reserved(1), "Unavailable drag retains its reservation")
	_expect(session.relocate(1, X, X + Y) and session.provisional_at(X + Y).tile_id == 1,
		"Relocation preserves typed tile identity")
	session.remove_at(X + Y)
	_expect(not session.reserved(1), "Returning a ghost frees its rack ID")


func _state(rack: String, plane: int) -> LexifoldRunState:
	var state := LexifoldRunState.new(42)
	state.mode = LexifoldRunState.Mode.PRACTICE
	state.turn.index = plane
	state.turn.scheduled_plane = plane
	for face in rack:
		var blank: bool = face == "?"
		state.rack.tiles.append(LexifoldTile.new(state.next_tile_id, "" if blank else face,
			0 if blank else rules.letter_value(face), blank))
		state.next_tile_id += 1
	return state


func _cube(state: LexifoldRunState, cell: Vector3i, letter: String) -> void:
	state.board.add_tile(cell, LexifoldTile.new(state.next_tile_id, letter, rules.letter_value(letter)))
	state.next_tile_id += 1


func _session(state: LexifoldRunState) -> LexifoldPlaySession:
	return LexifoldPlaySession.new(LexifoldRunController.new(state, rules, lexicon), rules)


func _bidirectional() -> void:
	for axis in 3:
		var step := LexifoldGrid.POSITIVE_STEPS[axis]
		var plane := 1 if axis == 2 else 0
		for sign in [-1, 1]:
			var state := _state("ROE", plane)
			_cube(state, Vector3i.ZERO, "S")
			var session := _session(state)
			for index in 3:
				session.place(index + 1, step * sign * [-2, -1, 1][index])
			_expect(session.preview.valid() and session.preview.primary.spelling == "ROSE" and
				session.preview.primary.reading_sign == sign, "ROSE accepted on axis %d sign %d" % [axis, sign])
		for word in ["STOP", "LIVE", "LEVEL", "XYZ"]:
			var state := _state(word, plane)
			var run := LexifoldRunController.new(state, rules, lexicon)
			var move := LexifoldPlacementDraft.new(axis, 0)
			for index in word.length():
				move.place(step * (index - 1), index + 1)
			var forward := run.preview(move)
			move.reading_sign = -1
			var reverse := run.preview(move)
			_expect(forward.valid() == (word != "XYZ") and reverse.valid() == forward.valid() and
				forward.primary.canonical_key() == reverse.primary.canonical_key() and
				forward.total == reverse.total and reverse.changed_runs.size() == 1,
				"One physical word for %s on axis %d" % [word, axis])
			if word != "XYZ":
				_expect(reverse.primary.spelling == word.reverse(), "Honor the known reading preference")


func _reverse_crosses() -> void:
	var state := _state("A", 0)
	_cube(state, -X, "C")
	_cube(state, X, "T")
	_cube(state, -Y, "T")
	_cube(state, Y, "C")
	_cube(state, -Z, "P")
	_cube(state, Z, "M")
	var session := _session(state)
	session.place(1, ZERO)
	var result := session.preview
	_expect(result.valid() and result.changed_runs.size() == 3 and result.total == 37,
		"One cube scores CAT, reverse CAT and out-of-plane reverse MAP once each")
	_expect(result.changed_runs[1].reading_sign == -1 and result.changed_runs[2].reading_sign == -1
		and result.milestone_masks[ZERO] == 3, "Reverse crosswords earn both Junction and Nexus")
	var committed := session.confirm()
	_expect(committed.valid() and session.state.board.tile_at(ZERO).milestone_mask == 3,
		"Commit shares the preview rules")
	for sign in [-1, 1]:
		var extension := _state("S", 0)
		_cube(extension, -X * sign, "C")
		_cube(extension, ZERO, "A")
		_cube(extension, X * sign, "T")
		var play := _session(extension)
		play.place(1, X * 2 * sign)
		_expect(play.preview.valid() and play.preview.primary.spelling == "CATS"
			and play.preview.changed_runs.size() == 1 and play.preview.total == 6,
			"Extend the reading from either physical endpoint")


func _reject_july() -> void:
	var state := _state("JULY", 1)
	var run := LexifoldRunController.new(state, rules, lexicon)
	var before := run.save_bytes()
	var draft := LexifoldPlacementDraft.new(LexifoldGrid.Axis.Z, 0)
	for index in 4:
		draft.place(-Z * index, index + 1)
	var unknown := run.preview(draft)
	_expect(not lexicon.contains("JULY") and not lexicon.contains("YLUJ") and lexicon.contains("ROSE"),
		"Pinned category policy excludes July; ordinary words still load")
	_expect(unknown.errors.size() == 1 and unknown.errors[0].code == LexifoldMoveEvaluation.ErrorCode.INVALID_WORD
		and unknown.primary.spelling == "YLUJ", "JULY is rejected by dictionary, with a valid physical line")
	draft.reading_sign = -1
	var intended := run.confirm(draft, state.revision)
	_expect(not intended.valid() and intended.primary.spelling == "JULY" and run.save_bytes() == before,
		"Known rejected intent is displayed without changing acceptance or state")


func _expect(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: ", message)
