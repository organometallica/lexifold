extends RefCounted

static var config: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/xp_economy.json"))


@warning_ignore("integer_division")
static func award(score: int, target: int) -> int:
	if target <= 0 or score <= target:
		return 0
	var excess := score - target
	if excess / target > 92233720368547757:
		return 9223372036854775807
	return excess / target * 100 + excess % target * 100 / target


static func weights(xp: int) -> Dictionary:
	var curve: Array = config.rarity
	var percent := 100 + mini(xp, 100)
	for index in range(1, curve.size()):
		var right: Array = curve[index]
		if percent <= right[0]:
			var left: Array = curve[index - 1]
			var span := int(right[0]) - int(left[0])
			var step := percent - int(left[0])
			var common := int(left[1]) * (span - step) + int(right[1]) * step
			var uncommon := int(left[2]) * (span - step) + int(right[2]) * step
			return {"common": common, "uncommon": uncommon, "rare": 100 * span - common - uncommon}
	return {"common": 20, "uncommon": 45, "rare": 35}


static func initial() -> Dictionary:
	return {"earned": 0, "spent": 0, "award": 0, "slots": 0, "amplifier": 0,
		"reservoir": 0, "rerolls": 0, "letter": "", "catalyst": "", "sold": []}


static func valid(state: Dictionary) -> bool:
	for key in ["earned", "spent", "award", "slots", "amplifier", "reservoir", "rerolls"]:
		if not state.get(key) is int or state[key] < 0:
			return false
	if state.spent > state.earned or state.award > state.earned or state.slots > config.slots.size() or \
		state.amplifier > config.amplifier.size() or state.reservoir > config.reservoir.size():
		return false
	if not state.get("letter") is String or (not state.letter.is_empty() and (state.letter.length() != 1 or not state.letter in "ABCDEFGHIJKLMNOPQRSTUVWXYZ")):
		return false
	var catalyst: Variant = state.get("catalyst", "")
	if not catalyst is String or (not catalyst.is_empty() and (catalyst.length() != 1 or not catalyst in "ABCDEFGHIJKLMNOPQRSTUVWXYZ")):
		return false
	if not state.get("sold") is Array:
		return false
	for item in state.sold:
		if item not in ["letter_pack", "blank_pack", "catalyst_pack"] or state.sold.count(item) != 1:
			return false
	return true


static func price(state: Dictionary, item: String) -> int:
	match item:
		"letter_pack", "blank_pack", "catalyst_pack":
			return -1 if item in state.sold or state.letter.is_empty() else int(config[item][0])
		"slots", "amplifier", "reservoir":
			return -1 if state[item] >= config[item].size() else int(config[item][state[item]])
		"reroll":
			return int(config.reroll[0]) + int(config.reroll[1]) * int(state.rerolls)
	return -1
