# Exact score and XP arithmetic

ScoreNumber represents ordinary values as nonnegative native integers. Values above 9,223,372,036,854,775,807 use canonical decimal strings in memory and in Godot's binary snapshot. Digits remain exact across addition, multiplication, nonnegative subtraction, comparison, and division with floor or ceiling. No floating-point arithmetic influences scores, mastery, XP affordability, or ranking.

Tile and baseline word arithmetic remain native. Persistent cube hardening is validated up to one billion additional points per cube. Placement events, stage and run totals, generated targets, and accumulated XP can promote. Checkpoint version 5 adds the Infinite state and large score payload while retaining ordinary native-integer finite saves. The score formatter switches to three significant digits at nine decimal digits. Rounding may carry into an additional exponent. Display-only interpolation uses per-mille progress, and the score tooltip retains the full value.

Mastery thresholds round up. A multiplier receipt adds floor(previous placement total × bonus fraction). Stateful percentage factors store the exact integer part of a value scaled by 10,000. A growth event updates that stored value for future placements and rounds down at that single update boundary. XP remains floor(100 × surplus ÷ target), with zero below target. Shop prices, paid-reroll counters, and rack and turn indexes remain native integers.

The wide path uses decimal digit arithmetic. Target recurrence is cached per difficulty and evaluated only as far as requested. Runtime and memory therefore grow with digit count and progression depth. Technical bounds include coordinate ranges, native counters, and the checkpoint size limit. The game has no configured final stage or score cap.

Run the synthetic exact-score and checkpoint checks with godot_console --headless --path . --script tests/ascension.gd.
