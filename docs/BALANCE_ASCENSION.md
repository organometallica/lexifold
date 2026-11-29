# Ascension balance probe

This comparison used the bundled dictionary and seeds 10000–10002 on Normal. The resource strategy ranks legal candidates, tries Renewal when stalled, and buys amplifier, offer slots, letter packs and Catalyst packs in that order. Each search used at most 7,000 nodes and retained 12 candidates. Infinite runs had a 15-stage search horizon. A search budget can miss legal candidates and stronger lines. There were no horizon survivors.

| Format and reward pool | Stages reached by seed | Final run scores | Best move | Offers and distinct identities |
| --- | --- | --- | ---: | --- |
| Extended baseline | 8, 8, 4 | 2,421 / 2,127 / 850 | 204 | 103 / 25 |
| Infinite, baseline Boons and enchantments | 10, 9, 4 | 2,959 / 2,300 / 850 | 204 | 121 / 26 |
| Infinite, expanded | 14, 12, 10 | 8,055 / 5,118 / 3,568 | 324 | 207 / 85 |

The Expanded run with seed 10000 placed 241 cubes. Its best individual move was 259. The 324-point move came from seed 10002. The most frequent expanded offer identities each appeared six times. Recycling Contract, Stockpile, Fulcrum and Lucent shared that frequency. Both Stage 8 Extended runs won and the remaining Extended run failed. The six Infinite runs were defeated.

Reproduce with tools/simulate_runs.gd, using the three seeds, --strategy=resource --difficulty=normal --budget=7000 --limit=12 --revised --shop=amplifier,slots,letter_pack,catalyst_pack. Switch among --format=extended, --format=infinite --horizon=15, and the latter with --boons limited to the original 19 and --enchantments=gilded,catalyst,growth,volatile,resonant. Monogram remains in the baseline eligibility. Logs are under builds/m510.

A separate synthetic Stage 50 fixture uses a 730-cube board and two preloaded stored factors to score 3.60 × 10³⁷ on a legal CAT. This fixture verifies the representation, scoring and graphical pipeline. The Stage 101 headless fixture verifies exact target comparison, XP and normal reward progression to Stage 102. No naturally simulated run reached scientific notation in this sample.

Three seeds and one strategy do not establish human difficulty or long-run viability. The current targets remain provisional, particularly after Stage 15. Compare additional difficulties, curves, and long-horizon build strategies during balance testing. Test how often players can actually assemble persistent multipliers, rather than using the synthetic fixture to infer they can.


## Additional single-seed probes

| Seed 10000, expanded pool | Growth percentages | Stage reached | Run score | Best move |
| --- | --- | ---: | ---: | ---: |
| Normal, resource, alternative growth | 125 / 145 / 175 | 17 | 12,374 | 343 |
| Easy, architect, slots first | 130 / 150 / 180 | 4 | 548 | 64 |
| Hard, lexical, consumables only | 140 / 180 / 220 | 6 | 934 | 65 |

Each variant used a 20-stage horizon, 7,000 nodes, and 12 retained candidates. The Normal variant used the same resource and shop strategy as the paired comparison. Its result supports evaluating gentler growth rates with more paired seeds. Easy and Hard also changed strategies and shop order, so their results cannot isolate difficulty.
