extends SceneTree

const Economy := preload("res://scripts/systems/xp_economy.gd")
const FORMAT := LexifoldRunState.Mode.STANDARD


func _initialize() -> void:
	var rules := LexifoldRulesContent.load_bundled().formatted("standard")
	var lexicon := LexifoldLexicon.load_bundled()
	var summary := {"sets": 0, "transitions": 0, "rng_advanced": 0, "fallback": 0,
		"full_repeated": 0, "full_expected": 0.0, "replication": 0, "save_roundtrips": 0,
		"offers": {}, "rarity": {}, "categories": {}}
	for seed_value in range(11000, 11300):
		var run := LexifoldRunController.start(seed_value, rules, lexicon, FORMAT, seed_value % 3, true, true, true, true)
		var previous: Array = []
		for stage in 4:
			var state := run.read_state()
			state.phase = LexifoldRunState.Phase.REWARD
			state.economy.award = [0, 20, 50, 100][(stage + seed_value) % 4]
			state.economy.earned = maxi(state.economy.earned, state.economy.award)
			state.economy.slots = seed_value % 4
			state.economy.reward_locked = false
			state.pending_offers.clear()
			run = LexifoldRunController.new(state, rules, lexicon)
			var replay := LexifoldRunController.resume(run.save_bytes(), rules, lexicon)
			var before := state.reward_rng.state
			run._seal_economy_offers()
			replay._seal_economy_offers()
			var result := run.read_state()
			var offers := result.pending_offers
			var entry: Dictionary = result.diagnostics.back().detail
			summary.sets += 1
			summary.rng_advanced += int(result.reward_rng.state != before)
			summary.replication += int(run.save_bytes() == replay.save_bytes())
			var restored := LexifoldRunController.resume(run.save_bytes(), rules, lexicon)
			summary.save_roundtrips += int(restored != null and restored.save_bytes() == run.save_bytes())
			if not previous.is_empty():
				summary.transitions += 1
				var full := offers.size() == previous.size()
				var full_chance := 1.0 if full else 0.0
				var exact := LexifoldRunController.resume(replay.save_bytes(), rules, lexicon)
				exact._state.pending_offers.clear()
				for key in entry.pools.size():
					var slot: Dictionary = entry.pools[key]
					var wanted := String(previous[key].id) if key < previous.size() else ""
					full = full and wanted == offers[key].id
					full_chance *= _probability(exact, slot, wanted)
					if key < previous.size():
						exact._state.pending_offers.append(previous[key])
				summary.full_repeated += int(full)
				summary.full_expected += full_chance
			var candidate_run := LexifoldRunController.resume(run.save_bytes(), rules, lexicon)
			candidate_run._state.pending_offers.clear()
			for index in entry.pools.size():
				var pool: Dictionary = entry.pools[index]
				var offer: Dictionary = offers[index]
				var cat: String = pool.category
				summary.fallback += int(pool.requested != cat)
				summary.offers[offer.id] = int(summary.offers.get(offer.id, 0)) + 1
				var rank := String(offer.rarity) if not String(offer.rarity).is_empty() else "enchantment"
				summary.rarity[rank] = int(summary.rarity.get(rank, 0)) + 1
				if not summary.categories.has(cat):
					summary.categories[cat] = {"draws": 0, "eligible_min": 999, "eligible_max": 0,
						"eligible_total": 0, "repeats": 0, "expected": 0.0, "comparisons": 0, "rarity_totals": {"common": 0, "uncommon": 0, "rare": 0}}
				var stats: Dictionary = summary.categories[cat]
				stats.draws += 1
				stats.eligible_min = mini(stats.eligible_min, pool.eligible)
				stats.eligible_max = maxi(stats.eligible_max, pool.eligible)
				stats.eligible_total += pool.eligible
				for r in pool.rarity_counts:
					stats.rarity_totals[r] += pool.rarity_counts[r]
				if index < previous.size() and previous[index].category == cat:
					stats.comparisons += 1
					stats.repeats += int(offer.id == previous[index].id)
					stats.expected += _probability(candidate_run, pool, previous[index].id)
				candidate_run._state.pending_offers.append(offer)
			previous = offers.duplicate(true)
			var selected := posmod(seed_value + stage, mini(3, offers.size()))
			var choice: Dictionary = offers[selected]
			if not run.choose_reward(selected, choice.targets[0] if choice.kind == "enchantment" else 0, result.revision):
				printerr("Unexpected reward rejection")
				quit(1)
				return
			if not run.start_next_stage(run.read_state().revision):
				quit(1)
				return
	print(JSON.stringify(summary))
	quit(0 if summary.replication == summary.sets and summary.save_roundtrips == summary.sets and summary.rng_advanced == summary.sets else 1)


func _probability(run: LexifoldRunController, pool: Dictionary, wanted: String) -> float:
	var ids := run._economy_candidates(pool.category)
	if wanted not in ids:
		return 0.0
	var rank := "common" if pool.category == "enchantment" else run._offer_rarity(wanted)
	var counts := run._reward_pool_summary(pool.category, ids, pool.requested)
	var total := 0
	for rarity in counts.weights:
		total += int(counts.weights[rarity])
	return float(counts.weights[rank]) / total / counts.rarity_counts[rank]
