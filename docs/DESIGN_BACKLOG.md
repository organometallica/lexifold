# Design backlog

Ideas raised in the third human playtest. Names, values and behavior remain provisional and require design review. Implementation is deferred. See the [M3.0 run design](ROGUELIKE_DESIGN.md) for proposed defaults and open decisions on draws and Insight.

## Assisted draws

M3.1 ships the approved difficulty-dependent weights for available bag tiles. The [M3.1 balance report](M3_1_BALANCE.md) measures rack composition. Evaluate placement frequency and stage results with M3.3 simulations and human playtests. Easy could start with substantial vowel/consonant and repetition assistance, Normal with moderate assistance, and Hard with unmodified draws. Assistance would decline through a run. Preserve deterministic RNG and finite bag accounting. Evaluate in balance simulation alongside progression.

## Insight, Blessings and Boons

Review whether a shared resource provisionally called Insight should replace or restructure existing consumables. Possible Blessings reveal a legal move, exchange tiles, transmute a letter, change the plane or amplify score. Possible Boons reduce costs, improve abilities, raise capacity, restore resource or reward conversion and conservation. Discuss six starting Insight, ten maximum and two restored on successful stage transitions as examples only. Design a single reconciled economy before implementation.

## Legal placement solver

Investigate deterministic hints, candidate enumeration, best-score searches and balance simulation. Search available rack IDs and blanks, all slices, both legal axes and readings, existing anchors, crosswords on all axes and active effects. Verify candidates with the authoritative validator. Evaluate indexes, tries, cross constraints, pruning, caching and interruptible execution. Distinguish a complete exhaustive no-move proof from an incomplete search. Solver support is a dependency for the hint Blessing and future balance simulation.

## Perspective mechanics

DROOP plus an off-slice Y inspired possible Parallax Boons for defined orthographic projections, Echo enchanted tiles and Phase Link Blessings for deliberate connections. Investigate discrete, deterministic projection rules. Accidental camera alignment must have no scoring effect. Projected letters should initially stay outside physical Junction and Nexus classification.

- **Parallax.** Specify a discrete projection with fixed axes and a deterministic policy for collisions or ties. Canonical identity must include projection rule, plane, projected endpoints and physical sources. Prevent rotating the camera or evaluating two readings from scoring the same projection twice.
- **Echo.** An enchanted physical cube could emit a letter at a fixed offset on a parallel slice. Define occupancy precedence, lifetime and source identity. A physical cube always wins a conflict. Multiple Echoes should never create an unbounded chain.
- **Phase Link.** Explicitly bind a physical cube to one virtual position for a bounded effect lifetime. Show the binding and confirm its trigger; define cost and cancellation in a later experiment.
- **Shared design question.** Separate physical and virtual run graphs and ledgers. Decide whether a physical run and its equivalent projection can both score, how to handle virtual-only anchors and whether an invalid projection blocks a physical move. Prefer nonblocking optional bonus experiments so ordinary placement remains intelligible. Projected connectivity never contributes to physical Junction or Nexus milestones. None of these mechanics enters M3.1-M3.4.


## Crown-dependent rewards

M3.2 crowns report stage mastery. Candidate experiments include higher-tier choices or recovery bonuses. Evaluate conditional rewards against score snowballing, resource scarcity and the incentive to keep playing short placements after meeting a target. Keep these experiments separate from the current deterministic offer distribution.


## Future solver and balance work

Compare late-stage failure rates under broader node budgets and better dense-board ordering. Add profiling on representative mobile devices before increasing default work limits. Study projection rules separately because virtual connectivity would require a different completeness argument. M3.4 can evaluate stage targets and effect interactions without changing the solver's authoritative-validation contract.


## Extended build experiments

Evaluate whether level-two offers arrive often enough, whether simpler lexical goals compete with milestone and expansion builds, and whether unfilled capacity is valuable at later stages. Try candidate-order and work-budget changes before attributing late failures entirely to targets. Closure and virtual connectivity both need precise definitions that identify newly formed patterns without rescoring old ones. Keep Parallax, projected Echo and Phase Link in the later experimental track.

## iPhone Duo compatibility

**Status:** Open. Track under M4 physical iOS verification before claiming iPhone Duo support. Requires a signed iOS build and a physical iPhone Duo.

- Verify startup and touchscreen placement on both the 5.4-inch outer display and the 7.6-inch inner display. Check landscape safe areas, tile legibility, and access to the rack and Confirm controls. [Apple technical specifications](https://www.apple.com/iphone-duo/specs/)
- Fold and unfold during a draft and after confirming a move. Verify that layout and touch targeting update without accidental placement or loss of committed progress.
- Verify backgrounding, save and resume, and late-run responsiveness on both displays. Record the iOS version, build, and results in the [device verification matrix](CROSS_PLATFORM.md).

The [tile-economy design](TILE_ECONOMY_DESIGN.md) tracks the mascot, bag population, fused fragments, variable capacity and persistent wildcard proposals.

Future share integrations include operating-system sharing, X and Instagram. Require explicit player action and keep seeds and diagnostics out of default images.

NEXI follow-ups include bespoke stretch, outfit and inspection poses, and more feedback from committed score events. Records may add details and lifetime metrics.

Post-freeze research may expand eligible rack-category content, which currently has one or two choices in audited draws. NEXI art and future behavior remain experimental.

## Deferred Ascension concepts

The [catalog disposition table](BOON_CATALOG.md) lists the resolved work-order entries and the prerequisites for deferred mechanics. Persistent wildcards, fused tiles, projection, virtual gaps and geometry-dependent effects remain experimental. Revisit late-run balance from human or longer seeded evidence after accepting the Ascension build. The mascot remains disabled.

### Android alpha follow-up

Verify the ARM64 alpha on physical phones and tablets, including small landscape layouts, cutout margins, two-finger touch, persistent rewards and audio interruptions. Profile late-run rendering and memory on hardware. Track iOS and iPadOS separately. [Device verification and checklist](ANDROID_VERIFICATION.md).
