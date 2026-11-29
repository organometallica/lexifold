class_name LexifoldPlaytestReport
extends RefCounted

const BUILD_PATH := "res://data/alpha_build.json"
const Score := preload("res://scripts/core/score_number.gd")
const Economy := preload("res://scripts/systems/xp_economy.gd")
const REPORT_DIR := "user://playtest_reports"


static func build_info() -> Dictionary:
	if OS.has_feature("closed_alpha") and FileAccess.file_exists(BUILD_PATH):
		var metadata: Variant = JSON.parse_string(FileAccess.get_file_as_string(BUILD_PATH))
		if metadata is Dictionary:
			return metadata
	return {"version": String(ProjectSettings.get_setting("application/config/version")), "source": "development"}


static func collect(session: LexifoldPlaySession, solver: Dictionary) -> Dictionary:
	var report := {"schema": 3, "timestamp_utc": Time.get_datetime_string_from_system(true) + "Z",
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
	report.run.stage_target = session.run.stage_target()
	report.run.outcome = report.run.phase if state.phase in [LexifoldRunState.Phase.WON,
		LexifoldRunState.Phase.LOST, LexifoldRunState.Phase.RETIRED, LexifoldRunState.Phase.ABANDONED] else "IN_PROGRESS"
	report.run.xp = {"earned": state.economy.get("earned", 0), "spent": state.economy.get("spent", 0)}
	report.run.balance_by_stage = {}
	report.run.scaling_boon_state = state.boon_state.duplicate(true)
	if content.is_infinite():
		var opening: Array[int] = []
		for stage in content.stages:
			opening.append(int(stage.target))
		report.run.progression = {"id": content.progression_id, "version": int(content.infinite.version),
			"opening_targets": opening, "turns": int(content.infinite.turns),
			"stage_ends": content.infinite.stage_ends.duplicate(),
			"growth_percent": content.infinite.growth_percent.duplicate(true)}
		var hardening := {"cubes": 0, "total": 0, "maximum": 0}
		for cell in state.board.sorted_cells():
			var amount := state.board.tile_at(cell).hardening
			if amount > 0:
				hardening.cubes += 1
				hardening.total = Score.add(hardening.total, amount)
				hardening.maximum = maxi(hardening.maximum, amount)
		report.run.work_hardening = hardening
	for id in state.boons:
		report.run.boons[id] = state.boon_level(id)
	for event in state.diagnostics:
		var detail: Dictionary = event.detail
		var row := {"action": event.action, "turn": event.turn, "stage": event.stage + 1}
		var balance: Dictionary = report.run.balance_by_stage.get(str(row.stage), {})
		if balance.is_empty():
			balance = {"effects": {}, "xp_earned": 0, "xp_spent": 0, "rerolls": 0, "upgrades": 0}
			report.run.balance_by_stage[str(row.stage)] = balance
		match String(event.action):
			"blessing":
				row.id = detail.id
				report.run.blessings[detail.id] = report.run.blessings.get(detail.id, 0) + 1
			"placement":
				row.points = detail.points
				row.junctions = detail.junctions
				row.nexuses = detail.nexuses
				row.multipliers = []
				for effect: Dictionary in detail.get("effects", []):
					_add_effect(balance.effects, row.multipliers, effect)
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
				balance.xp_spent = Score.add(balance.xp_spent, detail.cost)
				if detail.item == "reroll":
					balance.rerolls += 1
			"boon_xp":
				row.source = detail.source
				row.amount = detail.amount
				balance.xp_earned = Score.add(balance.xp_earned, detail.amount)
			"boon_target":
				row.effect = detail.action
				row.target_boon = detail.target
			"reward_chosen":
				row.id = detail.id
				row.kind = detail.kind
				row.level = detail.get("level", 1)
				balance.upgrades += int(detail.kind == "upgrade")
			"stage_result":
				row.score = event.stage_score
				row.target = detail.target
				row.qualified = detail.qualified
				row.failsafe = detail.get("saved", false)
				balance.score = row.score
				balance.target = row.target
				if detail.qualified and not state.economy.is_empty():
					balance.xp_earned = Score.add(balance.xp_earned, Economy.award(row.score, row.target))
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


# Receipt deltas are measured in their own phase. Later multipliers are not
# back-attributed to earlier effects.
static func _add_effect(totals: Dictionary, multipliers: Array, effect: Dictionary) -> void:
	if effect.kind == &"word":
		return
	var sources: Dictionary = effect.get("source_deltas", {})
	if not sources.is_empty():
		for id in sources:
			totals[id] = Score.add(totals.get(id, 0), sources[id])
		return
	var label := String(effect.get("label", ""))
	if label.is_empty():
		return
	var ids: Array = effect.get("sources", [])
	var source := String(ids[0]) if not ids.is_empty() else label.get_slice(" ×", 0).get_slice(" +", 0)
	var id := source.to_lower().replace(" ", "_")
	var delta: Variant = effect.get("phase_delta", 0)
	if effect.kind == &"shop_amplifier":
		delta = effect.points
	totals[id] = Score.add(totals.get(id, 0), delta)
	if int(effect.get("scale", 0)) > 0:
		multipliers.append({"id": id, "bonus_numerator": effect.numerator, "denominator": effect.scale,
			"level": effect.get("level", 1), "copied": effect.get("copied", ""), "points": delta})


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
