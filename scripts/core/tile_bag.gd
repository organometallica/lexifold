class_name LexifoldTileBag
extends RefCounted

# Draw from the end of the queue. Empty recipes represent blanks.
const CATALYST_PREFIX := "catalyst:"
var cycle: int = 0
var remaining_recipes: Array[String] = []


static func recipe_letter(recipe: String) -> String:
	return recipe.trim_prefix(CATALYST_PREFIX)


func refill(rules: LexifoldRulesContent, rng: LexifoldStableRng) -> void:
	remaining_recipes = rules.supply()
	rng.shuffle(remaining_recipes)


func draw(rules: LexifoldRulesContent, rng: LexifoldStableRng) -> String:
	if remaining_recipes.is_empty():
		refill(rules, rng)
	return remaining_recipes.pop_back()


func opening_rack(rules: LexifoldRulesContent, rng: LexifoldStableRng) -> Array[String]:
	var recipes: Array[String] = []
	for attempt in rules.number("opening_attempts"):
		refill(rules, rng)
		recipes.clear()
		var vowels := 0
		var consonants := 0
		for slot in rules.number("rack_size"):
			var recipe := draw(rules, rng)
			recipes.append(recipe)
			if not recipe.is_empty():
				if recipe in "AEIOU":
					vowels += 1
				else:
					consonants += 1
		if vowels >= rules.number("opening_min_vowels") and \
				consonants >= rules.number("opening_min_consonants"):
			break
	return recipes


func draw_standard(rules: LexifoldRulesContent, rng: LexifoldStableRng,
		rack: LexifoldRack, difficulty: int, stage: int) -> String:
	if remaining_recipes.is_empty():
		remaining_recipes = rules.supply()
		cycle += 1
	var counts: Dictionary[String, int] = {}
	for recipe in remaining_recipes:
		counts[recipe] = counts.get(recipe, 0) + 1
	var letters: Array[String] = []
	for tile in rack.tiles:
		letters.append("" if tile.is_blank else tile.letter)
	var policy := rules.draw_policy
	var schedule: Array = policy.strength[difficulty]
	var strength := int(schedule[mini(stage, schedule.size() - 1)])
	var mass: Dictionary[String, int] = {}
	var total := 0
	var order := "ABCDEFGHIJKLMNOPQRSTUVWXYZ".split("")
	order.append("")
	for letter in "ABCDEFGHIJKLMNOPQRSTUVWXYZ":
		var catalyst := CATALYST_PREFIX + letter
		if counts.has(catalyst):
			order.append(catalyst)
	for recipe in order:
		if counts.has(recipe):
			total += counts[recipe] * standard_weight(recipe_letter(recipe), letters, strength, policy)
			mass[recipe] = total
	var sample := rng.below(total)
	for recipe in order:
		if mass.has(recipe) and sample < mass[recipe]:
			remaining_recipes.erase(recipe)
			return recipe
	assert(false, "Standard sampler must select an available recipe")
	return ""


@warning_ignore("integer_division")
static func standard_weight(recipe: String, letters: Array[String], strength: int,
		policy: Dictionary) -> int:
	var vowels := 0
	for letter in letters:
		if not letter.is_empty() and letter in "AEIOU":
			vowels += 1
	var size_after := letters.size() + 1
	var denominator := int(policy.vowel_band_denominator)
	var lower := int(policy.vowel_band_low) * size_after / denominator
	var upper := (int(policy.vowel_band_high) * size_after + denominator - 1) / denominator
	if not recipe.is_empty() and recipe in "AEIOU":
		vowels += 1
	var vowel_penalty := maxi(0, lower - vowels) + maxi(0, vowels - upper)
	var matches := 0 if recipe.is_empty() else letters.count(recipe)
	var penalty := int(policy.vowel_penalty_factor) * vowel_penalty + maxi(0, matches - int(policy.free_matching_copies))
	var base := int(policy.base_weight)
	return clampi(base * base / (base + strength * penalty), int(policy.minimum_weight), base)
