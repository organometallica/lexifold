class_name LexifoldAscensionEffects
extends RefCounted

const Score := preload("res://scripts/core/score_number.gd")
const VOWELS := "AEIOU"
const RARE := "JQXZ"
const FACTOR_SCALE := 10000


static func tile_score(state: LexifoldRunState, result: LexifoldMoveEvaluation, rules: LexifoldRulesContent,
		word: LexifoldWordRun, cell: Vector3i, tile: LexifoldTile, initial: int) -> int:
	var value := initial
	var fresh := result.new_tiles.has(cell)
	var turn_in_stage := state.turn.index - rules.stage_start_turn(state.stage_index)
	var delta := 0
	match tile.enchantment_id:
		&"prism":
			var count := 0
			for position in word.cells():
				count += int(result.new_tiles.has(position))
			delta = 5 if count >= 3 else 0
		&"fulcrum": delta = 6 if not fresh and state.board.axis_count(cell) >= 2 else 0
		&"keystone": delta = 4 if not fresh and word == result.primary else 0
		&"lucent": delta = 5 if turn_in_stage == 0 else 0
	if delta > 0:
		_tile_receipt(result, word, cell, String(tile.enchantment_id), delta)
		value += delta
	for id in state.boons:
		var rule: Dictionary = rules.ascension.boons.get(id, {})
		if rule.get("mode") != "tile":
			continue
		var letters := "A" if rule.metric == "face_a" else "TE"
		if tile.letter in letters:
			delta = rules.boon_value(id, state.boon_level(id))
			_tile_receipt(result, word, cell, id, delta)
			value += delta
	var total := value
	if tile.enchantment_id == &"afterglow" and word != result.primary:
		_tile_receipt(result, word, cell, "afterglow", value)
		total += value
	for id in state.boons:
		var rule: Dictionary = rules.ascension.boons.get(id, {})
		if rule.get("mode") != "repeat" or not _repeat_matches(rule.metric, state, result, word, cell, tile):
			continue
		delta = value * rules.boon_value(id, state.boon_level(id))
		_tile_receipt(result, word, cell, id, delta)
		total += delta
	return total


static func _repeat_matches(metric: String, state: LexifoldRunState, result: LexifoldMoveEvaluation,
		word: LexifoldWordRun, cell: Vector3i, tile: LexifoldTile) -> bool:
	var fresh := result.new_tiles.has(cell)
	match metric:
		"new_one_point": return fresh and tile.printed_value == 1
		"rare_tile": return tile.letter in RARE
		"first_three":
			return fresh and int(state.boon_state.get("supercharger", {}).get("uses", 0)) < 3
		"first_new", "premium_first":
			for position in word.cells():
				var other := _tile(state, result, position)
				if (metric == "first_new" and result.new_tiles.has(position)) or \
						(metric == "premium_first" and other.printed_value >= 5):
					return position == cell
	return false


static func _tile_receipt(result: LexifoldMoveEvaluation, word: LexifoldWordRun, cell: Vector3i,
		id: String, delta: int) -> void:
	result.score_events.append({"kind": &"effect_detail", "label": id.replace("_", " ").capitalize(),
		"source": id, "points": 0, "phase_delta": delta, "axis": word.axis, "cells": word.cells(), "cell": cell})


static func placement(state: LexifoldRunState, result: LexifoldMoveEvaluation, rules: LexifoldRulesContent) -> void:
	var additions: Array[Dictionary] = []
	var multipliers: Array[Dictionary] = []
	var context := PlacementMeasures.new(state, result, rules)
	var owned := state.boons.duplicate()
	owned.sort()
	for id in owned:
		var definition: Dictionary = rules.ascension.boons.get(id, {})
		if definition.is_empty() or definition.mode in ["tile", "repeat", "copy", "harden", "lifecycle"]:
			continue
		_plan(id, id, definition, state, result, rules, context, additions, multipliers)
	if "echo_chamber" in owned:
		for target in state.boons:
			var definition: Dictionary = rules.ascension.boons.get(target, {})
			if rules.eligible_copy(target):
				_plan("echo_chamber", target, definition, state, result, rules, context, additions, multipliers)
				break
	var mirrored := String(state.boon_state.get("mirror", {}).get("target", ""))
	if "mirror" in owned and mirrored in owned and rules.eligible_copy(mirrored):
		_plan("mirror", mirrored, rules.ascension.boons[mirrored], state, result, rules, context, additions, multipliers)
	for event in additions:
		_append(result, event, event.amount)
	for event in multipliers:
		var points: Variant = Score.divide(Score.multiply(result.total, event.amount), event.scale)
		_append(result, event, points)
	if "work_hardening" in owned:
		var amount := rules.boon_value("work_hardening", state.boon_level("work_hardening"))
		for word in result.changed_runs:
			for cell in word.cells():
				if not result.new_tiles.has(cell) and not result.hardened_cells.has(cell):
					result.hardened_cells[cell] = _tile(state, result, cell).hardening + amount
	if "supercharger" in owned:
		var uses := int(state.boon_state.get("supercharger", {}).get("uses", 0))
		if uses < 3:
			result.boon_updates.supercharger = {"uses": uses + 1}


static func _plan(source: String, target: String, definition: Dictionary, state: LexifoldRunState,
		result: LexifoldMoveEvaluation, rules: LexifoldRulesContent, context: PlacementMeasures,
		additions: Array[Dictionary], multipliers: Array[Dictionary]) -> void:
	var level := state.boon_level(target)
	var strength := rules.boon_value(target, level)
	var record: Dictionary = state.boon_state.get(target, {})
	var copy := source != target
	var units: Variant = context.measure(definition.metric, record)
	var amount: Variant = 0
	var scale := 0
	match definition.mode:
		"flat", "wide_flat", "fallback":
			amount = Score.multiply(units, strength)
		"percent":
			amount = Score.multiply(units, strength)
			scale = 100
		"growing_flat":
			amount = record.get("points", 0)
			if Score.compare(units, 0) > 0:
				result.boon_updates[target] = {"points": Score.add(amount, Score.multiply(units, strength))}
		"sacrifice":
			amount = Score.subtract(record.get("factor", FACTOR_SCALE), FACTOR_SCALE)
			scale = FACTOR_SCALE
		"growing_factor":
			var factor: Variant = record.get("factor", FACTOR_SCALE)
			amount = Score.subtract(factor, FACTOR_SCALE)
			scale = FACTOR_SCALE
			if Score.compare(units, 0) > 0:
				result.boon_updates[target] = {"factor": Score.divide(Score.multiply(factor, 100 + strength), 100),
					"last_stage": state.stage_index}
		"decaying_flat":
			var uses := int(record.get("uses", 0))
			amount = maxi(0, strength - 2 * uses)
			if amount > 0:
				result.boon_updates[target] = {"uses": uses + 1}
		"stage_decay":
			amount = maxi(0, strength - 10 * (state.stage_index - int(record.get("stage", state.stage_index))))
	if Score.compare(amount, 0) <= 0:
		return
	var label := target.replace("_", " ").capitalize()
	if copy:
		label = source.replace("_", " ").capitalize() + " → " + label
	var event := {"source": source, "copied": target if copy else "", "label": label,
		"amount": amount, "scale": scale, "level": level}
	if scale > 0:
		multipliers.append(event)
	else:
		additions.append(event)


static func _append(result: LexifoldMoveEvaluation, event: Dictionary, points: Variant) -> void:
	result.score_events.append({"kind": &"modifier", "source": event.source,
		"label": event.label, "points": points, "level": event.level, "copied": event.copied,
		"numerator": event.amount, "scale": event.scale})
	result.total = Score.add(result.total, points)


static func _tile(state: LexifoldRunState, result: LexifoldMoveEvaluation, cell: Vector3i) -> LexifoldTile:
	return result.new_tiles.get(cell, state.board.tile_at(cell))


class PlacementMeasures:
	var state: LexifoldRunState
	var result: LexifoldMoveEvaluation
	var rules: LexifoldRulesContent
	var primary_cells: Array[Vector3i]
	var primary_values: Array[int] = []
	var held: Array[LexifoldTile] = []
	var primary_counts: Dictionary = {}
	var new_counts: Dictionary = {}
	var new_classes: Dictionary = {}
	var used_cells: Dictionary[Vector3i, bool] = {}

	func _init(run: LexifoldRunState, evaluation: LexifoldMoveEvaluation, content: LexifoldRulesContent) -> void:
		state = run
		result = evaluation
		rules = content
		primary_cells = result.primary.cells()
		var canonical := ""
		for cell in primary_cells:
			var tile := LexifoldAscensionEffects._tile(state, result, cell)
			primary_values.append(tile.printed_value)
			canonical += tile.letter
		if canonical != result.primary.spelling:
			primary_values.reverse()
		for letter in result.primary.spelling:
			primary_counts[letter] = primary_counts.get(letter, 0) + 1
		var reserved: Dictionary[int, bool] = {}
		for tile: LexifoldTile in result.new_tiles.values():
			new_counts[tile.letter] = new_counts.get(tile.letter, 0) + 1
			new_classes[tile.printed_value] = new_classes.get(tile.printed_value, 0) + 1
			reserved[tile.instance_id] = true
		for tile in state.rack.tiles:
			if not reserved.has(tile.instance_id):
				held.append(tile)

	func measure(metric: String, record: Dictionary) -> Variant:
		match metric:
			"placement": return 1
			"new_vowels": return _letters(VOWELS)
			"new_consonants": return result.new_tiles.size() - _letters(VOWELS)
			"new_rare": return _letters(RARE)
			"new_even": return _letters("BDFHJLNPRTVXZ")
			"new_odd": return _letters("ACEGIKMOQSUWY")
			"fibonacci_faces": return _letters("ABCEHMU")
			"new_one_point": return new_classes.get(1, 0)
			"repeated_faces": return _at_least(primary_counts, 2)
			"triple_faces": return _at_least(primary_counts, 3)
			"two_repeats": return int(_at_least(primary_counts, 2) >= 2)
			"new_triple_faces": return _at_least(new_counts, 3)
			"alphabet_neighbors":
				var pairs := 0
				var spelling := result.primary.spelling
				for i in range(1, spelling.length()):
					pairs += int(absi(spelling.unicode_at(i) - spelling.unicode_at(i - 1)) == 1)
				return pairs
			"value_pairs":
				var pairs := 0
				for count: int in new_classes.values():
					@warning_ignore("integer_division")
					pairs += count * (count - 1) / 2
				return pairs
			"rising_values":
				for i in range(1, primary_values.size()):
					if primary_values[i] <= primary_values[i - 1]:
						return 0
				return 1
			"uniform_values": return int(result.new_tiles.size() > 1 and new_classes.size() == 1)
			"rack_empty": return maxi(0, rules.rack_capacity(state) - held.size())
			"exchange_available": return int(not state.exchange_used)
			"exchange_used": return int(state.exchange_used)
			"after_exchange": return int(state.exchange_used and record.get("last_stage", -1) != state.stage_index)
			"never_exchanged": return int(state.ascension_exchanges == record.get("exchanges", 0))
			"sixth_placement": return int((state.ascension_placements + 1) % 6 == 0)
			"owned_boons": return state.boons.size()
			"rack_lowest":
				if held.is_empty():
					return 0
				var lowest := held[0].printed_value
				for tile in held:
					lowest = mini(lowest, tile.printed_value)
				return lowest
			"rack_consonants":
				for tile in held:
					if tile.is_blank or tile.letter in VOWELS:
						return 0
				return int(not held.is_empty())
			"long_word": return int(primary_cells.size() >= 6)
			"length_four": return int(primary_cells.size() == 4)
			"stage_repeated_length": return int(state.previous_stage == state.stage_index and state.previous_length == primary_cells.size())
			"blessing_this_turn": return int(not state.used_blessings.is_empty())
			"last_turn": return int(state.turn.index + 1 == rules.stage_start_turn(state.stage_index) + rules.stage_allowance(state.stage_index))
			"bag_tens": return Score.divide(state.bag.remaining_recipes.size(), 10)
			"generated_tens": return Score.divide(state.generated_recipes, 10)
			"paid_rerolls": return maxi(0, state.paid_rerolls - int(record.get("rerolls", 0)))
			"xp_reserve": return int(Score.compare(Score.subtract(state.economy.get("earned", 0), state.economy.get("spent", 0)), 50) >= 0)
			"xp_tens": return Score.divide(Score.subtract(state.economy.get("earned", 0), state.economy.get("spent", 0)), 10)
			"multiple_junctions":
				var count := 0
				for event in result.score_events:
					count += int(event.kind == &"junction")
				return int(count >= 2)
			"new_endpoint_consonants":
				var count := 0
				for cell in [primary_cells.front(), primary_cells.back()]:
					if result.new_tiles.has(cell) and not result.new_tiles[cell].letter in VOWELS:
						count += 1
				return count
			"value_classes":
				var distinct := {}
				for value in primary_values:
					distinct[value] = true
				return distinct.size()
			"two_secondary": return int(result.changed_runs.size() == 3)
			"four_words": return int(result.changed_runs.size() >= 4)
			"three_axes":
				var mask := 0
				for word in result.changed_runs:
					mask |= 1 << word.axis
				return int(mask == 7)
			"mixed_primary":
				var enchanted := 0
				for cell in primary_cells:
					enchanted += int(not LexifoldAscensionEffects._tile(state, result, cell).enchantment_id.is_empty())
				return int(enchanted > 0 and enchanted < primary_cells.size())
			"new_slice":
				var fixed: int = LexifoldGrid.SLICE_NORMALS[state.turn.active_plane()]
				var slice: int = primary_cells[0][fixed]
				return int(state.board.cells_in_slice(state.turn.active_plane(), slice).size() == 1)
			"within_bounds":
				if state.board.size() == 0:
					return 0
				var bounds := state.board.bounds()
				for cell in result.new_tiles:
					for axis in 3:
						if cell[axis] < bounds[0][axis] or cell[axis] > bounds[1][axis]:
							return 0
				return result.new_tiles.size()
			"premium_contacts", "outside_contacts": return _contacts(metric)
			"palindrome_intersection":
				var seen := {}
				for word in result.changed_runs:
					if word.spelling != word.spelling.reverse():
						continue
					for cell in word.cells():
						if seen.has(cell):
							return 1
						seen[cell] = true
				return 0
		return 0

	func _contacts(metric: String) -> int:
		var nearby: Dictionary[Vector3i, bool] = {}
		if metric == "outside_contacts" and used_cells.is_empty():
			for word in result.changed_runs:
				for cell in word.cells():
					used_cells[cell] = true
		var count := 0
		for cell in result.new_tiles:
			for neighbor in state.board.neighbors(cell):
				if metric == "premium_contacts":
					if state.board.tile_at(neighbor).printed_value >= 5:
						count += 1
						break
				elif not used_cells.has(neighbor):
					nearby[neighbor] = true
		return count if metric == "premium_contacts" else nearby.size()

	func _letters(faces: String) -> int:
		var count := 0
		for face in faces:
			count += int(new_counts.get(face, 0))
		return count

	func _at_least(counts: Dictionary, minimum: int) -> int:
		var count := 0
		for amount: int in counts.values():
			count += int(amount >= minimum)
		return count
