# Lexifold roadmap

Milestones and release gates follow [Game design](GAME_DESIGN.md) §14. Each task has its own acceptance check.

## M0 · Foundation (complete)

| Task | Status | Acceptance |
| --- | --- | --- |
| M0.1 Toolchain and project | Verified | Pinned standard Godot and Git documented. Compatibility startup scene boots on Windows. |
| M0.2 State and architecture | Verified | Typed, scene-independent models support sparse cells, tile identity, rack, supply, words, turns and run state. |
| M0.3 Headless test runner | Verified | Import succeeds, model checks pass and an intentional assertion failure returns exit 1. |
| M0.4 Dictionary rights review | Verified | Candidate and notice obligations recorded. M1 bundles a pinned release with notices. |
| M0.5 Windows export smoke check | Verified | Windows x64 release builds and boots with pinned templates. |

## M1 · Rules (complete)

| Task | Depends on | Status | Acceptance |
| --- | --- | --- | --- |
| M1.1 Versioned rules and lexicon | M0 | Verified | Reproduce a pinned, licensed, sorted A–Z lexicon with manifest, hash, notice and filtering tests. Load a small independent fixture lexicon for rule tests. |
| M1.2 Spatial and lexical evaluation | M1.1 | Verified | Cover all planes, negative coordinates, origin, anchor, gaps, overlap, wrong axis, blanks, maximal extensions, deduplication and invalid out-of-plane runs. |
| M1.3 Base scoring and milestones | M1.2 | Verified | CAT/BAT/MAP scores 5/10/22; direct Nexus awards both milestones; unchanged words and prior milestones stay unscored. |
| M1.4 Deterministic supply | M1.1 | Verified | Pin RNG/shuffle and iteration order; golden tests cover opening racks, draw/refill, exchange accounting and independent RNG streams. |
| M1.5 Transaction and simulation | M1.2–M1.4 | Verified | Preview equals commit; stale/repeated Confirm and invalid drafts preserve state; pass rotates; seeded CLI reproduces output, including a 210-cube fixture. |

## M2 · Interaction (Windows prototype complete)

- **M2-A Slice view** after M1. A player can select occupied slices and place through all planes while preserving canonical reading order.
- **M2-B Overview** after M2-A. Orbit and anchor picking preserve draft, coordinates and legality.
- **M2-C Shared input and preview** after M2-A. Verify mouse, keyboard, touch and controller placement, undo, blank assignment and preview/Confirm. Windows scripted input checks cover mouse, keyboard, and injected touch and controller events. Physical touch, controller and Deck checks remain pending.

- **Post-M2 Android and iOS package smoke checks (pending platform access).** Once the interactive prototype exists, build and boot packages with pinned templates. Android needs SDK/JDK and a device. iOS needs macOS/Xcode, signing and a device.

## M2.1 · Spatial interaction and usability (Windows build verified)

Authorized corrective milestone after the first human playtest. Reproduce false non-collinearity with SHOE/SOAR, infer legal manual axes, preserve positive reading and aggregate diagnostics. Verify drag, click and typed input against the same engine. Ship the revised orthographic modes, independent map, value annotations and visibility modes in a Windows playtest package.

## M2.2 · Direct interaction and spatial usability

Authorized after the second human playtest. Verify bidirectional reading and single physical-run scoring, direct signed keyboard entry, empty-space camera orbit, depth-aware slice picking, readable ghosts and the upcoming rotation indicator. Ship a new Windows playtest build.

## M2.3 · Interaction refinement and feedback

Authorized following the third human playtest. Verify dictionary feedback, projected arrow controls, cosmetic shuffle, exact drop targeting, independent canonical minimap rotation, score feedback and Practice results. Release a Windows playtest build. See the [design backlog](DESIGN_BACKLOG.md) for deferred proposals.

## M3.0 - Systems design and interface refinements

Scope is the segmented visibility selector, score emphasis and transfer, and the [proposed roguelike specification](ROGUELIKE_DESIGN.md). M2.3 human evaluation authorizes this work. Acceptance includes existing rules and determinism, full regressions, rendered ordinary/high-score and transfer checks, and Windows export when templates are available. Progression requires proposal approval.

## M3.1 - Run progression and tile economy

- **Dependencies and scope.** Authorized in the M3.1 work order. Add rack reordering, letter search, Standard phases, saved stage/run totals, targets, seed and difficulty picker, versioned tile sampler, terminal states and basic summaries. Keep legacy Practice playable.
- **Acceptance.** Win or fail complete five-stage runs without rewards. The board persists and passes advance the schedule. Interrupted saves resume at the correct phase and never duplicate a move. Targets are configurable independently of assistance.
- **Automated.** Boundary success/defeat, early target, last turn, empty board pass, target reset, both score totals, same-seed difficulties, Hard bag counts, opening/exchange/refill goldens, equivalent replay, recovery and legacy Practice.
- **Manual.** Play one full run and one failure, restart from stage result, and verify score/target clarity and seed retry.
- **Risks and deferrals.** Migration, stage boundaries and biased samples. Effects, reward offers, Insight, solver and tutorial integration deferred.

M3.1 is implemented for Windows playtesting. The [draw balance report](M3_1_BALANCE.md) records the completed 300,000-rack comparison. M3.2 requires explicit authorization. Verify the production score curve with real full-length runs. Current automated victory coverage uses configurable fixture targets. Keep comprehensive device and accessibility QA on the M4 schedule.

## M3.2 - Boons, Blessings and enchanted tiles

- **Dependencies and scope.** M3.1 phases and persistence. Add shared effect planning, structured ledger, Insight, four non-solver Blessings, Boons, enchantment targeting and persisted offer transactions. Provide a disabled-by-content Revelation integration contract.
- **Acceptance.** Preview matches award. Purchases, effects and offers survive restore and cannot duplicate. Each supported effect has accessible context.
- **Automated.** Each catalog fixture, deterministic effect ordering, simultaneous milestones, coefficient/cost limits, stack order, failed transaction rollback, stale commands and pending offer recovery.
- **Manual.** Exercise stacked scoring and Insight spend/recovery at a boundary. Review cost clarity and pending effect cues.
- **Risks and deferrals.** Compounding effects, resource loops and enchantment loss. Solver and Revelation remain deferred. M3.2 includes the authorized mastery display, stage-result modal and sealed reward UI. Human balance review at production targets remains open.

## M3.3 - Placement solver and balance simulation

- **Dependencies and scope.** Stable M3.2 evaluator. Implement deterministic cancellable search, Revelation, candidate enumeration and seeded strategy comparisons.
- **Acceptance.** Hints always validate. Exhaustion is distinct from incomplete search. Report latency and balance metrics against the reference fixtures and frozen seeds.
- **Automated.** Tiny exhaustive oracle, active slice coverage, wildcard identity, reverse and out-of-plane runs, effect ranking, cancellation, stale state, cache keys and no charges on failed hints.
- **Manual.** Use hints while rotating a dense board, inspect responsiveness and test unavailable hints.
- **Risks and deferrals.** Combinatorial growth and biased agents. Perspective effects, cloud services and full cross-platform optimization deferred.

M3.3 adds the [shared solver and Revelation](SOLVER.md), persistent Boon inspection and [recorded balance comparisons](M3_3_BALANCE.md). Full target and effect tuning require human evaluation and larger controlled samples. Explicit authorization gates M3.4.

## M3.4 - Complete roguelike integration and playtesting

- **Dependencies and scope.** M3.1-M3.3. Integrate and polish the interstage reward and progression screens, tutorial, accessible score/Insight presentation, results and feature-complete Windows export.
- **Acceptance.** A player learns, completes or fails an offline run, resumes and retries with different rewards. Record balance and interface issues. Human approval gates M4.
- **Automated.** End-to-end stages, all reward types, save/reload during transitions and activation, tiered score display, tutorial CAT/BAT/MAP and unscripted placement, reduced-motion synchronization and export smoke.
- **Manual.** Complete and fail packaged runs, suspend/reopen at offers, change difficulty, replay a seed, review controller focus and compact layout where available. Obtain external human evaluation.
- **Risks and deferrals.** Build diversity, onboarding and late-run readability. Final polish, comprehensive device QA and perspective mechanics deferred.

M3.4 adds optional Extended stages, an expanded Standard catalog, and a [paired balance report](M3_4_BALANCE.md). Finalizing the run length or changing existing targets needs more human evidence. M4 requires explicit authorization.

## M4 · Polish

- **M4.1 Presentation and accessibility** after M3. Verify original or licensed art/audio, focus, 4.5:1 text contrast, reduced motion, scalable HUD, safe areas and 44-pixel touch targets.
- **M4.2 Performance and recovery** after M4.1. Measure 210-cube preview latency, frame rate, startup/resume and session stability on representative devices against GDD §13.

- **M4.3 Physical mobile QA (deferred).** Test packaged builds on Android and iOS hardware for compatibility, touch, responsive layouts, safe areas, interruption and resume. Requires post-M2 package checks and devices.

## M5 · Playtest

- **M5.1 Build and install** after M4. Require verified package boots and M4 mobile QA before release on each mobile platform. Verify reproducible versioned exports, clean install/upgrade, offline run completion and bundled notices.
- **M5.2 Feedback and distribution** after M5.1. Verify consent-based local diagnostics export and survey. Publish release notes and distribute only when no P0/P1 blockers remain.


### M4.0 Closed alpha distribution

Package the validated Windows prototype with Quick Start, opt-in local reports, notices and feedback materials. This is a private distribution checkpoint. Later polish and device verification retain their existing acceptance gates.

### M4.1–M4.4 cross-platform development

Shared interaction routing, lifecycle cancellation, Practice checkpoints, controller focus, native touch tile movement, compact layout, and platform presets are implemented and under verification. Full controller-only and touchscreen-only runs and physical-device release checks remain open. See [the device matrix](CROSS_PLATFORM.md).

### M5 presentation playtest

Track the shared visual system, title and menu flow, audio, contextual guidance, and Windows playtest export in [Presentation playtest](PRESENTATION.md). Fuller contextual onboarding and physical-device acceptance remain open.

M5.6 tracks feedback-driven Windows presentation, packaged verification, and an isolated Hoarder trial. Transposition remains deferred pending bag recipe provenance. See [M5.6 feedback revision](M5_6_FEEDBACK.md).

M5.7 Windows alpha.4 implements New Run, summary export, companion and the XP Exchange. True Wildcards, full packaged and physical-device playthrough, listening and wider balance evaluation remain open. M6 has not started.

M5.8 alpha.5 implements revised policy, cards, NEXI, Monogram, and Records. Packaged interactivity and physical devices remain verification follow-ups. M6 has not started.

Alpha.6 is the M5.9 feature-frozen Windows playtest build. [Closeout disposition](M5_9_CLOSEOUT.md) tracks remaining human and physical verification. M6 requires approval.

### M5.10 Ascension

The scoped feature-freeze exception covers Infinite progression, exact scoring, catalog expansion, long-run UI, and a private Windows build. The verified implementation and limitations are tracked in [Infinite mode](INFINITE_MODE.md), [the catalog](BOON_CATALOG.md), and [Ascension balance](BALANCE_ASCENSION.md). Human acceptance and physical-device verification remain open. M6 requires explicit authorization.

### M5.10.1 Infinite calibration

Alpha.8 calibrates new Infinite runs and preserves alpha.7 saves. Curve comparisons, the full Boon scaling audit and report schema 3 are documented. Verified Windows smoke and regression results are recorded. Human pacing and outstanding device verification remain open. The gameplay freeze is reinstated and M6 requires explicit authorization.

### M4.A Android private playtest port

- Implemented phone and tablet layouts, native gesture arbitration, touch rewards and Exchange, Back handling and local file-picker exports without changing rules or balance.
- Exported and verified the signed ARM64 package and x86_64 emulator package. Booted the emulator version, checked gameplay, recovery, exports and dense boards, and generated the same-source Windows comparison ZIP.
- Pending physical ARM64 smoke checks and a full touch-only playthrough, including audio and sustained performance. iOS and iPadOS export, commercial signing and public distribution remain deferred. See [Android verification](ANDROID_VERIFICATION.md).

### M4.A.1 Android interaction and controller refinement

Implement and verify the controller-only navigation path, long-press signed direction selection, and primary Revelation adoption. Move Burnout into the Rare offer pool and preserve its scoring and decay. Generate a local same-signature alpha.10 Android update and paired Windows ZIP. Recheck physical AYN Thor controls, external Android and Windows controllers, Steam Deck and sustained usability before claiming physical-device coverage. This milestone leaves the feature freeze and the separate iOS and M6 gates in effect.

### Controller playtest follow-up

Alpha.11 addresses controller navigation on the title and in dialogs, adds direct rack entry from an empty cell, separates board cursor movement from writing direction, and improves rack focus and control prompts. Verify these paths on the physical handheld after emulator and graphical fixture checks.
