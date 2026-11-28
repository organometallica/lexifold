extends SceneTree


func _initialize() -> void:
	var rules := LexifoldRulesContent.load_bundled().formatted("standard")
	var lexicon := LexifoldLexicon.load_bundled()
	var original := LexifoldRunController.start(42, rules, lexicon, LexifoldRunState.Mode.STANDARD,
		LexifoldRunState.Difficulty.NORMAL)
	var state := original.read_state()
	var tile: LexifoldTile
	for candidate in state.rack.tiles:
		if not candidate.is_blank:
			tile = candidate
			break
	var valid := tile != null and not LexifoldRunController.select_hoarder_fixture_target(state, -1)
	valid = valid and LexifoldRunController.select_hoarder_fixture_target(state, tile.instance_id)
	valid = valid and not LexifoldRunController.select_hoarder_fixture_target(state, tile.instance_id)
	var id := tile.instance_id
	var neighbor := state.rack.tiles[-1].instance_id
	state.turn.index = original.stage_allowance() - 1
	state.turn.scheduled_plane = rules.plane_for_turn(state.turn.index)
	state.stage_score = original.stage_target()
	var fixture := LexifoldRunController.new(state, rules, lexicon)
	valid = valid and fixture.pass_turn(state.revision)
	var saved := fixture.read_state()
	valid = valid and saved.rack.tile_by_id(id).hoarder_bonus == 2
	if neighbor != id:
		valid = valid and saved.rack.tile_by_id(neighbor).hoarder_bonus == 0
	var restored := LexifoldRunController.resume(fixture.save_bytes(), rules, lexicon)
	valid = valid and restored != null and restored.save_bytes() == fixture.save_bytes()
	print("Hoarder fixture: %d passed, %d failed" % [int(valid), int(not valid)])
	quit(0 if valid else 1)
