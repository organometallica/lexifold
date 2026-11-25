# M3.3 solver performance and balance report

## Reproduction

Run after Godot import. These are local development commands and produce one JSONL settings record plus one record per run.

    godot --headless --path . --script res://tools/simulate_runs.gd -- --strategy=all --difficulty=all --count=8 --seed=10000 --budget=3000 --limit=16
    godot --headless --path . --script res://tools/simulate_runs.gd -- --strategy=resource --difficulty=normal --count=8 --seed=10000 --budget=3000 --limit=16 --no-powers
    godot --headless --path . --script res://tools/simulate_runs.gd -- --strategy=greedy --difficulty=normal --count=8 --seed=10000 --budget=3000 --limit=16 --no-powers --boons=
    godot --headless --path . --script res://tools/simulate_runs.gd -- --strategy=greedy --difficulty=normal --count=8 --seed=10000 --budget=3000 --limit=16 --enchant-first
    godot --headless --path . --script res://tools/simulate_runs.gd -- --bench
    godot --headless --path . --script res://tools/simulate_runs.gd -- --probe=0 --budget=30000 --limit=4
    godot --headless --path . --script res://tools/simulate_runs.gd -- --strategy=resource --difficulty=normal --count=1 --seed=10003 --budget=3000 --limit=16 --trace

Optional overrides include --targets, --strengths (single Easy or Normal), --boons and --blessings as comma-separated lists. Overrides are process-local. The settings record includes the chosen values and bundled content hashes. Trace emits coordinates, IDs, blank assignments, action journal and a checkpoint fingerprint independently of runtime measurements. Normal resource seed 10003 matched the matrix fingerprint byte-for-byte on a separate invocation.

## Strategy policies

- Random chooses among the first 16 legal candidates using a separate simulation RNG.
- Greedy chooses the highest score found in a 3,000-node scan.
- Architect ranks the first 16 using score, Junction and Nexus events, and open contacts around new cubes. It prefers compatible offered Boons.
- Lexicographer ranks the first 16 using score, primary length and rack use.
- Frontier ranks the first 16 using score and cubes beyond the previous bounds.
- Resource searches like Greedy. It doubles a move worth at least 18 when below target and able to pay. It tries Renewal after an unsuccessful search and the free exchange, and favors resource Boons.

All use the free exchange on an empty candidate set, then Pass if recovery still yields no candidate. They use the real validator, consume no future draws, and only see sealed rewards when available. Agents take the first offer unless their deterministic preference matches something else. The enchantment experiment instead picks the first legal enchantment and its first eligible tile. These choices approximate policies, and first-offer bias affects acquisition frequency.

## Performance

Godot 4.7.2 on the Windows development workstation, nine trials per fixture, Any mode, 75,000 work units.

| Fixture | Cubes | Median ms | Max ms | Status |
| --- | ---: | ---: | ---: | --- |
| Opening | 0 | 0.170 | 0.292 | Found |
| CAT | 3 | 0.214 | 0.272 | Found |
| Extended branches | 15 | 0.213 | 0.343 | Found |
| Dense word square | 28 | 0.179 | 0.219 | Found |
| Dense navigation fixture | 210 | 469.604 | 478.490 | Incomplete |

Godot's process static peak was 79,286,897 bytes across these trials. It includes the engine, dictionary, snapshot data and index, so it is not a solver-only allocation measure. Scripted rendered tests orbited the 210-cube board and changed visibility while its worker ran. They verified unchanged state and a stable search revision. Continuous frame-time profiling and measurements on mobile hardware remain open.

## Paired run matrix

The primary matrix has 144 runs across eight shared seeds, all six strategies and three difficulties. Targets remained 40/65/90/125/165. A 3,000-node decision budget, much smaller than the desktop Reveal budget, intentionally bounds each agent. It leaves many scans incomplete. Of 3,702 searches, 3,100 found a legal placement, 602 finished with no candidate before the budget, and zero certified a stall. There were 224 free exchanges, 350 passes, 4,981 Junctions and 218 Nexuses. Final boards averaged 66.8 cubes and peaked at 110. The matrix consumed 79.18 summed run seconds, with 74.32 seconds in search under concurrent workstation load.

| Strategy | Runs | Wins | Score per turn |
| --- | ---: | ---: | ---: |
| Random | 24 | 0 | 15.43 |
| Greedy | 24 | 3 | 22.38 |
| Architect | 24 | 10 | 24.34 |
| Lexicographer | 24 | 5 | 23.18 |
| Frontier | 24 | 7 | 23.70 |
| Resource | 24 | 6 | 25.74 |

Easy and Normal each won 11/48. Hard won 9/48. Per-stage success among arrivals was 144/144, 134/144, 90/134, 63/90 and 31/63. The overall win fraction was 21.5%. A descriptive resampling interval that treats each of the eight seeds as a block was roughly 10% to 35% (20,000 resamples). With only eight related seeds and deliberately bounded search, the interval describes the sampled policies and is not a human-win estimate.

The settings and per-run output include score distributions, mastery, rank of failure, rack vowel histograms, rare-letter use, reward IDs, resource changes, effect triggers and phase-local deltas. In the primary matrix the agents used Amplification 57 times and Renewal 28 times, spent 276 Insight and gained 608. Architect accounted for 4,980 phase-local points across rewarded moves, Frontier for 2,085, and Amplification for 1,821. These are ordered incremental contributions, not counterfactual causal estimates.

## Matched Normal experiments

| Policy | Wins / 8 | Score per turn |
| --- | ---: | ---: |
| Resource with Blessings | 3 | 25.90 |
| Same resource strategy without Blessings | 1 | 22.31 |
| Greedy with ordinary offer choice | 1 | 23.23 |
| Greedy with Boon pool disabled | 0 | 22.33 |
| Greedy prioritizing enchantments | 0 | 21.56 |

The enchantment-policy run acquired 24 enchantments across all five effects. Gilded added 78 phase-local points, Resonant 78 and Volatile 40. These numbers are sensitive to the first-eligible-tile policy and who survived long enough to acquire rewards. No resource loop or below-minimum payment was observed. The small comparisons do not establish a dominant build or an underpowered enchantment.

Keep production parameters unchanged for the next human playtest. The observed Stage 3 and Stage 5 declines justify a closer look at rack recovery and geometry, and the Stage 4 human defeat is one additional observation. Before proposing target changes, repeat the paired study with broader node budgets and less biased offer selection. Continue to track incomplete searches separately from actual stalls.
