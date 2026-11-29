# M5.10.1 calibration study

## Paired organic runs

Four Normal runs, seeds 10000–10003, used the full catalog, no starting Boons, the resource policy, and 7,000 solver nodes per search with at most 12 retained moves. The shop policy tried amplifier, offer slots, letter packs and Catalyst packs, in that order. The terminal horizon was Stage 20. Each policy saw only current game state. The changed target can also change XP, rarity, purchases and ensuing build paths.

| Curve | Reached stages by seed | Cleared 8 | Cleared 12 | Cleared 20 | Highest run score | Largest move |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| ascension-v1 | 14, 12, 10, 13 | 4/4 | 2/4 | 0/4 | 8,055 | 324 |
| ascension-v2 | 12, 8, 13, 10 | 3/4 | 1/4 | 0/4 | 7,360 | 609 |
| ascension-steep | 11, 8, 10, 8 | 2/4 | 0/4 | 0/4 | 5,182 | 261 |
| ascension-extreme | 9, 8, 8, 8 | 1/4 | 0/4 | 0/4 | 3,024 | 247 |

Calibration selected ascension-v2. It raised targets while allowing seed 10002 to build a stronger trajectory than on the original curve. That seed reached Stage 13 with 7,360 and a 609-point move. It cleared Stage 12 at 1.41× target and ended at 0.88×. Its largest direct score receipt across the run was Microarchitecture with 1,347 points, ahead of Clockwork (466) and Confluence (394). Seed 10000 reached Stage 12 at 0.83× after clearing Stage 8 at 2.32×. The two steeper variants ended most runs around the Stage 8–10 transition. This sample supports using the moderate increase for the next playtest.

## Controlled starting-build comparisons

Seeds 10000 and 10001 ran under ascension-v2 with a Stage 50 maximum, the same node/candidate budgets, and the policies below. Except for the ordinary control, selected starting Boons were preloaded. Later rewards were earned normally, so these are controlled starting conditions rather than isolated per-effect multipliers. The ordinary control restricted rewards to non-scoring utility, removed enchantments, and disabled Blessings. Bounded search can miss legal moves, and these results do not establish human difficulty.

| Build and policy | Reached stages | Clear 12 / 20 / 30 / 50 | XP earned by seed | XP spent by seed | Rerolls | Upgrades | Largest move |
| --- | --- | --- | --- | --- | ---: | ---: | ---: |
| Ordinary · greedy, no powers | 5, 5 | 0/2 / 0/2 / 0/2 / 0/2 | 623 / 847 | 0 / 0 | 0 | 0 | 75 |
| Fixed · Overclock, Vocalist, Consonance, greedy | 6, 13 | 1/2 / 0/2 / 0/2 / 0/2 | 1,125 / 2,202 | 0 / 0 | 0 | 0 | 332 |
| Linear · Invocation, Microarchitecture, Double Helix, lexical | 15, 16 | 2/2 / 0/2 / 0/2 / 0/2 | 3,493 / 6,400 | 350 / 375 | 0 | 5 | 1,060 |
| Spatial · Architect, Binary, Trinity, spatial | 11, 10 | 0/2 / 0/2 / 0/2 / 0/2 | 1,402 / 2,188 | 560 / 535 | 0 | 1 | 354 |
| Bag · Replicator, Commission, Expansion Engine, frontier | 11, 13 | 1/2 / 0/2 / 0/2 / 0/2 | 919 / 2,027 | 900 / 1,080 | 0 | 1 | 462 |
| XP · Capital, Compound Interest, Liquidity, resource | 18, 20 | 2/2 / 0/2 / 0/2 / 0/2 | 56,254 / 35,638 | 1,135 / 1,195 | 36 | 4 | 28,579 |
| Multiplier · Arcane Circuit, Perpetual Recycling, Grand Finale, resource | 12, 15 | 1/2 / 0/2 / 0/2 / 0/2 | 2,175 / 3,648 | 590 / 665 | 0 | 3 | 816 |
| Copy/repeat · Overclock, Mirror, Echo Chamber, Efficiency Core, Spotlight, combo | 12, 16 | 1/2 / 0/2 / 0/2 / 0/2 | 2,976 / 3,619 | 625 / 625 | 0 | 2 | 792 |
| Mixed · Grand Finale, Mirror, Arcane Circuit, Perpetual Recycling, Work Hardening, combo | 16, 17 | 2/2 / 0/2 / 0/2 / 0/2 | 3,629 / 7,089 | 1,000 / 1,025 | 0 | 1 | 5,280 |

All runs in both experiments ended by missing the target. No controlled run cleared Stage 20. The late horizons are therefore measured zero-survival observations for these policies. None reached the scientific-notation display threshold. A solver with budget exhaustion can miss scoring moves on large boards, so a low result does not prove that the build itself was incapable of improvement.

**Linear trajectory.** The second linear start cleared Stage 12 at 2.59× target and fell to 0.71× at Stage 16. Microarchitecture ended at +269 per placement and Double Helix at +145. Recorded direct phase points were 11,617 and 7,480 respectively. Substantial linear growth still lost ground.

**Economic trajectory.** The XP builds reached Stages 18 and 20. The latter was at 29.09× target on Stage 12 and 0.73× at Stage 20. Its Capital phase receipt totaled 223,433, ahead of Liquidity (69,333) and Score Amplifier (62,099). In the other seed, an earned Echo Chamber added 156,549 phase points by copying Capital. These payouts are produced by documented XP spending and score rules. Rising targets, spending and move quality affected their trajectory. No repeatable zero-cost transaction or same-action recursive payout was observed.

**Copy and multiplier trajectory.** The stronger mixed start achieved 3.20× on Stage 12, a 5,280-point best move, and 0.76× at Stage 17. Mirror copying Grand Finale produced 13,322 phase points across the run. Echo Chamber later added 5,864 from the same target. Arcane Circuit finished at 1.2761×. This is evidence of synergy and one-turn amplification, rather than evidence that the agent can maintain the theoretical late exponential envelope.

## Arithmetic horizon probes

These projections illustrate growth rates only. The baseline is 180 stage points. The linear model adds 60 stage points per completed stage. The compound illustration applies 1.60× per stage and a best-case illustration 2.25×. The models do not generate words, buy rewards, or survive intermediate stages automatically.

| Stage | Calibrated Normal target | Fixed ratio | Linear ratio | 1.60× compound ratio | 2.25× compound ratio |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 12 | 1,000 | 0.18× | 0.84× | 31.7× | 1.35e+3× |
| 20 | 45,042 | 0.00400× | 0.0293× | 30.2× | 1.96e+4× |
| 30 | 33,962,910 | 0.00000530× | 0.0000565× | 4.40× | 8.66e+4× |
| 50 | 151,277,415,827,566 | 1.19e-12× | 2.06e-11× | 0.0120× | 2.15e+5× |

## Reproduction

Example organic comparison command:

    godot_console --headless --path . --script tools/simulate_runs.gd -- --format=infinite --curve=ascension-v2 --horizon=20 --seed=10000 --count=4 --difficulty=normal --budget=7000 --limit=12 --strategy=resource --shop=amplifier,slots,letter_pack,catalyst_pack

Repeat with ascension-v1, ascension-steep and ascension-extreme. Controlled runs use the same tool with --horizon=50 --count=2 and starting Boons selected by the table. The original JSONL logs under builds/m5101 include settings, per-stage scores, target data, receipts and outcomes. See [the target audit](INFINITE_TARGET_AUDIT.md) for exact targets through Stage 50 and [Boon scaling](BOON_SCALING_AUDIT.md) for the complete audit.

For the controlled variants, add the following flags to the common format, curve, seed range, two-run count, node budget, and Stage 50 horizon:

| Build | Strategy and shop flags |
| --- | --- |
| Ordinary | --strategy=greedy --boons=steward,deep_reserves --exclude-boons=monogram --enchantments= --no-powers |
| Fixed | --strategy=greedy --no-powers |
| Linear | --strategy=lexicographer --shop=letter_pack |
| Spatial | --strategy=architect --shop=slots,letter_pack |
| Bag | --strategy=frontier --shop=letter_pack,catalyst_pack |
| XP | --strategy=resource --shop=amplifier,slots,reroll |
| Multiplier | --strategy=resource --shop=amplifier,letter_pack |
| Copy/repeat | --strategy=combo --shop=amplifier,slots |
| Mixed | --strategy=combo --shop=amplifier,slots,letter_pack |

Set --starting-boons to the IDs corresponding to the named starting loadout. The combo policy assigns Mirror to the first eligible owned target. Rerunning organic seed 10002 twice with final source reproduced Stage 13, 7,360 points, and the same checkpoint digest.

No Boon was changed. A full human playtest under the calibrated rules remains the next acceptance check. More paired seeds and long-horizon strategies are needed before drawing conclusions about Stage 20+ pacing.
