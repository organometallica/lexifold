# Infinite mode

Infinite is selected by default in New Run. Classic, Standard, and Extended remain selectable and their checkpoints keep their original format. Practice and Tutorial follow their existing rules. The mascot remains disabled.

New Infinite runs use ascension-v2. Their first eight targets are 40, 65, 90, 125, 170, 190, 220, and 260, with six turns each. Each later target is the previous target multiplied by the configured percentage and rounded up. Earlier Infinite checkpoints keep ascension-v1. See the [target audit](INFINITE_TARGET_AUDIT.md) for the previous curve and the alternative profiles.

| Stages | Easy | Normal | Hard |
| --- | ---: | ---: | ---: |
| 9–15 | 135% | 140% | 145% |
| 16–25 | 160% | 175% | 190% |
| 26 onward | 190% | 215% | 235% |

Reaching the target early leaves remaining turns available. A qualified stage receives normal mastery, Insight recovery, and score-relative XP. The shop and sealed reward choice precede the next stage. The board, rack, bag, RNG, score, upgrades, and effect state persist. The inherited draw-assistance schedule reaches zero at Stage 5 and stays there.

Stages 5, 8, 10, 15, 20, and each multiple of ten thereafter show a milestone label without a gameplay payout. A missed target ends the run unless the once-per-run Failsafe activates. Failsafe requires at least 80% of the target and opens intermission without mastery, normal stage XP, or stage recovery. Retirement requires explicit confirmation and preserves the board and build. Infinite never declares victory.

Records distinguish Infinite, finite configurations, and outcomes. Infinite records compare stage reached, stages cleared, then exact score. The result view lists only the most recent eight crowns when there are more. Share images include stage, score, largest move and build details. Game state and records remain local.

Infinite saves identify their format and lock the stage and effect manifests by hash. Schema 5 stores exact numbers, pending offers, paid rerolls, acquired effects and per-effect state. Earlier valid finite checkpoints still load under their matching finite manifests. Alpha.7 Infinite checkpoints and replays keep their original target manifest, and calibrated records use separate categories. The checkpoint reader and writer impose a 64 MiB safety limit. Hitting it fails the save and rolls back the transaction to its preceding checkpoint.

See [Ascension balance](BALANCE_ASCENSION.md) for observed progression and [exact scoring](LARGE_NUMBER_SCORING.md) for arithmetic.

Alpha.10 changes only Burnout’s rarity in the Infinite reward catalog. Previous effect hashes are accepted for restoration. Sealed reward choices and stored growth state carry forward. New offers use the current catalog. See [the Burnout comparison](BALANCE_BURNOUT.md).
