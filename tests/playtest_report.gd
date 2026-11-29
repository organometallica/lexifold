extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var rules := LexifoldRulesContent.load_bundled()
	var lexicon := LexifoldLexicon.load_bundled()
	var controller := LexifoldRunController.start(68, rules, lexicon, LexifoldRunState.Mode.STANDARD, LexifoldRunState.Difficulty.NORMAL)
	var session := LexifoldPlaySession.new(controller, rules)
	session.place(4, Vector3i.ZERO)
	session.place(2, Vector3i.RIGHT)
	session.place(6, Vector3i.RIGHT * 2)
	var placement := session.confirm()
	var before := controller.save_bytes()
	var report := LexifoldPlaytestReport.collect(session, {"revision": session.state.revision, "nodes": 7, "moves": ["PRIVATE"]})
	var encoded := JSON.stringify(report)
	var path := LexifoldPlaytestReport.save_local(encoded)
	var checks := [
		placement != null and placement.valid(),
		report.run.seed == "68" and report.run.score == 5 and report.run.events.size() == 1,
		report.solver.nodes == 7 and not encoded.contains("PRIVATE") and not encoded.contains("CAT"),
		report.run.id == LexifoldPlaytestReport.collect(session, {}).run.id,
		before == controller.save_bytes(),
		not path.is_empty() and FileAccess.get_file_as_string(path) == encoded,
		not LexifoldPlaytestReport.collect(null, {}).has("run"),
	]
	if not path.is_empty():
		DirAccess.remove_absolute(path)
	var app := preload("res://scenes/main.tscn").instantiate() as LexifoldPracticeScreen
	root.add_child(app)
	await process_frame
	app._show_quick_start()
	var quick := app.get_child(-1) as AcceptDialog
	checks.append(quick != null and quick.visible and quick.title == "How to play")
	quick.confirmed.emit()
	await process_frame
	app._begin_session(controller)
	app._show_playtest_report()
	checks.append(app._playtest_dialog.visible and not app._playtest_text.editable)
	checks.append(JSON.parse_string(app._playtest_text.text).run.seed == "68")
	app._playtest_dialog.confirmed.emit()
	var created := app._playtest_status.text.trim_prefix("Saved to ")
	checks.append(app._playtest_status.text.begins_with("Saved to ") and FileAccess.file_exists(created))
	if created.begins_with(ProjectSettings.globalize_path(LexifoldPlaytestReport.REPORT_DIR)):
		DirAccess.remove_absolute(created)
	app.queue_free()
	await process_frame
	checks.append_array(_calibration_report())
	var passed := checks.count(true)
	print("Playtest report: %d passed, %d failed" % [passed, checks.size() - passed])
	quit(0 if passed == checks.size() else 1)


func _calibration_report() -> Array:
	var rules := LexifoldRulesContent.load_bundled().formatted("infinite")
	var lexicon := LexifoldLexicon.from_words(["CAT"])
	var original := LexifoldRunController.start(334, rules, lexicon, LexifoldRunState.Mode.STANDARD,
		LexifoldRunState.Difficulty.NORMAL, true, true, true, true)
	var state := original.read_state()
	state.rack.tiles.clear()
	for index in 3:
		var face := "CAT"[index]
		state.rack.tiles.append(LexifoldTile.new(index + 1, face, rules.letter_value(face)))
	state.boons.assign(["overclock", "grand_finale", "arcane_circuit"])
	state.boon_state.arcane_circuit = {"factor": "1000000000000000000000000", "last_stage": 0}
	state.turn.index = 5
	state.turn.scheduled_plane = rules.plane_for_turn(5)
	var controller := LexifoldRunController.new(state, rules, lexicon)
	var draft := LexifoldPlacementDraft.new(LexifoldGrid.Axis.Y, 0)
	for index in 3:
		draft.place(Vector3i.UP * index, index + 1)
	var preview := controller.preview(draft)
	var result := controller.confirm(draft, 0)
	state = controller.read_state()
	var committed := controller.save_bytes()
	var session := LexifoldPlaySession.new(controller, rules)
	var report := LexifoldPlaytestReport.collect(session, {})
	var balance: Dictionary = report.run.balance_by_stage["1"]
	var public := JSON.stringify(report)
	return [
		result.valid() and result.total == preview.total and result.total is String,
		report.schema == 3 and report.run.progression.id == "ascension-v2" and report.run.stage_target == 40,
		report.run.scaling_boon_state.arcane_circuit.factor is String and balance.effects.arcane_circuit is String,
		balance.effects.overclock == 4 and balance.target == 40 and balance.score == result.total,
		report.run.xp.earned == state.economy.earned and balance.xp_earned == state.economy.earned,
		report.run.events.any(func(item: Dictionary) -> bool: return item.get("multipliers", []).size() >= 2),
		not public.contains("CAT") and not public.contains("instance_id") and not public.contains("\"targets\""),
		controller.save_bytes() == committed,
	]
