# Lexifold roguelike systems design

M3.0 design specification, 2026-11-24. The M3.1 work order authorizes the Standard run and deterministic assisted draws below. Their balance values remain provisional. M3.2 implements the approved Insight, Blessing, Boon and enchantment catalogs, plus the authorized mastery and reward interface. Solver-dependent features remain future work. Practice retains its legacy draws and 30-turn target-free loop.

## Standard run

| Stage | Turn allowance | Initial target |
| --- | ---: | ---: |
| Foundation | 6 | 40 |
| Expansion | 6 | 65 |
| Weave | 6 | 90 |
| Convergence | 6 | 125 |
| Nexus | 6 | 165 |

Keep all five stages and the physical board, rack, bag, tile IDs, milestone masks, Boons, Insight and cumulative score throughout the run. Targets and turn allowances come from versioned content. Clear only the prior stage score and reset the free exchange allowance on entering a new stage. Preserve the scheduled plane index across stages, including passes. Temporary turn effects expire on the defined turn boundary. No-move status is advisory: the player can still exchange, activate an eligible ability, or pass until the target check. Place or Pass spends one turn; unsuccessful actions and reward selection spend none.

On the last allowed turn, atomically record results. A target met or exceeded yields success. In the later effect-enabled run, after stages 1–4, grant stage recovery once, generate and save the reward offer, show results, then allow one Boon choice (or advance if no eligible offer). Stage 5 success gives victory without a reward or a recovery payout. Any missed target ends Standard in defeat. Explicit abandonment is a separate terminal outcome. Retain board inspection and the final stats for each terminal outcome. No town, shop, between-run unlocks or hidden extra turns.

**Early success default:** Keep the remaining turns up to the ordinary cap, exactly as the GDD does today, and show “Target met” immediately. Extra turns can build useful geometry or add run score, but the target yields one fixed reward and one recovery payout. Early termination would cut playtime and reward efficiency at the expense of board development and might reward intentionally delaying success. Carrying unused turns forward would make early success compound future power and change total run length. Neither alternative is part of the initial progression experiment.

Maintain stage score and run score as separate signed 64-bit counters fed by the same finalized move event total. The stage quota only reads the former. Current scoring derives changed-word, length, clearance, Junction and Nexus events in a single evaluator. Before adding Boons, introduce an ordered, immutable effect context from committed run state. Each modifier receives pre/post board facts and structured events; apply modifiers at their GDD-defined phase, emit explanatory events and accumulate without double-counting component and subtotal rows. No score changes across repeated previews or repeated confirmation. Define a content-validated score ceiling or checked arithmetic before adding large multipliers. UI score animation reads awarded values and never calculates game outcomes.

Stage state machine: PLAYING -> STAGE_RESULT -> REWARD_PENDING -> PLAYING, or terminal VICTORY/DEFEAT/ABANDONED. Save the transition identity and the sealed reward choices with the action. Never re-roll or repay by reopening a screen. Persist selected reward and new state in the same successful action. Reward generation has a separate seeded stream; availability filters never use draw RNG. Keep the one-of-three reward timing when rewards become available. M3.1 has no reward offers. A qualified nonfinal result continues directly to the next stage on confirmation. Missed targets and final success are presented as stage results first, then acknowledged to reveal defeat or victory.

Standard launch selects Easy, Normal or Hard and accepts a seed or creates one once. Recommend Normal as the initial default. Do not scale targets by difficulty in the first test, so assisted draws can be measured independently. Retry with the same seed, difficulty and ruleset; New Seed creates a distinct run. Practice remains untimed, capped at 30 turns and target-free, with optional rewards every six turns once rewards land. The GDD does not specify whether a final Practice reward is meaningful; omit it at turn 30 because no playable stage remains. Keep Practice out of Standard records and keep the current M3.0 Practice build unchanged. Tutorial uses an authored fixture, isolated from Standard saves and sampling.

## Deterministic assisted draws

Use integer weighted sampling without replacement from the actual available bag, never from the base distribution if a cycle is in progress. Each eligible recipe has a count; category ordering is A–Z then blank. For a draw, build cumulative mass in that order as count times weight, draw one unbiased bounded integer, and remove exactly one instance of the selected recipe. A cycle refills from the versioned base distribution only when a draw is needed and the bag is empty. The 100-recipe base distribution and printed values remain unchanged.

Let n be the existing rack size immediately before the draw and v the count of printed A/E/I/O/U. The assessment applies to the resulting partial rack of size m = n+1. The soft vowel band uses L(m) = floor(2m/7), U(m) = ceil(4m/7). For candidate c, let afterV = v + vowel(c) and matching be the count of matching printed nonblank letters already in the rack. Define:

- vowelPenalty = max(0, L(m) - afterV) + max(0, afterV - U(m)).
- repeatPenalty = max(0, matching - 1), so a second copy is unpenalized.
- weight(c) = clamp(floor(1024 * 1024 / (1024 + strength * (2 * vowelPenalty + repeatPenalty))), 160, 1024).

| Difficulty | Stage 1 | Stage 2 | Stage 3 | Stage 4 | Stage 5 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Easy | 900 | 675 | 450 | 225 | 0 |
| Normal | 450 | 338 | 225 | 113 | 0 |
| Hard | 0 | 0 | 0 | 0 | 0 |

Example: at Easy stage 1, drawing the seventh tile with one vowel and five nonvowels gives a vowel candidate weight of 1024 if there is no repeat penalty. A nonvowel without a repeat penalty gets floor(1048576 / 2824) = 371. If the rack already contains two copies of that nonvowel, its weight drops to floor(1048576 / 3724) = 281. On Hard all three weights are 1024. A bag with 100 recipes has total mass at most 102,400, safely within the existing bounded sampler range.

With no penalties, the per-copy weight is 1024. Strength zero is exactly uniform per bag occurrence. The lower bound protects rare letters from disappearing. Rare/high-value letters have no hidden class adjustment. Blanks occupy rack capacity and are neither vowels nor repeated printed letters. An enchanted occupied rack slot counts by printed face; the bag contains only base recipes. A placed assigned blank remains in the board as that face, never enters draw weighting. These coefficients and schedules are starting hypotheses, not guarantees.

Use the same current-stage per-draw function for opening, ordinary replenishment and exchanges (including Renewal). Opening is seven sequential draws from an empty rack. Proposed M3 version removes the legacy opening retry for all three difficulties; Hard gets independent uniform per-occurrence draws from the original finite contents. In an exchange, remove all chosen tiles before assessing the rack, draw replacements before putting any surrendered recipes back, and then return eligible base recipes in a fixed order. A refill triggered mid-exchange counts as the next cycle. This avoids immediate buyback of surrendered copies. Never reroll an unfavorable result or replace an excluded rare recipe.

Keep the existing Park–Miller draw and reward streams with rejection sampling for bounded indices. Reuse the current seed-to-stream derivation while incrementing the draw algorithm version. Fill counts from the manifest at cycle start without a shuffle. Add exchanged recipes to their counts after all replacement draws. Fix A-Z then blank ordering and the integer rounding above in golden fixtures. Store seed, difficulty, rules and dictionary hashes, draw algorithm version, remaining recipe counts/order, cycle counter, rack IDs/state, next ID, draw and reward stream state, and run phase. Save after each committed action. Use separate randomness for cosmetics. Older checkpoints keep the legacy algorithm and retry policy if supported; otherwise preserve the file and report a version mismatch. Do not reinterpret a saved legacy seed under new sampling.

Acceptance: golden opening and exchange vectors for every difficulty; mid-operation refill; every available occurrence keeps positive probability; Hard's first-cycle multiplicities equal the manifest; equivalent saved and uninterrupted runs match future draws and offers byte for byte. Compare mean vowel counts, repetition tails and stall/pass rates by stage across an identical seed corpus. Verify that changing camera, rack display or preview frequency consumes no gameplay randomness.

M3.1 implements this sampler and stage configuration. See the [balance report](M3_1_BALANCE.md) for the paired results and limits.

## Insight economy and transaction rules

Start at 6, cap at 10, restore 2 at each of the four successful interstage transitions. This yields at most 14 spendable Insight before cap overflow, enough for an opening choice and a mid-run cadence without allowing frequent spend on every turn. At no more than 2 per common Blessing this represents seven purchases if all recovery is used. At 3 per specialist ability it permits four with 2 remaining. If playtests show hoarding, measure cap waste, spend mix, use before defeat and late-stage starvation before changing the budget. A player who never spends reaches the cap at the second successful transition and loses up to four points to later cap overflow. The UI should expose the actual restore and overflow at each stage result. No recurring recharge from passing or zero-risk actions. Use the same pool for all difficulties initially so assistance is the sole difficulty variable.

A single Insight meter replaces one-charge consumable inventory in Standard once replacement abilities are approved. Retire the separate Refresh item when Renewal is implemented. Keep once-per-stage free Exchange, Pass, reachability of later slices and ordinary rack draws as an independent recovery floor. M3 must map or retire the old Wild and Gyroscope explicitly; avoid parallel inventories and preserve legacy saves under their own rules.

| Action category | Examples | Cost and timing |
| --- | --- | --- |
| Free presentation | Preview, cancel, inspect, shuffle rack | No turn or Insight, no RNG |
| Free transactional | One stage exchange, choose interstage reward | No turn or Insight, may change rack or reward state |
| Turn action | Confirm placement, Pass | One turn, zero Insight |
| Explicit activation | Blessing choice, inspected cost, activate | Pay only when its valid persistent outcome commits; normally no turn |

Show balance/cap on the HUD, show modified cost and eligibility on each ability, and explain whether activation spends a turn. Restrict activations to PLAYING at a settled revision, with no pending stage/reward transition or conflicting draft. Inspect targeting and price without mutation. Cancellation, insufficient funds, stale revision, invalid target or failed action leaves Insight, RNG and board unchanged. Reprice and revalidate in the authoritative controller, then commit outcome and resource delta together. Persist modifiers, active turn effects, rewards, capacity, balance, recovery flags and activation limit counters. No action can retroactively modify a recorded score.

Initial cost adjustment order: base + flat changes followed by rational multipliers and rounding up once, clamp to at least 1 on repeatable paid actions. Disallow zero-cost repeatable effects. Initial cap is fixed; any later capacity Boon clamps capacity to content-defined bounds and never fills new space automatically. Restores cannot be triggered by spend, cancellation, hints or exchange. Future conversion effects require explicit per-stage budget, unique one-time triggers, and protection against chaining conversion, multipliers and refunds. Recovery identifier is run ID + stage index so reload and repeated input never duplicate it. Run and stage scores count final awarded points after modifiers. Insight recovery never scales with the scoring multiplier.

## Initial Blessings

| Blessing | Provisional cost | Valid outcome |
| --- | ---: | --- |
| Revelation | 2 | Show one validator-checked legal placement from current rack and current plane, with exact cells and blanks. Solver uses bounded interruptible search and no draw RNG. Charge only when a valid result remains current and is revealed. A canceled, stale, exhausted or unfinished search costs nothing and reports whether exhaustive proof exists. Offer at most one successful reveal per turn until hint caching is designed. Revealing does not place tiles. Solver ship gate. |
| Renewal | 2 | Choose one to three distinct unreserved rack tiles and replace through the ordinary versioned exchange sampler, including refill-before-return. A free exchange remains separately available and unchanged. Explicit confirmation warns when an enchantment would be lost. Limit one successful Renewal per turn for the first balance slice. Insufficient selection or invalid IDs cost nothing. |
| Transmutation | 3 | Swap one available printed, nonblank, unenchanted recipe with a requested different letter that already exists in the current finite bag. Remove an actual matching occurrence deterministically, return the old recipe, retire the chosen rack ID and create a fresh ID at the same rack slot. No draw RNG or refill is needed. If the desired token is absent, show it unavailable and leave all state intact. Limit one successful Transmutation per turn until reviewed. Blanks and enchanted tiles cannot be targets. Printed value comes from the new recipe, with no enchantment or counters inherited. A returned recipe becomes ordinary available supply. |


| Blessing | Provisional cost | Valid outcome |
| --- | ---: | --- |
| Freedom | 4 | Select either plane other than the current scheduled plane, then select a legal slice. Pay when the override commits. One activation per turn. Confirm or Pass clears it and advances the original scheduled index exactly once. Resume-from-chosen-plane would let a player repeatedly skip planes with enough Insight and make the minimap prediction harder to interpret. |
| Amplification | 4 | Arm one charge for the current turn. Double the final score of the first valid confirmed placement after all other scoring phases. Invalid drafts preserve the charge. Pass clears it without refund. Stage boundaries and terminal states cannot carry an unused charge. One activation per turn; no extra stacking with itself. |

Every Standard run starts with the four non-solver Blessings once M3.2 lands. Revelation joins the starting list in M3.3 after its solver acceptance checks. Unlocking abilities as rewards would reduce onboarding complexity but hide core resource decisions behind randomized offers. Keep the initial list fixed. Enforce once per turn per ability; different abilities can be combined at full combined cost. A discounted cost never falls below one. Pending targeting can be canceled without charge; committed activations are irreversible. Save the activation receipt, turn ID, usage flags, armed score multiplier, plane override and (for Revelation) revealed move. A paid hint can be viewed again for free until turn end; after the position changes, hide stale hints without refund or a second charge that turn. No activation triggers another activation. Boons affect cost only where stated below.

Acceptance fixtures by ability:

- Revelation covers current, stale, canceled, exhausted and incomplete searches, cached reopening, exact blank assignments, no RNG draw and save/load at reveal.
- Renewal covers 1/2/3 tiles, duplicate IDs, refill before return, enchantment loss, unchanged free exchange and the per-turn limit.
- Transmutation covers missing token, blank/enchantment rejection, correct recipe count and new ID/value, save/load, no RNG and no immediate targeting of the same ID.
- Freedom covers either alternate plane, invalid slice, same-plane rejection, interrupted targeting, Confirm, Pass, predicted next plane and restore.
- Amplification covers ordered double scoring, invalid preview, pass expiry, reload, stale/repeated activation, overflow rejection and score transfer matching the awarded delta.

## Boons and interstage offers

All trigger prospectively. Each is unique, permanent and level one initially. An owned Boon cannot be offered again. Parameters are versioned and provisional. All caps are per committed move unless marked otherwise. Preview produces the same events and deltas as commit, with no mutation.

| Boon | Player-facing description and exact resolution | Interaction and required fixture |
| --- | --- | --- |
| Lexicographer | Primary words of six letters or more earn double their word value. Apply at primary-run multiplication before length bonuses. | Multiplies with Gilded. Test length five versus six and unchanged secondary value. |
| Minimalist | Earn +8 when the maximal primary word has exactly three letters. Emit one flat bonus. | Both readings share one grant. Test extension to four. |
| Architect | Double new Junction and Nexus milestone points. Apply per newly earned milestone. | Stacks with Catalyst to 4x. Test direct three-axis promotion and no historical bonus. |
| Heavy Metal | Double effective value of tiles with printed value at least five in every changed run they enter. | Growth cannot qualify a cheaper tile; a blank remains ineligible. Test effective vs printed and Volatile stacking. |
| Frontier | Earn +3 per new cube outside the pre-turn bounds, up to +12. Skip an empty board. | A cube outside multiple faces counts once. Test negative coordinates and opening. |
| Compaction | Earn +2 per unique new-to-old face adjacency on either axis perpendicular to the primary axis, up to +12. | Counts geometry once regardless of corresponding words. Test new-to-new exclusion and cap. |
| Reserve Rack | On the one free exchange each stage, gain +1 Insight if at least four distinct tiles are exchanged. | Renewal never triggers this effect. Spend the free exchange flag even at full Insight. Test three versus four, cap and stage rollover. |
| Enchanter | Add +2 to each enchanted tile's effective value in each changed run. Apply before tile multipliers. | Multiple changed axes can score the value; Growth still increments once. Test a two-run enchanted tile. |
| Nexus Scholar | Gain one Insight on the first move per stage that awards at least one new Nexus. | Cap may waste it. Consume the stage grant flag even at full capacity. Test multiple new Nexuses, previews and reload. |
| Steward | Renewal costs one less Insight, to a minimum of one. | Quote and commit must agree at the same revision. Test Renewal costs with and without the Boon, and stale quote rejection. |
| Frugal | At a successful nonfinal stage boundary, gain +1 Insight if balance was at least four before any stage recovery. | Add to the base recovery as a single capped grant. Test threshold, full capacity, final stage exclusion and reload. |

Keep the GDD free exchange allowance of one action per stage for one to seven tiles. Reserve Rack adds a bounded transactional recovery incentive. Preview eligibility uses the committed rack at evaluation time, independently of display order. Insight generated from a Nexus is counted before the Frugal threshold check if the same placement ends the stage.

Offer two distinct unowned Boons and one eligible enchantment, sampling in stable content-ID order from the independent reward stream. Eligible enchantment requires an unenchanted nonblank rack cube. Fill missing Boon slots from remaining distinct eligible enchantments. If the enchantment slot is missing, fill from unoffered Boons. If fewer than three legal options exist, show fewer. Persist the ordered offer and the eligible target snapshot before showing it. A reward choice is atomic and can affect only the next stage onward. Reserve a stage skip for no eligible offers. Test empty and singleton pools, combined fallback, unique ownership, target validation, reload and repeat-confirm rejection. The M3.2 stage-result modal opens the sealed reward choices. A confirmed choice advances to the next stage and announces its target. M3.4 retains the complete integration and human balance review.

Defer Boon levels, additional Blessings as rewards, Insight-only rewards and reward rerolls. Raising the resource cap may help banking but would weaken scarcity before spend rates are measured. Limited free activations require distinct depletion flags and can undercut cost reductions. Alternate Blessing upgrades can compete with stronger core Boons once usage is understood. Score-to-Insight conversion directly rewards score multipliers with more activations and is the highest loop risk; do not ship it initially. Frugal tests conservation with a bounded event; Nexus Scholar tests earned replenishment without proportional score conversion. Vowelist, Suffix Specialist, Chain Reaction and Symmetry remain legacy-design alternatives pending review of this smaller differentiated pool.

## Enchanted tiles

Grant via stage reward to one existing unenchanted nonblank rack instance. Keep its ID, recipe and printed value; attach one content effect ID. No random enchantment draws and no transfers. Exchanging an enchanted tile discards its enchantment after warning and returns only its base recipe. Transmutation excludes it. Once placed, it remains a physical cube with the effect and participates in normal connectivity. Persist ID, base recipe/value, blank flag and face, enchantment ID, Growth and milestone flags. Existing tile snapshots cover these fields; add versioned effect definitions, content validation, separate printed/effective display and per-effect events. Inspections give a badge, name and actual contextual values. Preserve the existing glyph and point-value toggle.

| Effect | Exact trigger and timing | Regression and interaction |
| --- | --- | --- |
| Gilded | Double each changed run containing any Gilded cube, once per run. | Two Gilded cubes still double once; dual readings never duplicate; stacks with Lexicographer. |
| Catalyst | Double each newly earned milestone bonus on this cube. | Direct Nexus produces two distinct awards; no repeat on extension; stacks with Architect. |
| Growth | Use stored bonus during scoring; gain +1 after any scored placement involving it, once per cube per move, cap +10. | Save/load mid-growth and test multi-axis scoring counts one increment. |
| Volatile | Multiply tile effective value by five in each changed run on the cube's placement turn only. | Check later extensions apply no multiplier; stacks with Heavy Metal. |
| Resonant | Add +3 per occupied face neighbor in post-placement geometry, max +18 per occurrence. | Test neighbors on all axes, no draft-order dependence, value multipliers apply afterward. |

## Deterministic effect resolution

1. Freeze ruleset, pre-state revision, rack and active plane. Validate placement using the existing evaluator. Build post-placement topology without mutating the board. Canonicalize changed runs by axis/start/end and compute new milestone flags by tile ID.
2. Compute value for each tile occurrence in each changed run: printed value plus existing Growth, Resonant and additive Boon values, then multiply eligible tile factors. Blank base is zero. Use checked nonnegative signed 64-bit arithmetic.
3. Sum each physical run once. Apply eligible run factors using unique run/effect keys. Record each run's subtotal and its explanatory effects separately, so clients never sum subtotals and component rows together.
4. Sum scored runs. Add primary length, rack clearance, independent milestone bonuses (with applicable milestone multipliers) and flat Boon bonuses. Apply the armed Amplification factor once to the whole result. Initial score factors are integers. Future rational score factors require an explicit new phase rounding contract. Costs round up once as above.
5. Build one immutable delta and a score ledger whose counted rows sum to the final award. Record move ID, phase, source/effect ID, affected tile IDs or canonical run ID, base amount, modifier, delta, subtotal and counted-row flag as applicable. Compute Growth and milestone writes, consume turn effects, apply bounded Insight grant, update stage and run totals, then derive stage result and stage recovery from post-score state. Preview may explain deterministic projected deltas; no reward/draw RNG is consulted.
6. Commit validates revision and action ID, reuses or reproduces the evaluator plan, applies the complete delta, replenishes via draw RNG, advances turn/schedule and generates any pending offers via reward RNG. Save before presenting results. Save failures must not expose a successful transaction, and replay cannot reapply it. Pass uses the same stage evaluator with no score events. Reward acquisition has its own transaction and never retriggers placement effects.

Sort within each phase by content priority, stable effect ID, then canonical run or tile ID. Use a stable event key containing action, phase, effect and target; deduplicate before awarding. One reducer per phase consumes only earlier phase facts, never events emitted by itself. No recursive signals, score proportional Insight, refunds or reprocessing. At initial content bounds reject overflow with a structured error and no mutation; validate worst-case supported catalog combinations before shipping. Use a hard checked 64-bit bound for stage and run accumulation. Resource restoration is bounded by catalog flags and capacity, with at most one Nexus grant and one Reserve Rack exchange grant per stage, and at most three nonfinal stage recovery per boundary. Test simultaneous triggers, randomized event input order, count-once ledger totals, rational cost rounding, limits, save failure and identical preview/commit.

## Legal-placement solver

The implemented solver uses sorted prefix intervals indexed from both readings of each accepted word. See [solver design and guarantees](SOLVER.md). Distinct reversed sequences enter independently as geometry candidates; canonical physical identity deduplicates validated output. A frequency index can reject impossible empty-board patterns and serve benchmark baselines, but cannot replace geometry-aware pruning. For nonempty board enumerate eligible committed anchors in every active-plane slice, both legal axes, and bounded start/end intervals. A run must contain at least one existing anchor and one new cube. Use occupied runs to skip fixed spans and stop exploring when the rack cannot fill intervening holes. On an empty board enumerate origins and intervals crossing it. Bound all intervals by lexicon maximum and the rack size, including lengths beyond seven from reused letters. Trie traversal consumes fixed board letters or unique rack instance IDs, branching for blanks with an explicit assigned face. Symmetry prune truly interchangeable IDs only, retaining distinctions for enchantments, value and effects.

Precompute legal cross-letter masks for candidate cells on the two perpendicular axes from fixed neighboring maximal segments, accepting either direction. Because other new cubes share the primary line, they cannot enter those perpendicular runs. Skip masks for length-one runs. Apply maximal-run boundary and minimum-length checks, then evaluate every candidate through the authoritative placement/effect pipeline. Deduplicate by coordinate, tile assignment and canonical primary run, preserving relevant identity and deterministic display intent. Rank finalized score descending, then canonical coordinates, word geometry and sorted placement IDs; ties never depend on worker order.

Search a detached snapshot on one worker with cancellable, deterministic node budgets. Publish result on the main thread with the originating revision. Return FOUND (valid candidates, with completeness flag), EXHAUSTIVE_NONE, or INCOMPLETE (including cancel/budget reason, never proof of a stall). Require complete coverage for a no-move conclusion. Any-move hints may stop at first valid candidate. Top-K results are labeled provisional until exhausted. Key caches by dictionary/rules hash, board/rack/effect revision and plane override. Exclude camera, visual rack order and selected slice from global solve keys. Reject stale results and revalidate on reveal before charging. Revelation can show a found legal move from an ongoing search, with no charge if no valid move is presented.

Provisional desktop targets on the 210-cube fixture: main-thread work under 4 ms per frame, first legal hint under 250 ms median and 1 s p95 where a move exists, cancel acknowledged under 50 ms. Budget full enumeration separately and report exhaustion and wall times by fixture; do not impose a timeout as a correctness limit. Test exhaustive results against a brute-force tiny lexicon, wildcards, dense out-of-plane masks, both read directions, overrides, score effects, timeouts and save/reload. M3.3 must demonstrate reliable valid hints before exposing Revelation.

## Progression interface and simulation

Start menu offers Standard difficulty and optional seed, Practice and authored Tutorial. Top HUD keeps run score visually distinct from stage progress (stage/5, turns remaining, stage score/target). Put Insight current/cap beside compact Blessing actions with eligible/disabled reasons and explicit costs. Inspect Boons or enchanted cube marks via expandable details, and keep the construction board, map, rack and live preview in their existing positions. Stage result summarizes score, target, remaining recovery and overflow. Reward pane presents up to three options with an explicit confirmation and target selection for enchantments. Victory and defeat expose seed, difficulty, stage reached, turns, score totals, milestones, awards, spend, cause, board inspection, replay and exit. Save phase restores the appropriate screen. Keep keyboard focus order, controller-friendly action labels, touch-sized targets, scrolling details on compact layouts and reduced motion.

Run paired seeds for all difficulties and strategies with frozen config and dictionary hashes. Log per turn and stage: mean score, stage completion, legal-move frequency with exhaustive/incomplete counts, rack vowel/consonant and duplicate histograms, certified stalls, Insight earned/spent/wasted, Blessing use, offer/select rates, effect marginal points, dominant combinations, diversity, run length and terminal causes. Track duration separately from simulation runtime. Compare fixed baselines: first legal, highest immediate score, topology-aware (favor future intersection opportunities), resource-capped greedy, and deliberate passes/exchanges. Replay counterfactual scores for marginal effects where state is unchanged, and use paired independent runs when actions diverge. Publish sample size, quantiles and confidence intervals, node budget and censored results. Do not treat incomplete searches as dead ends.

Use simulation to identify distribution tails, target cliffs, dominant multipliers, resource waste, reward eligibility and variance by seed. Human testing determines readability, vocabulary accessibility, meaningful strategy, satisfaction, hint value, frustration and session duration. A solver with an exhaustive dictionary and perfect geometric enumeration overestimates human options; a greedy solver underestimates longer-term structure planning. Record none of the provisional numbers as measured outcomes.

## Review decisions and compatibility

- Standard retains the GDD's six turns even when target is reached early. Initial stage targets stay 40/65/90/125/165, shared across Easy/Normal/Hard.
- Approve the versioned draw rule and retirement of the legacy opening retry for new Standard runs. Hard samples uniformly from the original finite supply. Keep legacy practice fixtures and saves under legacy policy.
- Approve replacing Refresh, Wild and Gyroscope with the one-pool model. Renewal is bounded to three; Transmutation swaps an actual finite recipe and does not generate a wildcard; Freedom resumes the scheduled cycle. Amplification adds a new final scoring phase.
- Approve the proposed unique Boon catalog and retained enchantments, offer composition, and no additional inventory/upgrade levels at launch. Original passive effects and stage reward rules remain the previous specification until formally revised.
- Confirm the numeric targets, draw strengths, Insight budget and Boon caps as initial tuning defaults. Solver budgets and threshold targets require measurement. Confirm whether legacy Standard saves exist before enabling a migration path.
- Keep Parallax, Echo and Phase Link in the [experimental backlog](DESIGN_BACKLOG.md) until independent evaluation after baseline progression. Virtual connectivity cannot create physical Junctions or Nexuses.

See the [staged roadmap](ROADMAP.md) for dependency gates. The M3.1 work order authorizes progression, assisted draws and two spatial planning tools. The remaining mechanics require their respective implementation gates.


## M3.2 mastery and shipped scope

Mastery compares confirmed stage score with ceil(target × percent / 100) for 100/120/150. A draft can project a different crown without awarding it. The highest newly crossed tier is celebrated; reaching Gold does not cap score. Crown tier never changes Insight, reward composition, or turn allowance.

The tested shipping catalog includes Renewal, Transmutation, Freedom and Amplification, all eleven unique Boons, and the five enchantments above. Insight capacity is stored with the run at its approved fixed value. No current effect increases capacity. M3.3 enables Revelation for new Standard runs after the solver checks. Prior checkpoints retain their rules policy. Enchanted rack and board tiles keep their instance ID; the bag holds base recipes, and exchanging an enchantment destroys its effect as specified. Existing M3.1 saves continue with their original draws and progression.


## M3.4 format and catalog overlay

The [M3.4 specification](M3_4_EXTENDED.md) defines Standard, Classic and Extended. Its expanded rarity and upgrade rules supersede the earlier level-one policy only in Standard and Extended. The [catalog audit](internal/BOON_CATALOG.md) gives exact effects, levels and test fixtures. The five established stage targets and Frontier's value are unchanged. Perspective mechanics and crown-based mechanical rewards remain experimental backlog entries.

[Experimental tile economy](TILE_ECONOMY_DESIGN.md) records the Hoarder trial and deferred Transposition recipe model.

See [XP economy](XP_ECONOMY.md) and [The Exchange](SHOP_CATALOG.md) for alpha.4 progression and provisional prices.

See [alpha.5 feedback revision](M5_8_REBALANCE.md) for policy migration and additive Monogram scoring.

## M5.10 Ascension overlay

Infinite adds generated stages, separate retirement and ranking, exact score and XP arithmetic, and a larger reward catalog. Existing finite mode definitions remain the balance controls. See [progression](INFINITE_MODE.md), [effects](EFFECT_ARCHITECTURE.md), and [build archetypes](BUILD_ARCHETYPES.md).

Alpha.8 reuses all existing Boon mechanics and changes only future-run Infinite targets. Keep the alpha.7 profile reproducible. See [curve calibration](INFINITE_TARGET_AUDIT.md) and [Boon scaling](BOON_SCALING_AUDIT.md).
