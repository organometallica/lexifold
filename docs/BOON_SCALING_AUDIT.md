# Boon scaling audit

This audits all 99 Boons available to Infinite runs. Individual tile enchantments are documented separately in the reward catalog. No Boon strengths, triggers, ranks, or prices changed in alpha.8. Here k is the configured strength at the owned level. Fractional score adjustments floor at their own resolution phase.

| Boon ID | Classification | Actual scaling |
| --- | --- | --- |
| lexicographer | Conditional multiplier | ×2 on the primary word subtotal when its length is at least six. |
| minimalist | Conditional additive | +8 per placement with exactly three primary letters. |
| architect | Conditional multiplier | ×2 each newly earned milestone. An eligible Catalyst can double the resulting milestone again. |
| heavy_metal | Conditional multiplier | ×2 eligible tile value in each changed word if printed value is at least five. |
| frontier | Conditional additive | +3 per new cube outside the old bounds, capped at +12 per placement. |
| compaction | Conditional additive | +2 per eligible perpendicular new-to-old face contact, capped at +12. |
| reserve_rack | Resource generation | +1 Insight for the first applicable free exchange of at least four tiles. |
| enchanter | Conditional additive | +2 effective value for each enchanted tile in a changed word before tile multipliers. |
| nexus_scholar | Resource generation | +1 Insight on first new Nexus per stage, once even when at capacity. |
| steward | Utility | Renewal costs one less Insight, with floor one. |
| frugal | Resource generation | +1 stage recovery if holding at least four Insight, bounded by capacity. |
| high_rise | Conditional additive | +6/+9 once when building above previous maximum Y, excluding the opener. |
| gravity_well | Conditional additive | +2/+3 per qualifying new cube within Manhattan distance two of an old Nexus, maximum three. |
| crossroads | Conditional additive | +7/+10 once for at least two new Junctions. |
| vowel_harmony | Conditional additive | +5 once for at least three distinct vowels in the primary. |
| palindrome | Conditional additive | +10 once for a palindrome primary of length at least five. |
| double_take | Conditional additive | +6 once for two distinct accepted primary readings. |
| providence | Utility | First successful Blessing per stage costs one less, with floor one. |
| deep_reserves | Utility | Raises Insight capacity by two once. |
| monogram | Conditional additive | +2/+3/+4 per newly placed cube matching the designated consonant. |
| overclock | Fixed additive | Add k per successful placement. Strength 4/7. Every placement earns +k points. |
| vocalist | Conditional additive | Add k × eligible units in the placement phase. Strength 2/3. Earn +k per new vowel cube. |
| consonance | Conditional additive | Add k × eligible units in the placement phase. Strength 2/3. Earn +k per new consonant cube. |
| common_ground | Conditional additive | Add k × eligible units in the placement phase. Strength 3/5. Earn +k per new cube printed at one point. |
| doublet | Conditional additive | Add k × eligible units in the placement phase. Strength 3/5. Earn +k per distinct repeated letter in the primary word. |
| triplicate | Conditional additive | Add k × eligible units in the placement phase. Strength 8/12. Earn +k per distinct letter appearing three or more times in the primary word. |
| double_double | Conditional additive | Add k × eligible units in the placement phase. Strength 10/15. Earn +k when two distinct letters repeat in the primary word. |
| alphabetical | Conditional additive | Add k × eligible units in the placement phase. Strength 6/9. Earn +k per adjacent consecutive alphabet pair in the primary word. Either direction counts. |
| harmony | Conditional additive | Add k × eligible units in the placement phase. Strength 3/5. Earn +k per unordered equal-value pair of new cubes. |
| triad | Conditional additive | Add k × eligible units in the placement phase. Strength 15/24. Earn +k per letter appearing on at least three new cubes. |
| ascension | Conditional multiplier | Multiply accumulated placement total by (100 + k × units) / 100, flooring this effect. Strength 35/55. Add k% to placement score when printed values along the accepted primary spelling increase strictly. |
| uniformity | Conditional additive | Add k × eligible units in the placement phase. Strength 8/13. Earn +k when at least two new cubes share the same printed value. |
| empty_space | Conditional additive | Add k × eligible units in the placement phase. Strength 3/5. Earn +k per open rack slot immediately after reserving the proposed cubes. |
| conservation | Conditional additive | Add k × eligible units in the placement phase. Strength 8/12. Earn +k while the free exchange is still available. |
| no_retreat | Conditional additive | Add k × eligible units in the placement phase. Strength 10/15. Earn +k after using your free exchange. |
| clockwork | Conditional multiplier | Multiply accumulated placement total by (100 + k × units) / 100, flooring this effect. Strength 100/175. Add k% to every sixth successful placement. Passes do not count. |
| reserve_power | Conditional additive | Add k × eligible units in the placement phase. Strength 4/6. Earn +k per point printed on the lowest-value tile left in the rack. |
| golden_sequence | Conditional additive | Add k × eligible units in the placement phase. Strength 3/5. Earn +k for each new A, B, C, E, H, M, or U. |
| rare_earth | Conditional additive | Add k × eligible units in the placement phase. Strength 8/12. Earn +k per new J, Q, X, or Z. |
| network_effect | Conditional additive | Add k × eligible units in the placement phase. Strength 2/3. Earn +k per owned Boon. |
| efficiency_core | Repeated scoring contribution | Add k copies of the same eligible post-addition numerical value per changed word. Strength 1/2. Repeat each new one-point cube’s effective scoring contribution k times per changed word. |
| parity | Conditional additive | Add k × eligible units in the placement phase. Strength 3/5. Earn +k per new letter at an even alphabet position. |
| antiparity | Conditional additive | Add k × eligible units in the placement phase. Strength 3/5. Earn +k per new letter at an odd alphabet position. |
| alpha | Conditional additive | Add k to each eligible cube in each changed word before Ascension repeats. Strength 4/7. Each A in a changed word gains +k effective value after ordinary tile effects. |
| pure_reserve | Conditional multiplier | Multiply accumulated placement total by (100 + k × units) / 100, flooring this effect. Strength 40/65. Add k% when the remaining rack is nonempty and contains only consonants. |
| long_distance | Persistent linear growth | Add stored P. On commit, set P to P + k × qualifying units. Strength 5/8. After a primary of six or more letters, permanently add +k to future placements. |
| depleting_cell | Conditional additive | Add max(0,k−2n), with n qualifying depletion steps. Strength 30/45. Start at +k per placement. The bonus drops by 2 after each placement, to zero. |
| conductivity | Conditional additive | Add k × eligible units in the placement phase. Strength 4/6. Earn +k per distinct old face-neighbor outside every changed word. |
| stockpile | Tile economy, conditional additive | Add k × floor(pre-placement remaining recipes / 10). Strength 2/3. Earn +k per ten tiles remaining in the bag before placement. |
| work_hardening | Persistent linear growth, conditional additive | Add k future points to each reused cube once per placement. Each eligible changed word scores the resulting cube value on future moves. Strength 1/2. Permanently add +k to the future value of each reused cube once per placement. |
| rhythm | Conditional multiplier | Multiply accumulated placement total by (100 + k × units) / 100, flooring this effect. Strength 20/35. Add k% when the previous successful placement in this stage had the same primary length. |
| tetragram | Persistent linear growth | Add stored P. On commit, set P to P + k × qualifying units. Strength 4/7. Every four-letter primary permanently adds +k to future placements. |
| spotlight | Repeated scoring contribution | Add k copies of the same eligible post-addition numerical value per changed word. Strength 1/2. Repeat the first premium cube’s numeric contribution k times in each changed word. |
| invocation | Persistent linear growth | Add stored P. On commit, set P to P + k × qualifying units. Strength 4/7. A placement on a turn with a successful Blessing permanently adds +k to future placements. |
| capital | XP economy, nonlinear additive | Add k × floor(unspent XP / 10). Feedback can magnify XP-linked builds. Strength 1/2. Earn +k per ten unspent XP. |
| burnout | Conditional additive | Add max(0,k−10s), with s stages since acquisition. Strength 80/120. Start at +k. The bonus drops by 10 after each stage since acquisition, to zero. |
| double_helix | Persistent linear growth | Add stored P. On commit, set P to P + k × qualifying units. Strength 5/9. Creating two or more Junctions permanently adds +k to future placements. |
| fragile_focus | Conditional multiplier | Multiply accumulated placement total by (100 + k × units) / 100, flooring this effect. Strength 65/100. Add k% while no exchange has been used since acquisition. |
| signal_pair | Conditional additive | Add k to each eligible cube in each changed word before Ascension repeats. Strength 2/3. Each T or E in a changed word gains +k effective value. |
| supercharger | Repeated scoring contribution | Add k copies of the same eligible post-addition numerical value per changed word. Strength 2/3. For the first three placements after acquisition, repeat new tile contributions k times in each changed word. |
| grand_finale | Conditional multiplier | Multiply accumulated placement total by (100 + k × units) / 100, flooring this effect. Strength 100/160. Add k% on the final turn of any stage. |
| rare_resonator | Repeated scoring contribution | Add k copies of the same eligible post-addition numerical value per changed word. Strength 1/2. Repeat J, Q, X, and Z contributions k times in each changed word. |
| foundation_stone | Repeated scoring contribution | Add k copies of the same eligible post-addition numerical value per changed word. Strength 2/3. Repeat the first new cube’s contribution k times in each changed word. |
| piercing | Conditional additive | Add k × eligible units in the placement phase. Strength 6/9. Earn +k per newly placed consonant at an endpoint of the primary. |
| spectrum | Conditional additive | Add k × eligible units in the placement phase. Strength 2/3. Earn +k per distinct printed value in the primary word. |
| microarchitecture | Persistent linear growth | Add stored P. On commit, set P to P + k × qualifying units. Strength 1/2. Permanently add +k to future placements per new one-point cube. |
| binary | Conditional multiplier | Multiply accumulated placement total by (100 + k × units) / 100, flooring this effect. Strength 60/90. Add k% when exactly two secondary words are scored. |
| trinity | Conditional multiplier | Multiply accumulated placement total by (100 + k × units) / 100, flooring this effect. Strength 80/120. Add k% when the scored words occupy all three axes. |
| confluence | Conditional multiplier | Multiply accumulated placement total by (100 + k × units) / 100, flooring this effect. Strength 100/150. Add k% when at least four physical words score. |
| bimodal | Conditional additive | Add k × eligible units in the placement phase. Strength 12/18. Earn +k when the primary word mixes ordinary and enchanted cubes. |
| isolation | Conditional additive | Add k × eligible units in the placement phase. Strength 12/18. Earn +k after building in a parallel slice that previously contained only the single anchor cube. |
| induction | Conditional additive | Add k × eligible units in the placement phase. Strength 4/6. Earn +k per new cube touching a premium existing cube. |
| densification | Conditional additive | Add k × eligible units in the placement phase. Strength 4/6. Earn +k per new cube when none expands the bounding box. Excludes the opener. |
| palindrome_palace | Conditional multiplier | Multiply accumulated placement total by (100 + k × units) / 100, flooring this effect. Strength 30/45. Add k% when a move scores intersecting palindromes. |
| arcane_circuit | Compounding multiplier | Multiply by stored F / 10,000. Eligible commit replaces F with floor(F × (100+k) / 100). Strength 5/8. After scoring with a Blessing used this turn, permanently multiply your placement factor by 1 + k%. |
| perpetual_recycling | Compounding multiplier | Multiply by stored F / 10,000. Eligible commit replaces F with floor(F × (100+k) / 100). Strength 6/9. After the first placement following a free exchange each stage, permanently multiply your placement factor by 1 + k%. |
| echo_chamber | Effect copying | Resolve the target stateless scoring effect once at its live level. Neither mutating nor recursive effects qualify. Strength 1. Repeat the first acquired eligible Ascension flat or multiplier effect at its current level. Stateless numeric output only. |
| rack_extension | Tile economy | Add k permanent rack slots, clamped with combined modifiers. Strength 1/2. Increase rack capacity by k slots. New capacity is filled when the next stage begins. |
| expansion_tank | Tile economy | Add two slots for the next stage, then one the following stage, then zero. Excess cubes remain held. Strength 2. Gain k rack slots next stage. Lose one added slot each following stage. Excess tiles stay playable but draws wait for room. |
| compact_reactor | Tile economy, conditional multiplier | Subtract one rack capacity within the configured bounds and multiply placement score by (100+k)/100. Strength 40/65. Reduce capacity by one and add k% to each placement. Excess tiles remain playable. |
| replicator | Tile economy | Add k plain face recipes on the first eligible single-cube placement each stage. Strength 1/2. The first one-cube placement of each stage adds k copies of its letter to the bag. Blanks do not trigger. |
| cultivation | Tile economy | Add k Monogram letter recipes on stage entry if designated. Strength 2/3. Add k copies of your Monogram letter when a stage starts. Requires Monogram. |
| commission | Tile economy | Add one Catalyst recipe using the prior shop letter per stage entry. Strength 1. On entering each stage, add one Catalyst tile using the previous intermission’s featured Catalyst letter. |
| expansion_engine | Tile economy, persistent linear growth | Add k × floor(generated recipes / 10), including paid packs. Strength 7/11. Earn +k for every ten added tile recipes this run, including purchased packs. |
| rainy_day | XP economy | Add k XP after a successful stage with no free exchange. Strength 12/18. Earn k bonus XP when clearing a stage without an exchange. |
| dividend | XP economy | Add k XP per qualified stage. Strength 8/13. Earn k bonus XP when clearing a stage. |
| compound_interest | XP economy | Add min(35,floor(pre-award unspent XP × k / 100)) at a qualified boundary. Strength 10/15. On clearing a stage, earn k% of XP held before the scoring award, up to 35 XP. |
| prospector | XP economy | Add k XP once for a committed placement with a qualifying new premium face. Strength 6/10. Earn k XP after a placement using a new J, Q, X, or Z. |
| recycling_contract | XP economy | Add k XP on the first free exchange if it contains a tile printed at least five points. Strength 8/12. Earn k XP for the first free exchange of a stage if it includes at least one printed high-value tile. Renewal does not qualify. |
| liquidity | XP economy, conditional multiplier | Add k% to placement total if unspent XP is at least 50. Strength 30/45. While holding at least 50 unspent XP, add k% to placements. |
| market_analyst | XP economy, persistent linear growth | Add k × paid rerolls since acquisition. No gain from free or rejected actions. Strength 3/5. Earn +k on every placement per paid reward reroll since acquiring this Boon. |
| versatility | XP economy | Add k XP per distinct Blessing used during a successfully cleared stage. Strength 4/7. Earn k XP per distinct Blessing used during a stage when clearing it. |
| failsafe | Utility | Once, survive a failure at or above 80% target without ordinary recovery, mastery or XP. Strength 80. Once per run, survive a failed stage with at least k% of its target. This grants access to intermission with no crowns or ordinary stage XP. |
| second_chance | Tile economy, utility | Add one free exchange per stage. First-exchange benefits stay bounded. Strength 1. Gain one extra free exchange per stage. Other first-exchange rewards still trigger only once. |
| steady_climb | Persistent linear growth | Add k × level × counted units. Level increases only with another fallback acquisition. Strength 3. Every level adds +3 points per placement. Offered if the placement reward pool is exhausted. |
| supply_reserve | Persistent linear growth | Add k × level × counted units. Level increases only with another fallback acquisition. Strength 2. Every level adds +2 points per ten remaining recipes. Offered if the rack reward pool is exhausted. |
| abbreviation | Utility | Allow accepted two-letter primary words. Strength 1. Dictionary-valid two-letter primary words are allowed. Ordinary connectivity rules still apply. |
| mirror | Effect copying | Resolve the target stateless scoring effect once at its live level. Neither mutating nor recursive effects qualify. Strength 1. Choose an eligible owned Ascension scoring Boon in Powers. Mirror repeats its current numerical effect. |
| assimilation | Compounding multiplier, utility | Multiply by stored F / 10,000. Confirmed sacrifice multiplies F by (100+k) / 100, once per stage. Strength 20/30. Once per stage, sacrifice an eligible Ascension scoring Boon to permanently multiply future placement scores by 1 + k%. |

## Dominant and potentially self-reinforcing effects

The developer reported one unusually strong Rare linear effect, but the available observation does not identify it. Work Hardening, Double Helix, and combinations with repeatedly triggered tile effects are candidates to inspect in a voluntary report. Work Hardening is linear per reused cube, with higher effective growth when more high-value cubes and crosswords qualify. Double Helix stores one increment for a qualifying placement, irrespective of how many additional Junctions occur after the threshold. Repeats reuse a numerical subtotal and cannot replay committed growth, tile creation, currencies or rewards.

Capital and score multipliers can turn retained XP into additional score and further XP. With six placements, k=2, and no other multiplier, the marginal XP contributed by that loop is approximately 120/T per XP held at target T, ignoring integer rounding and assuming qualification. At a target of 260 that is about 0.46 XP per starting XP. Larger targets weaken the loop at fixed multipliers. Strong multipliers can reverse that relationship. The spending tradeoff and rising deterministic target remain. There is no recursive same-action payout.

Arcane Circuit, Perpetual Recycling and Assimilation multiply stored factors. Conditional multipliers, copied factors and repeated tile contributions affect the current receipt in order. They do not directly increase an underlying factor. The most useful dominance signal is per-stage observed phase deltas alongside acquired levels and accumulated factors. A phase delta is incremental to the then-current subtotal. It is independent of later multipliers and should not be interpreted as counterfactual causal attribution.
