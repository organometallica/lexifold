class_name LexifoldBoardFixtures
extends RefCounted


static func load_specs() -> Array:
	var content: Variant = JSON.parse_string(FileAccess.get_file_as_string(
		"res://data/board_fixtures.json"))
	return content.boards if content is Dictionary and content.get("version") == 1 else []


static func start(spec: Dictionary, seed_value: int, rules: LexifoldRulesContent,
		lexicon: LexifoldLexicon) -> LexifoldRunController:
	var controller := LexifoldRunController.start(seed_value, rules, lexicon,
		LexifoldRunState.Mode.PRACTICE)
	var state := controller.read_state()
	if spec.has("rack"):
		state.rack.tiles.clear()
		for letter in spec.rack:
			var face: String = "" if letter == "?" else letter
			state.rack.tiles.append(LexifoldTile.new(state.next_tile_id, face, rules.letter_value(face), face.is_empty()))
			state.next_tile_id += 1
	for word in spec.words:
		var start_cell := Vector3i(int(word[2][0]), int(word[2][1]), int(word[2][2]))
		var step := LexifoldGrid.POSITIVE_STEPS[int(word[1])]
		for index in word[0].length():
			var cell: Vector3i = start_cell + index * step
			if not state.board.occupied(cell):
				_add(state, cell, word[0][index], rules)
	if spec.has("volume"):
		var size_values: Array = spec.volume
		var recipe: String = spec.recipe
		for x in int(size_values[0]):
			for y in int(size_values[1]):
				for z in int(size_values[2]):
					_add(state, Vector3i(x - 3, y - 2, z - 2), recipe[(x + y + z) % recipe.length()], rules)
	for cell in state.board.sorted_cells():
		var axes := state.board.axis_count(cell)
		state.board.tile_at(cell).milestone_mask = (1 if axes >= 2 else 0) | (2 if axes == 3 else 0)
	return LexifoldRunController.new(state, rules, lexicon)


static func _add(state: LexifoldRunState, cell: Vector3i, letter: String,
		rules: LexifoldRulesContent) -> void:
	state.board.add_tile(cell, LexifoldTile.new(state.next_tile_id, letter, rules.letter_value(letter)))
	state.next_tile_id += 1
