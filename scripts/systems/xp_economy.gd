extends RefCounted

const Score := preload("res://scripts/core/score_number.gd")

static var config: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/xp_economy.json"))


static func award(score: Variant, target: Variant) -> Variant:
	if Score.compare(target, 0) <= 0 or Score.compare(score, target) <= 0:
		return 0
	var excess: Variant = Score.subtract(score, target)
	return Score.divide(Score.multiply(excess, 100), target)


static func weights(xp: Variant) -> Dictionary:
	var curve: Array = config.rarity
	var percent := 200 if Score.compare(xp, 100) >= 0 else 100 + int(xp)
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


static func initial(revised := false, run_id := "") -> Dictionary:
	var result := {"earned": 0, "spent": 0, "award": 0, "slots": 0, "amplifier": 0,
		"reservoir": 0, "rerolls": 0, "letter": "", "catalyst": "", "sold": []}
	if revised:
		result.merge({"revision": 2, "upgrade_this_stage": "", "revelation_uses": 0,
			"amplification_uses": 0, "monogram": "", "run_id": run_id, "reward_locked": false})
	return result


static func revised(state: Dictionary) -> bool:
	return state.get("revision", 1) == 2


static func is_permanent(item: String) -> bool:
	return item in ["slots", "amplifier", "reservoir"]


static func catalog(state: Dictionary) -> Dictionary:
	return config.revision_2 if revised(state) else config


static func valid(state: Dictionary) -> bool:
	for key in ["earned", "spent", "award"]:
		if not Score.is_canonical(state.get(key)):
			return false
	for key in ["slots", "amplifier", "reservoir", "rerolls"]:
		if not state.get(key) is int or state[key] < 0:
			return false
	if Score.compare(state.spent, state.earned) > 0 or Score.compare(state.award, state.earned) > 0 or state.slots > config.slots.size() or \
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
	if state.has("revision"):
		if not revised(state) or state.get("upgrade_this_stage") not in ["", "slots", "amplifier", "reservoir"]:
			return false
		for key in ["revelation_uses", "amplification_uses"]:
			if not state.get(key) is int or state[key] < 0:
				return false
		var monogram: Variant = state.get("monogram")
		if not monogram is String or (not monogram.is_empty() and (monogram.length() != 1 or not monogram in config.revision_2.consonants)):
			return false
		if not state.get("run_id") is String or not state.get("reward_locked") is bool:
			return false
	return true


static func balance(state: Dictionary) -> Variant:
	return Score.subtract(state.get("earned", 0), state.get("spent", 0))


static func price(state: Dictionary, item: String) -> int:
	var prices := catalog(state)
	if revised(state) and ((is_permanent(item) and not state.upgrade_this_stage.is_empty()) or (item == "reroll" and state.reward_locked)):
		return -1
	match item:
		"letter_pack", "blank_pack", "catalyst_pack":
			return -1 if item in state.sold or state.letter.is_empty() else int(prices[item][0])
		"slots", "amplifier", "reservoir":
			return -1 if state[item] >= config[item].size() else int(prices[item][state[item]])
		"reroll":
			return int(prices.reroll[0]) + int(prices.reroll[1]) * int(state.rerolls)
	return -1
