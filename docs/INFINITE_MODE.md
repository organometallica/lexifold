# Infinite mode

Infinite is selected by default in New Run. Classic, Standard, and Extended remain selectable and their checkpoints keep their original format. Practice and Tutorial follow their existing rules. The mascot remains disabled.

Infinite uses the Extended opening targets of 40, 65, 90, 125, 165, 175, 185, and 195, each with six turns. Each later target is the previous target multiplied by the configured percentage and rounded up. These provisional rates are in data/infinite_stages.json.

| Stages | Easy | Normal | Hard |
| --- | ---: | ---: | ---: |
| 9–15 | 130% | 135% | 140% |
| 16–25 | 150% | 165% | 180% |
| 26 onward | 180% | 200% | 220% |

Reaching the target early leaves remaining turns available. A qualified stage receives normal mastery, Insight recovery, and score-relative XP. The shop and sealed reward choice precede the next stage. The board, rack, bag, RNG, score, upgrades, and effect state persist. The inherited draw-assistance schedule reaches zero at Stage 5 and stays there.

Stages 5, 8, 10, 15, 20, and each multiple of ten thereafter show a milestone label without a gameplay payout. A missed target ends the run unless the once-per-run Failsafe activates. Failsafe requires at least 80% of the target and opens intermission without mastery, normal stage XP, or stage recovery. Retirement requires explicit confirmation and preserves the board and build. Infinite never declares victory.

Records distinguish Infinite, finite configurations, and outcomes. Infinite records compare stage reached, stages cleared, then exact score. The result view lists only the most recent eight crowns when there are more. Share images include stage, score, largest move and build details. Game state and records remain local.

Infinite saves identify their format and lock the stage and effect manifests by hash. Schema 5 stores exact numbers, pending offers, paid rerolls, acquired effects and per-effect state. Earlier valid finite checkpoints still load under their matching finite manifests. The checkpoint reader and writer impose a 64 MiB safety limit. Hitting it fails the save and rolls back the transaction to its preceding checkpoint.

See [Ascension balance](BALANCE_ASCENSION.md) for observed progression and [exact scoring](LARGE_NUMBER_SCORING.md) for arithmetic.
