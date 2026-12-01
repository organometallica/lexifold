class_name LexifoldRunCodec
extends RefCounted

const Economy := preload("res://scripts/systems/xp_economy.gd")
const SCHEMA := 5
# Alpha.7–9 Infinite used the same effects with Burnout in the Uncommon pool.
const PRE_BURNOUT_RARITY_HASH := "6e841a4823047c4870b90e9649a9eaccd3622a1f29aafd34470c7ab607d6fb01"
const DIGEST_BYTES := 32
const MAX_BYTES := 64 * 1024 * 1024


static func encode(state: LexifoldRunState, rules: LexifoldRulesContent,
		lexicon: LexifoldLexicon) -> PackedByteArray:
	var payload := var_to_bytes(snapshot(state, rules, lexicon))
	return _digest(payload) + payload


static func decode(data: PackedByteArray, rules: LexifoldRulesContent,
		lexicon: LexifoldLexicon) -> LexifoldRunState:
	if data.size() < DIGEST_BYTES + 4 or data.size() > MAX_BYTES:
		return null
	var payload_bytes := data.slice(DIGEST_BYTES)
	if data.slice(0, DIGEST_BYTES) != _digest(payload_bytes):
		return null
	var payload: Variant = bytes_to_var(payload_bytes)
	return restore(payload, rules, lexicon) if payload is Dictionary else null


static func snapshot(state: LexifoldRunState, rules: LexifoldRulesContent,
		lexicon: LexifoldLexicon) -> Dictionary:
	var rack: Array[Dictionary] = []
	for tile in state.rack.tiles:
		rack.append(tile.snapshot())
	var snapshot_data := {"schema": (4 if Economy.revised(state.economy) else 3) if not state.economy.is_empty() else 2, "rules": rules.hash, "dictionary": lexicon.hash,
		"difficulty": int(state.difficulty), "cycle": state.bag.cycle,
		"draw_policy": rules.draw_policy.get("hash", "") if state.difficulty >= 0 else "",
		"stage_manifest": rules.stage_hash if state.difficulty >= 0 else "",
		"diagnostics": state.diagnostics.duplicate(true),
		"seed": state.seed,
		"powers": {"hash": rules.roguelike_hash, "insight": state.insight,
			"capacity": state.insight_capacity, "boons": state.boons.duplicate(),
			"used": state.used_blessings.duplicate(), "nexus": state.nexus_insight_used,
			"offers": state.pending_offers.duplicate(true), "recovery": state.stage_recovery,
			"slice": state.override_slice, "solver_rules": state.solver_rules,
			"word_bonus_hash": rules.word_bonus_hash if state.solver_rules else "",
			"revelation": state.revelation.duplicate(true)} if state.roguelike else {}, "revision": state.revision, "mode": int(state.mode),
		"phase": int(state.phase), "stage": state.stage_index, "turn": state.turn.index,
		"plane": int(state.turn.scheduled_plane), "override": state.turn.has_plane_override,
		"override_plane": int(state.turn.override_plane), "anchor": state.turn.last_anchor,
		"stage_score": state.stage_score, "total_score": state.total_score,
		"exchanged": state.exchange_used, "next_id": state.next_tile_id,
		"draw_rng": state.draw_rng.state, "reward_rng": state.reward_rng.state,
		"bag": state.bag.remaining_recipes.duplicate(), "rack": rack,
		"board": state.board.snapshot(), "history": state.score_history.duplicate(true)}
	if rules.is_infinite() or state.stage_score is String or state.total_score is String:
		snapshot_data.schema = SCHEMA
		snapshot_data.format = rules.run_format
	if rules.is_infinite():
		snapshot_data.ascension = {"boons": state.boon_state.duplicate(true), "exchanges": state.ascension_exchanges,
			"placements": state.ascension_placements, "previous_stage": state.previous_stage, "previous_length": state.previous_length,
			"stage_exchanges": state.stage_exchanges, "stage_blessings": state.stage_used_blessings.duplicate(),
			"stage_saved": state.stage_saved, "failsafe_spent": state.failsafe_spent,
			"generated": state.generated_recipes, "rerolls": state.paid_rerolls}
	if not rules.expansion.is_empty():
		snapshot_data.expansion = {"levels": state.boon_levels.duplicate(), "stage_blessing_used": state.stage_blessing_used}
	if state.hoarder_tile_id > 0:
		snapshot_data.hoarder_target = state.hoarder_tile_id
	if not state.economy.is_empty():
		snapshot_data.economy = state.economy.duplicate(true)
	if state.active_turn_ms > 0:
		snapshot_data.active_turn_ms = state.active_turn_ms
	if not state.timing.is_empty():
		snapshot_data.timing = state.timing.duplicate(true)
	return snapshot_data


static func restore(data: Dictionary, rules: LexifoldRulesContent,
		lexicon: LexifoldLexicon) -> LexifoldRunState:
	if data.get("schema") not in [1, 2, 3, 4, SCHEMA] or data.get("rules") != rules.hash or \
			data.get("dictionary") != lexicon.hash:
		return null
	if data.get("format", rules.run_format) != rules.run_format or (rules.is_infinite() and data.get("format") != "infinite"):
		return null
	for field in ["seed", "revision", "mode", "phase", "stage", "turn", "plane",
			"override_plane", "next_id", "draw_rng", "reward_rng"]:
		if not data.get(field) is int or (field != "seed" and data[field] < 0):
			return null
	for field in ["stage_score", "total_score"]:
		if not LexifoldScoreNumber.is_canonical(data.get(field)):
			return null
	for field in ["override", "exchanged"]:
		if not data.get(field) is bool:
			return null
	for field in ["bag", "rack", "board", "history"]:
		if not data.get(field) is Array:
			return null
	var difficulty: Variant = data.get("difficulty", -1) if data.schema >= 2 else -1
	var cycle: Variant = data.get("cycle", 0) if data.schema >= 2 else 0
	if not difficulty is int or difficulty < -1 or difficulty > 2 or not cycle is int or cycle < 0:
		return null
	if not data.get("anchor") is Vector3i or data.mode >= LexifoldRunState.Mode.size() or \
			data.phase >= LexifoldRunState.Phase.size() or \
			(not rules.is_infinite() and data.stage >= (rules.stages.size() if difficulty >= 0 else rules.values["stage_targets"].size())) or \
			(rules.is_infinite() and (difficulty < 0 or data.stage > data.turn)) or \
			data.override_plane >= LexifoldGrid.PlacementPlane.size() or \
			data.plane != rules.plane_for_turn(data.turn) or data.next_id < 1 or \
			not _valid_rng(data.draw_rng) or not _valid_rng(data.reward_rng) or \
			data.rack.size() > (LexifoldRulesContent.MAX_RACK_CAPACITY if rules.is_infinite() else rules.number("rack_size")):
		return null

	if difficulty >= 0 and (cycle < 1 or data.mode != LexifoldRunState.Mode.STANDARD or
			data.get("draw_policy") != rules.draw_policy.get("hash")):
		return null
	if difficulty >= 0:
		if data.has("stage_manifest"):
			if data.stage_manifest != rules.stage_hash:
				return null
		elif not _matches_previous_standard_stages(rules):
			return null
	var diagnostics: Variant = data.get("diagnostics", [])
	if not diagnostics is Array:
		return null
	var state := LexifoldRunState.new(data.seed)
	for event in diagnostics:
		if not event is Dictionary:
			return null
		state.diagnostics.append(event.duplicate(true))
	var hoarder: Variant = data.get("hoarder_target", 0)
	if not hoarder is int or hoarder < 0 or hoarder >= data.next_id or (hoarder > 0 and difficulty < 0):
		return null
	state.hoarder_tile_id = hoarder
	state.difficulty = difficulty
	state.bag.cycle = cycle
	state.board = LexifoldBoard.restore(data.board)
	if state.board == null:
		return null
	var ids: Dictionary[int, bool] = {}
	for cell in state.board.sorted_cells():
		var tile := state.board.tile_at(cell)
		if tile.instance_id >= data.next_id or not _valid_value(tile, rules):
			return null
		ids[tile.instance_id] = true
	for entry in data.rack:
		if not entry is Dictionary:
			return null
		var tile := LexifoldTile.restore(entry)
		if tile == null or ids.has(tile.instance_id) or tile.instance_id >= data.next_id or \
				(tile.is_blank and not tile.letter.is_empty()) or not _valid_value(tile, rules):
			return null
		ids[tile.instance_id] = true
		state.rack.tiles.append(tile)
	var economy: Variant = data.get("economy", {})
	if not economy is Dictionary or (not economy.is_empty() and (difficulty < 0 or not Economy.valid(economy))):
		return null
	state.economy = economy.duplicate(true)
	for recipe in data.bag:
		if not recipe is String:
			return null
		var letter := LexifoldTileBag.recipe_letter(recipe)
		if not rules.values["letters"].has(letter) or (recipe != letter and (letter.is_empty() or state.economy.is_empty())):
			return null
		state.bag.remaining_recipes.append(recipe)
	for entry in data.history:
		if not entry is Dictionary or not entry.get("turn") is int or \
				not LexifoldScoreNumber.is_canonical(entry.get("points")) or not entry.get("events") is Array:
			return null
		state.score_history.append(entry.duplicate(true))

	var active_ms: Variant = data.get("active_turn_ms", 0)
	if not active_ms is int or active_ms < 0:
		return null
	state.active_turn_ms = active_ms
	var timing: Variant = data.get("timing", [])
	if not timing is Array:
		return null
	var previous_turn := -1
	for row in timing:
		if not row is Dictionary or not row.get("turn") is int or row.turn <= previous_turn or row.turn >= data.turn or \
				not row.get("stage") is int or row.stage < 0 or row.stage > data.stage or \
				not row.get("ms") is int or row.ms < 0 or not row.get("placement") is bool:
			return null
		previous_turn = row.turn
		state.timing.append(row.duplicate())
	var powers: Variant = data.get("powers", {})
	if not powers is Dictionary:
		return null
	if not powers.is_empty():
		if not _restore_powers(state, powers, rules) or difficulty < 0:
			return null
	if not rules.expansion.is_empty():
		var extra: Variant = data.get("expansion")
		if not extra is Dictionary or not extra.get("levels") is Dictionary or not extra.get("stage_blessing_used") is bool:
			return null
		for id in extra.levels:
			var level: Variant = extra.levels[id]
			if id not in state.boons or not level is int or level < 2 or level > rules.boon_level_cap(id):
				return null
			state.boon_levels[id] = level
		state.stage_blessing_used = extra.stage_blessing_used
	elif data.has("expansion"):
		return null
	if rules.is_infinite() and not _restore_ascension(state, data.get("ascension"), rules):
		return null
	state.revision = data.revision
	state.mode = data.mode
	state.phase = data.phase
	state.stage_index = data.stage
	state.turn.index = data.turn
	state.turn.scheduled_plane = data.plane
	state.turn.has_plane_override = data.override
	state.turn.override_plane = data.override_plane
	state.turn.last_anchor = data.anchor
	state.stage_score = data.stage_score
	state.total_score = data.total_score
	state.exchange_used = data.exchanged
	state.next_tile_id = data.next_id
	state.draw_rng.state = data.draw_rng
	state.reward_rng.state = data.reward_rng
	return state


static func _restore_ascension(state: LexifoldRunState, data: Variant, rules: LexifoldRulesContent) -> bool:
	if not data is Dictionary or not data.get("boons") is Dictionary:
		return false
	for key in ["exchanges", "placements", "previous_stage", "previous_length", "stage_exchanges", "generated", "rerolls"]:
		if not data.get(key) is int or data[key] < (-1 if key == "previous_stage" else 0):
			return false
	for id in data.boons:
		if id not in state.boons or not rules.ascension.boons.has(id) or not data.boons[id] is Dictionary:
			return false
		var record: Dictionary = data.boons[id]
		for key in record:
			if key == "target":
				if id != "mirror" or not record[key] is String or record[key] not in state.boons or not rules.eligible_copy(record[key]):
					return false
				continue
			if key not in ["points", "factor", "uses", "stage", "last_stage", "exchanges", "rerolls"] or \
					not LexifoldScoreNumber.is_canonical(record[key]):
				return false
			if key == "factor" and LexifoldScoreNumber.compare(record[key], 10000) < 0:
				return false
			if key not in ["factor", "points"] and not record[key] is int:
				return false
	if not data.get("stage_saved") is bool or not data.get("failsafe_spent") is bool or \
			(data.stage_saved and not data.failsafe_spent) or not data.get("stage_blessings") is Array or data.stage_exchanges > 2:
		return false
	for id in data.stage_blessings:
		if not id in rules.roguelike.blessings or id in state.stage_used_blessings:
			return false
		state.stage_used_blessings.append(id)
	state.stage_exchanges = data.stage_exchanges
	state.stage_saved = data.stage_saved
	state.failsafe_spent = data.failsafe_spent
	state.generated_recipes = data.generated
	state.paid_rerolls = data.rerolls
	state.boon_state = data.boons.duplicate(true)
	state.ascension_exchanges = data.exchanges
	state.ascension_placements = data.placements
	state.previous_stage = data.previous_stage
	state.previous_length = data.previous_length
	return true


static func _restore_powers(state: LexifoldRunState, powers: Dictionary, rules: LexifoldRulesContent) -> bool:
	var previous_hash := "6e91701de54b7805cc5bfa2c154519634cb0ccf533815b425a3aeb2972147a51"
	var saved_hash: Variant = powers.get("hash")
	var compatible_catalog: bool = saved_hash == rules.roguelike_hash or \
		(rules.is_infinite() and saved_hash == PRE_BURNOUT_RARITY_HASH)
	if not compatible_catalog and saved_hash != previous_hash:
		return false
	if not powers.get("solver_rules", false) is bool or not powers.get("revelation", {}) is Dictionary:
		return false
	state.solver_rules = powers.get("solver_rules", false)
	if state.solver_rules and (powers.get("word_bonus_hash") != rules.word_bonus_hash or
			not compatible_catalog):
		return false
	state.revelation = powers.get("revelation", {}).duplicate(true)
	if not state.revelation.is_empty() and not _valid_hint(state.revelation, state, rules):
		return false
	for field in ["insight", "capacity", "recovery", "slice"]:
		if not powers.get(field) is int:
			return false
	if powers.insight < 0 or powers.capacity < powers.insight or powers.recovery < 0 or \
			not powers.get("nexus") is bool:
		return false
	for field in ["boons", "used", "offers"]:
		if not powers.get(field) is Array:
			return false
	for id in powers.boons:
		if (id not in rules.roguelike.boons and not (id == "monogram" and Economy.revised(state.economy))) or id in state.boons:
			return false
		state.boons.append(id)
	for id in powers.used:
		if id not in rules.roguelike.blessings or id in state.used_blessings:
			return false
		state.used_blessings.append(id)
	for offer in powers.offers:
		if not offer is Dictionary or not offer.get("targets") is Array:
			return false
		var pool: Dictionary = rules.roguelike.boons if offer.get("kind") in ["boon", "upgrade"] else rules.roguelike.enchantments
		if offer.get("id") == "monogram" and Economy.revised(state.economy) and offer.kind in ["boon", "upgrade"]:
			var consonant: Variant = offer.get("consonant")
			if not consonant is String or consonant.length() != 1 or not consonant in Economy.config.revision_2.consonants:
				return false
		elif not pool.has(offer.get("id")):
			return false
		state.pending_offers.append(offer.duplicate(true))
	if ("monogram" in state.boons) != (not String(state.economy.get("monogram", "")).is_empty()):
		return false
	state.roguelike = true
	state.insight = powers.insight
	state.insight_capacity = powers.capacity
	state.nexus_insight_used = powers.nexus
	state.stage_recovery = powers.recovery
	state.override_slice = powers.slice
	return true


static func _valid_hint(hint: Dictionary, state: LexifoldRunState, rules: LexifoldRulesContent) -> bool:
	if not state.solver_rules or not hint.get("axis") is int or hint.axis < 0 or hint.axis >= 3 or \
			not hint.get("slice") is int or hint.get("sign") not in [-1, 1] or not hint.get("placements") is Array \
			or hint.placements.is_empty() or hint.placements.size() > (LexifoldRulesContent.MAX_RACK_CAPACITY if rules.is_infinite() else rules.number("rack_size")):
		return false
	for item in hint.placements:
		if not item is Dictionary or not item.get("cell") is Vector3i or not item.get("id") is int or \
				not item.get("blank") is String or state.rack.tile_by_id(item.id) == null:
			return false
	return true


# Early Schema 2 recorded the same Standard stages through the legacy values.
static func _matches_previous_standard_stages(rules: LexifoldRulesContent) -> bool:
	var targets: Array = rules.values.stage_targets
	if targets.size() != rules.stages.size():
		return false
	for index in targets.size():
		if int(targets[index]) != int(rules.stages[index].target) or \
				int(rules.stages[index].turns) != rules.number("turns_per_stage"):
			return false
	return true


static func _valid_rng(value: int) -> bool:
	return value > 0 and value < LexifoldStableRng.MODULUS


static func _valid_value(tile: LexifoldTile, rules: LexifoldRulesContent) -> bool:
	return (tile.hardening == 0 or rules.is_infinite()) and \
		(tile.enchantment_id.is_empty() or rules.roguelike.enchantments.has(String(tile.enchantment_id))) and \
		tile.printed_value == rules.letter_value("" if tile.is_blank else tile.letter)


static func _digest(data: PackedByteArray) -> PackedByteArray:
	var sha := HashingContext.new()
	sha.start(HashingContext.HASH_SHA256)
	sha.update(data)
	return sha.finish()
