extends SceneTree

const SAMPLES := 5000
const FIRST_SEED := 10000
const VOWELS := "AEIOU"
const RARE := "JQXZ"
const RETAINED := ["", "BCD", "AEI", "SS_"]

var _rules: LexifoldRulesContent
var _failures := 0


func _initialize() -> void:
	_rules = LexifoldRulesContent.load_bundled()
	if _rules == null:
		quit(1)
		return
	print("difficulty,stage,context,samples,mean_vowels,no_vowels_pct,no_consonants_pct,repeated_pct,triples_pct,rare_draw_pct,usable_band_pct,vowel_histogram")
	for difficulty in 3:
		for stage in _rules.stages.size():
			for context: String in RETAINED:
				_sample(difficulty, stage, context)
	print("Finite accounting failures: %d" % _failures)
	quit(1 if _failures else 0)


func _sample(difficulty: int, stage: int, faces: String) -> void:
	var histogram: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0]
	var vowel_sum := 0
	var no_consonants := 0
	var repeats := 0
	var triples := 0
	var rare_draws := 0
	var slots_drawn := 0
	var usual_band := 0
	for seed_value in range(FIRST_SEED, FIRST_SEED + SAMPLES):
		var rack := LexifoldRack.new()
		var bag := LexifoldTileBag.new()
		bag.remaining_recipes = _rules.supply()
		bag.cycle = 1
		var rng := LexifoldStableRng.new(seed_value)
		for label in faces.split("", false):
			var recipe := "" if label == "_" else label
			bag.remaining_recipes.erase(recipe)
			_add(rack, recipe)
		while rack.tiles.size() < _rules.number("rack_size"):
			var size_before := bag.remaining_recipes.size()
			var recipe := bag.draw_standard(_rules, rng, rack, difficulty, stage)
			_failures += int(bag.remaining_recipes.size() != size_before - 1)
			slots_drawn += 1
			rare_draws += int(not recipe.is_empty() and recipe in RARE)
			_add(rack, recipe)
		var vowels := 0
		var consonants := 0
		var counts: Dictionary[String, int] = {}
		var max_count := 0
		for tile in rack.tiles:
			if tile.is_blank:
				continue
			if tile.letter in VOWELS:
				vowels += 1
			else:
				consonants += 1
			counts[tile.letter] = counts.get(tile.letter, 0) + 1
			max_count = maxi(max_count, counts[tile.letter])
		histogram[vowels] += 1
		vowel_sum += vowels
		no_consonants += int(consonants == 0)
		repeats += int(max_count >= 2)
		triples += int(max_count >= 3)
		usual_band += int(vowels >= 2 and vowels <= 4)
		var actual := bag.remaining_recipes.duplicate()
		for tile in rack.tiles:
			actual.append(tile.letter)
		actual.sort()
		var expected := _rules.supply()
		expected.sort()
		_failures += int(actual != expected)
	print("%s,%d,%s,%d,%.4f,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%s" % [
		["Easy", "Normal", "Hard"][difficulty], stage + 1, faces if not faces.is_empty() else "empty",
		SAMPLES, float(vowel_sum) / SAMPLES, 100.0 * histogram[0] / SAMPLES,
		100.0 * no_consonants / SAMPLES, 100.0 * repeats / SAMPLES, 100.0 * triples / SAMPLES,
		100.0 * rare_draws / slots_drawn, 100.0 * usual_band / SAMPLES,
		"/".join(histogram.map(func(count: int) -> String: return str(count)))])


func _add(rack: LexifoldRack, recipe: String) -> void:
	rack.tiles.append(LexifoldTile.new(rack.tiles.size() + 1, recipe,
		_rules.letter_value(recipe), recipe.is_empty()))
