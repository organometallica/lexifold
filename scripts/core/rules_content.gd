class_name LexifoldRulesContent
extends RefCounted

const MAX_RACK_CAPACITY := 9
const ASCENSION_FALLBACKS := {"placement": "steady_climb", "rack": "supply_reserve"}
const PATH := "res://data/rules.json"

var values: Dictionary
var hash: String
var draw_policy: Dictionary
var stages: Array
var stage_hash: String
var run_format := "classic"
var expansion: Dictionary = {}
var infinite: Dictionary = {}
var progression_id := ""
var ascension: Dictionary = {}
var _generated_targets: Array[Array] = [[], [], []]
var reward_exclusions: Array[String] = []
var roguelike: Dictionary
var roguelike_hash: String
var word_bonus_hash: String
var word_bonus: Dictionary[String, bool] = {}
var word_bonus_numerator: int
var word_bonus_denominator: int


static func load_bundled() -> LexifoldRulesContent:
	var raw := FileAccess.get_file_as_string(PATH)
	var parsed: Variant = JSON.parse_string(raw)
	if not parsed is Dictionary or parsed.get("version") != 1:
		push_error("Unable to load Lexifold rules v1")
		return null
	var rules := LexifoldRulesContent.new()
	rules.values = parsed
	rules.hash = raw.sha256_text()
	var policy_raw := FileAccess.get_file_as_string("res://data/standard_draws.json")
	var policy: Variant = JSON.parse_string(policy_raw)
	if not policy is Dictionary or policy.get("version") != 1:
		push_error("Unable to load Standard draw policy v1")
		return null
	rules.draw_policy = policy
	rules.draw_policy["hash"] = policy_raw.sha256_text()
	var stage_raw := FileAccess.get_file_as_string("res://data/standard_stages.json")
	var manifest: Variant = JSON.parse_string(stage_raw)
	if not manifest is Dictionary or manifest.get("version") != 1 or not manifest.get("stages") is Array or \
			manifest.stages.size() != policy.strength[0].size():
		push_error("Invalid Standard stage manifest")
		return null
	var ids := {}
	for stage in manifest.stages:
		if not stage is Dictionary or not stage.get("id") is String or stage.id.is_empty() or \
				ids.has(stage.id) or not stage.get("turns") is float or not stage.get("target") is float or \
				stage.turns != int(stage.turns) or stage.turns < 1 or \
				stage.target != int(stage.target) or stage.target < 1 or stage.target > 1000000000:
			push_error("Invalid Standard stage definition")
			return null
		ids[stage.id] = true
	rules.stages = manifest.stages
	rules.stage_hash = stage_raw.sha256_text()
	var effect_raw := FileAccess.get_file_as_string("res://data/roguelike.json")
	var effects: Variant = JSON.parse_string(effect_raw)
	if not effects is Dictionary or effects.get("version") != 1:
		push_error("Invalid roguelike manifest")
		return null
	rules.roguelike = effects
	rules.roguelike_hash = effect_raw.sha256_text()
	var bonus_raw := FileAccess.get_file_as_string("res://data/word_bonus.json")
	var bonus: Variant = JSON.parse_string(bonus_raw)
	if not bonus is Dictionary or bonus.get("version") != 1:
		push_error("Invalid word modifier manifest")
		return null
	rules.word_bonus_hash = bonus_raw.sha256_text()
	rules.word_bonus_numerator = int(bonus.numerator)
	rules.word_bonus_denominator = int(bonus.denominator)
	if rules.word_bonus_denominator < 1 or rules.word_bonus_numerator < rules.word_bonus_denominator:
		return null
	for spelling in bonus.words:
		if not spelling is String or not LexifoldLexicon.ascii_letters(spelling):
			return null
		rules.word_bonus[spelling.to_upper()] = true
	return rules


func formatted(format: String, curve := "") -> LexifoldRulesContent:
	if format == run_format:
		return self
	if run_format != "classic" or format not in ["standard", "extended", "infinite"]:
		return null
	var raw := FileAccess.get_file_as_string("res://data/run_expansion.json")
	var manifest: Variant = JSON.parse_string(raw)
	if not manifest is Dictionary or not _valid_expansion(manifest):
		push_error("Invalid run expansion manifest")
		return null
	var result := LexifoldRulesContent.new()
	result.values = values.duplicate(true)
	result.hash = hash
	result.stage_hash = stage_hash
	result.stages = stages.duplicate(true)
	result.draw_policy = draw_policy.duplicate(true)
	result.roguelike = roguelike.duplicate(true)
	result.roguelike_hash = (roguelike_hash + raw).sha256_text()
	result.word_bonus = word_bonus
	result.word_bonus_hash = word_bonus_hash
	result.word_bonus_numerator = word_bonus_numerator
	result.word_bonus_denominator = word_bonus_denominator
	result.run_format = format
	result.expansion = manifest
	for id in manifest.boons:
		result.roguelike.boons[id] = manifest.boons[id].description.replace("{value}", str(int(manifest.boons[id].levels[0])))
	if format in ["extended", "infinite"]:
		result.stages.append_array(manifest.extended_stages.duplicate(true))
		result.stage_hash = (stage_hash + raw).sha256_text()
		for schedule in result.draw_policy.strength:
			for added in manifest.extended_stages:
				schedule.append(0)
		result.draw_policy.hash = (String(draw_policy.hash) + result.stage_hash).sha256_text()
	if format == "infinite":
		var infinite_raw := FileAccess.get_file_as_string("res://data/infinite_stages.json")
		var definition: Variant = JSON.parse_string(infinite_raw)
		if not definition is Dictionary or definition.get("version") != 1 or not _valid_infinite(definition, result.stages.size()):
			push_error("Invalid Infinite stage manifest")
			return null
		var effect_raw := FileAccess.get_file_as_string("res://data/ascension_boons.json")
		var effects: Variant = JSON.parse_string(effect_raw)
		if not effects is Dictionary or not result._valid_ascension(effects):
			push_error("Invalid Ascension reward manifest")
			return null
		result.ascension = effects
		for id in effects.boons:
			result.roguelike.boons[id] = result.boon_description(id)
		for id in effects.enchantments:
			result.roguelike.enchantments[id] = effects.enchantments[id]
		result.roguelike_hash = (result.roguelike_hash + effect_raw).sha256_text()
		result.infinite = definition
		result.progression_id = "ascension-v1"
		result.stage_hash = (result.stage_hash + infinite_raw).sha256_text()
		if curve != "ascension-v1" and not result._apply_calibration(curve):
			push_error("Invalid Infinite calibration")
			return null
	return result


func _apply_calibration(curve: String) -> bool:
	var path := "res://data/infinite_calibration.json"
	var definition: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not definition is Dictionary or definition.get("version") != 2 or not definition.get("curves") is Dictionary:
		return false
	var id: String = definition.get("default", "") if curve.is_empty() else curve
	var profile: Variant = definition.curves.get(id)
	if not profile is Dictionary or not profile.get("early_targets") is Array or profile.early_targets.size() != stages.size():
		return false
	var candidate := infinite.duplicate(true)
	candidate.version = 2
	candidate.growth_percent = profile.get("growth_percent")
	if not _valid_infinite(candidate, stages.size()):
		return false
	var previous := 0
	for index in stages.size():
		var target: Variant = profile.early_targets[index]
		if not _positive_integer(target) or target <= previous:
			return false
		previous = int(target)
		stages[index].target = previous
	infinite = candidate
	progression_id = id
	stage_hash = (stage_hash + JSON.stringify({"id": id, "version": 2, "profile": profile})).sha256_text()
	return true


func _valid_ascension(definition: Dictionary) -> bool:
	if definition.get("version") != 1 or not definition.get("boons") is Dictionary or not definition.get("enchantments") is Dictionary:
		return false
	for id in definition.boons:
		var effect: Variant = definition.boons[id]
		if roguelike.boons.has(id) or not effect is Dictionary or effect.get("category") not in ["placement", "rack"] or \
				effect.get("rarity") not in ["common", "uncommon", "rare"] or not effect.get("metric") is String or \
				not effect.get("description") is String or not effect.get("levels") is Array or effect.levels.is_empty():
			return false
		for value in effect.levels:
			if not _positive_integer(value):
				return false
	for id in definition.enchantments:
		if roguelike.enchantments.has(id) or not definition.enchantments[id] is String:
			return false
	return true


func primary_minimum(state: LexifoldRunState) -> int:
	return 2 if is_infinite() and "abbreviation" in state.boons else number("primary_min_length")


func eligible_copy(id: String) -> bool:
	return not ascension.is_empty() and ascension.boons.get(id, {}).get("mode") in ["flat", "wide_flat", "percent"]


func rack_capacity(state: LexifoldRunState) -> int:
	var capacity := number("rack_size")
	if not is_infinite():
		return capacity
	if "rack_extension" in state.boons:
		capacity += boon_value("rack_extension", state.boon_level("rack_extension"))
	if "expansion_tank" in state.boons:
		var acquired := int(state.boon_state.get("expansion_tank", {}).get("stage", state.stage_index))
		capacity += clampi(3 - (state.stage_index - acquired), 0, 2)
	if "compact_reactor" in state.boons:
		capacity -= 1
	return clampi(capacity, 4, MAX_RACK_CAPACITY)


func boon_category(id: String) -> String:
	if not ascension.is_empty() and ascension.boons.has(id):
		return ascension.boons[id].category
	return "rack" if id in ["reserve_rack", "steward"] else "placement"


func _valid_infinite(definition: Dictionary, early_stages: int) -> bool:
	if not _positive_integer(definition.get("turns")) or not definition.get("stage_ends") is Array or not definition.get("growth_percent") is Array:
		return false
	var previous := early_stages
	for end in definition.stage_ends:
		if not _positive_integer(end) or int(end) <= previous:
			return false
		previous = int(end)
	if definition.growth_percent.size() != 3:
		return false
	for factors in definition.growth_percent:
		if not factors is Array or factors.size() != definition.stage_ends.size() + 1:
			return false
		for factor in factors:
			if not _positive_integer(factor) or factor <= 100:
				return false
	return true


func is_infinite() -> bool:
	return not infinite.is_empty()


func has_next_stage(index: int) -> bool:
	return is_infinite() or index + 1 < stages.size()


func stage_allowance(index: int) -> int:
	return int(stages[index].turns) if index < stages.size() else int(infinite.turns)


func stage_target(index: int, difficulty: int) -> Variant:
	if index < stages.size():
		return int(stages[index].target)
	var targets := _generated_targets[difficulty]
	while targets.size() <= index - stages.size():
		var previous: Variant = int(stages.back().target) if targets.is_empty() else targets.back()
		var stage_number := stages.size() + targets.size() + 1
		var phase := 0
		for end in infinite.stage_ends:
			if stage_number <= int(end):
				break
			phase += 1
		var factor := int(infinite.growth_percent[difficulty][phase])
		targets.append(LexifoldScoreNumber.divide(LexifoldScoreNumber.multiply(previous, factor), 100, true))
	return targets[index - stages.size()]


static func infinite_milestone(stages_cleared: int) -> bool:
	return stages_cleared in [5, 8, 10, 15] or (stages_cleared >= 20 and stages_cleared % 10 == 0)


func _valid_expansion(data: Dictionary) -> bool:
	if data.get("version") != 1 or not data.get("extended_stages") is Array or data.extended_stages.is_empty() or \
			not data.get("boons") is Dictionary or not data.get("rarities") is Dictionary or \
			not data.get("existing_rarities") is Dictionary:
		return false
	var existing := {}
	for stage in stages:
		existing[stage.id] = true
	for item in data.extended_stages:
		if not item is Dictionary or not item.get("id") is String or item.id.is_empty() or existing.has(item.id) or \
				not _positive_integer(item.get("turns")) or not _positive_integer(item.get("target")):
			return false
		existing[item.id] = true
	for rank in ["common", "uncommon", "rare"]:
		if not _positive_integer(data.rarities.get(rank)):
			return false
	for id in data.boons:
		var boon: Variant = data.boons[id]
		if roguelike.boons.has(id) or not boon is Dictionary or not data.rarities.has(boon.get("rarity")) or \
				not boon.get("description") is String or not boon.get("levels") is Array or boon.levels.is_empty():
			return false
		for points in boon.levels:
			if not _positive_integer(points):
				return false
	for id in data.existing_rarities:
		if not data.rarities.has(data.existing_rarities[id]):
			return false
	for key in ["gravity_distance", "gravity_cap_tiles", "crossroads_min", "harmony_vowels", "palindrome_min"]:
		if not _positive_integer(data.get(key)):
			return false
	return true


func _positive_integer(value: Variant) -> bool:
	return (value is int or value is float) and value >= 1 and value <= 1000000000 and value == int(value)


func boon_level_cap(id: String) -> int:
	if is_infinite() and id in ASCENSION_FALLBACKS.values():
		return 2147483647
	if not ascension.is_empty() and ascension.boons.has(id):
		return ascension.boons[id].levels.size()
	if id == "monogram":
		return 3
	return expansion.boons[id].levels.size() if not expansion.is_empty() and expansion.boons.has(id) else 1


func boon_value(id: String, level: int) -> int:
	if not ascension.is_empty() and ascension.boons.has(id):
		return int(ascension.boons[id].levels[0]) * level if id in ASCENSION_FALLBACKS.values() else int(ascension.boons[id].levels[level - 1])
	return int(expansion.boons[id].levels[level - 1])


func boon_description(id: String, level: int = 1) -> String:
	if not ascension.is_empty() and ascension.boons.has(id):
		return ascension.boons[id].description.replace("{value}", str(boon_value(id, level)))
	if expansion.is_empty() or not expansion.boons.has(id):
		return roguelike.boons[id]
	return expansion.boons[id].description.replace("{value}", str(boon_value(id, level)))


func boon_rarity(id: String) -> String:
	if not ascension.is_empty() and ascension.boons.has(id):
		return ascension.boons[id].rarity
	if expansion.is_empty():
		return ""
	if expansion.boons.has(id):
		return expansion.boons[id].rarity
	return expansion.existing_rarities.get(id, "common")


func effect(key: String) -> int:
	return int(roguelike.params[key])


func mastery_threshold(target: Variant, tier: int) -> Variant:
	return LexifoldScoreNumber.divide(LexifoldScoreNumber.multiply(target, int(roguelike.mastery[tier - 1])), 100, true)


func mastery(score: Variant, target: Variant) -> int:
	if LexifoldScoreNumber.compare(target, 0) <= 0:
		return 0
	for tier in range(3, 0, -1):
		if LexifoldScoreNumber.compare(score, mastery_threshold(target, tier)) >= 0:
			return tier
	return 0


func number(key: String) -> int:
	return int(values[key])


func letter_value(letter: String) -> int:
	return int(values["letters"][letter][1])


func supply() -> Array[String]:
	var recipes: Array[String] = []
	for letter in "ABCDEFGHIJKLMNOPQRSTUVWXYZ".split(""):
		for count in int(values["letters"][letter][0]):
			recipes.append(letter)
	for count in int(values["letters"][""][0]):
		recipes.append("")
	return recipes


func plane_for_turn(index: int) -> LexifoldGrid.PlacementPlane:
	var cycle: Array = values["plane_cycle"]
	return LexifoldGrid.PlacementPlane[cycle[index % cycle.size()]]


func length_bonus(length: int) -> int:
	return int(values["length_bonuses"].get(str(mini(length, 7)), 0))


func stage_start_turn(index: int) -> int:
	var completed := 0
	for prior in mini(index, stages.size()):
		completed += int(stages[prior].turns)
	if index > stages.size():
		completed += (index - stages.size()) * int(infinite.turns)
	return completed


func stage_insight_recovery(balance: int, boons: Array[String]) -> int:
	var recovery := int(roguelike.recovery)
	if "frugal" in boons and balance >= effect("frugal_min"):
		recovery += effect("frugal_gain")
	return recovery
