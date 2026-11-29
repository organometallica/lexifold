class_name LexifoldPlaytestReport
extends RefCounted

const BUILD_PATH := "res://data/alpha_build.json"
const REPORT_DIR := "user://playtest_reports"


static func build_info() -> Dictionary:
	if OS.has_feature("closed_alpha") and FileAccess.file_exists(BUILD_PATH):
		var metadata: Variant = JSON.parse_string(FileAccess.get_file_as_string(BUILD_PATH))
		if metadata is Dictionary:
			return metadata
	return {"version": String(ProjectSettings.get_setting("application/config/version")), "source": "development"}


static func collect(session: LexifoldPlaySession, solver: Dictionary) -> Dictionary:
	var report := {"schema": 2, "timestamp_utc": Time.get_datetime_string_from_system(true) + "Z",
		"build": build_info(), "platform": {"os": OS.get_name(), "version": OS.get_version(),
		"engine": Engine.get_version_info().string}, "technical_errors": []}
	if session == null:
		return report
	var state := session.state
	var content := session.rules
	var identity := "%s|%s|%s|%s|%s|%s" % [state.seed, state.difficulty, state.mode,
		content.stage_hash, content.draw_policy.hash, content.roguelike_hash]
	var scores := []
	var best: Variant = 0
	for record in state.score_history:
		scores.append(record.points)
		if LexifoldScoreNumber.compare(record.points, best) > 0:
			best = record.points
	report.run = {"id": identity.sha256_text().substr(0, 20), "seed": str(state.seed),
		"difficulty": LexifoldRunState.Difficulty.keys()[state.difficulty + 1],
		"mode": LexifoldRunState.Mode.keys()[state.mode], "configuration": content.run_format,
		"stage": state.stage_index + 1, "turns_completed": state.turn.index,
		"phase": LexifoldRunState.Phase.keys()[state.phase], "score": state.total_score,
		"stage_score": state.stage_score, "best_move": best, "turn_scores": scores,
		"boons": {}, "blessings": {}, "events": [], "rules": content.hash,
		"stages": content.stage_hash, "draw_policy": content.draw_policy.hash,
		"roguelike": content.roguelike_hash}
	for id in state.boons:
		report.run.boons[id] = state.boon_level(id)
	for event in state.diagnostics:
		var detail: Dictionary = event.detail
		var row := {"action": event.action, "turn": event.turn, "stage": event.stage + 1}
		match String(event.action):
			"blessing":
				row.id = detail.id
				report.run.blessings[detail.id] = report.run.blessings.get(detail.id, 0) + 1
			"placement":
				row.points = detail.points
				row.junctions = detail.junctions
				row.nexuses = detail.nexuses
			"insight":
				row.cause = detail.cause
				row.amount = detail.amount
				row.balance = detail.balance
			"reward_offer":
				row.reason = detail.get("reason", "legacy_unspecified")
				row.choices = []
				for offer: Dictionary in detail.get("choices", []):
					var choice := {"id": offer.id, "kind": offer.kind,
						"category": offer.get("category", ""), "rarity": offer.get("rarity", ""),
						"level": offer.get("level", 1)}
					if offer.has("consonant"):
						choice.consonant = offer.consonant
					row.choices.append(choice)
				if detail.has("pools"):
					row.pools = detail.pools.duplicate(true)
			"shop_purchase":
				row.item = detail.item
				row.cost = detail.cost
			"reward_chosen":
				row.id = detail.id
				row.kind = detail.kind
				row.level = detail.get("level", 1)
			"stage_result":
				row.score = event.stage_score
				row.target = detail.target
			"outcome":
				row.phase = detail.phase
			"pass", "exchange":
				pass
			_:
				continue
		report.run.events.append(row)
	if not solver.is_empty() and solver.get("revision") == state.revision:
		report.solver = {"status": solver.get("status"), "nodes": solver.get("nodes"),
			"elapsed_us": solver.get("elapsed_us"), "complete": solver.get("complete")}
	if session.run.checkpoint_error != OK:
		report.technical_errors.append({"component": "checkpoint", "code": session.run.checkpoint_error})
	return report


static func save_local(contents: String) -> String:
	if DirAccess.make_dir_recursive_absolute(REPORT_DIR) != OK:
		return ""
	var filename := "%s/lexifold-%s-%d.json" % [REPORT_DIR,
		Time.get_datetime_string_from_system(true).replace(":", "-"), Time.get_ticks_usec()]
	var file := FileAccess.open(filename, FileAccess.WRITE)
	if file == null or not file.store_string(contents):
		return ""
	file.flush()
	return ProjectSettings.globalize_path(filename) if file.get_error() == OK else ""
