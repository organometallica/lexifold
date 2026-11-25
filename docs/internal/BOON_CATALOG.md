# Internal Boon catalog

Classic uses the original eleven, unique and level one. Standard and Extended use all nineteen. Acquisition affects future actions only. New Boons enter the unowned pool. For the three eligible Boons, an upgrade replaces the current value at level two. Offers never grant repeat copies or stack duplicates. Distinct named effects can interact according to the normal effect order.

## Existing catalog audit

| Identifier and name | Role and player-facing action | Exact trigger and output | Expanded rarity | Regression |
| --- | --- | --- | --- | --- |
| lexicographer · Lexicographer | Extend long primary words | Length six or greater doubles primary word value before length bonuses. Stacks with Gilded. | Uncommon | JAZZES with Gilded and Heavy Metal |
| minimalist · Minimalist | Play short words | Exactly three letters in the maximal primary word, +8 once. | Common | CAT versus opening Frontier |
| architect · Architect | Build intersections on new axes | Doubles newly scored Junction and Nexus awards. Catalyst can combine for 4×. | Uncommon | JAM and MAP milestone fixtures |
| heavy_metal · Heavy Metal | Reuse rare printed letters | Each tile printed at least 5 points doubles effective value in each changed run. | Common | JAZZES rare tiles |
| frontier · Frontier | Expand either end along the construction axis | +3 per distinct new cube outside the pre-turn bounds, up to +12. Excludes the opener. | Uncommon | Boundary and both-end expansion |
| compaction · Compaction | Build beside an old word | +2 per new-to-old face pair perpendicular to the primary; +12 cap. | Common | Two qualifying perpendicular contacts |
| reserve_rack · Reserve Rack | Refresh four or more letters in the free exchange | Restore 1 Insight once through the free stage exchange. Renewal does not count. | Common | Free exchange and Steward |
| enchanter · Enchanter | Score enchanted tiles in multiple words | +2 effective tile value per changed run before tile multipliers. | Uncommon | Enchanter followed by Volatile |
| nexus_scholar · Nexus Scholar | Make a three-axis intersection | +1 Insight on first new Nexus per stage; opportunity used even at capacity. | Rare | Nexus award and stage flag |
| steward · Steward | Buy Renewal for less | Reduce Renewal cost by one, minimum one. Stacks with Providence in expanded runs. | Uncommon | Price and minimum |
| frugal · Frugal | Keep four Insight before a successful boundary | Recover +1 at nonfinal stage recovery when current Insight is at least four. | Common | Cap, recovery preview and save |

The existing choices support long versus short words and planar expansion versus tighter contact. Frontier and Compaction are contrasting geometry incentives. Architect amplifies every new milestone; the new Crossroads requires several Junctions in the same transaction. Existing resource choices mainly either reward saving or target Renewal. They lacked a first-use discount and a reserve-capacity choice. The catalog had no dual-reading, vowel-diversity or palindrome incentive before M3.4.

## Expanded additions

| Identifier and name | Role and exact effect | Levels and rarity | Regression |
| --- | --- | --- | --- |
| high_rise · High Rise | Extend above the old maximum Y. Earn one flat bonus on non-opening placements, independent of how many cubes cross the maximum. Can stack with Frontier. | +6/+9, Uncommon | Upward boundary and simultaneous Frontier |
| gravity_well · Gravity Well | Build within Manhattan distance two of a pre-existing Nexus. Count each new cube once, at most three per move, regardless of overlapping old Nexuses. | +2/+3 per cube, Rare | Existing Nexus radius and replacement level |
| crossroads · Crossroads | Earn one flat bonus if a move earns two or more new Junction milestones, including direct Nexus promotions. | +7/+10, Uncommon | Two valid crosswords and Architect |
| vowel_harmony · Vowel Harmony | Earn +5 if the primary contains three distinct A/E/I/O/U faces. Assigned blanks count. | One level, Common | AUDIO and Gilded |
| palindrome · Palindrome | Earn +10 if the primary has five or more letters and one spelling in both directions. | One level, Rare | LEVEL and Gilded |
| double_take · Double Take | Earn +6 if the primary has two different accepted readings. A physical word gets one baseline score and a palindrome cannot trigger this effect. | One level, Uncommon | STOP/POTS and LEVEL |
| providence · Providence | First successful Blessing each stage costs one less with a floor of one. Failed and cancelled attempts preserve the opportunity. Applies to Revelation on delivery. | One level, Uncommon | Steward floor, activation, Revelation and restore |
| deep_reserves · Deep Reserves | Add two unfilled Insight capacity on acquisition. | One level, Common | Capacity 12, unchanged balance, save and replay |

Spatial and lexical effects enter the flat placement phase before Amplification. All use the authoritative pre-turn board, accepted primary readings or actual new milestone events. Receipts identify the effect and level. The solver uses the same evaluator and benefits from no special exceptions. Resource effects resolve in the controller's checkpoint transaction. Stage resets do not erase levels. The existing catalog lives in data/roguelike.json. Expansion descriptions, thresholds, ranks and values are in data/run_expansion.json.

Deferred candidates include Closure, which needs a readable definition of a newly closed loop, anagrams, which would require a historical spelling index, and tile duplication or additional wildcards, which would alter the current supply model. Further resource generation is deferred pending playtest data. No new Boon changes printed tile values or the assistance schedule.
