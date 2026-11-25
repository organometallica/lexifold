class_name LexifoldRulesContent
extends RefCounted

const PATH := "res://data/rules.json"

var values: Dictionary
var hash: String
var draw_policy: Dictionary
var stages: Array
var stage_hash: String
var run_format := "classic"
var expansion: Dictionary = {}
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


func formatted(format: String) -> LexifoldRulesContent:
	if format == run_format:
		return self
	if run_format != "classic" or format not in ["standard", "extended"]:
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
	if format == "extended":
		result.stages.append_array(manifest.extended_stages.duplicate(true))
		result.stage_hash = (stage_hash + raw).sha256_text()
		for schedule in result.draw_policy.strength:
			for added in manifest.extended_stages:
				schedule.append(0)
		result.draw_policy.hash = (String(draw_policy.hash) + result.stage_hash).sha256_text()
	return result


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
	return expansion.boons[id].levels.size() if not expansion.is_empty() and expansion.boons.has(id) else 1


func boon_value(id: String, level: int) -> int:
	return int(expansion.boons[id].levels[level - 1])


func boon_description(id: String, level: int = 1) -> String:
	if expansion.is_empty() or not expansion.boons.has(id):
		return roguelike.boons[id]
	return expansion.boons[id].description.replace("{value}", str(boon_value(id, level)))


func boon_rarity(id: String) -> String:
	if expansion.is_empty():
		return ""
	if expansion.boons.has(id):
		return expansion.boons[id].rarity
	return expansion.existing_rarities.get(id, "common")


func effect(key: String) -> int:
	return int(roguelike.params[key])


# Splitting the target before multiplication keeps exact ceil percentages.
@warning_ignore("integer_division")
func mastery_threshold(target: int, tier: int) -> int:
	var percent := int(roguelike.mastery[tier - 1])
	var extra := percent - 100
	return target + (target / 100) * extra + ((target % 100) * extra + 99) / 100


func mastery(score: int, target: int) -> int:
	if target <= 0:
		return 0
	for tier in range(3, 0, -1):
		if score >= mastery_threshold(target, tier):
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
	for prior in index:
		completed += int(stages[prior].turns)
	return completed


func stage_insight_recovery(balance: int, boons: Array[String]) -> int:
	var recovery := int(roguelike.recovery)
	if "frugal" in boons and balance >= effect("frugal_min"):
		recovery += effect("frugal_gain")
	return recovery
