# Burnout rarity correction

Burnout (burnout) was Uncommon in the Infinite placement catalog. Catalog v2 moves it to Rare. Level 1 starts at +80 and level 2 at +120. Scoring adds max(0, level value minus 10 times the difference between current and acquisition stage) once per valid placement, independent of how many words it scores. Upgrade changes the level value and keeps the original acquisition stage. The usual interstage acquisition means the following playable stage starts at +70 or +110. The additive phase precedes multiplicative Boons, Amplification and shop amplification. The effect is excluded from the stateless copy pool.

## Controlled comparison

The fixture models six otherwise identical placements whose non-Burnout score sums to the exact Normal Infinite stage target in each cohort. It then adds six level-1 payouts, multiplies by no additional effects and uses the actual XP and rarity-weight functions. The current approved target curve is unchanged.

| First stage after acquisition | Target | Added score | Added as % of target | Additional XP | Rare weight share before / after | Playable stages at ≥5% of target |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 2 | 65 | 420 | 646.15% | 646 | 10% / 35% | 7 |
| 8 | 260 | 420 | 161.54% | 161 | 10% / 35% | 6 |
| 20 | 45,042 | 420 | 0.93% | 0 | 10% / 10% | 0 |

The Rare share is the raw weight when all rarities are available before card-category, eligibility and offer rules. The fixture isolates contribution and does not estimate natural acquisition frequency or the number of successful placements in a real run. It also verifies zero contribution at age 8 for level 1, level 2's +40 at age 8 and zero at age 12, and tests Amplification on the entire placement subtotal. Run it with godot --headless --path . --script tests/handheld_refinement.gd.

Existing saved offers keep their recorded rarity and exact targets. Newly generated offers and rerolls use Rare. The compatibility migration preserves both gameplay random streams and does not redraw old offers. Review real early-acquisition frequency and earned XP after the handheld playtest before considering a further change.
