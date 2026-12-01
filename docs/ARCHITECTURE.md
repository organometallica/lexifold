# Lexifold architecture

[Game design](GAME_DESIGN.md) defines gameplay and release acceptance. The project uses standard Godot 4, GDScript and the Compatibility renderer. The startup scene hosts the Practice menu, gameplay HUD and independent construction and structure viewports. The headless engine has no dependency on that scene, camera or input device.

## Headless interfaces

| Component | Responsibility |
| --- | --- |
| `LexifoldGrid`, `LexifoldBoard`, `LexifoldWordRun` | Sparse `Dictionary[Vector3i, LexifoldTile]`, positive axis steps, inclusive bounds, neighbors, occupied slices, anchor candidates, maximal runs and ordered board snapshots. |
| `LexifoldTile`, `LexifoldRack`, `LexifoldTileBag` | Identity, blank assignment, printed value, effect slots and milestone flags. The rack holds instances. The bag holds recipes and instantiates new IDs through the controller. |
| `LexifoldRulesContent`, `LexifoldLexicon` | Versioned rule and balance data from `data/rules.json`, plus an offline dictionary hash set checked against its manifest on load. |
| `LexifoldPlacementDraft` | Primary axis, slice and assignments of rack IDs to integer coordinates, with an optional blank face per placement. |
| `LexifoldPlacementEvaluator` | Pure evaluation over committed state and a temporary tile overlay. Validates complete maximal runs across all three axes and deduplicates by axis and endpoints. |
| `LexifoldMoveEvaluation` | Revision, validity, error codes with coordinates and optional word, changed runs, score events and proposed tile/milestone changes. |
| `LexifoldScoreEngine` | Adds signed 64-bit score events in order for changed runs, primary length, rack clearance and milestones. Future tile value and word multipliers fit into run scoring, with flat effects added as events and state changes included in the delta. |
| `LexifoldTurnState` | Tracks scheduled and active plane, predicts the next plane, retains the last anchor and derives its default slice. Advances on placement or pass and expires an override. |
| `LexifoldRunController` | Owns run state. Implements seed start, preview, revision-checked Confirm, pass, free exchange, six-turn stage boundaries and checkpoints. Supplies detached state via `read_state()`. |
| `LexifoldRunCodec` | Writes schema-tagged binary snapshots using built-in variants, without object serialization. Checks a SHA-256 payload digest, rules and dictionary hashes, tile identity and state fields before restoring. |

## Transactions and determinism

Call `preview(draft)` and pass its revision to `confirm(draft, revision)`. Confirm re-evaluates through the same evaluator and checks the revision before modifying committed state. Each successful action publishes a new revision. Preview and rejected actions leave the bag, RNG, board and other state unchanged. A legal placement consumes the selected instances, replenishes the rack, applies milestone masks, records the score and advances the turn. Word and milestone output uses lexicographic coordinate order after the primary word.

Draw and reward state use separate Park–Miller MINSTD streams (multiplier 48271, modulus 2147483647, stream offset 104729). Bounded draws use rejection sampling. Supply starts in A–Z order followed by blanks, shuffles using descending Fisher–Yates and draws from the tail. Opening policy checks at most 20 full starting-rack candidates. Exchange draws before shuffling returned recipes back into the remainder, using rack order to make selection ordering immaterial.

Use `save_bytes()` / `resume()` or `write_checkpoint(path)` / `read_checkpoint(path, rules, lexicon)` for explicit baseline checkpoints. File writes replace the destination after a temporary sibling is written. Per-action autosave, backups, migrations and pending-offer data belong to M3. The controller supports Standard stage target checks and Practice's 30-turn cap. It exposes a reward boundary for the future reward subsystem and continues once that boundary has been resolved. The prototype uses the final stage result at Practice turn 30, with reward boundaries at the four preceding stage completions.

## Presentation and platform verification

- **LexifoldPracticeScreen** owns the menu, modal actions, rack and preview UI. It translates input to shared session methods and disables placement during camera rotation or while a modal is active.
- **LexifoldPlaySession** holds the detached snapshot and draft state, including rack display order, tile reservation, cursor, anchor and undo history. Placement previews and commits go through the controller. Practice advances the existing stage boundaries without adding reward content.
- **LexifoldSpatialView** uses a separate 3D viewport. Construction picking intersects a camera ray with the exact engine slice. Overview picking intersects visible cube bounds and selects an existing cell. Camera transforms, framing and projected selections are presentation data. Committed meshes update when board or slice state changes. Draft meshes, cursor and issue marks have a separate visual layer.
- **LexifoldBoardFixtures** builds deterministic developer-only sessions from versioned board configuration data. The large volume fixture is synthetic stress data. Ordinary Practice uses the seeded engine setup.

### M2.2 placement and presentation

The evaluator extracts canonical runs, checks both dictionary readings, and resolves display spelling separately. The axis and canonical endpoints remain the deduplication key. Only primary drafts with known direction supply a reading preference. Checkpoint fields and rules-content hashes are unchanged so older checkpoints still load. Previously committed score events keep their historical spelling and scores.

The PlaySession submits the same draft for typed, clicked and dragged tiles. Direct typing records cursor, draft and direction before each successful operation. Traversing an existing face records a reversible cursor move without reserving a tile. A missing or conflicting letter does not advance the cursor.

The main view ray-tests rendered cube bounds by depth before using the active-plane intersection for empty cells. Native tile dragging uses the plane intersection and treats a visible cube in front as an unavailable target. Empty-space dragging rotates the camera independently of the selected slice. Both viewports consume the same detached board and keep their own transforms. The map projects the upcoming transition from the main camera basis to the shared next construction basis and draws a dashed plane. Ghosted cube surfaces, glyphs, values and milestone marks use separate visual treatments. Show tile values remains a local presentation preference.

The desktop layout puts illustrated presets and spatial controls on the construction viewport, the compact rack below it, and the map and move preview in the sidebar. Compact windows collapse map and details independently.

The Windows interaction suite drives the scene with input events, checks detached and authoritative state, and can capture the rendered viewport. Physical touch, controller and Steam Deck verification require the respective devices.

Initial Android and iOS package and device smoke checks follow M2. M4 covers physical-device compatibility, touch and responsive layouts. Each mobile release requires successful platform export verification. Platform tooling and hardware are verification dependencies for those checks.


### M2.3 presentation

Rack shuffle uses a local RandomNumberGenerator and keeps reserved display slots fixed. The HUD selects arrow direction using projected axis vectors, and Alt+arrows retain cursor navigation. Drag targeting and commit checks share the active-plane coordinate; the no-depth footprint exposes unavailable targets separately. Depth-aware cube clicks still navigate slices. Primary-run markers come from engine cells. Ghost surfaces, letters and hover guides remain presentation only.

The minimap uses canonical bases from the active/next run planes and projects them through its own camera, with a screen-plane fallback for a collapsed arc. Score tiers, motion amplitudes and transfer timing load from data/score_feedback.json. The HUD holds the previous visual board during the transfer, publishes authoritative state on completion or interruption, and then invokes the existing plane transition. Practice statistics are derived from committed score history and physical board occupancy.


### M3.0 interface and approved implementation boundary

The visibility buttons share a single selection group, with an explicit check mark and keyboard cycling. The selected enum is persisted with presentation preferences in a ConfigFile, separate from run state.

The Run Score badge reads the cumulative authoritative score. The sidebar consumes structured events for primary and secondary words, milestones and other contributions. Score tiers and visual parameters come from data/score_feedback.json. Future relative intensity can map awarded totals and stage or target context into a presentation tier without editing the score evaluator. The UI count-up interpolates an already committed delta and settles on engine state if interrupted. Reduced motion bypasses animated transfer and leaves a static preview cue. Procedural energy accents occupy a separate lane outside the board.

The [M3 proposal](ROGUELIKE_DESIGN.md) is a design handoff. Existing progression and random streams are still the M2.3 implementation. Proposed M3.1-M3.4 boundaries keep versioned draw policy in the run controller, phase-ordered scoring in the evaluator, and solver work on detached snapshots. The run score badge and transfer consume committed ledger data. Stage progress will receive a separate HUD indicator.


### M3.1 Standard and spatial planning

The versioned Standard stage manifest defines stage ID, turn allowance, score target and a reserved reward-pool ID. The run controller derives stage-local turns by subtracting preceding allowances from total turns. Schema 2 snapshots identify both the draw and stage manifests. Earlier Standard snapshots without a stage hash are accepted only when their original stage settings match. The Standard action journal stores local outcome, stage, rack and draw information inside the same rollback and checkpoint boundary as gameplay. It is visible in the developer inspector and excludes placed word strings. Presentation events never enter this journal.

The stage HUD layers confirmed progress over a valid projected total. It derives threshold crossing from the authoritative pre/post commit scores. The celebration uses the existing score transfer tween and synchronizes on interruption. Stage summaries use committed scoring events and turn records. A qualified nonfinal stage can extend into a future offer phase through the existing controller transition boundary.

The Standard menu supplies an explicit Easy, Normal or Hard difficulty to the run controller. Standard uses integer cumulative masses over the remaining finite recipes in A–Z/blank order. The parameters and policy version live in data/standard_draws.json. The existing bag recipe queue remains the serialized container; Standard interprets it as a multiset. Legacy callers and Practice retain the shuffle/pop policy. Codec schema 2 persists difficulty, cycle and the independent policy hash. Schema 1 decodes with legacy semantics and remains usable by the headless API. The Standard resume menu accepts the new Standard mode only.

Confirm, Pass, Exchange, stage continuation and Abandon publish through the optional controller autosave transaction. A failed write restores pre-action state. Before replacing the primary file, preserve its last valid version as backup. A detached UI session reads the saved phase. The Standard HUD shows stage score and target alongside the cumulative badge. The existing placement evaluator and rotation path serve both modes.

Rack reorder uses the existing drag payload without a board source. A projected rack order and insertion outline render until drop, without changing the run or the presentation order. The actual rack-order mutation occurs on release. Key entry resolves duplicate letter instances in authoritative rack order. The finder caches a letter-to-canonical-coordinate index for each detached board snapshot. Both spatial views render the same selected letter through lightweight shared outline geometry. Selection and browsing never navigate or change the engine; Go to routes through ordinary cube selection and draft protection.


### M3.2 effects, mastery and rehydration

The roguelike content manifest carries bounds, prices, thresholds, descriptions and version hash. The Standard checkpoint adds Insight, capacity, Boons, used Blessings, the override slice, once-per-stage resource flags, recovery and ordered pending offers. A checkpoint without the effect section retains the M3.1 behavior. The existing tile snapshot stores the enchantment ID and Growth counter.

The placement evaluator computes enhanced tile values, canonical word subtotals, length and clearance bonuses, milestone and flat effects, then the final Amplification adjustment. Counted rows add to the awarded points. Informational rows explain subtotals. Growth and Insight preview deltas are separate. The controller applies them in the same checkpoint transaction as score and rack replenishment. The stage boundary seals offers using reward RNG only. Result acknowledgment changes phase without generating choices again. The reward transaction validates the sealed target and cannot replay at a stale revision.

The upper HUD uses exact mastery thresholds and shows actual score after Gold. The stage modal and reward interface reconstruct from saved phases and hold focus for deliberate advancement. Finder markers share a two-frame geometry mesh per viewport, separate from cube opacity and scoring marks. Reduced motion keeps both visible at a fixed accent.


### M3.3 search and hint transactions

LexifoldPlacementSolver performs detached deterministic geometry and dictionary traversal and delegates all accepted candidates to LexifoldPlacementEvaluator. LexifoldSolverWorker owns the background task and cancellation token. The UI cache keys results by controller and revision. A successful Revelation purchase is validated against the live revision and checkpoints a serializable hint before exposing the placement. Legacy saves keep their original score and ability policy. The [solver reference](SOLVER.md) documents prefix indexing, work limits and completeness.

The simulator uses the same engine, deterministic node budgets and a separate agent RNG. Placement commits attach phase-local modifier deltas for internal diagnostics. Timing columns are observational and excluded from the checkpoint fingerprint.


### M3.4 format and reward isolation

Classic retains M3.3 content hashes. Expanded formats compose an additional manifest with the existing rules. Extended appends stage definitions and zero strengths to the five-stage profile. The manager selects checkpoint content by matching stage, draw and effect hashes. The stage counter continues to derive from the sum of configured allowances. Expanded snapshots add only owned upgrade levels and the first-successful-Blessing stage flag. The existing Insight capacity field stores Deep Reserves. Score resolution reads levels through the authoritative state and emits flat phase receipts. Acquisition validates sealed eligibility and revision, then updates the next stage in the same checkpoint transaction.


### M4.0 distribution boundary

The closed-alpha export feature omits developer menu controls and board fixture data. Build metadata comes from the staged source checkpoint. The local report service allowlists summary fields and writes to user://playtest_reports only after explicit confirmation. Gameplay checkpoints and RNG are independent of reporting.

The Milestone 4 action routing, mobile interruption handling, Practice checkpoint, and window adaptations are described in [Cross-platform development](CROSS_PLATFORM.md).

M5.6 adds presentation-only urgency resources and display preferences. The Hoarder fixture carries optional checkpoint fields on the existing tile and run objects. See [M5.6 feedback revision](M5_6_FEEDBACK.md).

M5.7 keeps shop transactions in the run controller and checkpoint. Presentation timing uses optional metadata and does not participate in scoring or RNG. See [run statistics](RUN_STATISTICS.md).

Economy policy v2 and reward lockout are persisted checkpoint fields. [Local Records](LOCAL_RECORDS.md) uses an independent versioned store.

The M5.9 HUD uses a viewport-local countdown driven by the authoritative stage allowance. The opt-in diagnostic schema 2 records generated reward sets.

### M5.10 Ascension

RulesContent owns generated targets and the versioned Infinite catalog. ScoreNumber centralizes exact wide arithmetic. The same effect evaluator drives visible previews, commit and solver rankings. RunCodec seals the format, effect state and pending offers. See [effect resolution](EFFECT_ARCHITECTURE.md) and [numeric representation](LARGE_NUMBER_SCORING.md).

The Infinite rules loader resolves the progression profile before initializing a run. It hashes the active calibration profile into the stage manifest while preserving the original draw and effect identities. Resume tries both packaged Infinite manifests, new-run selection uses ascension-v2, and replay uses the loaded manifest. Report schema 3 aggregates phase deltas from committed receipts. It exports profile data, exact score and XP values, multiplier fractions where recorded, scaling state, and sanitized historical reward and shop events. Reports remain opt-in and local.

## Android presentation and document export

`LexifoldPracticeScreen` selects phone or tablet layout from the physical short edge in density-independent pixels. The entry path can accept a profile override for reproducible layout fixtures. The phone profile moves the existing sidebar into Board tools and moves the same Confirm button beside the rack, preserving a single draft and spatial state. The tablet profile uses the adjacent sidebar. The safe-area conversion scales physical display insets into the viewport.

Native tile touches use the existing selection, reorder and drop actions. `LexifoldSpatialView` owns camera gestures and board picking. If another contact interrupts a tile drag, the interface cancels the pending drag and transfers the contact positions to that common gesture path. Committed transactions still use the same run controller and recovery format.

Android document export obtains a destination from the platform file dialog, then writes the already-rendered PNG or consent-reviewed JSON via FileAccess. The callback reports cancellation or I/O failure. Desktop exports retain their local file behavior. The report includes the artifact's platform and source checkpoint digest. [Android device and build evidence](ANDROID_VERIFICATION.md) records the current scope.

## M4.A.1 handheld refinement

The practice screen separates construction, rack, HUD and modal controller routing. It supplies standard accept/cancel bindings for the native Godot controls. Y is edge-triggered per active controller so Revelation adoption and confirmation require separate presses. Controller navigation and touch continue to call the same draft and authoritative actions. Interruptions clear the active pointer candidate and held controller state.

A stationary selected-cell touch opens the shared signed-direction chooser. It uses the main camera projection to orient the four directions and clamps to the construction viewport inside the safe area. The board arrow is drawn above rendered tiles and reads the same entry axis and sign. The main confirmation button reads the displayed, still-valid Revelation hint from the run controller. Adopting it edits the draft, while confirming uses the existing validation and save transaction.

Infinite reward manifest v2 moves Burnout to Rare. RunCodec accepts the exact previous Infinite effect hash as a compatibility migration and preserves sealed offers, the RNG state and existing effect ledgers. The next save carries the current catalog hash. Newly generated offers use Rare. Stage targets and other Boons are unchanged.

## Controller focus follow-up

Title navigation searches only its visible menu panel and excludes the decorative board. Embedded dialogs handle controller cancellation and movement in their own viewport. Blessing pickers and blank assignment link their body controls with the footer explicitly. Board A arms an empty cell and focuses an available rack tile. Confirming that tile uses the ordinary provisional placement path. The controller helpers change selection, display and draft state; run authority and checkpoint formats are unchanged.
