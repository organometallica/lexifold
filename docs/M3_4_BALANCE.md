# M3.4 comparative balance report

The human M3.3 playtest won Normal with Bronze in Stage 5 and reported Frontier as strategically important. The simulations below evaluate reproducible agent behavior. They do not estimate human win rates.

## Reproduce

Run the following with Godot 4.7.2 after importing the project. Each result includes config hashes, stage profiles, sequential action receipts, score distributions, search outcomes, geometry, levels, and a replay fingerprint. Trace adds placement coordinates, tile IDs and the authoritative action journal.

    godot --headless --path . --script res://tools/simulate_runs.gd -- --format=classic --strategy=all --difficulty=all --seed=10001 --count=4 --budget=3000 --limit=16
    godot --headless --path . --script res://tools/simulate_runs.gd -- --format=standard --strategy=all --difficulty=all --seed=10001 --count=4 --budget=3000 --limit=16
    godot --headless --path . --script res://tools/simulate_runs.gd -- --format=extended --strategy=all --difficulty=all --seed=10001 --count=4 --budget=3000 --limit=16
    godot --headless --path . --script res://tools/simulate_runs.gd -- --format=extended --strategy=frontier --difficulty=all --seed=10001 --count=4 --budget=3000 --limit=16 --exclude-boons=frontier
    godot --headless --path . --script res://tools/simulate_runs.gd -- --format=extended --strategy=frontier --difficulty=all --seed=10001 --count=4 --budget=3000 --limit=16 --exclude-boons=frontier --starting-boons=frontier
    godot --headless --path . --script res://tools/simulate_runs.gd -- --format=extended --strategy=resource --difficulty=all --seed=10001 --count=4 --budget=3000 --limit=16 --no-powers
    godot --headless --path . --script res://tools/simulate_runs.gd -- --format=extended --strategy=architect --difficulty=all --seed=10002 --count=2 --budget=9000 --limit=24 --prefer-upgrades

The first three commands form a 216-run paired matrix across four seeds, all six M3.3 policies and Easy, Normal and Hard. The following commands add 24 controlled Frontier runs, 12 resource-policy runs and six higher-budget upgrade-priority runs. The historical pilot used targets 40/65/90/125/165/185/205/225 and the earlier M3.3 strategy reward preferences. The pilot-to-final comparison is descriptive because both the preset and preferences changed. All starting-Boons and pool exclusions are simulation controls only.

A traced Classic Normal resource run at seed 10003 matched the original M3.3 fingerprint. A traced Extended Easy architect run at seed 10002 matched the higher-budget cohort fingerprint and won in 48 turns. Re-run it with the last command above using --difficulty=easy --count=1 --trace.

## Progression and rewards

| Format | Wins / 72 | Easy / Normal / Hard wins (each out of 24) | Points/turn | Mean turns | Largest board |
| --- | ---: | --- | ---: | ---: | ---: |
| Classic | 23 | 9 / 7 / 7 | 24.04 | 24.8 | 107 |
| Standard | 8 | 4 / 2 / 2 | 21.48 | 24.0 | 107 |
| Extended | 0 | 0 / 0 / 0 | 21.76 | 25.2 | 134 |

Stage successes among arrivals in Classic were 72/72, 68/72, 48/68, 37/48 and 23/37. Expanded Standard and Extended shared 72/72, 68/72, 45/68, 31/45 and 8/31. Extended then cleared 3/8 on Stage 6 and 3/3 on Stage 7. Stage 8 scores were 75, 153 and 164 against 195. The six-run higher-budget architect cohort reached Stage 6 four times, took six upgrades and won twice, with final stage scores of 216 and 217. This non-paired sensitivity cohort uses different search and upgrade choices, so neither change alone explains the difference.

Extended's primary cohort earned 30 Bronze, 41 Silver and 159 Gold stage results, alongside 72 failures. It used 122 free exchanges and 186 passes, with 326 incomplete searches and no certified stalls. Incompleteness is common at the small agent budget and can produce a pass even when a legal move exists. The resource policy averaged 22.93 points per turn and reached Stage 6 twice. The same seed policy with paid powers disabled averaged 18.85 and never reached Stage 6. That comparison includes legitimate divergences in draws after paid exchanges.

In the 72-run Extended cohort, eight upgrades were selected (six Gravity Well and two Crossroads). The agents selected Deep Reserves 41 times and Vowel Harmony 17 times. Crossroads triggered 31 times for 235 phase-local points. Vowel Harmony triggered 31 times for 155. Gravity Well triggered seven times for 20. In the higher-budget group Crossroads contributed 274 points and Gravity Well 33. Since the fallback picks the first offered option, acquisition frequency is strongly affected by offer ordering and policy. An infrequent effect in this sample is a playtest question.

## Controlled Frontier comparison

Both conditions used the Extended frontier policy, four seed pairs per difficulty, identical legal action rules and a pool excluding Frontier. One side received Frontier before the opener, and the other did not. Thus the starting trait differed while future offer eligibility stayed aligned. Boards and future draws can diverge when the assignment changes the policy's decisions. The experiment tests the whole policy response to early access, not acquisition at a normal reward boundary.

| Measure | Start with Frontier | Control |
| --- | ---: | ---: |
| Wins / 12 | 2 | 0 |
| Reached Stage 6 | 5 | 1 |
| Points per turn | 27.59 | 21.79 |
| Mean bounding X × Y × Z | 32.75 × 13.92 × 3.92 | 24.08 × 12.17 × 3.92 |
| Mean bounding volume | 1,963 | 1,215 |
| Mean density | 10.8% | 12.4% |
| Mean branch points (at least three face neighbors) | 36.8 | 26.4 |
| Mean branch ends | 15.3 | 12.3 |
| Junctions / Nexuses | 666 / 19 | 466 / 14 |

Frontier contributed 1,551 points in 221 eligible turns, averaging 7.02 points per trigger and 129.25 per run. Its phase-local share was 13.6% of total score. Summed per stage, its contributions were 444 / 267 / 231 / 201 / 192 / 81 / 78 / 57. Later totals also reflect attrition. Eleven of twelve paired runs gained total score with early Frontier, with paired deltas from −57 to +931. A single valid placement can extend both ends of its legal axis, but its anchored line fixes the other two coordinates inside the old bounds. Each new outlying cube is awarded once and the per-turn cap remains +12. Frontier has one level. Review found no duplicate scoring or resource loop.

For comparison, the default Extended architect agents averaged bounding volume 944, density 13.1% and 28.6 branch points. Lexicographer averaged 959, 13.6% and 28.2. Resource averaged 971, 15.2% and 23.2. These groups differ in policy and Boon access. The differences suggest useful geometry objectives to observe in human play, without establishing what any single reward caused.

## Prioritized recommendations

1. Repeat paired comparisons with broader budgets and more than four seeds per stratum. Separate reward-policy and catalog effects from rarity dilution before revising Stage 5.
2. Keep Frontier at +3 per cube, capped at +12, for the next playtest. Compare normal-time acquisition with an experimental +2 or +10 cap only if humans repeatedly observe dominance over comparable offered alternatives.
3. Investigate clearer opportunities to use Gravity Well and underrepresented lexical effects before reducing productive spatial rewards. Test expansion rarity, then upgrade frequency, separately.
4. Retain 175/185/195 as provisional Extended targets. Both final-stage successes occurred with broader search and preferential upgrades. Human fatigue, rack recovery and difficulty need assessment before choosing a final format.

The main sample uses four shared seeds and bounded, lexicon-aware agents. No production targets, Frontier parameters, assistance strengths or solver limits were changed based on these pilot results.
