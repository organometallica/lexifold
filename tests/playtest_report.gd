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
	var passed := checks.count(true)
	print("Playtest report: %d passed, %d failed" % [passed, checks.size() - passed])
	quit(0 if passed == checks.size() else 1)
