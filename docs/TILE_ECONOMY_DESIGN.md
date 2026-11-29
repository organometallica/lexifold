# Experimental tile economy

## Hoarder fixture

Select one existing nonblank rack instance explicitly through the development fixture API. A successful stage boundary adds two points while that instance remains in the rack. There is no retroactive growth, more than one acquisition, or ordinary reward offer. The provisional cap is +16. Rearrangement and draft selection leave ownership intact. A committed or exchanged instance leaves the rack permanently and cannot earn further appreciation. Transmutation keeps the instance and earned bonus. Enchantments remain independent. The bonus contributes to ordinary word scoring before word multipliers. Printed-value eligibility checks retain their original meaning. The target and nonzero bonuses survive checkpoint round-trips. The experiment has fixture coverage and a rack marker. A player-facing acquisition flow and a dedicated appreciation animation remain open.

## Transposition proposal

Select one present A/E/I/O/U vowel and one present consonant in canonical order using authoritative draw RNG. Swap both populations simultaneously for the current supply cycle. No eligible pair means no mutation or RNG draw. Retain the destination letter's printed value and preserve independent modifiers and provenance. Rack and board remain intact. Show origin and destination on drawn tiles, with a violet border and glyph. The effect ends at replenishment. Prototype balance would allow one use per run.

Deferred because the current bag stores unowned letter recipes as strings and creates instance IDs only when drawing. A letter-only replacement would lose original-letter metadata, while preassigning IDs would change the established economy. Version a recipe record with origin and optional modifiers, update assisted sampling and exchange/Transmutation selection to compare destination faces, and serialize recipe order and provenance. Test simultaneous replacement, exhaustion, repeated eligibility, ordinary seed replay, solver use of resulting tile values, and reload before and after the first altered draw.

## Reactive mascot

An optional small digital companion can react to target pressure, Junctions, Nexuses, unusual words and mastery through concise, rate-limited text. Give it mute and reduced-motion settings, no blocking interface, no unsolicited hints, and no access to unpublished score rules. Rendering consumes public presentation events only. Test accessibility, repetition limits, and unchanged run/RNG state.

## Bag population workshop

Explore adding or removing one to three recipes, replacing small letter populations, repricing selected recipes by one point, and adding rare, vowel, blank or enchanted recipes. Scope initial candidates to the current bag cycle, use explicit player selection with a deterministic order, and permit one activation per run before considering upgrades. New IDs are allocated on draw. Removal must preserve a minimum playable population and cannot remove committed or held tiles. Keep assisted draws weighted from actual destination faces. Track recipe metadata and origin in saves and score previews. Test exhaustion, reroll prevention, deterministic replay and solver candidate generation. A future bag count screen could show aggregate populations without revealing draw order.

## Fused fragments

Represent QU, TH, ING and related fragments as ordered character tokens occupying one cell and one slot. Keep the internal order when reversing the physical cell sequence. Candidate policy uses character count for dictionary minimum, cube count for geometry, intersections and length bonuses. Validate all changed axes through the whole token. Score one physical word by canonical endpoints, even if multiple spellings validate. Define typed token selection, anchor split restrictions, wildcard interactions, point values and serialization before implementing. Solver needs token edges into the dictionary trie and canonical candidate deduplication. Test QU + I + C + K expanding to QUICK, reverse axes, crosswords, and mixed ordinary versus fused racks.

## Variable capacity

Try one temporary extra slot or one lost slot in exchange for a documented benefit. Establish capacity bounds before tuning. On shrink, block transition until the player explicitly returns the overflow and record the chosen IDs. Preserve the current bag and draw stream except for actual returns/draws. Recompute assisted weight from actual rack size. Define full-rack bonuses using capacity at the start of a committed move. Version any temporary expiration and recovery state. Test full/shrinking racks, blanks, duplicate and enchanted IDs, solver limits, narrow UI, and reload while choosing overflow.

## Persistent wildcard

Use * for a committed cube that can resolve separately along each physical word axis. Keep ? as its existing ordinary blank. An initial design could choose the first valid deterministic dictionary reading and display resolved strings in preview/inspection, with physical identity based on endpoints. Only changed maximal words should score. Decide assignment persistence on extension, value, caps, multiple wildcard interactions, and fused support before implementation. Limit initial availability and use trie branching with cross constraints and per-axis pruning. An incomplete search must remain incomplete. Verify W*LD and the perpendicular OPEN example, reverse reading, several wildcards, one-time milestones and deterministic save/load.

M5.7 adds tagged Catalyst recipes. True Wildcards remain deferred. The solver treats fixed board cells as single literal characters, and independent wildcard readings need authoritative validation and exhaustive-search checks across affected axes.

## Implemented in Infinite

Rack Extension, Expansion Tank and Compact Reactor make effective capacity authoritative. It is bounded to 4–9. Decreasing capacity retains excess held tiles, and replenishment waits until enough slots open. A rack-clearance bonus requires a full rack at current capacity. Ordinary keyboard slots and solver instance masks support the full nine. Monogram and Cultivation use a designated ordinary letter. Replicator adds a plain face recipe. Commission adds a Catalyst recipe using the already sealed shop letter. Each physical draw still creates a unique tile ID. See [Ascension effects](EFFECT_ARCHITECTURE.md).
