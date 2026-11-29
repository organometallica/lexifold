# Lexifold — Game Design Document

**Pre-alpha playtest specification** · A three-dimensional word-building roguelike

Working title · Version 0.1 · November 23, 2026

## The pitch

Build a floating sculpture of intersecting words, one turn at a time. Every confirmed word rotates the available construction plane by 90 degrees. Letters become reusable infrastructure, and three-axis intersections become powerful scoring opportunities. Between stages, choose upgrades that change how the sculpture grows. The goal is to make a casual word puzzle with the emergent strategy and replayability of a run-based roguelike.

## Product definition

| **Format**     | **Prototype commitment**                                                             |
|----------------|--------------------------------------------------------------------------------------|
| Platforms      | Steam (Windows first; Steam Deck/Linux compatibility), iOS and Android               |
| Audience       | Adult and teen word-puzzle players; casual sessions with strategic depth             |
| Run            | Five stages × six turns; approximately 20–35 minutes, interruptible at any time      |
| Mode           | Offline, single-player; seeded Standard and untimed Practice                         |
| Presentation   | Tactile letter cubes, readable orthographic placement, freely orbitable 3D sculpture |
| Business model | Not tested in prototype; no ads, purchases, or accounts                              |

## Design pillars

- Readable first: the placement interface must be as approachable as a flat crossword.

- Spatial consequence: the next plane is predictable; every placement changes future options.

- Build identity: rewards change incentives, not just the size of a score.

- Low friction: no timers, no forced camera manipulation, no irreversible preview mistakes.

Prototype values are hypotheses, not final balance. This document specifies a complete first playable build; subsequent changes should be data-driven.

## 1. Scope & deliverables

A vertical slice that can be distributed to external playtesters.

### Must ship (P0)

Complete five-stage Standard run; seeded start and replay; Practice mode with no targets; guided tutorial; seven-letter rack; three-plane placement; full word validation; Junction/Nexus scoring; ten passive rewards; five enchanted tile types; three single-use tools; stage result/reward screens; pause/resume; settings; run summary; local diagnostics and feedback export. All playable with mouse, touch, and gamepad.

### Polish and distribution (P0)

One cohesive visual theme, animated plane rotation, readable score breakdown, original audio cues, reduced motion, color-independent markers, controller focus, safe-area-aware landscape layouts, local autosave, credits/license notices, installable desktop and mobile test builds. The build must be understandable without a developer present.

### Deliberately excluded

Shop/currency, bosses, procedural environmental restrictions, infinite ranked runs, competitive dictionary modes, multiplayer, online leaderboards, accounts, cloud saves, meta-progression, collectible cosmetics, different letters on opposing cube faces, structural decay and geometric pattern bonuses. Do not build these until the plane mechanic proves itself.

### Player experience goals

| **Moment**       | **Intended experience**                                                   |
|------------------|---------------------------------------------------------------------------|
| First 60 seconds | Understands that cubes can be reused and that next plane differs.         |
| First stage      | Forms a Junction; understands score and forecast.                         |
| Second stage     | Chooses a reward and intentionally pursues its effect.                    |
| Late run         | Chooses between easy expansion and valuable constrained intersections.    |
| End of run       | Understands failure or success; wants to retry with a different approach. |

### Release definition

A versioned, reproducible build and source repository; bundled dictionary and notices; deterministic seed and test fixtures; install instructions; short feedback questionnaire; QA checklist and known-issues list. No placeholder UI on the main gameplay path. Prototype does not need store launch readiness or monetization.

## 2. The run & turn loop

### Run structure

| **Stage**       | **Turns** | **Target** | **Purpose**                         |
|-----------------|-----------|------------|-------------------------------------|
| 1 · Foundation  | 6         | 40         | Learn anchoring and plane rotation. |
| 2 · Expansion   | 6         | 65         | First build-specific reward active. |
| 3 · Weave       | 6         | 90         | More multi-axis opportunities.      |
| 4 · Convergence | 6         | 125        | Reward combinations matter.         |
| 5 · Nexus       | 6         | 165        | Final optimization challenge.       |

Targets apply to points earned in that stage only. Surplus does not carry into the next stage, but all points contribute to total run score. Always finish six turns, even after meeting target. If stage score meets target, advance; otherwise end the run. After stages 1–4 choose one reward from three offers. Stage 5 success ends the run in victory. Board, rack, score history, passives and unused tools persist; stage score and free exchange reset. Rotation is continuous across stages.

### Turn sequence

- Start: show current plane, next plane, stage progress, rack and available tools. Draw to seven if necessary.

- Plan: select slice, choose axis and start cell, place provisional cubes. Undo/edit freely; no scoring or RNG effects during preview.

- Validate: check all altered words, connection, rack ownership and active plane. Show precise score and error locations.

- Commit: confirm transaction; score, update tiles and effects, consume placed rack tiles, draw replacements; advance turn counter.

- Rotate: animate the transition; show next active plane and default to a slice containing the last placed word anchor; after a pass retain the last anchor, or use the zero slice if the board is empty. After turn six, show stage results before reward or end screen.

### Non-placement actions

Shuffle rack display freely. Once per stage exchange 1–7 selected tiles without spending a turn (return their base recipes after drawing; enchantments lost). Pass ends the turn for zero points and rotates; optional confirmation. Tools do not spend turns. A player may pass even if a valid play exists. There is no automatic defeat for a stuck rack; a stage ends only at its turn limit or abandonment.

### Practice

Same rules, targets disabled, 30-turn cap, rewards every six turns; no Standard high-score records. Tutorial replay and seed selection are independent of run saves.

## 3. Spatial model & rotation

Authoritative game coordinates are independent of the camera.

### Board representation

Sparse integer lattice keyed by (x, y, z), with each cube occupying exactly one coordinate. First successfully committed word contains origin (0,0,0), regardless of turn number. No gravity or support requirement; all cubes are face-connected through words. No diagonal placement. Coordinates may be negative. Maximum 210 placed cubes in a 30-turn run; do not allocate a dense grid.

| **Turn index mod 3** | **Active plane** | **Slice coordinate** | **Legal word axes** |
|----------------------|------------------|----------------------|---------------------|
| 0                    | XY               | z = k                | +X, +Y              |
| 1                    | XZ               | y = k                | +X, +Z              |
| 2                    | YZ               | x = k                | +Y, +Z              |

The player can select any occupied slice perpendicular to its normal, by stepping through occupied coordinates or clicking an anchor in the 3D overview. While the board is empty, only the zero-coordinate slice of the scheduled plane is available, even after a pass. The canonical cell order is low-to-high on each axis. Dictionary words may read in either direction. Label axis arrows and keep reading order legible regardless of camera orbit. The direction control selects either sign of either permitted axis when the draft is empty. Drafts with an established line may reverse sign without changing that line. Manual placements with enough coordinates infer their axis from the cells. For one new tile, prefer the selected direction when legal and fall back to the other legal axis when it produces a valid move.

### Worked example: a three-axis intersection

| **Turn** | **Word and coordinates**           | **Result**          |
|----------|------------------------------------|---------------------|
| 1 · XY   | CAT: C(-1,0,0), A(0,0,0), T(1,0,0) | A is Linear.        |
| 2 · XZ   | BAT: B(0,0,-1), A(0,0,0), T(0,0,1) | A becomes Junction. |
| 3 · YZ   | MAP: M(0,-1,0), A(0,0,0), P(0,1,0) | A becomes Nexus.    |

The six surrounding cubes form three perpendicular words sharing the same A. Their appearance is not a separate game object; the Junction/Nexus status is derived from occupied axial neighbors. A cube cannot belong to two separate maximal words along the same axis.

### Camera behavior

The opening placement uses a face-on orthographic view. After the first committed word, default to a shallow angled orthographic view so cube depth is visible while picking still intersects the exact active slice. Allow a face-on toggle and immediate return from the full-size orbit view. Rotate the camera briefly between construction planes, show the old and new plane labels, and use an instant cut with reduced motion. Camera framing, pan, zoom and empty-space drag orbit are presentation only. Illustrated presets sit inside the viewport. When the construction plane is nearly edge-on, prompt for a construction preset.

Show a persistent structure minimap in the desktop layout with its own orbit, zoom, framing and axis gizmo. The map marks the active slice and previews the upcoming plane with a dashed grid and curved arrow projected using the main camera transition. A deliberately armed map pick may select a construction slice. The map can collapse on smaller screens and expand to full-size inspection. Support **Active only**, **Ghost others** and **Show all** (default) in the construction view. Visibility affects rendering only.

## 4. Placement & lexical rules

### Validation contract

- A move contains at least one new cube, all new cubes lie on one permitted axis within the selected slice, and no cell is already occupied.

- Each new cube consumes a distinct rack instance; blank assignments must be A–Z and fixed on commit. Existing cubes cannot move or be replaced.

- Scan the primary axis from the first new cube in both directions until gaps; its maximal contiguous sequence includes all new cubes, has length ≥3, and is in the dictionary.

- After the opening move, the primary maximal sequence must include at least one existing cube. Merely touching another word is insufficient. On opening move, primary sequence contains origin.

- For every new cube scan all three axes, deduplicate maximal runs by (axis, start, end), and validate every run of length ≥2. All changed runs must be valid, including out-of-plane crosswords.

- Reject atomically if any rule fails. Unchanged existing words are not rescored. No two-letter primary plays; two-letter secondary words are permitted.

**Authorized M2.2 rule revision.** A maximal physical run is legal if either reading is a dictionary word. Use the same test for primary and secondary runs, including extensions and out-of-plane crosswords. Identify and score each physical run once by axis and canonical endpoints. If both readings are accepted, display the known intended direction when available or the low-to-high reading otherwise. ROSE remains valid if its physical order is ESOR. STOP/POTS and LEVEL each score once; a sequence with neither reading accepted is invalid.

### Dictionary policy

Use a bundled, version-pinned English word list derived from a redistributable source (candidate: English Speller Database/SCOWL). Build a curated US-English list, ASCII A–Z only, 2+ letters; exclude proper names, abbreviations, punctuation, and a reviewed set of slurs. Include common inflections and plural forms. Do not use a proprietary tournament list without permission. Use the same list in all modes, include its license/attribution, and expose dictionary version in diagnostics. Acceptance is binary, not frequency-based.

Dictionary pipeline: source release → normalization/filter → explicit additions/removals → sorted unique file → SHA-256 manifest → automated tests → bundled asset. Report rejected words via feedback. A spelling-list corpus is not inherently a game lexicon; curate short words and common variants before distributing.

### Errors & feedback

| **Failure**             | **UI response**                                               |
|-------------------------|---------------------------------------------------------------|
| Invalid sequence        | Underline letters; show exact word and axis; disable Confirm. |
| Gap / collision         | Outline affected cells and show actionable explanation.       |
| No anchor / wrong plane | Highlight eligible anchors and current plane label.           |
| No new tiles            | Confirm disabled; no state mutation.                          |
| Blank unset             | Prompt for letter before preview can validate.                |

## 5. Scoring specification

All calculations are deterministic integers; preview and commit share one evaluator.

### Base scoring

Score every unique changed maximal run of length ≥2. Each run earns the sum of effective tile values. Add a primary-word length bonus of +3 at length 5, +6 at 6, +10 at ≥7; +25 if all seven rack tiles present immediately before commit are placed. Add +5 per new Junction and +15 per new Nexus. A tile that reaches all three axes without previously earning a Junction milestone earns both milestones (+20); each milestone is awarded once per tile lifetime. New cubes may also earn milestones. Blank value is zero unless explicitly increased by an effect.

| **Value** | **Letters**         |
|-----------|---------------------|
| 0         | Blank               |
| 1         | A E I L N O R S T U |
| 2         | D G                 |
| 3         | B C M P             |
| 4         | F H V W Y           |
| 5         | K                   |
| 8         | J X                 |
| 10        | Q Z                 |

### Evaluation order

1\. Compute changed runs and pre/post occupancy. 2. Compute effective per-tile values (stored base + Growth counters + additive passive modifiers, then applicable tile/passive value multipliers). 3. For each run, sum effective values, apply eligible word multipliers; then sum runs. 4. Add primary length, rack clearance, milestone and flat passive bonuses. 5. Apply any final turn multiplier (none in v0.1). 6. Commit score, award milestone flags and increment Growth counters once per scored Growth tile. All multipliers stack multiplicatively unless explicitly capped. No rounding is required.

### Example (unmodified tiles)

| **Move**                | **Calculation**               | **Score** |
|-------------------------|-------------------------------|-----------|
| CAT                     | C3 + A1 + T1                  | 5         |
| BAT                     | B3 + A1 + T1 + new Junction 5 | 10        |
| MAP                     | M3 + A1 + P3 + new Nexus 15   | 22        |
| Total after three turns | 5 + 10 + 22                   | 37        |

Stage and run score are incremented by the same turn score. Existing tiles contribute to new runs but a prior unchanged run never scores again. For example, extending CAT to CATS scores CATS, not CAT + CATS. Keep a score event log of each component, with word text and coordinates for inspectability.

## 6. Letter supply & player tools

### Draw model

Use a shuffled 100-token supply cycle, independent of board occupancy. Tokens are recipes that instantiate unique rack cubes; placed cubes never return to the supply as objects. When the current supply is exhausted, generate another complete cycle using the run RNG. This preserves a familiar distribution indefinitely without undermining board persistence. Do not expose a misleading remaining-tile total for the entire run.

| **Letters**           | **Counts per 100-token cycle** |
|-----------------------|--------------------------------|
| A B C D E F G H I     | 9 2 2 4 12 2 3 2 9             |
| J K L M N O P Q R     | 1 1 4 2 6 8 2 1 6              |
| S T U V W X Y Z blank | 4 6 4 2 2 1 2 1 2              |

Opening rack: draw seven; if fewer than two A/E/I/O/U or fewer than two non-vowel nonblank tiles, reshuffle the full starting supply and retry (maximum 20 attempts; then accept). No hidden draw adjustments later. Exchange draws replacements before reinserting exchanged base recipes into the shuffled remainder using the draw RNG; if supply is insufficient, refill normally. Display a warning before discarding enchanted tiles. Rack order is cosmetic; blank is not classified as vowel until assigned.

### Run tools

| **Tool**  | **Charges** | **Rule**                                                                                                                                |
|-----------|-------------|-----------------------------------------------------------------------------------------------------------------------------------------|
| Refresh   | 1/run       | Extra exchange of 1–7 rack tiles, following ordinary exchange rules.                                                                    |
| Wild      | 1/run       | Convert one unplaced rack cube to a zero-value blank; retain any enchantment. Consumed immediately.                                     |
| Gyroscope | 1/run       | Select any construction plane for the current turn only; next scheduled plane is unchanged. Select a valid slice; consumed immediately. |

Tools are separate from the free stage exchange. Require confirmation before a tool changes state; clear any pending draft first. Once consumed, they cannot be undone. Tools cannot be combined to create extra turns. Using Gyroscope and then passing still consumes the charge. Tool usage is persisted immediately.

### Stall handling

No compulsory hints or time limits. A Show anchor command reveals eligible occupied slices and empty axial cells without suggesting dictionary words. Optional full move search is P1; prototype can measure passes and exchange usage without a solver. Stage failure never removes the ability to view the sculpture.

## 7. Reward system & build diversity

### Reward generation

After a successful stage (except the final), offer two distinct unowned passives sampled uniformly without replacement, plus one uniformly sampled enchantment type eligible for at least one unenchanted nonblank rack tile. Choose exactly one reward; enchantments require selecting a target rack cube and cannot overwrite an effect. If no eligible tile, offer a third unowned passive. If fewer than two passives remain, use distinct eligible enchantment offers; if no legal offers, skip. No rerolls. Display actual rules, not vague rarity labels. RNG for rewards is independent of draw RNG.

| **Passive**       | **Exact effect**                                                                                              |
|-------------------|---------------------------------------------------------------------------------------------------------------|
| Architect         | Double Junction and Nexus milestone bonuses.                                                                  |
| Lexicographer     | ×2 primary word value if length ≥6, before length bonus.                                                      |
| Minimalist        | +8 flat points if primary length =3.                                                                          |
| Vowelist          | +2 effective value for A/E/I/O/U in scored runs.                                                              |
| Heavy Metal       | ×2 effective letter value for printed base ≥5.                                                                |
| Frontier          | +3 for each new cube outside the pre-turn axis-aligned bounding box; no opening-turn bonus.                   |
| Compaction        | +2 per distinct face-adjacent pair of new/old cubes perpendicular to the primary axis (count each pair once). |
| Suffix Specialist | +6 if a pre-existing maximal primary-axis word of ≥2 letters is extended; once per turn.                      |
| Chain Reaction    | Each secondary run adds +4 flat points.                                                                       |
| Symmetry          | ×4 primary word value if it is a palindrome.                                                                  |

### Intended archetypes

Architect/Compaction: dense interlocking words. Frontier/Lexicographer: branching long words. Minimalist/Chain Reaction: compact frequent crosswords. Vowelist/Heavy Metal: value-driven vocabulary. These are emergent combinations, not selectable classes.

All passives persist and are unique. An acquired passive affects future scoring only, not historic score. Balance numbers are configuration fields. No reward should depend on having a specific rare dictionary word to function.

## 8. Enchanted tiles

### Five effects

| **Name / mark** | **Trigger and effect**                                                                                                                                                |
|-----------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Gilded · ×2     | Any scored run containing at least one Gilded cube has its word value doubled once, even if multiple Gilded cubes are in that run.                                    |
| Catalyst · J+   | Double milestone bonuses for this cube; stacks with Architect (×4).                                                                                                   |
| Growth · ↑      | After each turn in which the cube belongs to at least one scored run, increase its stored value by 1, including its placement turn; cap +10. Increment once per turn. |
| Volatile · !    | On its placement turn only, multiply this tile’s effective value by 5 in each changed run containing it. Subsequent turns use normal value.                           |
| Resonant · +    | Add 3 to effective value per occupied face neighbor after the proposed placement (0–6), then apply applicable multipliers. Evaluated per scored run.                  |

Printed base value is immutable for a letter; a Wild conversion sets it to zero. Growth and Resonant additions occur before Heavy Metal and Volatile multipliers. Gilded and primary word multipliers stack. Catalyst affects milestones only. Vowelist applies to the assigned letter of a blank; Heavy Metal uses printed base. Enchantments remain on placed cubes for the entire run. No new enchantments are randomly drawn; all arise from stage rewards.

### Information design

Every enchanted cube has a distinct symbol plus a different material treatment; color is supplementary. Detail panel shows effect, current value, number of axes occupied, and earned milestones. Growth counter and spent Volatile status are explicit. Reward preview shows selected letter before confirming. During a move, highlight triggered effects and expand score breakdown on demand.

### Example synergy

A Catalyst A that already belongs to CAT becomes a Junction when BAT is played. The bonus is 5 × 2 = 10, or 20 with Architect. On MAP, Nexus earns 15 × 2 = 30, or 60 with Architect. Neither bonus is awarded again on later extensions. A Gilded letter in a word doubles that run’s value but not milestone or flat bonuses.

### Balance guardrails

Keep rewards unique and effects finite: no retrigger loops, no free recursive actions, no score multipliers based on cumulative score. Use signed 64-bit score storage. Track actual points contributed by each effect and selection frequency; tune weak rewards rather than adding complexity.

## 9. Interaction & navigation

One shared placement model; device-specific input adapters.

### Placement interaction

Click, drag and keyboard input edit one draft. Select a construction cell and type directly. A matching committed or provisional face advances the cursor without consuming a tile. A conflict or missing rack letter leaves the cursor and draft in place. New faces reserve distinct rack IDs or blanks. Tab cycles the signed entry direction, Backspace reverses an entry (including traversal of committed cubes), Escape cancels the draft, and Enter explicitly confirms. Clicking a visible off-slice cube selects its parallel slice while preserving view orientation and zoom. A pending draft requires confirmation or cancellation before changing slices.

| **Action**     | **Desktop**          | **Touch**                 | **Controller**            |
|----------------|----------------------|---------------------------|---------------------------|
| Select / place | Click tile or cell   | Tap tile or cell          | D-pad focus + A           |
| Choose axis    | Tab or button        | Axis button               | Y / face top              |
| Slice step     | [ / ]      | Slice arrows              | LB / RB                   |
| Pan / zoom     | Middle drag / wheel  | Two-finger pan / pinch    | Right stick / triggers    |
| 3D overview    | Drag empty space; optional illustrated presets | Overview; one-finger drag | View button / right stick |
| Undo / clear   | Backspace / button   | Undo / Clear              | X / hold X (clear)        |
| Confirm / back | Enter / Esc          | Confirm / Back            | A on Confirm / B          |

Controller focus has separate rack, board and HUD zones; D-pad navigates cells in canonical screen directions, with shoulder shortcuts for slices. Always expose a visible focused cell and selected rack tile. On touch, tapping is primary; gestures never required to place a word. Disable gameplay actions during rotation/commit animation; back closes overlays first. Keyboard-only navigation mirrors controller focus. Rebind desktop controls or provide alternative accessible on-screen equivalents.

### Viewport policy

Landscape-only mobile prototype; support 16:9, 16:10 and wider phone ratios, tablet landscape and Steam Deck 1280×800. On resize, retain selection and camera state. UI scale options 100/125/150%; minimum 44 logical-pixel touch targets, with safe-area padding. Offer Active only, Ghost others and Show all. Keep Confirm available when collapsing map or preview details. Zoom-to-fit and anchor recenter available at all times.

## 10. Screens, onboarding & feedback

### Screen flow

Title → New Standard / Practice / Tutorial / Continue → Gameplay → Stage result → Reward → Gameplay → Run result → Retry seed / New seed / Title. Settings and feedback are reachable from pause and title. Continue visible only when a valid save exists; replacing an active run requires confirmation. Tutorial is isolated from saved run.

| **Screen**   | **Essential contents**                                                                                                    |
|--------------|---------------------------------------------------------------------------------------------------------------------------|
| Title        | Play, Continue, Practice, Tutorial, settings, credits, build version.                                                     |
| Gameplay     | Stage/turn, score/target, current and next plane, board/slice navigator, rack, tools, undo/clear, preview/Confirm, pause. |
| Stage result | Stage score vs goal, total, key bonuses, continue or failure reason.                                                      |
| Reward       | Three offers; effect detail; rack target selection when required.                                                         |
| Run result   | Victory/failure, seed, total, turns, words, Junctions/Nexuses, reward history, inspect 3D board, retry and feedback.      |
| Settings     | UI scale, sound/music, reduced motion, contrast, opacity, input help, reset tutorial.                                     |

### Guided tutorial (approximately 3 minutes)

- Fixed rack and board; place CAT on X through origin. Teach select/start/confirm.

- Rotate to XZ; place BAT on Z through A; show +5 Junction and stage forecast.

- Rotate to YZ; place MAP on Y through A; show +15 Nexus and why A is now maximally connected.

- Show an invalid draft and correction, slice selection, preview, and free exchange; then let player make one unscripted legal play.

- Show sample reward and explain persistence, then start Standard with a fresh seed. Skip/replay available.

### Feedback states

Commit: soft cube snap, score count-up, milestone ring and readable text, then short rotation. Failure: no harsh sound; show target deficit and score breakdown. Hints: context-sensitive first-use prompts, dismissible. All important information survives muted audio, colorblind mode and disabled animation.

## 11. Art, audio & accessibility

### Visual direction: tactile typographic sculpture

A calm workshop-like environment: warm neutral cube faces, dark high-contrast letters, subdued cool background, restrained accent colors and subtle directional shadows. Distinct edge profiles and markings signal state. No ornamental elements compete with letter legibility. Use original logo, typography, iconography and sound; do not imitate another word game’s trade dress.

| **Asset** | **Minimum deliverable**                                                                                                                     |
|-----------|---------------------------------------------------------------------------------------------------------------------------------------------|
| Cubes     | One beveled mesh, letter atlas for A–Z and blank, small value digits, five effect decals, Junction/Nexus markers, ghost and invalid states. |
| Board     | Active-slice grid, axis arrows, anchor marker, cursor, bounding guides, lightweight shadow treatment.                                       |
| UI        | Responsive menu and HUD, reward cards, score breakdown, tutorial overlays, controller prompts, loading/empty/error states.                  |
| Audio     | Place, undo, invalid, confirm, rotation, Junction, Nexus, reward, success/failure; one optional ambient loop.                               |
| Motion    | 150 ms tile snap, 250–400 ms plane rotation, brief score animation, immediate reduced-motion alternatives.                                  |

### Accessibility acceptance

Letters and UI text must remain legible at default zoom; minimum 4.5:1 contrast target for ordinary text. Junction uses two axis marks, Nexus three; enchantment symbols persist in monochrome. Invalid positions use an outline plus explanatory text. Support reduced motion, separate music/SFX volume, mute, scalable HUD, focus visibility, no time pressure, and haptic toggle on supported devices. Never depend on red/green distinctions. Provide plain text descriptions of current slice, selected tile and score components. Full screen-reader integration is a later milestone; document limitations and avoid claiming compliance.

### Rendering priorities

Rack and board tiles share a large letter, a small upper-right point value and space for effect indicators. A persistent Show tile values setting hides the annotation only. Two or three geometric marks identify Junctions and Nexuses. Hover and reservation marks supplement color.

Letter glyphs must face the reader in orthographic placement; in 3D, show legible labels on exposed faces with canonical axis indicators. Use an unlit or simple lit material, low-poly geometry, no expensive post-processing. Keep ghosted cubes from obscuring active slice; hide them entirely if requested. All interaction targets use exact grid coordinates, not projected mesh overlap.

## 12. Technical architecture

Recommended stack: stable Godot 4.x, GDScript, single project.

### Architecture boundaries

| **Module**                | **Responsibility**                                                                                             |
|---------------------------|----------------------------------------------------------------------------------------------------------------|
| RunState / Board          | Sparse coordinate map; rack, bag, scores, stage, turn, tools, reward flags; immutable snapshots for evaluator. |
| Rules / Lexicon           | Canonical axes, maximal runs, validation, dictionary hash-set lookup, deduplication.                           |
| ScoreEngine               | Pure preview calculation and effect resolution; returns structured score events and state delta.               |
| RunController             | Transactional commits, RNG streams, stage state machine, reward generation, persistence.                       |
| BoardView / SliceView     | 3D mesh instances, orthographic interaction, ghost previews, ray/cell picking, camera fitting.                 |
| UI / InputRouter          | Device-specific commands mapped to shared actions, focus, overlays, responsive layout.                         |
| SaveService / Diagnostics | Schema migration, atomic writes, local event log, consent-based export.                                        |
| ContentData               | Versioned JSON or Godot resources for values, thresholds, effects, tutorial, dictionary manifest.              |

### State and determinism

Tile = id, letter, printedValue, enchantment, growthCount, milestoneMask; RackTile includes unassigned blank flag. RunState = schemaVersion, rulesVersion, dictionaryHash, seed, drawRngState, rewardRngState, bag recipe queue, rack, board, stageIndex, turnIndex, scores, rewards, tools, exchangeUsed, phase, pendingOffers. Use a specified stable PRNG and shuffle algorithm (e.g., PCG32 + Fisher–Yates), golden seed tests, sorted coordinate iteration for deterministic results. UI randomness uses independent RNG. Never consume RNG during preview.

### Transaction contract

evaluate(snapshot, draft) → validity, changedRuns, scoreEvents, delta; commit checks snapshot revision, applies delta once, updates draw/turn, saves atomically, then animates. A failed action makes no mutation. Store run state after every confirmed action and before stage/reward transitions; animation is presentation only. Resume reconstructs from committed phase, not a partially animated scene. Drafts may be discarded on suspension with a visible explanation.

Use Godot’s Compatibility renderer where viable and test the Mobile renderer as needed on iOS/Android. Pin the verified engine/export-template version and use the same rules code across targets. See platform references in Section 17.

## 13. Persistence, QA & performance

### Local persistence

One active Standard and one active Practice save; tutorial completion and preferences separate. Write temp file, validate, atomically replace primary, retain last-known-good backup. Save pending reward offers and all RNG states; closing the app cannot reroll offers or undo a commit. Save version mismatch: attempt supported migration; otherwise explain and preserve file, allow a new run. Corrupt file: recover backup or offer safe reset. Store run history (last 20 Standard results) and personal best. No cloud synchronization.

### Performance targets (acceptance on representative devices)

| **Metric**      | **Target**                                                                                   |
|-----------------|----------------------------------------------------------------------------------------------|
| Frame rate      | 60 fps desktop and recent phones; stable ≥30 fps on baseline devices with quality reduction. |
| Input / preview | Valid/invalid response within 100 ms p95 at 210 cubes; no visible stalling.                  |
| Load / resume   | ≤5 s cold start and ≤2 s resume on test devices, excluding OS launch overhead.               |
| Session         | 30-minute run without crash, memory growth or thermal throttling that prevents interaction.  |
| Build           | Offline launch; no network required; target <150 MB installed, subject to export overhead.  |

### Core automated test fixtures

- CAT/BAT/MAP: 5, 10, 22 points; correct scheduled planes and milestone masks.

- CAT → CATS: score CATS only; no repeated milestone. One new cube forms two valid perpendicular runs; deduplicate and score each once.

- A newly placed cube joining three valid axial words earns +20; Catalyst/Architect stack correctly. Reject an off-plane cross-run if neither reading is accepted. Reject collisions, gaps, disconnected words and unset blanks.

- Growth increments once across multiple runs; Gilded cap per run; Volatile expires after placement; Resonant counts final occupancy; preview equals commit.

- Exchange and supply refill preserve token accounting; identical seed/actions produce identical draws, offers and scores. Tool override preserves scheduled rotation.

- Save/reload during reward, transition, exchange and failed stage; corrupt backup recovery; repeated Confirm cannot double-apply.

Use headless GDScript tests for rules and seed fixtures, plus device UI smoke tests. Test both orientations of each view, negative coordinates, long words, 210-tile synthetic board, app suspension, resize, controller disconnect and repeated input.

## 14. Distribution & development plan

### Platform strategy

| **Target**         | **Prototype delivery / validation**                                                                                                                 |
|--------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------|
| Steam / Windows    | Export Windows x64; initial local zip or private Steam build, then Steam Playtest for external cohort if onboarded. Mouse, keyboard and controller. |
| Steam Deck / Linux | Test Windows build via Proton and/or native Linux export on actual Deck; check controller focus, suspend/resume, 1280×800. No verified badge claim. |
| iOS                | macOS/Xcode export and signed device builds; TestFlight for external testing when configured. Validate safe areas, interruption and touch.          |
| Android            | Android SDK/JDK per pinned Godot docs; signed APK for internal sideload or Play internal testing; check touch, suspend and multiple GPU tiers.      |

Use one repository and export presets. Keep platform SDK credentials out of version control. Steamworks integration is optional for offline prototype; no achievements, overlay dependency or cloud saves. Mobile builds must not contain desktop-only assumptions. Verify a packaged Windows boot in M0. Perform initial Android and iOS package and device smoke checks after M2, when interactive gameplay exists. During M4 verify mobile compatibility, touchscreen interactions and responsive layouts on physical devices. Successful mobile export verification is mandatory before releasing on the respective platform. Missing mobile tooling or hardware defers these checks while platform-independent development continues.

### Implementation milestones (order, not a schedule commitment)

| **Milestone**    | **Exit condition**                                                                           |
|------------------|----------------------------------------------------------------------------------------------|
| M0 · Foundation  | Pinned engine, Git, Windows package boots, headless startup and foundation tests pass, architecture documented, dictionary rights review started. |
| M1 · Rules       | Headless board, validation, scoring, draw and rotation pass fixtures; seeded CLI simulation. |
| M2 · Interaction | Playable 3D and slice views with full desktop/touch/controller placement and preview.        |
| M2.1 · Spatial usability | Correct manual axis inference, three draft inputs, three camera modes, interactive map, tile legibility and visibility controls verified in a Windows package. Second observed playtest and human approval required before M3. |
| M2.2 · Direct interaction | Bidirectional validation, direct signed entry, camera presets, depth-aware slice selection and upcoming rotation indicator. Human evaluation and approval gate M3. |
| M3 · Run         | Five stages, rewards, tools, deterministic saves, tutorial and result flow complete.         |
| M4 · Polish      | Final prototype art/audio, accessibility options, mobile performance, crash and recovery QA. |
| M5 · Playtest    | Versioned builds distributed; feedback export and survey work; no blocking bugs.             |

Suggested sequence: validate the word engine before implementing reward content; test touch and controller during M2 rather than porting after desktop completion. Gate new features on the playtest outcomes, not content quantity.

### Authorized M2.3 interaction revision

Practice remains untimed with a 30-turn cap. The HUD announces remaining turns and the final panel summarizes score, turns, words, best move, cubes, Junctions, Nexuses and seed. Camera inspection stays available.

Arrow keys at a selected construction cell set the projected signed entry direction; Alt+arrows move the cursor, and Tab remains an alternative. Rack Shuffle changes only the order of unreserved display slots. Show All is the default. Rack drops use the active-plane intersection and surface an exact coordinate footprint even when visible cubes overlap it. Clicking a committed cube continues to use depth-ranked picking. Proposal links and scores follow physical connectivity only. The independent map previews the canonical turn-plane rotation.

The uppercase SCOWL category remains excluded, including July. Known rejected spellings are shown as entered; structural errors continue to have separate feedback. Valid preview feedback tiers begin at 15, 25, 40 and 60. Presentation transfers points after the authoritative commit and before the existing turn animation.

### M3.0 design review and M3.1 implementation

The [M3 run design proposal](ROGUELIKE_DESIGN.md) defines recommended progression, deterministic draws, Insight, Blessings, Boons, enchantments, effect ordering and the shared solver. M3.0 authorizes presentation changes. The M3.1 work order approves baseline Standard progression and deterministic assisted draws. Practice retains its documented legacy rules. Reward, tool and solver revisions remain future scope. The M3.0 interface adds an always-visible segmented visibility selector with a saved setting, and stronger score tiers with an interruptible count-up. The score count-up and visual effects are cosmetic.


#### Authorized M3.1 baseline

Standard uses the five stages, six-turn limit and targets in §2. In M3.1 a successful nonfinal stage goes directly from stage result to the next stage. The reward and tool rules in §§6–8 describe future scope. The [roguelike design](ROGUELIKE_DESIGN.md) specifies the approved difficulty-dependent Standard draw policy. It replaces the opening retry and later shuffle behavior for Standard only. Practice still uses the legacy draw policy and remains target-free.

Standard displays confirmed and valid projected stage progress separately and celebrates the first committed threshold crossing. Stage results report the score margin and turns used. The local Standard action journal is recorded with the same transactions as gameplay. The [balance report](M3_1_BALANCE.md) documents the provisional settings and simulated rack-composition results.

Rack dragging can reorder tiles without changing ownership or draws. Shuffle and alphabetical Sort act on visual slots. The letter finder can highlight a selected identity on both views. It uses committed cubes, respects visibility, and changes slices only on an explicit Go to action. Existing draft protection applies.

## 15. Playtest design & success criteria

### Test protocol

Recruit 12–20 testers across casual word-game players and experienced roguelike players, with desktop/Deck/mobile representation. Begin with 3–5 observed sessions to catch onboarding and camera failures; then distribute unmoderated builds. Each tester completes tutorial, attempts two Standard runs (same seed for comparison, then random seed) and optionally Practice. Record device, experience and build; avoid collecting personal identifiers.

| **Question**                | **Metric / initial target**                                                                        |
|-----------------------------|----------------------------------------------------------------------------------------------------|
| Can people play unaided?    | ≥80% complete tutorial and first legal unscripted play within 5 minutes.                           |
| Is rotation understood?     | ≥80% correctly identify next plane and legal anchor/slice after stage 1.                           |
| Is navigation friction low? | Median ≤2 slice changes per successful move; <15% of observed play time lost to camera confusion. |
| Does geometry matter?       | ≥60% intentionally create a Nexus or describe a move chosen for future rotation.                   |
| Is progression viable?      | ≥70% clear stage 1; 20–50% clear full run on first two attempts (initial tuning range).            |
| Is replay appealing?        | ≥60% voluntarily start a second run or rate replay intent ≥4/5.                                    |
| Is the build stable?        | No known save-loss/score-corruption defects; ≥95% observed sessions crash-free.                    |

### Local diagnostics

Record version, platform, random run ID, seed, rules/dictionary hashes, stage/turn, action type, active plane/slice, score components, draft invalid reason codes, time to commit, passes/exchanges/tools, reward choice, milestone count, occupancy and bounding dimensions. Record aggregate invalid attempts rather than every keystroke; no raw player word strings by default. Export optional JSON plus summary only after explicit consent; seed/actions may reproduce board content, so disclose any detailed replay export separately. No analytics SDK required.

### Post-run questionnaire

Rate clarity of rotation, ease of placement, satisfaction of Junction/Nexus creation, fairness of letter draws, reward relevance, difficulty and replay interest (1–5). Free text: what confused you; describe your strategy; what felt unfair; what would make you play again; any rejected word or device-specific issue. Collect actionable defects with seed and turn number.

## 16. Balance experiments & release gates

### Hypotheses to test

| **Risk**                         | **Experiment / response**                                                                                                                                                |
|----------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Rotation feels arbitrary         | Compare fixed cycle against free-plane control in a developer test build; measure planning, enjoyment and confusion. Preserve rotation if it creates meaningful choices. |
| Dense boards become unreadable   | Compare hide vs ghost off-slice; evaluate time to anchor selection and errors; improve navigation before simplifying rules.                                              |
| Rack luck overwhelms skill       | Measure passes, exchange use and blocked turns. Test second free exchange or reduced rare-letter weights only if needed.                                                 |
| Milestones dominate / trivialize | Compare score share and spatial density across seed sets; adjust +5/+15 before adding restrictions.                                                                      |
| Rewards feel irrelevant          | Inspect selection rate, triggered effect points and resulting geometry. Adjust effect values or offer weighting.                                                         |
| Run too long on mobile           | Measure time and interruption; evaluate shorter three-stage mode only after core run is understood.                                                                      |

### Go/no-go criteria

Proceed toward full production only when players can explain rotation unaided, intentionally use three-axis intersections, navigate without frustration, and return for a different build. Fix correctness and readability before altering score curve. If replay interest is weak despite good usability, test reward diversity and structural incentives; do not immediately add bosses or a shop.

### Open decisions for post-prototype

Full run length, long-term bag customization, persistent meta progression, boss restrictions, geometric pattern bonuses, daily seed challenges, localization, advanced word suggestions, premium pricing, mobile portrait support, and Steam feature integration. The working title requires trademark and storefront availability review before public branding.

### Release checklist

All P0 screens implemented; tutorial and full run playable offline; clean install/upgrade verified; correct dictionary notices; deterministic fixtures pass; accessible control and contrast checks; no P0/P1 blocker; feedback and crash logs usable; builds and source tagged; testers receive concise instructions and known issues.

## 17. Reference & implementation notes

### Primary technical references

Godot documentation — renderer overview: https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html

Godot documentation — iOS export (macOS and Xcode required): https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html

Godot documentation — Android export: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html

Godot documentation — platform-specific development: https://docs.godotengine.org/en/stable/tutorials/platform/index.html

Steamworks — Steam Playtest: https://partner.steamgames.com/doc/features/playtest

English Speller Database / SCOWL — source and release information: https://wordlist.aspell.net/ and https://github.com/en-wl/wordlist

References checked November 23, 2026. Pin stable engine version and word-list release before implementation; review the exact licenses and redistribution terms of all bundled data and assets. Store submission and signing requirements should be rechecked when distributing.

### Content manifest (initial configuration)

| **File / resource**    | **Contents**                                                                                                              |
|------------------------|---------------------------------------------------------------------------------------------------------------------------|
| rules.json             | Version, base values, bag counts, plane cycle, run length, stage targets, bonuses, tool limits.                           |
| rewards.json           | Ten unique passive definitions and five enchantment definitions; localized name, description, icon and effect identifier. |
| lexicon.txt + manifest | Normalized sorted words; source version, generation script, SHA-256, license and exceptions.                              |
| tutorial.json          | Fixed racks and steps, expected coordinates and scripted explanations.                                                    |
| fixtures/              | Golden move and seed examples, invalid moves, save recovery and scoring interactions.                                     |
| release_notes.md       | Build version, platform install instructions, known issues, playtest survey and privacy notice.                           |

### Definition of the first deliverable

A player can download Lexifold, learn the rules in minutes, construct a genuine three-axis word sculpture, finish or fail a complete run, choose a different build on a second attempt, and submit useful feedback without developer assistance. Anything not necessary to that experience is secondary.

## 18. Interface wireframes

Illustrative layout; labels and interactions are specified in Sections 9–11.

```text
+-----------------------------------------------------------------------+
| STAGE 02 / EXPANSION       ACTIVE: XZ                  [PAUSE]        |
| 28 / 65 POINTS  TURN 2/6   NEXT: YZ                                   |
+-------------------------------------------+---------------------------+
| PLACEMENT: y = 0  [< SLICE >]  AXIS: +Z   | MOVE PREVIEW              |
|                                           | BAT                       |
|        .    .    .    .    .    .          | Word value             5  |
|        .    .   (B)   .    .    .          | New Junction          +5  |
|        .   [C]  [A]  [T]   .    .  +X ->  | TOTAL                 10  |
|        .    .   (T)   .    .    .          | ------------------------- |
| +Z     .    .    .    .    .    .          | [3D OVERVIEW]             |
|  v     .    .    .    .    .    .          | Current slice / anchor    |
|                                           | TOOLS                     |
| Tap anchor / choose axis / place letters  | Refresh / Wild / Gyro     |
+-------------------------------------------+---------------------------+
| RACK                                      |                           |
| [B] [E] [I] [T] [R] [N] [O] [UNDO] [CLEAR] | [CONFIRM +10]             |
|                                           | Exchange: 1 available     |
+-------------------------------------------+---------------------------+
```

Wireframe notation: `[C]`, `[A]`, `[T]` on the grid are committed cubes; `(B)` and `(T)` are provisional cubes forming BAT along +Z. Dots indicate empty cells. The rack depicts the pre-commit rack; provisional cubes must be marked as reserved/unavailable in the interactive rack. Use distinct outlines and symbols as well as material treatments.

Figure 1. Landscape placement view. The active slice is directly editable; a miniature overview identifies the current plane and anchor. The score panel exposes the predicted word and Junction bonus.

### Responsive layout rules

At narrower landscape widths, collapse the score breakdown and overview into tabs; keep the rack, grid, plane label, target, Confirm and Undo permanently visible. On wider desktop screens, display the breakdown alongside the board. Do not force a modal for every letter placement. In overview mode, swap the central board for the orbitable structure; a prominent Place button returns to the same selected slice.


### Authorized M3.2 Standard revision

For new Standard runs, the [roguelike design](ROGUELIKE_DESIGN.md) supersedes the original single-charge tool and passive catalogs. A shared Insight pool starts at 6, caps at 10, and restores 2 after each successful nonfinal stage. The approved catalog specifies conditional Boon recovery, Blessing prices, enchantments, and offer eligibility. The free exchange remains independent. Crowns are informational. Bronze requires 100% of target, Silver 120%, and Gold 150%. Thresholds use exact ceiling arithmetic. The highest crossed tier receives a single presentation event for each confirmed placement. Scoring and stage duration remain the same.

After final-turn score presentation, acknowledge the stage result. Qualified nonfinal stages with legal offers require choosing one sealed reward. Next-stage entry follows that choice. Final victory and failure grant neither stage recovery nor offers. Continuing an M3.1 checkpoint retains its original progression policy.


### Authorized M3.3 Standard presentation

New Standard runs show owned Boons as inspectable HUD chips and include core descriptions on Blessing controls. Revelation costs two Insight upon delivering a validated hint. Players can inspect, dismiss, navigate to or adopt it. Legal-placement availability is advisory and never causes defeat or uses Insight. See [search guarantees](SOLVER.md).


### Authorized M3.4 expansion

The default Standard run retains five six-turn stages and the established targets. Classic preserves the M3.3 Boon pool and reward distribution. Extended is an optional experimental eight-stage format. Reward rarity and the expanded Boon catalog apply only to Standard and Extended. See the [format specification](M3_4_EXTENDED.md) for the exact targets, recovery and acquisition rules. The playtest's “Regular” difficulty corresponds to the implemented label Normal.

Milestone 4 desktop simulations and physical release verification are tracked separately in [Cross-platform development](CROSS_PLATFORM.md). Normal Practice can resume its last committed checkpoint independently of Standard. Developer fixtures do not create a Practice checkpoint.

The [M5.6 feedback revision](M5_6_FEEDBACK.md) specifies the stage urgency presentation and isolated tile-economy trial; ordinary scoring and reward pools retain their existing rules.

M5.7 authorizes run-local XP and interstage Exchange for newly configured runs. See [XP economy](XP_ECONOMY.md).

The [M5.8 revision](M5_8_REBALANCE.md) confirms two-letter dictionary-valid secondary words, introduces Monogram and revises new-run shop and Blessing balance.

The gameplay feature set is frozen at M5.9. Existing mechanics may be verified and corrected; experimental ideas remain deferred.

### Authorized M5.10 Ascension revision

Infinite is the default new-run format. Its six-turn stages use the Extended targets through Stage 8, then exact deterministic difficulty scaling. Infinite can end in defeat or confirmed retirement. Classic, Standard, Extended, Practice and Tutorial keep their existing format-specific rules. Only Abbreviation changes primary length in Infinite, through the authoritative validator and solver. See [Infinite mode](INFINITE_MODE.md) and [the reward catalog](BOON_CATALOG.md) for the scoped revisions.

### Authorized M5.10.1 balance calibration

New Infinite runs use the calibrated ascension-v2 stage profile. The first four stage targets match alpha.7. Stages 5–8 and the later difficulty-specific growth percentages increase. Saved Infinite runs keep their original profile. Targets never respond to a player’s score, recent results, or Boons. This calibration adds no gameplay features and reinstates the gameplay freeze. See [the curve audit](INFINITE_TARGET_AUDIT.md).
