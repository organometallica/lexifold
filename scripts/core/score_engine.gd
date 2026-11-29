class_name LexifoldScoreEngine
extends RefCounted

const Score := preload("res://scripts/core/score_number.gd")
const Economy := preload("res://scripts/systems/xp_economy.gd")


static func score_placement(state: LexifoldRunState, result: LexifoldMoveEvaluation,
		rules: LexifoldRulesContent) -> void:
	_score_runs(state, result, rules)
	var length_points := rules.length_bonus(result.primary.spelling.length())
	if length_points > 0:
		_add(result, {"kind": &"length", "points": length_points})
	var capacity := rules.rack_capacity(state)
	if state.rack.tiles.size() == capacity and result.new_tiles.size() == capacity:
		_add(result, {"kind": &"rack_clearance", "points": rules.number("rack_clearance")})
	_score_milestones(state, result, rules)
	if not state.roguelike:
		return
	_score_flat(state, result, rules)
	if not rules.expansion.is_empty():
		_score_expansion(state, result, rules)
	var monogram := String(state.economy.get("monogram", ""))
	if not monogram.is_empty() and state.boon_level("monogram") > 0:
		var matched := 0
		for tile: LexifoldTile in result.new_tiles.values():
			matched += int(tile.letter == monogram)
		if matched > 0:
			var level := state.boon_level("monogram")
			_add(result, {"kind": &"modifier", "label": "Monogram", "sources": ["Monogram"],
				"letter": monogram, "units": matched, "level": level,
				"points": matched * int(Economy.config.revision_2.monogram_points[level - 1])})
	if not rules.ascension.is_empty():
		LexifoldAscensionEffects.placement(state, result, rules)
	if "amplification" in state.used_blessings:
		var factor := rules.effect("amplification_factor")
		_add(result, {"kind": &"modifier", "label": "Amplification ×%d" % factor,
			"points": Score.multiply(result.total, factor - 1), "numerator": factor - 1, "scale": 1})
	if not state.economy.is_empty() and state.economy.amplifier > 0:
		var level := int(state.economy.amplifier)
		var bonus: Variant = Score.divide(Score.multiply(result.total, level), 10)
		_add(result, {"kind": &"shop_amplifier", "label": "Score Amplifier", "points": bonus, "numerator": level, "scale": 10})
	var target: Variant = rules.stage_target(state.stage_index, state.difficulty)
	var score: Variant = Score.add(state.stage_score, result.total)
	result.mastery = rules.mastery(score, target)
	var balance := state.insight
	if "nexus_scholar" in state.boons and not state.nexus_insight_used:
		for event in result.score_events:
			if event.kind == &"nexus":
				var requested := rules.effect("nexus_gain")
				var gain := mini(requested, state.insight_capacity - balance)
				balance += gain
				result.resource_events.append({"cause": "nexus_scholar", "amount": gain,
					"requested": requested, "balance": balance})
				break
	if Score.compare(score, target) >= 0 and rules.has_next_stage(state.stage_index) and \
			state.turn.index + 1 == rules.stage_start_turn(state.stage_index) + rules.stage_allowance(state.stage_index):
		var requested := rules.stage_insight_recovery(balance, state.boons)
		var gain := mini(requested, state.insight_capacity - balance)
		result.resource_events.append({"cause": "stage_recovery", "amount": gain,
			"requested": requested, "balance": balance + gain})


static func _score_runs(state: LexifoldRunState, result: LexifoldMoveEvaluation,
		rules: LexifoldRulesContent) -> void:
	for word in result.changed_runs:
		var points := 0
		var gilded := false
		var cells := word.cells()
		for cell in cells:
			var tile: LexifoldTile = result.new_tiles.get(cell, state.board.tile_at(cell))
			points += _tile_value(state, result, rules, cell, tile, word)
			gilded = gilded or tile.enchantment_id == &"gilded"
		if state.roguelike:
			if gilded:
				points = _word_factor(result, word, "Gilded", points, rules.effect("gilded_factor"))
			if word == result.primary and cells.size() >= rules.effect("long_length") and "lexicographer" in state.boons:
				points = _word_factor(result, word, "Lexicographer", points, rules.effect("long_factor"))
		var base := points
		if state.solver_rules:
			for reading in word.accepted_readings:
				if rules.word_bonus.has(reading.to_upper()):
					points = _word_bonus(points, rules)
					break
		_add(result, {"kind": &"word", "points": points, "word": word.spelling,
			"internal_adjustment": points - base,
			"axis": word.axis, "cells": cells, "primary": word == result.primary})


@warning_ignore("integer_division")
static func _word_bonus(value: int, rules: LexifoldRulesContent) -> int:
	return value * rules.word_bonus_numerator / rules.word_bonus_denominator


static func _tile_value(state: LexifoldRunState, result: LexifoldMoveEvaluation, rules: LexifoldRulesContent,
		cell: Vector3i, tile: LexifoldTile, word: LexifoldWordRun) -> int:
	var value := tile.printed_value + tile.hoarder_bonus + tile.hardening
	if tile.hardening > 0:
		_explain(result, word, "Work Hardening", cell, tile.hardening)
	if tile.hoarder_bonus > 0:
		_explain(result, word, "Hoarder +%d" % tile.hoarder_bonus, cell, tile.hoarder_bonus)
	if not state.roguelike:
		return value
	if tile.enchantment_id == &"growth":
		value += tile.growth_count
		result.growth_cells[cell] = mini(tile.growth_count + 1, rules.effect("growth_cap"))
		if tile.growth_count > 0:
			_explain(result, word, "Growth +%d" % tile.growth_count, cell, tile.growth_count)
	if tile.enchantment_id == &"resonant":
		var bonus := _face_neighbors(state.board, result, cell) * rules.effect("resonant_points")
		value += bonus
		_explain(result, word, "Resonant +%d" % bonus, cell, bonus)
	if not tile.enchantment_id.is_empty() and "enchanter" in state.boons:
		value += rules.effect("enchanter_points")
		_explain(result, word, "Enchanter +%d" % rules.effect("enchanter_points"), cell, rules.effect("enchanter_points"))
	if tile.printed_value >= rules.effect("heavy_min") and "heavy_metal" in state.boons:
		var added := value * (rules.effect("heavy_factor") - 1)
		value += added
		_explain(result, word, "Heavy Metal ×%d" % rules.effect("heavy_factor"), cell, added, rules.effect("heavy_factor"))
	if tile.enchantment_id == &"volatile" and result.new_tiles.has(cell):
		var added := value * (rules.effect("volatile_factor") - 1)
		value += added
		_explain(result, word, "Volatile ×%d" % rules.effect("volatile_factor"), cell, added, rules.effect("volatile_factor"))
	return LexifoldAscensionEffects.tile_score(state, result, rules, word, cell, tile, value) if not rules.ascension.is_empty() else value


static func _explain(result: LexifoldMoveEvaluation, word: LexifoldWordRun, label: String,
		cell: Vector3i, delta: int, multiplier := 1) -> void:
	_add(result, {"kind": &"effect_detail", "points": 0, "label": label, "phase_delta": delta,
		"axis": word.axis, "cells": word.cells(), "cell": cell, "numerator": multiplier - 1,
		"scale": 1 if multiplier > 1 else 0})


static func _word_factor(result: LexifoldMoveEvaluation, word: LexifoldWordRun, label: String,
		points: int, factor: int) -> int:
	_explain(result, word, "%s ×%d" % [label, factor], word.cells()[0], points * (factor - 1), factor)
	return points * factor


static func _face_neighbors(board: LexifoldBoard, result: LexifoldMoveEvaluation, cell: Vector3i) -> int:
	var count := 0
	for axis in 3:
		for direction in [-1, 1]:
			if LexifoldGrid.can_step(cell, axis, direction):
				var neighbor: Vector3i = cell + LexifoldGrid.POSITIVE_STEPS[axis] * direction
				count += int(board.occupied(neighbor) or result.new_tiles.has(neighbor))
	return count


static func _score_flat(state: LexifoldRunState, result: LexifoldMoveEvaluation, rules: LexifoldRulesContent) -> void:
	if "minimalist" in state.boons and result.primary.cells().size() == rules.effect("short_length"):
		_add(result, {"kind": &"modifier", "label": "Minimalist", "points": rules.effect("short_points")})
	if "frontier" in state.boons and state.board.size() > 0:
		var outer := 0
		var bounds := state.board.bounds()
		for cell in result.new_tiles:
			for axis in 3:
				if cell[axis] < bounds[0][axis] or cell[axis] > bounds[1][axis]:
					outer += 1
					break
		if outer > 0:
			_add(result, {"kind": &"modifier", "label": "Frontier",
				"points": mini(outer * rules.effect("frontier_points"), rules.effect("frontier_cap"))})
	if "compaction" in state.boons:
		var contacts := 0
		for cell in result.new_tiles:
			for neighbor in state.board.neighbors(cell):
				contacts += int(neighbor[result.primary.axis] == cell[result.primary.axis])
		if contacts > 0:
			_add(result, {"kind": &"modifier", "label": "Compaction",
				"points": mini(contacts * rules.effect("compaction_points"), rules.effect("compaction_cap"))})


static func _score_expansion(state: LexifoldRunState, result: LexifoldMoveEvaluation,
		rules: LexifoldRulesContent) -> void:
	var spelling := result.primary.spelling
	for id: String in ["high_rise", "gravity_well", "crossroads", "vowel_harmony", "palindrome", "double_take"]:
		var level := state.boon_level(id)
		if level == 0:
			continue
		var units := 0
		match id:
			"high_rise":
				if state.board.size() > 0:
					var top := state.board.bounds()[1].y
					for cell in result.new_tiles:
						if cell.y > top:
							units = 1
							break
			"gravity_well":
				units = _near_nexuses(state.board, result, int(rules.expansion.gravity_distance),
					int(rules.expansion.gravity_cap_tiles))
			"crossroads":
				var junctions := 0
				for event in result.score_events:
					junctions += int(event.kind == &"junction")
				units = int(junctions >= int(rules.expansion.crossroads_min))
			"vowel_harmony":
				var vowels := {}
				for face in spelling:
					if face in "AEIOU":
						vowels[face] = true
				units = int(vowels.size() >= int(rules.expansion.harmony_vowels))
			"palindrome":
				units = int(spelling.length() >= int(rules.expansion.palindrome_min) and spelling == spelling.reverse())
			"double_take":
				units = int(result.primary.accepted_readings.size() == 2)
		if units > 0:
			_add(result, {"kind": &"modifier", "label": id.replace("_", " ").capitalize(),
				"source": id, "level": level, "points": units * rules.boon_value(id, level)})


static func _near_nexuses(board: LexifoldBoard, result: LexifoldMoveEvaluation, radius: int, cap: int) -> int:
	var count := 0
	for cell: Vector3i in result.new_tiles:
		var found := false
		for x in range(-radius, radius + 1):
			for y in range(-radius + absi(x), radius - absi(x) + 1):
				for z in range(-radius + absi(x) + absi(y), radius - absi(x) - absi(y) + 1):
					if cell.x + x < LexifoldGrid.CELL_MIN or cell.x + x > LexifoldGrid.CELL_MAX or \
							cell.y + y < LexifoldGrid.CELL_MIN or cell.y + y > LexifoldGrid.CELL_MAX or \
							cell.z + z < LexifoldGrid.CELL_MIN or cell.z + z > LexifoldGrid.CELL_MAX:
						continue
					var neighbor := cell + Vector3i(x, y, z)
					if board.occupied(neighbor) and board.axis_count(neighbor) == 3:
						found = true
						break
				if found:
					break
			if found:
				break
		if found:
			count += 1
			if count >= cap:
				break
	return count


static func _score_milestones(state: LexifoldRunState, result: LexifoldMoveEvaluation,
		rules: LexifoldRulesContent) -> void:
	var board := state.board
	# Only new cells and their real face neighbors can gain an occupied axis.
	var affected: Dictionary[Vector3i, bool] = {}
	for cell in result.new_tiles:
		affected[cell] = true
		for neighbor in board.neighbors(cell):
			affected[neighbor] = true
	var ordered: Array[Vector3i] = affected.keys()
	ordered.sort_custom(LexifoldGrid.coordinate_less)
	for cell in ordered:
		var existing := board.tile_at(cell)
		var previous_axes := board.axis_count(cell) if existing != null else 0
		var new_axes := board.axis_count(cell, result.new_tiles)
		var tile: LexifoldTile = result.new_tiles.get(cell, existing)
		var mask := tile.milestone_mask
		if previous_axes < 2 and new_axes >= 2 and not (mask & LexifoldTile.Milestone.JUNCTION):
			mask |= LexifoldTile.Milestone.JUNCTION
			_add(result, _milestone_event(state, rules, tile, cell, &"junction"))
		if previous_axes < 3 and new_axes == 3 and not (mask & LexifoldTile.Milestone.NEXUS):
			mask |= LexifoldTile.Milestone.NEXUS
			_add(result, _milestone_event(state, rules, tile, cell, &"nexus"))
		if mask != tile.milestone_mask:
			result.milestone_masks[cell] = mask


static func _milestone_event(state: LexifoldRunState, rules: LexifoldRulesContent, tile: LexifoldTile,
		cell: Vector3i, kind: StringName) -> Dictionary:
	var points := rules.number(String(kind))
	var labels: PackedStringArray = []
	var deltas := {}
	if state.roguelike:
		if "architect" in state.boons:
			deltas.architect = points * (rules.effect("architect_factor") - 1)
			points += deltas.architect
			labels.append("Architect ×%d" % rules.effect("architect_factor"))
		if tile.enchantment_id == &"catalyst":
			deltas.catalyst = points * (rules.effect("catalyst_factor") - 1)
			points += deltas.catalyst
			labels.append("Catalyst ×%d" % rules.effect("catalyst_factor"))
	return {"kind": kind, "points": points, "cell": cell, "sources": labels, "source_deltas": deltas}


static func _add(result: LexifoldMoveEvaluation, event: Dictionary) -> void:
	result.score_events.append(event)
	result.total = Score.add(result.total, event.points)
