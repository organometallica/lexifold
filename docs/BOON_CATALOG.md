# Ascension reward catalog

Infinite includes 109 distinct player rewards. The count covers 99 Boons and ten individual enchantments. Standard, Extended and Classic retain their earlier catalogs. The Hoarder diagnostic fixture is excluded.

## Existing definitions

See [the baseline audit](internal/BOON_CATALOG.md) for the original 19 Boons and regression fixtures. Monogram is a placement Boon with a consonant fixed by its first sealed offer. Each new matching tile scores +2/+3/+4 at levels 1–3. The original individual enchantments are Gilded, Catalyst, Growth, Volatile and Resonant. Each enchantment targets an eligible plain nonblank instance.

## New definitions

An upgrade replaces the configured value and preserves earned state. Steady Climb and Supply Reserve are fallback rewards. They grow by +3 and +2 per level respectively and appear when their category’s eligible pool is exhausted. See [resolution order](EFFECT_ARCHITECTURE.md).

| ID | Category | Rarity | Levels | Primitive | Effect |
| --- | --- | --- | --- | --- | --- |
| overclock | placement | common | 4, 7 | flat / placement | Every placement earns +{value} points. |
| vocalist | placement | common | 2, 3 | flat / new_vowels | Earn +{value} per new vowel cube. |
| consonance | placement | common | 2, 3 | flat / new_consonants | Earn +{value} per new consonant cube. |
| common_ground | placement | common | 3, 5 | flat / new_one_point | Earn +{value} per new cube printed at one point. |
| doublet | placement | common | 3, 5 | flat / repeated_faces | Earn +{value} per distinct repeated letter in the primary word. |
| triplicate | placement | uncommon | 8, 12 | flat / triple_faces | Earn +{value} per distinct letter appearing three or more times in the primary word. |
| double_double | placement | uncommon | 10, 15 | flat / two_repeats | Earn +{value} when two distinct letters repeat in the primary word. |
| alphabetical | placement | common | 6, 9 | flat / alphabet_neighbors | Earn +{value} per adjacent consecutive alphabet pair in the primary word. Either direction counts. |
| harmony | placement | uncommon | 3, 5 | flat / value_pairs | Earn +{value} per unordered equal-value pair of new cubes. |
| triad | placement | rare | 15, 24 | flat / new_triple_faces | Earn +{value} per letter appearing on at least three new cubes. |
| ascension | placement | rare | 35, 55 | percent / rising_values | Add {value}% to placement score when printed values along the accepted primary spelling increase strictly. |
| uniformity | placement | common | 8, 13 | flat / uniform_values | Earn +{value} when at least two new cubes share the same printed value. |
| empty_space | rack | common | 3, 5 | flat / rack_empty | Earn +{value} per open rack slot immediately after reserving the proposed cubes. |
| conservation | rack | common | 8, 12 | flat / exchange_available | Earn +{value} while the free exchange is still available. |
| no_retreat | rack | common | 10, 15 | flat / exchange_used | Earn +{value} after using your free exchange. |
| clockwork | placement | uncommon | 100, 175 | percent / sixth_placement | Add {value}% to every sixth successful placement. Passes do not count. |
| reserve_power | rack | uncommon | 4, 6 | flat / rack_lowest | Earn +{value} per point printed on the lowest-value tile left in the rack. |
| golden_sequence | placement | common | 3, 5 | flat / fibonacci_faces | Earn +{value} for each new A, B, C, E, H, M, or U. |
| rare_earth | placement | common | 8, 12 | flat / new_rare | Earn +{value} per new J, Q, X, or Z. |
| network_effect | placement | rare | 2, 3 | flat / owned_boons | Earn +{value} per owned Boon. |
| efficiency_core | placement | uncommon | 1, 2 | repeat / new_one_point | Repeat each new one-point cube’s effective scoring contribution {value} times per changed word. |
| parity | placement | common | 3, 5 | flat / new_even | Earn +{value} per new letter at an even alphabet position. |
| antiparity | placement | common | 3, 5 | flat / new_odd | Earn +{value} per new letter at an odd alphabet position. |
| alpha | placement | common | 4, 7 | tile / face_a | Each A in a changed word gains +{value} effective value after ordinary tile effects. |
| pure_reserve | rack | uncommon | 40, 65 | percent / rack_consonants | Add {value}% when the remaining rack is nonempty and contains only consonants. |
| long_distance | placement | uncommon | 5, 8 | growing_flat / long_word | After a primary of six or more letters, permanently add +{value} to future placements. |
| depleting_cell | placement | common | 30, 45 | decaying_flat / placement | Start at +{value} per placement. The bonus drops by 2 after each placement, to zero. |
| conductivity | placement | uncommon | 4, 6 | flat / outside_contacts | Earn +{value} per distinct old face-neighbor outside every changed word. |
| stockpile | rack | common | 2, 3 | flat / bag_tens | Earn +{value} per ten tiles remaining in the bag before placement. |
| work_hardening | placement | rare | 1, 2 | harden / placement | Permanently add +{value} to the future value of each reused cube once per placement. |
| rhythm | placement | uncommon | 20, 35 | percent / stage_repeated_length | Add {value}% when the previous successful placement in this stage had the same primary length. |
| tetragram | placement | uncommon | 4, 7 | growing_flat / length_four | Every four-letter primary permanently adds +{value} to future placements. |
| spotlight | placement | uncommon | 1, 2 | repeat / premium_first | Repeat the first premium cube’s numeric contribution {value} times in each changed word. |
| invocation | placement | uncommon | 4, 7 | growing_flat / blessing_this_turn | A placement on a turn with a successful Blessing permanently adds +{value} to future placements. |
| capital | rack | uncommon | 1, 2 | wide_flat / xp_tens | Earn +{value} per ten unspent XP. |
| burnout | placement | uncommon | 80, 120 | stage_decay / placement | Start at +{value}. The bonus drops by 10 after each stage since acquisition, to zero. |
| double_helix | placement | rare | 5, 9 | growing_flat / multiple_junctions | Creating two or more Junctions permanently adds +{value} to future placements. |
| fragile_focus | rack | rare | 65, 100 | percent / never_exchanged | Add {value}% while no exchange has been used since acquisition. |
| signal_pair | placement | common | 2, 3 | tile / face_te | Each T or E in a changed word gains +{value} effective value. |
| supercharger | placement | rare | 2, 3 | repeat / first_three | For the first three placements after acquisition, repeat new tile contributions {value} times in each changed word. |
| grand_finale | placement | rare | 100, 160 | percent / last_turn | Add {value}% on the final turn of any stage. |
| rare_resonator | placement | rare | 1, 2 | repeat / rare_tile | Repeat J, Q, X, and Z contributions {value} times in each changed word. |
| foundation_stone | placement | uncommon | 2, 3 | repeat / first_new | Repeat the first new cube’s contribution {value} times in each changed word. |
| piercing | placement | common | 6, 9 | flat / new_endpoint_consonants | Earn +{value} per newly placed consonant at an endpoint of the primary. |
| spectrum | placement | common | 2, 3 | flat / value_classes | Earn +{value} per distinct printed value in the primary word. |
| microarchitecture | placement | uncommon | 1, 2 | growing_flat / new_one_point | Permanently add +{value} to future placements per new one-point cube. |
| binary | placement | uncommon | 60, 90 | percent / two_secondary | Add {value}% when exactly two secondary words are scored. |
| trinity | placement | rare | 80, 120 | percent / three_axes | Add {value}% when the scored words occupy all three axes. |
| confluence | placement | rare | 100, 150 | percent / four_words | Add {value}% when at least four physical words score. |
| bimodal | placement | common | 12, 18 | flat / mixed_primary | Earn +{value} when the primary word mixes ordinary and enchanted cubes. |
| isolation | placement | uncommon | 12, 18 | flat / new_slice | Earn +{value} after building in a parallel slice that previously contained only the single anchor cube. |
| induction | placement | common | 4, 6 | flat / premium_contacts | Earn +{value} per new cube touching a premium existing cube. |
| densification | placement | common | 4, 6 | flat / within_bounds | Earn +{value} per new cube when none expands the bounding box. Excludes the opener. |
| palindrome_palace | placement | rare | 30, 45 | percent / palindrome_intersection | Add {value}% when a move scores intersecting palindromes. |
| arcane_circuit | placement | rare | 5, 8 | growing_factor / blessing_this_turn | After scoring with a Blessing used this turn, permanently multiply your placement factor by 1 + {value}%. |
| perpetual_recycling | rack | rare | 6, 9 | growing_factor / after_exchange | After the first placement following a free exchange each stage, permanently multiply your placement factor by 1 + {value}%. |
| echo_chamber | placement | rare | 1 | copy / placement | Repeat the first acquired eligible Ascension flat or multiplier effect at its current level. Stateless numeric output only. |
| rack_extension | rack | uncommon | 1, 2 | lifecycle / capacity | Increase rack capacity by {value} slots. New capacity is filled when the next stage begins. |
| expansion_tank | rack | rare | 2 | lifecycle / capacity | Gain {value} rack slots next stage. Lose one added slot each following stage. Excess tiles stay playable but draws wait for room. |
| compact_reactor | rack | rare | 40, 65 | percent / placement | Reduce capacity by one and add {value}% to each placement. Excess tiles remain playable. |
| replicator | rack | uncommon | 1, 2 | lifecycle / single_cube | The first one-cube placement of each stage adds {value} copies of its letter to the bag. Blanks do not trigger. |
| cultivation | rack | uncommon | 2, 3 | lifecycle / monogram | Add {value} copies of your Monogram letter when a stage starts. Requires Monogram. |
| commission | rack | rare | 1 | lifecycle / stage_entry | On entering each stage, add one Catalyst tile using the previous intermission’s featured Catalyst letter. |
| expansion_engine | rack | uncommon | 7, 11 | flat / generated_tens | Earn +{value} for every ten added tile recipes this run, including purchased packs. |
| rainy_day | rack | uncommon | 12, 18 | lifecycle / no_exchange | Earn {value} bonus XP when clearing a stage without an exchange. |
| dividend | rack | common | 8, 13 | lifecycle / stage_success | Earn {value} bonus XP when clearing a stage. |
| compound_interest | rack | rare | 10, 15 | lifecycle / xp_interest | On clearing a stage, earn {value}% of XP held before the scoring award, up to 35 XP. |
| prospector | placement | uncommon | 6, 10 | lifecycle / rare_placement | Earn {value} XP after a placement using a new J, Q, X, or Z. |
| recycling_contract | rack | uncommon | 8, 12 | lifecycle / ordinary_exchange | Earn {value} XP for the first free exchange of a stage if it includes at least one printed high-value tile. Renewal does not qualify. |
| liquidity | rack | uncommon | 30, 45 | percent / xp_reserve | While holding at least 50 unspent XP, add {value}% to placements. |
| market_analyst | rack | uncommon | 3, 5 | wide_flat / paid_rerolls | Earn +{value} on every placement per paid reward reroll since acquiring this Boon. |
| versatility | rack | uncommon | 4, 7 | lifecycle / distinct_blessings | Earn {value} XP per distinct Blessing used during a stage when clearing it. |
| failsafe | placement | rare | 80 | lifecycle / partial_clear | Once per run, survive a failed stage with at least {value}% of its target. This grants access to intermission with no crowns or ordinary stage XP. |
| second_chance | rack | uncommon | 1 | lifecycle / exchange_allowance | Gain one extra free exchange per stage. Other first-exchange rewards still trigger only once. |
| steady_climb | placement | common | 3 | fallback / placement | Every level adds +3 points per placement. Offered if the placement reward pool is exhausted. |
| supply_reserve | rack | common | 2 | fallback / bag_tens | Every level adds +2 points per ten remaining recipes. Offered if the rack reward pool is exhausted. |
| abbreviation | placement | rare | 1 | lifecycle / placement | Dictionary-valid two-letter primary words are allowed. Ordinary connectivity rules still apply. |
| mirror | placement | rare | 1 | copy / placement | Choose an eligible owned Ascension scoring Boon in Powers. Mirror repeats its current numerical effect. |
| assimilation | placement | rare | 20, 30 | sacrifice / placement | Once per stage, sacrifice an eligible Ascension scoring Boon to permanently multiply future placement scores by 1 + {value}%. |
| prism | enchantment | equal tile-offer weight | 1 | tile | A changed word with three or more new cubes gains +5 from each Prism cube in that word. |
| fulcrum | enchantment | equal tile-offer weight | 1 | tile | This cube gains +6 effective value when it already occupies a Junction or Nexus. |
| keystone | enchantment | equal tile-offer weight | 1 | tile | This cube gains +4 effective value when reused in the primary word. |
| lucent | enchantment | equal tile-offer weight | 1 | tile | This cube gains +5 effective value during the first placement opportunity of each stage. |
| afterglow | enchantment | equal tile-offer weight | 1 | tile | Repeat this cube’s effective value once in changed secondary words. |

## Adaptation dispositions

| Entry | Concept | Disposition |
| --- | --- | --- |
| 1 | Overclock | Implemented as overclock. |
| 2 | Vocalist | Implemented as vocalist. |
| 3 | Consonance | Implemented as consonance. |
| 4 | Heavy Metal | Previously implemented as heavy_metal. |
| 5 | Common Ground | Implemented as common_ground. |
| 6 | Doublet | Implemented as doublet. |
| 7 | Triplicate | Implemented as triplicate. |
| 8 | Double Double | Implemented as double_double. |
| 9 | Alphabetical | Implemented as alphabetical. |
| 10 | Harmony | Implemented as harmony. |
| 11 | Twins | Deferred pending a distinct trigger and regression coverage. |
| 12 | Triad | Implemented as triad. |
| 13 | Symmetry | Deferred pending a distinct trigger and regression coverage. |
| 14 | Ascension | Implemented with modified semantics. Accepted reading order and printed values. |
| 15 | Uniformity | Implemented as uniformity. |
| 16 | Minimalist | Previously implemented as minimalist. |
| 17 | Empty Space | Implemented as empty_space. |
| 18 | Abbreviation | Implemented as abbreviation. |
| 19 | Resonator | Deferred. Requires bounded temporary effect ownership or independent repeat/copy eligibility. |
| 20 | Credit Line | Deferred. Requires a bounded payout, shop eligibility and repeat transaction tests. |
| 21 | Assimilation | Implemented as assimilation. |
| 22 | Conservation | Implemented as conservation. |
| 23 | No Retreat | Implemented as no_retreat. |
| 24 | Masonry | Deferred. Requires targeted tile operations with instance identity and bag accounting. |
| 25 | Clockwork | Implemented as clockwork. |
| 26 | Lucky Letter | Deferred. Requires an independent bounded effect-randomness stream with deterministic preview. |
| 27 | Static | Deferred. Requires an independent bounded effect-randomness stream with deterministic preview. |
| 28 | Last Light | Deferred pending a distinct trigger and regression coverage. |
| 29 | Reserve Power | Implemented as reserve_power. |
| 30 | Market Access | Deferred. Requires a bounded payout, shop eligibility and repeat transaction tests. |
| 31 | Golden Sequence | Implemented as golden_sequence. |
| 32 | Alloy | Deferred. Requires a persistently designated target with an inspectable targeting interface. |
| 33 | Rare Earth | Implemented as rare_earth. |
| 34 | Network Effect | Implemented as network_effect. |
| 35 | Rainy Day | Implemented as rainy_day. |
| 36 | Efficiency Core | Implemented as efficiency_core. |
| 37 | Transcendence | Deferred. Requires a persistently designated target with an inspectable targeting interface. |
| 38 | Unstable Reactor | Deferred. Requires an independent bounded effect-randomness stream with deterministic preview. |
| 39 | Parity | Implemented as parity. |
| 40 | Antiparity | Implemented as antiparity. |
| 41 | Alpha | Implemented as alpha. |
| 42 | Prospector | Implemented as prospector. |
| 43 | Specialization | Deferred. Requires per-letter, physical-word or cube-history indexing. |
| 44 | Ascetic | Deferred pending a distinct trigger and regression coverage. |
| 45 | Research Grant | Deferred. Requires per-letter, physical-word or cube-history indexing. |
| 46 | Nest Egg | Deferred. Requires a bounded payout, shop eligibility and repeat transaction tests. |
| 47 | Overtime | Deferred. Requires a persisted turn allowance schedule and tradeoff UI. |
| 48 | Pure Reserve | Implemented as pure_reserve. |
| 49 | Long Distance | Implemented as long_distance. |
| 50 | Depleting Cell | Implemented as depleting_cell. |
| 51 | Replicator | Implemented with modified semantics. Copies the nonblank face as a plain recipe. |
| 52 | Conductivity | Implemented as conductivity. |
| 53 | Stockpile | Implemented as stockpile. |
| 54 | Catalytic Sacrifice | Deferred. Requires targeted tile operations with instance identity and bag accounting. |
| 55 | Arcane Circuit | Implemented with modified semantics. Grows after a scored placement using a Blessing that turn. |
| 56 | Work Hardening | Implemented with modified semantics. Future value, once per reused cube per placement. |
| 57 | Scrapyard | Deferred. Requires a bounded payout, shop eligibility and repeat transaction tests. |
| 58 | Momentum | Deferred pending a distinct trigger and regression coverage. |
| 59 | Resonance Cascade | Deferred pending a distinct trigger and regression coverage. |
| 60 | Contract | Deferred. Requires serialized stage objective generation, progress and exactly-once redemption. |
| 61 | Stable Reactor | Deferred. Requires an independent bounded effect-randomness stream with deterministic preview. |
| 62 | Rhythm | Implemented as rhythm. |
| 63 | Abstinence | Deferred. Requires targeted retirement or tracked opportunity skipping with explicit commit boundaries. |
| 64 | Singularity | Deferred. Requires targeted retirement or tracked opportunity skipping with explicit commit boundaries. |
| 65 | Tetragram | Implemented as tetragram. |
| 66 | Convergence | Deferred pending a distinct trigger and regression coverage. |
| 67 | Fabricator | Deferred. Requires bounded temporary effect ownership or independent repeat/copy eligibility. |
| 68 | Deconstructor | Deferred. Requires targeted tile operations with instance identity and bag accounting. |
| 69 | Bridge | Deferred. Requires token-aware word resolution, bidirectional solver and draft input integration. |
| 70 | Expansion Engine | Implemented as expansion_engine. |
| 71 | Street Hacker | Deferred. Requires a bounded payout, shop eligibility and repeat transaction tests. |
| 72 | Kingmaker | Deferred pending a distinct trigger and regression coverage. |
| 73 | Letter Dividend | Deferred. Requires a bounded payout, shop eligibility and repeat transaction tests. |
| 74 | Compound Contract | Deferred. Requires a bounded payout, shop eligibility and repeat transaction tests. |
| 75 | Contrarian | Deferred. Requires per-letter, physical-word or cube-history indexing. |
| 76 | Gilded Touch | Deferred. Requires targeted tile operations with instance identity and bag accounting. |
| 77 | Override | Deferred. Requires stage restrictions or a challenge-stage system outside M5.10. |
| 78 | Spotlight | Implemented as spotlight. |
| 79 | Appraisal | Deferred. Requires a bounded payout, shop eligibility and repeat transaction tests. |
| 80 | Expansion Tank | Implemented as expansion_tank. |
| 81 | Purist | Deferred. Requires targeted tile operations with instance identity and bag accounting. |
| 82 | Parking Meter | Deferred. Requires a bounded payout, shop eligibility and repeat transaction tests. |
| 83 | Recycling Contract | Implemented with modified semantics. Premium letters and the first free exchange. |
| 84 | Compound Interest | Implemented as compound_interest. |
| 85 | Bonus Shipment | Deferred. Requires a bounded payout, shop eligibility and repeat transaction tests. |
| 86 | Invocation | Implemented as invocation. |
| 87 | Reserve Rack | Modified. Rack Extension adds capacity. The existing Reserve Rack retains its exchange effect. |
| 88 | Second Chance | Implemented as second_chance. |
| 89 | Foundation | Deferred pending a distinct trigger and regression coverage. |
| 90 | Dividend | Implemented as dividend. |
| 91 | Probability Engine | Deferred. Requires an independent bounded effect-randomness stream with deterministic preview. |
| 92 | Coalition | Deferred pending a distinct trigger and regression coverage. |
| 93 | Capital | Implemented with modified semantics. One unit per ten unspent XP. |
| 94 | Liquidation | Deferred. Requires a bounded payout, shop eligibility and repeat transaction tests. |
| 95 | Refinement | Deferred. Requires targeted tile operations with instance identity and bag accounting. |
| 96 | Market Analyst | Implemented as market_analyst. |
| 97 | Burnout | Implemented as burnout. |
| 98 | Double Helix | Implemented as double_helix. |
| 99 | Elemental Affinity | Deferred. Requires a persistently designated target with an inspectable targeting interface. |
| 100 | Fragile Focus | Implemented with modified semantics. The bonus ends after an exchange following acquisition. |
| 101 | Signal Pair | Implemented as signal_pair. |
| 102 | Supercharger | Implemented as supercharger. |
| 103 | Recycler | Deferred. Requires a bounded payout, shop eligibility and repeat transaction tests. |
| 104 | Power Letters | Merged with Heavy Metal for premium-letter strategy. |
| 105 | Furnace | Deferred. Requires a bounded payout, shop eligibility and repeat transaction tests. |
| 106 | Mint | Deferred. Requires a bounded payout, shop eligibility and repeat transaction tests. |
| 107 | Failsafe | Implemented with modified semantics. Intermission without ordinary XP, mastery or Insight recovery. |
| 108 | Grand Finale | Implemented as grand_finale. |
| 109 | Rare Resonator | Implemented as rare_resonator. |
| 110 | Portfolio | Deferred pending a distinct trigger and regression coverage. |
| 111 | Compression | Deferred. Requires a persisted turn allowance schedule and tradeoff UI. |
| 112 | Commission | Implemented as commission. |
| 113 | Hybridization | Deferred. Requires a persistently designated target with an inspectable targeting interface. |
| 114 | Self Denial | Deferred. Requires targeted retirement or tracked opportunity skipping with explicit commit boundaries. |
| 115 | Foundation Stone | Implemented as foundation_stone. |
| 116 | Vowel Dividend | Deferred. Requires a bounded payout, shop eligibility and repeat transaction tests. |
| 117 | Volatile Core | Deferred. Requires an independent bounded effect-randomness stream with deterministic preview. |
| 118 | Piercing | Implemented as piercing. |
| 119 | Dark Matter | Merged with Heavy Metal for premium-letter strategy. |
| 120 | Fracture | Deferred. Requires bounded temporary effect ownership or independent repeat/copy eligibility. |
| 121 | Replication License | Deferred. Requires bounded temporary effect ownership or independent repeat/copy eligibility. |
| 122 | Spectrum | Implemented as spectrum. |
| 123 | Mirror | Implemented as mirror. |
| 124 | Microarchitecture | Implemented as microarchitecture. |
| 125 | Lean Inventory | Deferred. Requires a persisted turn allowance schedule and tradeoff UI. |
| 126 | Probability Distortion | Deferred. Requires an independent bounded effect-randomness stream with deterministic preview. |
| 127 | Letter of the Day | Deferred. Requires a persistently designated target with an inspectable targeting interface. |
| 128 | Bimodal | Implemented as bimodal. |
| 129 | Defiance | Deferred. Requires stage restrictions or a challenge-stage system outside M5.10. |
| 130 | Scrap Drive | Deferred. Requires a bounded payout, shop eligibility and repeat transaction tests. |
| 131 | Binary | Implemented as binary. |
| 132 | Trinity | Implemented as trinity. |
| 133 | Confluence | Implemented as confluence. |
| 134 | Vector | Deferred. Requires per-letter, physical-word or cube-history indexing. |
| 135 | Monoculture | Deferred. Requires a persistently designated target with an inspectable targeting interface. |
| 136 | Compact Reactor | Implemented as compact_reactor. |
| 137 | Latent Copy | Deferred. Requires bounded temporary effect ownership or independent repeat/copy eligibility. |
| 138 | Echo Chamber | Implemented with modified semantics. First owned eligible Ascension numeric scoring definition. |
| 139 | Versatility | Implemented as versatility. |
| 140 | Hoarder Queen | Deferred. Requires a persistently designated target with an inspectable targeting interface. |
| 141 | Augmented Civilization | Deferred pending a distinct trigger and regression coverage. |
| 142 | Spellforge | Deferred. Requires a bounded payout, shop eligibility and repeat transaction tests. |
| 143 | Research Subsidy | Deferred. Requires a bounded payout, shop eligibility and repeat transaction tests. |
| 144 | Learning from Failure | Deferred. Requires targeted tile operations with instance identity and bag accounting. |
| 145 | Liquidity | Implemented as liquidity. |
| 146 | Entropy | Deferred. Requires targeted tile operations with instance identity and bag accounting. |
| 147 | Royal Alphabet | Deferred. Requires a persistently designated target with an inspectable targeting interface. |
| 148 | Perpetual Recycling | Implemented with modified semantics. Grows once per stage following a free exchange and a committed placement. |
| 149 | Architect's Privilege | Deferred. Requires stage restrictions or a challenge-stage system outside M5.10. |
| 150 | Exponential Replication | Deferred. Requires targeted tile operations with instance identity and bag accounting. |
| Spatial | Parallax | Deferred. Requires token-aware word resolution, bidirectional solver and draft input integration. |
| Spatial | Orbital Resonance | Deferred. Requires per-letter, physical-word or cube-history indexing. |
| Spatial | Gravity Well | Previously implemented as gravity_well. |
| Spatial | High Rise | Previously implemented as high_rise. |
| Spatial | Mirror World | Deferred. Requires canonical geometry fixtures and duplicate detection. |
| Spatial | Palindrome Palace | Implemented as palindrome_palace. |
| Spatial | Double Take | Previously implemented as double_take. |
| Spatial | Deep Roots | Deferred. Requires per-letter, physical-word or cube-history indexing. |
| Spatial | Archaeologist | Deferred. Requires per-letter, physical-word or cube-history indexing. |
| Spatial | Closure | Deferred. Requires canonical geometry fixtures and duplicate detection. |
| Spatial | Isolation | Implemented with modified semantics. A slice with one existing anchor cube. A completely empty slice cannot satisfy the anchor rule. |
| Spatial | Densification | Implemented as densification. |
| Spatial | Schrödinger's Letter | Deferred. Requires token-aware word resolution, bidirectional solver and draft input integration. |
| Spatial | Lexical Fusion | Deferred. Requires token-aware word resolution, bidirectional solver and draft input integration. |
| Spatial | Contagion | Deferred. Requires targeted tile operations with instance identity and bag accounting. |
| Spatial | Induction | Implemented as induction. |
| Spatial | Conduit | Deferred. Requires canonical geometry fixtures and duplicate detection. |
| Spatial | Threefold | Deferred. Requires per-letter, physical-word or cube-history indexing. |
| Spatial | Time Capsule | Deferred. Requires per-letter, physical-word or cube-history indexing. |
| Spatial | Fractal | Deferred. Requires canonical geometry fixtures and duplicate detection. |
| Spatial | Cultivation | Implemented as cultivation. |
| Spatial | Transposition | Deferred. Requires targeted tile operations with instance identity and bag accounting. |
| Spatial | Hoarder | Existing developer fixture. No ordinary offer grants this effect. |
| Spatial | Monogram | Previously implemented as monogram. |
| Spatial | Inflation | Deferred. Requires targeted tile operations with instance identity and bag accounting. |
| Spatial | Redistribution | Deferred. Requires targeted tile operations with instance identity and bag accounting. |
| Spatial | Inheritance | Deferred. Requires targeted tile operations with instance identity and bag accounting. |
| Spatial | Conjugation | Deferred. Requires token-aware word resolution, bidirectional solver and draft input integration. |
| Spatial | Suffix Smith | Deferred. Requires token-aware word resolution, bidirectional solver and draft input integration. |
| Spatial | Prefix Smith | Deferred. Requires token-aware word resolution, bidirectional solver and draft input integration. |
| Spatial | Digraph | Deferred. Requires token-aware word resolution, bidirectional solver and draft input integration. |
| Spatial | Diphthong | Deferred. Requires token-aware word resolution, bidirectional solver and draft input integration. |
