extends SceneTree

const Score := preload("res://scripts/core/score_number.gd")
const Mode := LexifoldRunState.Mode
const Phase := LexifoldRunState.Phase
const Solver := preload("res://scripts/core/placement_solver.gd")
const STRATEGIES := ["random", "greedy", "architect", "lexicographer", "frontier", "resource", "combo"]
const DIFFICULTIES := ["easy", "normal", "hard"]

var _rules: LexifoldRulesContent
var _lexicon: LexifoldLexicon
var _revised := false
var _horizon := 15
var _xp_enabled := false
var _shop_priority: Array[String] = []
var _prefer_upgrades := false
var _starting_boons: Array[String] = []


func _initialize() -> void:
	_rules = LexifoldRulesContent.load_bundled()
	_lexicon = LexifoldLexicon.load_bundled()
	var options := {}
	for token in OS.get_cmdline_user_args():
		var key := token.get_slice("=", 0).trim_prefix("--")
		options[key] = token.get_slice("=", 1) if "=" in token else true
	_revised = options.has("revised")
	_xp_enabled = _revised or options.has("xp")
	if options.has("shop"):
		_shop_priority.assign(String(options.shop).split(",", false))
	var format: String = options.get("format", "classic")
	if format == "infinite":
		_revised = true
		_xp_enabled = true
	_horizon = clampi(int(options.get("horizon", "15")), 1, 1000)
	_rules = _rules.formatted(format, String(options.get("curve", "")))
	if _rules == null:
		printerr("Unknown run format")
		quit(1)
		return
	if options.has("probe"):
		var fixtures := LexifoldBoardFixtures.load_specs()
		var index := int(options.probe)
		if index < 0 or index >= fixtures.size():
			printerr("Unknown fixture index")
			quit(1)
			return
		_probe(fixtures[index], int(options.get("seed", "68")),
			int(options.get("budget", "75000")), int(options.get("limit", "8")))
		quit()
		return
	if options.has("bench"):
		_benchmark()
		quit()
		return
	var strategy: String = options.get("strategy", "greedy")
	var chosen: String = options.get("difficulty", "normal")
	var count := int(options.get("count", "4"))
	var seed_start := int(options.get("seed", "10000"))
	var budget := int(options.get("budget", "10000"))
	var limit := int(options.get("limit", "16"))
	if count < 1 or budget < 1 or limit < 1 or (strategy != "all" and strategy not in STRATEGIES) or \
			(chosen != "all" and chosen not in DIFFICULTIES):
		printerr("Invalid simulation options")
		quit(1)
		return
	if options.has("growth"):
		var phases := String(options.growth).split(",", false)
		if not _rules.is_infinite() or chosen == "all" or phases.size() != _rules.infinite.stage_ends.size() + 1:
			printerr("A growth variant requires Infinite, one difficulty, and one percentage per phase")
			quit(1)
			return
		for phase in phases.size():
			if not phases[phase].is_valid_int() or int(phases[phase]) <= 100 or int(phases[phase]) > 1000:
				printerr("Growth percentages must be within 101–1000")
				quit(1)
				return
			_rules.infinite.growth_percent[DIFFICULTIES.find(chosen)][phase] = int(phases[phase])
	var strategies := STRATEGIES if strategy == "all" else [strategy]
	var difficulties := DIFFICULTIES if chosen == "all" else [chosen]
	if options.has("targets"):
		var targets: PackedStringArray = String(options.targets).split(",")
		if targets.size() != _rules.stages.size():
			printerr("Targets must contain one integer per stage")
			quit(1)
			return
		for index in targets.size():
			if not targets[index].is_valid_int() or int(targets[index]) < 1:
				printerr("Targets must be positive integers")
				quit(1)
				return
			_rules.stages[index].target = int(targets[index])
	if options.has("strengths"):
		var strengths: PackedStringArray = String(options.strengths).split(",")
		if strengths.size() != _rules.stages.size() or chosen == "all" or chosen == "hard":
			printerr("Strengths need one value per stage and Easy or Normal")
			quit(1)
			return
		for index in strengths.size():
			if not strengths[index].is_valid_int() or int(strengths[index]) < 0:
				printerr("Strengths must be nonnegative integers")
				quit(1)
				return
			_rules.draw_policy.strength[DIFFICULTIES.find(chosen)][index] = int(strengths[index])
	for key in ["boons", "blessings", "enchantments"]:
		if options.has(key):
			var allowed: PackedStringArray = String(options[key]).split(",", false)
			for id in _rules.roguelike[key].keys():
				if id not in allowed:
					_rules.roguelike[key].erase(id)
	if options.has("prefer-upgrades"):
		_prefer_upgrades = true
	if options.has("exclude-boons"):
		for id in String(options["exclude-boons"]).split(",", false):
			_rules.reward_exclusions.append(id)
	if options.has("starting-boons"):
		for id in String(options["starting-boons"]).split(",", false):
			if not _rules.roguelike.boons.has(id) or id in _starting_boons:
				printerr("Starting Boons must be distinct catalog IDs")
				quit(1)
				return
			_starting_boons.append(id)
	print(JSON.stringify({"kind": "settings", "xp_enabled": _xp_enabled, "revised": _revised, "shop_priority": _shop_priority, "format": format, "curve": _rules.progression_id, "prefer_upgrades": _prefer_upgrades, "starting_boons": _starting_boons, "reward_exclusions": _rules.reward_exclusions, "seed": seed_start, "count": count, "strategies": strategies,
		"difficulties": difficulties, "budget": budget, "use_powers": not options.has("no-powers"), "enchant_first": options.has("enchant-first"), "limit": limit, "stages": _rules.stages,
		"horizon": _horizon if _rules.is_infinite() else 0, "growth": _rules.infinite.get("growth_percent", []), "strengths": _rules.draw_policy.strength, "boons": _rules.roguelike.boons.keys(),
		"blessings": _rules.roguelike.blessings.keys(), "dictionary": _lexicon.hash,
		"rules": _rules.hash, "stage_hash": _rules.stage_hash, "draw_hash": _rules.draw_policy.hash,
		"effects": _rules.roguelike_hash, "word_modifier": _rules.word_bonus_hash}))
	for name in strategies:
		for difficulty in difficulties:
			for seed_value in range(seed_start, seed_start + count):
				print(JSON.stringify(_play(seed_value, DIFFICULTIES.find(difficulty), name, budget, limit,
					options.has("trace"), not options.has("no-powers"), options.has("enchant-first"))))
	quit()


func _play(seed_value: int, difficulty: int, strategy: String, budget: int,
		limit: int, trace: bool, use_powers: bool, enchant_first: bool) -> Dictionary:
	var started := Time.get_ticks_usec()
	var agent_rng := LexifoldStableRng.new(seed_value, 17)
	var run := LexifoldRunController.start(seed_value, _rules, _lexicon, Mode.STANDARD, difficulty, true, true, _xp_enabled, _revised)
	if not _starting_boons.is_empty():
		var seeded_state := run.read_state()
		seeded_state.boons = _starting_boons.duplicate()
		if "deep_reserves" in _starting_boons and not _rules.expansion.is_empty():
			seeded_state.insight_capacity += _rules.boon_value("deep_reserves", 1)
		run = LexifoldRunController.new(seeded_state, _rules, _lexicon)
	var searches := {"found": 0, "none": 0, "incomplete": 0, "bounded_found": 0, "us": 0, "nodes": 0}
	var action_trace: Array[Dictionary] = []
	var expansions := 0
	var horizon_reached := false
	while true:
		var state := run.read_state()
		match state.phase:
			Phase.STAGE_RESULT:
				if _rules.is_infinite() and state.stage_index + 1 >= _horizon and (state.stage_saved or Score.compare(state.stage_score, run.stage_target()) >= 0):
					horizon_reached = true
					break
				run.advance_stage_result(state.revision)
			Phase.REWARD:
				for item in _shop_priority:
					if run.buy_exchange_item(item, state.revision):
						state = run.read_state()
				if state.economy.get("reward_locked", false):
					run.start_next_stage(state.revision)
					continue
				var pick := _reward_index(state.pending_offers, strategy, enchant_first)
				var offer := state.pending_offers[pick]
				run.choose_reward(pick, offer.targets[0] if offer.kind == "enchantment" else 0, state.revision)
			Phase.PLAYING:
				if strategy == "combo":
					var targets := run.boon_targets("mirror")
					if not targets.is_empty() and state.boon_state.get("mirror", {}).get("target", "") != targets[0]:
						run.target_boon("mirror", targets[0], state.revision)
						state = run.read_state()
				var mode := Solver.Mode.AGENT if strategy == "random" else Solver.Mode.HIGH_SCORE
				if strategy in ["architect", "lexicographer", "frontier"]:
					mode = Solver.Mode.AGENT
				var result := Solver.search(state, _rules, _lexicon, mode, budget, limit)
				searches.us += result.elapsed_us
				searches.nodes += result.nodes
				match result.status:
					Solver.Status.FOUND:
						searches.found += 1
						searches.bounded_found += int(not result.complete)
					Solver.Status.EXHAUSTIVE_NONE: searches.none += 1
					_: searches.incomplete += 1
				if result.moves.is_empty():
					if run.exchanges_left() > 0 and run.exchange(_replacement_ids(state), state.revision):
						continue
					if strategy in ["resource", "combo"] and use_powers and run.activate_blessing("renewal",
							state.revision, _replacement_ids(state)):
						continue
					run.pass_turn(state.revision)
					continue
				var move: Dictionary = _pick(result.moves, state, strategy, agent_rng)
				if strategy in ["resource", "combo"] and use_powers and Score.compare(move.evaluation.total, 18) >= 0 and \
						Score.compare(state.stage_score, run.stage_target()) < 0 and state.insight >= run.blessing_cost("amplification"):
					run.activate_blessing("amplification", state.revision)
					state = run.read_state()
				var award := run.confirm(move.draft, state.revision)
				if not award.valid():
					push_error("Solver/commit disagreement")
					break
				var bounds := state.board.bounds()
				for cell in award.new_tiles:
					if bounds.is_empty() or cell != cell.clamp(bounds[0], bounds[1]):
						expansions += 1
				if trace:
					var tiles: Array[Dictionary] = []
					for tile in move.draft.placements:
						tiles.append({"cell": [tile.cell.x, tile.cell.y, tile.cell.z], "id": tile.tile_id, "blank": tile.blank_letter})
					action_trace.append({"turn": state.turn.index, "axis": int(move.draft.axis), "tiles": tiles, "points": award.total})
			_: break
	var final := run.read_state()
	var result := _summary(final)
	result.xp = final.economy
	result.purchases = {}
	for event in final.diagnostics:
		if event.action == &"shop_purchase":
			var item: String = event.detail.item
			result.purchases[item] = int(result.purchases.get(item, 0)) + 1
	var dims := Vector3i.ZERO
	var bounds := final.board.bounds()
	if not bounds.is_empty():
		dims = bounds[1] - bounds[0] + Vector3i.ONE
	var volume := dims.x * dims.y * dims.z
	var branching := 0
	var ends := 0
	var longest_line := 0
	for cell in final.board.sorted_cells():
		var contacts := final.board.neighbors(cell).size()
		branching += int(contacts >= 3)
		ends += int(contacts == 1)
		for axis in 3:
			longest_line = maxi(longest_line, final.board.run_at(cell, axis).spelling.length())
	result.merge({"kind": "run", "format": _rules.run_format, "horizon_reached": horizon_reached,
		"outcome": "HORIZON" if horizon_reached else Phase.keys()[final.phase], "dimensions": [dims.x, dims.y, dims.z],
		"volume": volume, "density": float(final.board.size()) / maxi(1, volume), "branch_points": branching,
		"branch_ends": ends, "longest_line": longest_line, "expansion_tiles": expansions,
		"checkpoint_bytes": run.save_bytes().size(), "seed": seed_value, "difficulty": DIFFICULTIES[difficulty], "strategy": strategy,
		"score": final.total_score, "turns": final.turn.index, "stage": final.stage_index + 1, "cubes": final.board.size(),
		"search": searches, "runtime_us": Time.get_ticks_usec() - started,
		"scaling_state": final.boon_state, "rerolls": final.paid_rerolls,
		"defeat_reason": "stage_target" if final.phase == Phase.LOST else "",
		"replay_sha256": Marshalls.raw_to_base64(run.save_bytes()).sha256_text()})
	if trace:
		result["placements"] = action_trace
		result["journal"] = final.diagnostics
	return result


func _summary(state: LexifoldRunState) -> Dictionary:
	var summary := {"exchanges": 0, "passes": 0, "scores": [], "stages": [], "boons": state.boons,
		"rewards": {}, "blessings": {}, "insight_in": 0, "insight_out": 0,
		"junctions": 0, "nexuses": 0, "rack_vowels": [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
		"rare_used": 0, "scientific_moves": 0, "effects": {}, "effect_points": {}, "effect_points_by_stage": {}, "reward_offers": {},
		"upgrades": {}, "words_by_length": {}, "letter_use": {}, "immaturity_bonus": 0}
	for turn in state.score_history:
		for event in turn.events:
			if event.kind == &"word":
				var length := str(event.word.length())
				summary.words_by_length[length] = summary.words_by_length.get(length, 0) + 1
	for event in state.diagnostics:
		var detail: Dictionary = event.detail
		match event.action:
			&"start", &"placement", &"exchange":
				var vowels := 0
				for face: String in event.rack:
					vowels += int(not face.is_empty() and face in "AEIOU")
				summary.rack_vowels[vowels] += 1
		match event.action:
			&"placement":
				summary.scores.append(detail.points)
				summary.scientific_moves += int(Score.compare(detail.points, 100000000) >= 0)
				summary.junctions += detail.junctions
				summary.nexuses += detail.nexuses
				for effect in detail.effects:
					var label: String = effect.label if not String(effect.label).is_empty() else String(effect.kind)
					summary.effects[label] = summary.effects.get(label, 0) + 1
					var delta: Variant = effect.points if effect.kind == &"shop_amplifier" else effect.phase_delta
					if Score.compare(delta, 0) != 0:
						summary.effect_points[label] = Score.add(summary.effect_points.get(label, 0), delta)
					var stage := str(event.stage + 1)
					if not summary.effect_points_by_stage.has(stage):
						summary.effect_points_by_stage[stage] = {}
					var stage_effects: Dictionary = summary.effect_points_by_stage[stage]
					stage_effects[label] = Score.add(stage_effects.get(label, 0), delta)
					for source in effect.source_deltas:
						stage_effects[source] = Score.add(stage_effects.get(source, 0), effect.source_deltas[source])
						summary.effect_points[source] = Score.add(summary.effect_points.get(source, 0), effect.source_deltas[source])
					summary.immaturity_bonus += effect.get("immaturity_bonus", 0)
			&"pass": summary.passes += 1
			&"exchange": summary.exchanges += 1
			&"stage_result": summary.stages.append({"stage": event.stage + 1, "score": event.stage_score,
				"target": detail.target, "qualified": detail.qualified, "mastery": detail.mastery})
			&"reward_offer":
				for offer in detail.choices:
					var code: String = offer.kind + ":" + offer.id
					summary.reward_offers[code] = summary.reward_offers.get(code, 0) + 1
			&"reward_chosen":
				summary.rewards[detail.id] = summary.rewards.get(detail.id, 0) + 1
				if detail.kind == "upgrade":
					summary.upgrades[detail.id] = summary.upgrades.get(detail.id, 0) + 1
			&"blessing": summary.blessings[detail.id] = summary.blessings.get(detail.id, 0) + 1
			&"insight":
				summary.insight_in += maxi(0, detail.amount)
				summary.insight_out += maxi(0, -detail.amount)
	for cell in state.board.sorted_cells():
		var tile := state.board.tile_at(cell)
		summary.rare_used += int(not tile.is_blank and tile.letter in "JQXZ")
		summary.letter_use[tile.letter] = summary.letter_use.get(tile.letter, 0) + 1
	return summary


func _replacement_ids(state: LexifoldRunState) -> Array[int]:
	var ids: Array[int] = []
	for tile in state.rack.tiles:
		if not tile.is_blank and tile.enchantment_id.is_empty() and tile.letter not in "AEIOU":
			ids.append(tile.instance_id)
			if ids.size() == 3:
				break
	if ids.is_empty():
		ids.append(state.rack.tiles[0].instance_id)
	return ids


func _reward_index(offers: Array[Dictionary], strategy: String, enchant_first: bool) -> int:
	if enchant_first:
		for index in offers.size():
			if offers[index].kind == "enchantment":
				return index
	if _prefer_upgrades:
		for index in offers.size():
			if offers[index].kind == "upgrade":
				return index
	var wants: Array = {
		"architect": ["architect", "crossroads", "gravity_well", "compaction", "nexus_scholar"],
		"frontier": ["frontier", "high_rise"],
		"lexicographer": ["lexicographer", "vowel_harmony", "double_take", "palindrome"],
		"resource": ["providence", "frugal", "reserve_rack", "steward", "deep_reserves"]
	}.get(strategy, [])
	for desired in wants:
		for index in offers.size():
			if offers[index].id == desired:
				return index
	return 0


func _pick(moves: Array[Dictionary], state: LexifoldRunState, strategy: String,
		rng: LexifoldStableRng) -> Dictionary:
	if strategy == "random":
		return moves[rng.below(moves.size())]
	var best := moves[0]
	var best_rank: Variant = 0
	var bounds := state.board.bounds()
	for move in moves:
		var evaluation: LexifoldMoveEvaluation = move.evaluation
		var rank: Variant = evaluation.total
		match strategy:
			"architect":
				for event in evaluation.score_events:
					rank = Score.add(rank, 30 if event.kind == &"nexus" else (12 if event.kind == &"junction" else 0))
				for cell in evaluation.new_tiles:
					rank = Score.add(rank, 6 - state.board.neighbors(cell, evaluation.new_tiles).size())
			"lexicographer":
				rank = Score.add(rank, 5 * evaluation.primary.cells().size() + 2 * evaluation.new_tiles.size())
			"frontier":
				for cell in evaluation.new_tiles:
					if bounds.is_empty() or cell != cell.clamp(bounds[0], bounds[1]):
						rank = Score.add(rank, 8)
		if Score.compare(rank, best_rank) > 0:
			best_rank = rank
			best = move
	return best


func _benchmark() -> void:
	var run := LexifoldRunController.start(68, _rules, _lexicon, Mode.STANDARD, LexifoldRunState.Difficulty.NORMAL)
	var states := [{"name": "opening", "state": run.read_state()}]
	var fixtures := LexifoldBoardFixtures.load_specs()
	for index in [0, 5, 2, 3]:
		states.append({"name": fixtures[index].label,
			"state": LexifoldBoardFixtures.start(fixtures[index], 68, _rules, _lexicon).read_state()})
	var large := {"label": "Dense 336-cube stress", "words": [], "volume": [8, 7, 6], "recipe": "CAT", "rack": "AETRSL?"}
	states.append({"name": large.label, "state": LexifoldBoardFixtures.start(large, 68, _rules, _lexicon).read_state()})
	for fixture in states:
		var samples: Array[int] = []
		var result: Dictionary
		for repeat in 9:
			result = Solver.search(fixture.state, _rules, _lexicon, Solver.Mode.ANY, 75000, 1)
			samples.append(result.elapsed_us)
		samples.sort()
		print(JSON.stringify({"fixture": fixture.name, "cubes": fixture.state.board.size(), "budget": 75000,
			"nodes": result.nodes, "status": Solver.Status.keys()[result.status],
			"median_us": samples[4], "maximum_us": samples[8],
			"process_static_peak_bytes": OS.get_static_memory_peak_usage()}))


func _probe(fixture: Dictionary, seed_value: int, budget: int, limit: int) -> void:
	var state := LexifoldBoardFixtures.start(fixture, seed_value, _rules, _lexicon).read_state()
	var result := Solver.search(state, _rules, _lexicon, Solver.Mode.EXHAUSTIVE, budget, limit)
	print(JSON.stringify({"fixture": fixture.label, "status": Solver.Status.keys()[result.status],
		"complete": result.complete, "count": result.count, "validated": result.validated,
		"nodes": result.nodes, "elapsed_us": result.elapsed_us}))
	for move in result.moves:
		var placements: Array[Dictionary] = []
		for tile in move.draft.placements:
			placements.append({"coordinate": [tile.cell.x, tile.cell.y, tile.cell.z],
				"id": tile.tile_id, "blank": tile.blank_letter})
		print(JSON.stringify({"word": move.evaluation.primary.spelling, "axis": move.draft.axis,
			"slice": move.draft.slice, "score": move.evaluation.total,
			"tiles": placements, "score_events": move.evaluation.score_events}))
