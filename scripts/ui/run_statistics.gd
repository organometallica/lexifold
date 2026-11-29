extends RefCounted


static func build(state: LexifoldRunState, stage := -1) -> Dictionary:
	var result := {"ms": 0, "timed": 0, "placement_ms": 0, "fastest": -1,
		"slowest": 0, "primary": 0, "secondary": 0, "longest": "", "cells": 0,
		"junctions": 0, "nexuses": 0, "best": 0, "largest_factor": 0, "turns": 0, "cubes": 0, "crowns": [], "blessings": 0, "purchases": 0, "boon_moves": {}, "monogram": {}}
	var stage_by_turn := {}
	for event in state.diagnostics:
		if event.action in [&"placement", &"pass"]:
			stage_by_turn[event.turn] = event.stage
		if stage < 0 or event.stage == stage:
			if event.action == &"blessing":
				result.blessings += 1
			elif event.action == &"shop_purchase":
				result.purchases += 1
			elif event.action == &"placement":
				result.cubes += int(event.detail.get("cubes", 0))
				var triggered := {}
				for effect in event.detail.get("effects", []):
					for source in effect.get("sources", []):
						var id := String(source).to_lower().replace(" ", "_")
						if id in state.boons:
							triggered[id] = true
				for id in triggered:
					result.boon_moves[id] = int(result.boon_moves.get(id, 0)) + 1
		if event.action == &"stage_result" and event.detail.qualified:
			result.crowns.append(["", "Bronze", "Silver", "Gold"][event.detail.mastery])
	for row in state.timing:
		if stage >= 0 and row.stage != stage:
			continue
		result.ms += row.ms
		result.timed += 1
		if row.placement:
			result.placement_ms += row.ms
			result.fastest = row.ms if result.fastest < 0 else mini(result.fastest, row.ms)
			result.slowest = maxi(result.slowest, row.ms)
	var placements := 0
	for turn in state.score_history:
		if stage >= 0 and stage_by_turn.get(turn.turn, -1) != stage:
			continue
		result.turns += 1
		if LexifoldScoreNumber.compare(turn.points, result.best) > 0:
			result.best = turn.points
		var multiplier: Variant = 10000
		var has_multiplier := false
		for event in turn.events:
			var scale := int(event.get("scale", 0))
			if scale > 0:
				has_multiplier = true
				multiplier = LexifoldScoreNumber.divide(LexifoldScoreNumber.multiply(multiplier,
					LexifoldScoreNumber.add(event.numerator, scale)), scale)
			if event.get("label") == "Monogram":
				var level: int = event.level
				if not result.monogram.has(level):
					result.monogram[level] = {"tiles": 0, "points": 0}
				result.monogram[level].tiles += event.units
				result.monogram[level].points += event.points
			match event.kind:
				&"junction": result.junctions += 1
				&"nexus": result.nexuses += 1
				&"word":
					if event.primary:
						result.primary += 1
					else:
						result.secondary += 1
					var word: String = event.word
					if word.length() > result.longest.length() or (word.length() == result.longest.length() and word < result.longest):
						result.longest = word
						result.cells = event.cells.size()
		if has_multiplier and LexifoldScoreNumber.compare(multiplier, result.largest_factor) > 0:
			result.largest_factor = multiplier
	for row in state.timing:
		if row.placement and (stage < 0 or row.stage == stage):
			placements += 1
	result.average = int(float(result.placement_ms) / placements) if placements else -1
	return result


static func duration(ms: int) -> String:
	if ms < 0:
		return "Unavailable"
	var seconds := int(ms / 1000.0)
	return "%d:%02d" % [int(seconds / 60.0), seconds % 60]


static func detail(stats: Dictionary) -> String:
	var longest := "—" if stats.longest.is_empty() else "%s (%d letters)" % [stats.longest, stats.longest.length()]
	var elapsed := duration(stats.ms) if stats.timed > 0 else "Unavailable"
	if stats.timed > 0 and stats.timed < stats.turns:
		elapsed += " (partial)"
	return "Active time %s  ·  Average placement %s\nLongest %s  ·  %d words scored\n%d Junctions  ·  %d Nexuses" % [
		elapsed, duration(stats.average), longest, stats.primary + stats.secondary, stats.junctions, stats.nexuses]
