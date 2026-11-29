class_name LexifoldRunController
extends RefCounted

const Score := preload("res://scripts/core/score_number.gd")
const Phase := LexifoldRunState.Phase
const Mode := LexifoldRunState.Mode
const Difficulty := LexifoldRunState.Difficulty
const Economy := preload("res://scripts/systems/xp_economy.gd")
const Error := LexifoldMoveEvaluation.ErrorCode

var _state: LexifoldRunState
var _rules: LexifoldRulesContent
var _lexicon: LexifoldLexicon
var _checkpoint_path := ""
var elapsed_turn_ms := -1
var checkpoint_error: int = OK


# Takes ownership of the supplied state. Use start() or resume() for ordinary runs.
func _init(state: LexifoldRunState, rules: LexifoldRulesContent, lexicon: LexifoldLexicon) -> void:
	_state = state
	_rules = rules
	_lexicon = lexicon


static func start(seed_value: int, rules: LexifoldRulesContent, lexicon: LexifoldLexicon,
		mode: LexifoldRunState.Mode = Mode.STANDARD,
		difficulty: LexifoldRunState.Difficulty = Difficulty.LEGACY, roguelike := true, solver_rules := true, xp_enabled := false, revised := false, run_id := "") -> LexifoldRunController:
	var state := LexifoldRunState.new(seed_value)
	state.mode = mode
	state.difficulty = difficulty if mode == Mode.STANDARD else Difficulty.LEGACY
	state.roguelike = roguelike and state.difficulty != Difficulty.LEGACY
	state.solver_rules = state.roguelike and solver_rules
	if xp_enabled and state.roguelike:
		state.economy = Economy.initial(revised, run_id)
	if state.roguelike:
		state.insight = int(rules.roguelike.start)
		state.insight_capacity = int(rules.roguelike.capacity)
	state.turn.scheduled_plane = rules.plane_for_turn(0)
	state.turn.override_plane = state.turn.scheduled_plane
	var controller := LexifoldRunController.new(state, rules, lexicon)
	if state.difficulty == Difficulty.LEGACY:
		for recipe in state.bag.opening_rack(rules, state.draw_rng):
			controller._append_tile(recipe)
	else:
		controller._replenish()
		controller._record(&"start", 1, {"seed": seed_value, "difficulty": int(difficulty), "stages": rules.stages.duplicate(true), "format": rules.run_format})
	return controller


static func resume(data: PackedByteArray, rules: LexifoldRulesContent,
		lexicon: LexifoldLexicon) -> LexifoldRunController:
	var state := LexifoldRunCodec.decode(data, rules, lexicon)
	return LexifoldRunController.new(state, rules, lexicon) if state != null else null


func content() -> LexifoldRulesContent:
	return _rules


func save_bytes() -> PackedByteArray:
	return LexifoldRunCodec.encode(_state, _rules, _lexicon)


func write_checkpoint(path: String) -> int:
	var data := save_bytes()
	if data.size() > LexifoldRunCodec.MAX_BYTES:
		return ERR_OUT_OF_MEMORY
	return _write_bytes(path, data)


static func _write_bytes(path: String, bytes: PackedByteArray) -> int:
	var temporary := "%s.%d-%d.tmp" % [path, OS.get_process_id(), Time.get_ticks_usec()]
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	var written := file.store_buffer(bytes)
	file.flush()
	var status := file.get_error()
	file.close()
	if not written or status != OK:
		DirAccess.remove_absolute(temporary)
		return status if status != OK else ERR_FILE_CANT_WRITE
	status = DirAccess.rename_absolute(temporary, path)
	if status != OK:
		DirAccess.remove_absolute(temporary)
	return status


static func read_checkpoint(path: String, rules: LexifoldRulesContent,
		lexicon: LexifoldLexicon) -> LexifoldRunController:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > LexifoldRunCodec.MAX_BYTES:
		return null
	return resume(file.get_buffer(file.get_length()), rules, lexicon)


# Attach after explicitly creating a new run or recovering an existing one.
# Each subsequent transaction retains the last valid primary as a backup.
func set_autosave(path: String, initialize: bool) -> bool:
	checkpoint_error = write_checkpoint(path) if initialize else OK
	if checkpoint_error != OK:
		return false
	_checkpoint_path = path
	return true


func _before_autosave() -> PackedByteArray:
	checkpoint_error = OK
	return save_bytes() if not _checkpoint_path.is_empty() else PackedByteArray()


func _publish(before: PackedByteArray) -> bool:
	if _checkpoint_path.is_empty():
		return true
	var primary := read_checkpoint(_checkpoint_path, _rules, _lexicon)
	if primary != null:
		checkpoint_error = primary.write_checkpoint(_checkpoint_path + ".backup")
	if checkpoint_error == OK:
		checkpoint_error = write_checkpoint(_checkpoint_path)
	if checkpoint_error != OK:
		_state = LexifoldRunCodec.decode(before, _rules, _lexicon)
		return false
	return true


func read_state() -> LexifoldRunState:
	return LexifoldRunCodec.restore(LexifoldRunCodec.snapshot(_state, _rules, _lexicon),
		_rules, _lexicon)


func preview(draft: LexifoldPlacementDraft) -> LexifoldMoveEvaluation:
	return LexifoldPlacementEvaluator.evaluate(_state, draft, _rules, _lexicon)


func confirm(draft: LexifoldPlacementDraft, expected_revision: int) -> LexifoldMoveEvaluation:
	if expected_revision != _state.revision:
		var stale := LexifoldMoveEvaluation.new(_state.revision)
		stale.reject(Error.STALE_REVISION)
		return stale
	var evaluation := preview(draft)
	if not evaluation.valid():
		return evaluation

	# The checkpoint publishes the completed transaction or the snapshot is restored.
	var before := _before_autosave()
	var first_draw := _state.next_tile_id
	var consumed: Dictionary[int, bool] = {}
	var cells: Array[Vector3i] = evaluation.new_tiles.keys()
	cells.sort_custom(LexifoldGrid.coordinate_less)
	for cell in cells:
		var tile := LexifoldTile.restore(evaluation.new_tiles[cell].snapshot())
		_state.board.add_tile(cell, tile)
		consumed[tile.instance_id] = true
	for cell in evaluation.milestone_masks:
		_state.board.tile_at(cell).milestone_mask = evaluation.milestone_masks[cell]
	for cell in evaluation.growth_cells:
		_state.board.tile_at(cell).growth_count = evaluation.growth_cells[cell]
	for cell in evaluation.hardened_cells:
		_state.board.tile_at(cell).hardening = evaluation.hardened_cells[cell]
	for id in evaluation.boon_updates:
		_state.boon_state[id] = evaluation.boon_updates[id]
	if _rules.is_infinite():
		_state.ascension_placements += 1
		_state.previous_stage = _state.stage_index
		_state.previous_length = evaluation.primary.cells().size()
	for event in evaluation.resource_events:
		if event.cause == "nexus_scholar":
			_state.nexus_insight_used = true
			_change_insight(event.cause, int(event.requested))
	for index in range(_state.rack.tiles.size() - 1, -1, -1):
		if consumed.has(_state.rack.tiles[index].instance_id):
			_state.rack.tiles.remove_at(index)
	if _rules.is_infinite():
		_apply_ascension_placement(evaluation)
	_replenish()
	_state.stage_score = LexifoldScoreNumber.add(_state.stage_score, evaluation.total)
	_state.total_score = LexifoldScoreNumber.add(_state.total_score, evaluation.total)
	_state.score_history.append({"turn": _state.turn.index, "points": evaluation.total,
		"events": evaluation.score_events.duplicate(true)})
	_state.turn.last_anchor = Vector3i.ZERO
	for cell in evaluation.primary.cells():
		if not evaluation.new_tiles.has(cell):
			_state.turn.last_anchor = cell
			break
	var junctions := 0
	var nexuses := 0
	for event in evaluation.score_events:
		junctions += int(event.kind == &"junction")
		nexuses += int(event.kind == &"nexus")
	_record(&"placement", first_draw, {"points": evaluation.total, "cubes": cells.size(), "junctions": junctions, "nexuses": nexuses, "mastery": evaluation.mastery, "effects": _effect_receipts(evaluation)})
	_record_elapsed(true)
	_finish_turn()
	if not _publish(before):
		var failed := LexifoldMoveEvaluation.new(_state.revision)
		failed.reject(Error.CHECKPOINT_FAILED)
		return failed
	return evaluation


func checkpoint_playable_elapsed(ms: int) -> void:
	if _checkpoint_path.is_empty() or _state.phase != Phase.PLAYING or ms <= _state.active_turn_ms:
		return
	var before := _before_autosave()
	_state.active_turn_ms = ms
	_publish(before)


func _record_elapsed(placement: bool) -> void:
	if elapsed_turn_ms >= 0 or _state.active_turn_ms > 0:
		var measured := maxi(_state.active_turn_ms, elapsed_turn_ms)
		_state.timing.append({"turn": _state.turn.index, "stage": _state.stage_index,
			"ms": measured, "placement": placement})
		elapsed_turn_ms = -1
		_state.active_turn_ms = 0


func pass_turn(expected_revision: int) -> bool:
	if not _can_act(expected_revision):
		return false
	var before := _before_autosave()
	_state.score_history.append({"turn": _state.turn.index, "points": 0, "events": []})
	_record(&"pass")
	_record_elapsed(false)
	_finish_turn()
	return _publish(before)


func exchanges_left() -> int:
	if not _rules.is_infinite():
		return int(not _state.exchange_used)
	return maxi(0, 1 + int("second_chance" in _state.boons) - _state.stage_exchanges)


func exchange(ids: Array[int], expected_revision: int) -> bool:
	if not _can_act(expected_revision) or exchanges_left() <= 0 or ids.is_empty() or \
			ids.size() > _state.rack.tiles.size():
		return false
	if not _valid_ids(ids):
		return false
	var before := _before_autosave()
	if _rules.is_infinite():
		if _state.stage_exchanges == 0 and "recycling_contract" in _state.boons:
			for id in ids:
				if _state.rack.tile_by_id(id).printed_value >= 5:
					_grant_xp("recycling_contract", _boon_value("recycling_contract"))
					break
		_state.stage_exchanges += 1
	_replace_tiles(ids, &"exchange")
	if (not _rules.is_infinite() or _state.stage_exchanges == 1) and _state.roguelike and "reserve_rack" in _state.boons and ids.size() >= _rules.effect("reserve_min"):
		_change_insight("reserve_rack", _rules.effect("reserve_gain"))
	_state.exchange_used = true
	_state.revelation.clear()
	_state.revision += 1
	return _publish(before)


func _valid_ids(ids: Array[int]) -> bool:
	var selected: Dictionary[int, bool] = {}
	for id in ids:
		if selected.has(id) or _state.rack.tile_by_id(id) == null:
			return false
		selected[id] = true
	return true


func _replace_tiles(ids: Array[int], action: StringName) -> void:
	if _rules.is_infinite():
		_state.ascension_exchanges += 1
	var first_draw := _state.next_tile_id
	var returned: Array[String] = []
	for tile in _state.rack.tiles:
		if tile.instance_id in ids:
			returned.append("" if tile.is_blank else tile.letter)
	for index in range(_state.rack.tiles.size() - 1, -1, -1):
		if _state.rack.tiles[index].instance_id in ids:
			_state.rack.tiles.remove_at(index)
	_replenish()
	_state.bag.remaining_recipes.append_array(returned)
	if _state.difficulty == Difficulty.LEGACY:
		_state.draw_rng.shuffle(_state.bag.remaining_recipes)
	_record(action, first_draw, {"returned": returned})


func blessing_cost(id: String) -> int:
	if not _state.roguelike or not _rules.roguelike.blessings.has(id) or (id == "revelation" and not _state.solver_rules):
		return 0
	var cost := int(_rules.roguelike.blessings[id][0])
	if Economy.revised(_state.economy) and id in ["revelation", "amplification"]:
		cost += int(_state.economy[id + "_uses"]) * int(Economy.config.revision_2.blessing_escalation)
	if id == "renewal" and "steward" in _state.boons:
		cost -= _rules.effect("steward_discount")
	if not _rules.expansion.is_empty() and not _state.stage_blessing_used and "providence" in _state.boons:
		cost -= _rules.boon_value("providence", _state.boon_level("providence"))
	return maxi(1, cost)


func blessing_status(id: String) -> String:
	var cost := blessing_cost(id)
	if cost == 0 or _state.phase != Phase.PLAYING:
		return "Unavailable"
	if id in _state.used_blessings:
		return "Already used this turn"
	if _state.insight_capacity < cost:
		return "Cost exceeds maximum Insight"
	if _state.insight < cost:
		return "Insufficient Insight"
	return ""


func activate_blessing(id: String, expected_revision: int, ids: Array[int] = [],
		letter := "", plane := -1, slice := 0) -> bool:
	if id == "revelation" or expected_revision != _state.revision or not blessing_status(id).is_empty():
		return false
	if id in ["freedom", "amplification"] and not ids.is_empty():
		return false
	match id:
		"renewal":
			if ids.is_empty() or ids.size() > _rules.effect("renewal_limit") or not _valid_ids(ids):
				return false
		"transmutation":
			if ids.size() != 1 or not _valid_ids(ids) or letter.length() != 1 or not letter in _state.bag.remaining_recipes:
				return false
			var tile := _state.rack.tile_by_id(ids[0])
			if tile.is_blank or not tile.enchantment_id.is_empty() or tile.letter == letter:
				return false
		"freedom":
			if plane < 0 or plane >= 3 or plane == _state.turn.scheduled_plane or slice not in _state.board.occupied_slices(plane):
				return false
	var before := _before_autosave()
	_change_insight(id, -blessing_cost(id))
	if id == "amplification" and Economy.revised(_state.economy):
		_state.economy.amplification_uses += 1
	_state.used_blessings.append(id)
	_state.stage_blessing_used = true
	_state.revelation.clear()
	match id:
		"renewal":
			_replace_tiles(ids, &"renewal_draw")
		"transmutation":
			var tile := _state.rack.tile_by_id(ids[0])
			var index := _state.rack.tiles.find(tile)
			var next := _state.next_tile_id
			_state.bag.remaining_recipes.erase(letter)
			_state.bag.remaining_recipes.append(tile.letter)
			_state.rack.tiles[index] = LexifoldTile.new(next, letter, _rules.letter_value(letter))
			_state.next_tile_id += 1
			_record(&"transmutation_swap", next, {"returned": tile.letter})
		"freedom":
			_state.turn.has_plane_override = true
			_state.turn.override_plane = plane
			_state.override_slice = slice
	_record(&"blessing", -1, {"id": id, "targets": ids.duplicate(), "plane": plane, "slice": slice})
	_state.revision += 1
	return _publish(before)


func reveal(draft: LexifoldPlacementDraft, expected_revision: int) -> bool:
	if expected_revision != _state.revision or not blessing_status("revelation").is_empty():
		return false
	var evaluation := preview(draft)
	if not evaluation.valid():
		return false
	var before := _before_autosave()
	_change_insight("revelation", -blessing_cost("revelation"))
	if Economy.revised(_state.economy):
		_state.economy.revelation_uses += 1
	_state.used_blessings.append("revelation")
	_state.stage_blessing_used = true
	_state.revelation = {"axis": int(draft.axis), "slice": draft.slice, "sign": evaluation.primary.reading_sign,
		"placements": []}
	for tile in draft.placements:
		_state.revelation.placements.append({"cell": tile.cell, "id": tile.tile_id, "blank": tile.blank_letter})
	_record(&"blessing", -1, {"id": "revelation"})
	_state.revision += 1
	return _publish(before)


func hint_draft() -> LexifoldPlacementDraft:
	if _state.revelation.is_empty():
		return null
	var draft := LexifoldPlacementDraft.new(_state.revelation.axis, _state.revelation.slice)
	draft.reading_sign = _state.revelation.sign
	for tile in _state.revelation.placements:
		draft.place(tile.cell, tile.id, tile.blank)
	return draft


func _change_insight(cause: String, amount: int) -> int:
	var before := _state.insight
	_state.insight = clampi(before + amount, 0, _state.insight_capacity)
	var delta := _state.insight - before
	_record(&"insight", -1, {"cause": cause, "amount": delta, "requested": amount, "balance": _state.insight})
	return delta


static func _effect_receipts(evaluation: LexifoldMoveEvaluation) -> Array[Dictionary]:
	var receipts: Array[Dictionary] = []
	for event in evaluation.score_events:
		if event.has("label") or not event.get("sources", []).is_empty() or event.get("internal_adjustment", 0) > 0:
			receipts.append({"kind": event.kind, "label": event.get("label", ""),
				"points": event.points, "sources": event.get("sources", [event.source] if event.has("source") else []),
				"immaturity_bonus": event.get("internal_adjustment", 0),
				"phase_delta": event.get("phase_delta", event.points if event.kind == &"modifier" else 0),
				"source_deltas": event.get("source_deltas", {}), "copied": event.get("copied", ""),
				"level": event.get("level", 1), "numerator": event.get("numerator", 0), "scale": event.get("scale", 0)})
	return receipts


func _seal_offers() -> void:
	if not _state.economy.is_empty():
		_seal_economy_offers()
		return
	if not _rules.expansion.is_empty():
		_seal_expanded_offers()
		return
	var boon_pool: Array = _rules.roguelike.boons.keys()
	boon_pool.sort()
	for id in _rules.reward_exclusions:
		boon_pool.erase(id)
	for id in _state.boons:
		boon_pool.erase(id)
	var targets: Array[int] = []
	for tile in _state.rack.tiles:
		if not tile.is_blank and tile.enchantment_id.is_empty():
			targets.append(tile.instance_id)
	var enchant_pool: Array = _rules.roguelike.enchantments.keys() if not targets.is_empty() else []
	enchant_pool.sort()
	for kind in ["boon", "boon", "enchantment"]:
		var actual: String = kind
		var pool := boon_pool if kind == "boon" else enchant_pool
		if pool.is_empty():
			actual = "enchantment" if kind == "boon" else "boon"
			pool = enchant_pool if kind == "boon" else boon_pool
		if not pool.is_empty():
			var id: String = pool.pop_at(_state.reward_rng.below(pool.size()))
			_state.pending_offers.append({"kind": actual, "id": id,
				"targets": targets.duplicate() if actual == "enchantment" else []})
	_record(&"reward_offer", -1, {"choices": _state.pending_offers.duplicate(true)})


func _seal_expanded_offers() -> void:
	var fresh: Array = _rules.roguelike.boons.keys()
	fresh.sort()
	for id in _rules.reward_exclusions:
		fresh.erase(id)
	var upgrades: Array[String] = []
	for id in _state.boons:
		fresh.erase(id)
		if _state.boon_level(id) < _rules.boon_level_cap(id):
			upgrades.append(id)
	upgrades.sort()
	var targets: Array[int] = []
	for tile in _state.rack.tiles:
		if not tile.is_blank and tile.enchantment_id.is_empty():
			targets.append(tile.instance_id)
	var enchantments: Array = _rules.roguelike.enchantments.keys() if not targets.is_empty() else []
	enchantments.sort()
	for preference in [["boon", "upgrade", "enchantment"], ["upgrade", "boon", "enchantment"],
			["enchantment", "boon", "upgrade"]]:
		for kind: String in preference:
			var pool: Array = fresh if kind == "boon" else (upgrades if kind == "upgrade" else enchantments)
			if pool.is_empty():
				continue
			var id: String = pool.pop_at(_state.reward_rng.below(pool.size())) if kind == "enchantment" else _draw_rarity(pool)
			_state.pending_offers.append({"kind": kind, "id": id,
				"rarity": _rules.boon_rarity(id) if kind != "enchantment" else "",
				"level": _state.boon_level(id) + 1 if kind == "upgrade" else 1,
				"targets": targets.duplicate() if kind == "enchantment" else []})
			break
	_record(&"reward_offer", -1, {"choices": _state.pending_offers.duplicate(true)})


func _draw_rarity(pool: Array) -> String:
	var groups := {}
	for id: String in pool:
		var rarity := _offer_rarity(id)
		if not groups.has(rarity):
			groups[rarity] = []
		groups[rarity].append(id)
	var order := ["common", "uncommon", "rare"]
	var weights: Dictionary = _rules.expansion.rarities if _state.economy.is_empty() else Economy.weights(_state.economy.award)
	var total := 0
	for rank in order:
		if groups.has(rank):
			total += int(weights[rank])
	var roll := _state.reward_rng.below(total)
	for rank in order:
		if not groups.has(rank):
			continue
		var weight := int(weights[rank])
		if roll < weight:
			var choices: Array = groups[rank]
			var id: String = choices[_state.reward_rng.below(choices.size())]
			pool.erase(id)
			return id
		roll -= weight
	return ""


func _offer_rarity(id: String) -> String:
	var rarity := "rare" if id == "monogram" else _rules.boon_rarity(id)
	return "common" if rarity.is_empty() else rarity


func _economy_candidates(category: String) -> Array:
	var pool: Array = []
	if category == "enchantment":
		for tile in _state.rack.tiles:
			if not tile.is_blank and tile.enchantment_id.is_empty():
				pool = _rules.roguelike.enchantments.keys()
				break
	else:
		var ids: Array = _rules.roguelike.boons.keys()
		if Economy.revised(_state.economy) and not _rules.expansion.is_empty():
			ids.append("monogram")
		for id in ids:
			if id in _rules.reward_exclusions or id in LexifoldRulesContent.ASCENSION_FALLBACKS.values() or _rules.boon_category(id) != category:
				continue
			if id not in _state.boons or _state.boon_level(id) < _rules.boon_level_cap(id):
				pool.append(id)
	for offer in _state.pending_offers:
		pool.erase(offer.id)
	if pool.is_empty() and _rules.is_infinite() and LexifoldRulesContent.ASCENSION_FALLBACKS.has(category):
		var fallback: String = LexifoldRulesContent.ASCENSION_FALLBACKS[category]
		if _rules.roguelike.boons.has(fallback) and _state.boon_level(fallback) < _rules.boon_level_cap(fallback) and not _state.pending_offers.any(func(offer: Dictionary) -> bool: return offer.id == fallback):
			pool.append(fallback)
	pool.sort()
	return pool


func _reward_pool_summary(category: String, pool: Array, preferred: String) -> Dictionary:
	var counts := {"common": 0, "uncommon": 0, "rare": 0}
	for id: String in pool:
		counts[_offer_rarity(id) if category != "enchantment" else "common"] += 1
	var weights := Economy.weights(_state.economy.award) if category != "enchantment" else {"common": 1}
	var effective := {}
	for rarity in counts:
		if counts[rarity] > 0:
			effective[rarity] = weights[rarity]
	return {"requested": preferred, "category": category, "eligible": pool.size(),
		"rarity_counts": counts, "weights": effective}


func _append_economy_offer(preferred: String, audit: Array = []) -> bool:
	var order := [preferred, "placement", "rack"]
	if preferred == "enchantment":
		order = ["enchantment", "placement", "rack"]
	for category: String in order:
		var pool := _economy_candidates(category)
		if pool.is_empty():
			continue
		audit.append(_reward_pool_summary(category, pool, preferred))
		var id: String = pool[_state.reward_rng.below(pool.size())] if category == "enchantment" else _draw_rarity(pool)
		var kind := "enchantment" if category == "enchantment" else ("upgrade" if id in _state.boons else "boon")
		var targets: Array[int] = []
		if kind == "enchantment":
			for tile in _state.rack.tiles:
				if not tile.is_blank and tile.enchantment_id.is_empty():
					targets.append(tile.instance_id)
		var offer := {"kind": kind, "category": category, "id": id,
			"rarity": "" if kind == "enchantment" else _offer_rarity(id), "targets": targets,
			"level": _state.boon_level(id) + 1 if kind == "upgrade" else 1}
		if id == "monogram":
			var consonants: String = Economy.config.revision_2.consonants
			offer.consonant = _state.economy.monogram if kind == "upgrade" else consonants[_state.reward_rng.below(consonants.length())]
		_state.pending_offers.append(offer)
		return true
	return false


func _seal_economy_offers(reason := "stage") -> void:
	_state.pending_offers.clear()
	var audit: Array = []
	for category in ["placement", "rack", "enchantment"]:
		_append_economy_offer(category, audit)
	for index in _state.economy.slots:
		_append_economy_offer("placement" if index % 2 == 0 else "rack", audit)
	_record(&"reward_offer", -1, {"reason": reason, "choices": _state.pending_offers.duplicate(true), "pools": audit})


func buy_exchange_item(item: String, expected_revision: int) -> bool:
	var economy := _state.economy
	if _state.phase != Phase.REWARD or _state.revision != expected_revision or economy.is_empty():
		return false
	var cost := Economy.price(economy, item)
	if cost < 0 or Score.compare(cost, Economy.balance(economy)) > 0:
		return false
	if item == "slots" and not economy.get("reward_locked", false) and _economy_candidates("placement").is_empty() and _economy_candidates("rack").is_empty():
		return false
	var before := _before_autosave()
	match item:
		"letter_pack", "blank_pack", "catalyst_pack":
			var recipe := ""
			if item == "letter_pack":
				recipe = economy.letter
			elif item == "catalyst_pack":
				recipe = LexifoldTileBag.CATALYST_PREFIX + economy.catalyst
			_add_recipes(recipe, int(Economy.config[item][1]))
			economy.sold.append(item)
		"slots":
			if not economy.get("reward_locked", false):
				var audit: Array = []
				_append_economy_offer("placement" if economy.slots % 2 == 0 else "rack", audit)
				_record(&"reward_offer", -1, {"reason": "added_slot",
					"choices": _state.pending_offers.duplicate(true), "pools": audit})
			economy.slots += 1
		"amplifier":
			economy.amplifier += 1
		"reservoir":
			economy.reservoir += 1
			_state.insight_capacity += 1
		"reroll":
			economy.rerolls += 1
			if _rules.is_infinite():
				_state.paid_rerolls += 1
			_seal_economy_offers("reroll")
	if Economy.revised(economy) and Economy.is_permanent(item):
		economy.upgrade_this_stage = item
	economy.spent = Score.add(economy.spent, cost)
	_record(&"shop_purchase", -1, {"item": item, "cost": cost})
	_state.revision += 1
	return _publish(before)


func choose_reward(index: int, tile_id: int, expected_revision: int) -> bool:
	if not _state.roguelike or _state.phase != Phase.REWARD or expected_revision != _state.revision or \
			index < 0 or index >= _state.pending_offers.size():
		return false
	var offer := _state.pending_offers[index]
	var tile := _state.rack.tile_by_id(tile_id)
	if offer.kind == "boon":
		if offer.id in _state.boons or tile_id != 0:
			return false
	elif offer.kind == "upgrade":
		var current := _state.boon_level(offer.id)
		if tile_id != 0 or current < 1 or current >= _rules.boon_level_cap(offer.id) or offer.level != current + 1:
			return false
	elif tile_id not in offer.targets or tile == null or tile.is_blank or not tile.enchantment_id.is_empty():
		return false
	var before := _before_autosave()
	if offer.kind == "boon":
		_state.boons.append(offer.id)
		if offer.id in ["burnout", "expansion_tank"]:
			_state.boon_state[offer.id] = {"stage": _state.stage_index}
		elif offer.id == "fragile_focus":
			_state.boon_state[offer.id] = {"exchanges": _state.ascension_exchanges}
		elif offer.id == "market_analyst":
			_state.boon_state[offer.id] = {"rerolls": _state.paid_rerolls}
		if offer.id == "monogram":
			_state.economy.monogram = offer.consonant
		if offer.id == "deep_reserves":
			_state.insight_capacity += _rules.boon_value(offer.id, 1)
			_record(&"capacity", -1, {"cause": offer.id, "capacity": _state.insight_capacity})
	elif offer.kind == "upgrade":
		_state.boon_levels[offer.id] = offer.level
	else:
		tile.enchantment_id = StringName(offer.id)
	_record(&"reward_chosen", -1, {"kind": offer.kind, "id": offer.id, "tile": tile_id, "level": offer.get("level", 1)} if not _rules.expansion.is_empty() else {"kind": offer.kind, "id": offer.id, "tile": tile_id})
	if Economy.revised(_state.economy):
		_state.economy.reward_locked = true
		_state.pending_offers.clear()
	else:
		_enter_next_stage()
	_state.revision += 1
	return _publish(before)


func start_next_stage(expected_revision: int) -> bool:
	if expected_revision != _state.revision or _state.phase != Phase.REWARD or not _state.economy.get("reward_locked", false):
		return false
	var before := _before_autosave()
	_enter_next_stage()
	_state.revision += 1
	return _publish(before)


func abandon(expected_revision: int) -> bool:
	if expected_revision != _state.revision or _state.difficulty == Difficulty.LEGACY or \
			_state.phase not in [Phase.PLAYING, Phase.STAGE_RESULT, Phase.REWARD] or \
			(_state.phase == Phase.REWARD and not _rules.is_infinite()):
		return false
	var before := _before_autosave()
	_state.phase = Phase.RETIRED if _rules.is_infinite() else Phase.ABANDONED
	_state.used_blessings.clear()
	_state.revelation.clear()
	_state.turn.has_plane_override = false
	_state.override_slice = 0
	_state.pending_offers.clear()
	_record(&"outcome", -1, {"phase": int(_state.phase)})
	_state.revision += 1
	return _publish(before)


func stage_target() -> Variant:
	if _state.mode != Mode.STANDARD:
		return 0
	if _state.difficulty != Difficulty.LEGACY:
		return _rules.stage_target(_state.stage_index, _state.difficulty)
	return int(_rules.values["stage_targets"][_state.stage_index])


func has_next_stage() -> bool:
	return _rules.is_infinite() or _state.stage_index + 1 < stage_count()


func stage_count() -> int:
	if _rules.is_infinite():
		return 0
	return _rules.stages.size() if _state.difficulty != Difficulty.LEGACY else _rules.values.stage_targets.size()


func stage_turn() -> int:
	if _state.difficulty == Difficulty.LEGACY:
		return _state.turn.index - _state.stage_index * _rules.number("turns_per_stage")
	return _state.turn.index - _rules.stage_start_turn(_state.stage_index)


func stage_allowance() -> int:
	return _rules.stage_allowance(_state.stage_index) if _state.difficulty != Difficulty.LEGACY else _rules.number("turns_per_stage")


func _record(action: StringName, first_draw := -1, detail: Dictionary = {}) -> void:
	if _state.difficulty == Difficulty.LEGACY:
		return
	var rack: Array[String] = []
	var draws: Array[Dictionary] = []
	for tile in _state.rack.tiles:
		rack.append(tile.letter)
		if first_draw > 0 and tile.instance_id >= first_draw:
			draws.append({"id": tile.instance_id, "face": tile.letter})
	if _rules.is_infinite() and action == &"blessing":
		var id: String = detail.get("id", "")
		if not id.is_empty() and id not in _state.stage_used_blessings:
			_state.stage_used_blessings.append(id)
	_state.diagnostics.append({"action": action, "turn": _state.turn.index,
		"stage": _state.stage_index, "stage_score": _state.stage_score, "rack": rack,
		"draws": draws, "bag_cycle": _state.bag.cycle, "detail": detail})


func advance_stage_result(expected_revision: int) -> bool:
	if expected_revision != _state.revision or _state.phase != Phase.STAGE_RESULT:
		return false
	var before := _before_autosave()
	var final_stage := not has_next_stage()
	if _state.mode == Mode.STANDARD and not _state.stage_saved and Score.compare(_state.stage_score, stage_target()) < 0:
		_state.phase = Phase.LOST
	elif (_state.mode == Mode.STANDARD and final_stage) or \
			(_state.mode == Mode.PRACTICE and _state.turn.index >= _rules.number("practice_turn_cap")):
		_state.phase = Phase.WON
	elif _state.roguelike and not _state.pending_offers.is_empty():
		_state.phase = Phase.REWARD
	elif _state.difficulty != Difficulty.LEGACY:
		_enter_next_stage()
	else:
		_state.phase = Phase.REWARD
	if _state.phase in [Phase.WON, Phase.LOST]:
		_record(&"outcome", -1, {"phase": int(_state.phase)})
	_state.revision += 1
	return _publish(before)


# Extension point for M3. Call after the reward subsystem resolves the boundary.
func continue_after_reward(expected_revision: int) -> bool:
	if _state.roguelike or expected_revision != _state.revision or _state.phase != Phase.REWARD:
		return false
	var before := _before_autosave()
	_enter_next_stage()
	_state.revision += 1
	return _publish(before)


func _enter_next_stage() -> void:
	_state.stage_index += 1
	_state.stage_score = 0
	_state.stage_recovery = 0
	_state.pending_offers.clear()
	_state.nexus_insight_used = false
	_state.stage_blessing_used = false
	_state.exchange_used = false
	_state.stage_exchanges = 0
	_state.stage_used_blessings.clear()
	_state.stage_saved = false
	_state.phase = Phase.PLAYING
	if _rules.is_infinite():
		if "cultivation" in _state.boons and not String(_state.economy.get("monogram", "")).is_empty():
			_add_recipes(_state.economy.monogram, _boon_value("cultivation"))
		var featured := String(_state.economy.get("catalyst", ""))
		if "commission" in _state.boons and not featured.is_empty():
			_add_recipes(LexifoldTileBag.CATALYST_PREFIX + featured, 1)
		_replenish()


func _can_act(expected_revision: int) -> bool:
	return _state.phase == Phase.PLAYING and expected_revision == _state.revision


func _append_tile(recipe: String) -> void:
	var letter := LexifoldTileBag.recipe_letter(recipe)
	var tile := LexifoldTile.new(_state.next_tile_id, letter, _rules.letter_value(letter), letter.is_empty())
	if recipe.begins_with(LexifoldTileBag.CATALYST_PREFIX):
		tile.enchantment_id = &"catalyst"
	_state.rack.tiles.append(tile)
	_state.next_tile_id += 1


func _replenish() -> void:
	while _state.rack.tiles.size() < _rules.rack_capacity(_state):
		var recipe := _state.bag.draw(_rules, _state.draw_rng) if _state.difficulty == Difficulty.LEGACY else \
			_state.bag.draw_standard(_rules, _state.draw_rng, _state.rack, _state.difficulty, _state.stage_index)
		_append_tile(recipe)


# Developer fixtures explicitly choose a rack instance before constructing the controller.
const HOARDER_APPRECIATION := 2
const HOARDER_CAP := 16


static func select_hoarder_fixture_target(state: LexifoldRunState, tile_id: int) -> bool:
	var tile := state.rack.tile_by_id(tile_id)
	if state.difficulty < 0 or state.phase != Phase.PLAYING or state.hoarder_tile_id != 0 or tile == null or tile.is_blank:
		return false
	state.hoarder_tile_id = tile_id
	return true


func _finish_turn() -> void:
	_state.turn.advance(_rules)
	_state.used_blessings.clear()
	_state.revelation.clear()
	_state.override_slice = 0
	if _state.mode != Mode.TUTORIAL and stage_turn() >= stage_allowance():
		_state.phase = Phase.STAGE_RESULT
		var target: Variant = stage_target()
		var qualified := Score.compare(_state.stage_score, target) >= 0
		if not qualified and _rules.is_infinite() and not _state.failsafe_spent and "failsafe" in _state.boons:
			var threshold: Variant = Score.divide(Score.multiply(target, _boon_value("failsafe")), 100, true)
			if Score.compare(_state.stage_score, threshold) >= 0:
				_state.failsafe_spent = true
				_state.stage_saved = true
				_record(&"failsafe", -1, {"target": target})
		var survived := qualified or _state.stage_saved
		if not _state.economy.is_empty():
			var xp: Variant = Economy.award(_state.stage_score, target) if qualified else 0
			if qualified and _rules.is_infinite():
				_award_ascension_stage_xp()
			_state.economy.award = xp
			_state.economy.earned = Score.add(_state.economy.earned, xp)
			if survived and has_next_stage():
				var shop_rng := LexifoldStableRng.new(_state.seed, 100 + _state.stage_index)
				_state.economy.letter = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"[shop_rng.below(26)]
				_state.economy.catalyst = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"[shop_rng.below(26)]
				_state.economy.sold.clear()
				_state.economy.rerolls = 0
				if Economy.revised(_state.economy):
					_state.economy.upgrade_this_stage = ""
					_state.economy.reward_locked = false
		var held := _state.rack.tile_by_id(_state.hoarder_tile_id)
		if qualified and held != null:
			held.hoarder_bonus = mini(HOARDER_CAP, held.hoarder_bonus + HOARDER_APPRECIATION)
		_record(&"stage_result", -1, {"target": target, "qualified": qualified, "saved": _state.stage_saved,
			"mastery": _rules.mastery(_state.stage_score, stage_target())})
		if _state.roguelike and survived and has_next_stage():
			if qualified:
				var recover := _rules.stage_insight_recovery(_state.insight, _state.boons)
				_state.stage_recovery = _change_insight("stage_recovery", recover)
			_seal_offers()
	_state.revision += 1


func boon_targets(action: String) -> Array[String]:
	var targets: Array[String] = []
	if not _rules.is_infinite() or action not in ["mirror", "assimilation"] or action not in _state.boons:
		return targets
	if action == "assimilation" and _state.boon_state.get(action, {}).get("last_stage", -1) == _state.stage_index:
		return targets
	var mirrored := String(_state.boon_state.get("mirror", {}).get("target", ""))
	for id in _state.boons:
		if _rules.eligible_copy(id) and (action != "assimilation" or id != mirrored):
			targets.append(id)
	return targets


func target_boon(action: String, target: String, expected_revision: int) -> bool:
	if not _can_act(expected_revision) or target not in boon_targets(action):
		return false
	if action == "mirror" and _state.boon_state.get(action, {}).get("target", "") == target:
		return false
	var before := _before_autosave()
	if action == "mirror":
		_state.boon_state.mirror = {"target": target}
	else:
		_state.boons.erase(target)
		_state.boon_levels.erase(target)
		_state.boon_state.erase(target)
		var factor: Variant = _state.boon_state.get(action, {}).get("factor", LexifoldAscensionEffects.FACTOR_SCALE)
		factor = Score.divide(Score.multiply(factor, 100 + _boon_value(action)), 100)
		_state.boon_state.assimilation = {"factor": factor, "last_stage": _state.stage_index}
	_record(&"boon_target", -1, {"action": action, "target": target})
	_state.revision += 1
	return _publish(before)


func _boon_value(id: String) -> int:
	return _rules.boon_value(id, _state.boon_level(id))


func _add_recipes(recipe: String, count: int) -> void:
	for index in count:
		_state.bag.remaining_recipes.append(recipe)
	if _rules.is_infinite():
		_state.generated_recipes += count


func _grant_xp(source: String, amount: Variant) -> void:
	if _state.economy.is_empty() or Score.compare(amount, 0) <= 0:
		return
	_state.economy.earned = Score.add(_state.economy.earned, amount)
	_record(&"boon_xp", -1, {"source": source, "amount": amount})


func _apply_ascension_placement(result: LexifoldMoveEvaluation) -> void:
	if "replicator" in _state.boons and result.new_tiles.size() == 1:
		var tile: LexifoldTile = result.new_tiles.values()[0]
		if not tile.is_blank and _state.boon_state.get("replicator", {}).get("last_stage", -1) != _state.stage_index:
			_state.boon_state.replicator = {"last_stage": _state.stage_index}
			_add_recipes(tile.letter, _boon_value("replicator"))
			_record(&"tile_generation", -1, {"source": "replicator", "letter": tile.letter, "count": _boon_value("replicator")})
	if "prospector" in _state.boons:
		for tile: LexifoldTile in result.new_tiles.values():
			if not tile.is_blank and tile.letter in "JQXZ":
				_grant_xp("prospector", _boon_value("prospector"))
				break


func _award_ascension_stage_xp() -> void:
	if "compound_interest" in _state.boons:
		var amount: Variant = Score.divide(Score.multiply(Economy.balance(_state.economy), _boon_value("compound_interest")), 100)
		_grant_xp("compound_interest", 35 if Score.compare(amount, 35) > 0 else amount)
	if "rainy_day" in _state.boons and not _state.exchange_used:
		_grant_xp("rainy_day", _boon_value("rainy_day"))
	if "dividend" in _state.boons:
		_grant_xp("dividend", _boon_value("dividend"))
	if "versatility" in _state.boons:
		_grant_xp("versatility", _boon_value("versatility") * _state.stage_used_blessings.size())
