# M5.9 feature freeze

Alpha.6 freezes the gameplay catalog and rules. Do not add Boons, abilities, recipes, currencies, modes, shop items, account progression or projection mechanics. Keep physical platform verification in M4 and require explicit approval before M6.

## Presentation and guidance

Prominent bordered callouts highlight the opening grid cell, Confirm, the active plane and slice controls, move preview, Powers, camera presets and the stage HUD. On opening, use the active input device's actual controls. Got it dismisses that topic, Skip persists, and How to Play replays the guidance. Intermission explanations appear with choices for XP, crowns, rewards, rack targeting, rarity and shop purchases. The event-driven tooltip sequence covers the opening and basic construction. Additional per-control and first-effect guidance has not been verified comprehensively with a novice player.

The viewport no longer instantiates NEXI. The original art, implementation, and settings keys are retained as experimental work. Even existing enabled preferences cannot activate it. The fixed lower-left counter reads the current stage allowance minus turns consumed. Its numeral warms gradually, pulsing yellow at two turns and red at one. Reduced motion uses static emphasis. Practice and non-playable states hide the panel. The HUD remains responsible for actual score risk.

## Reward audit

Run godot --headless --path . --script tools/audit_rewards.gd. Seeds 11000–11299, four sequential Standard intermissions per seed, balanced across Easy/Normal/Hard, zero through three appended slots, and XP award bands 0/20/50/100. A deterministic policy selects one of the baseline offers after each stage, updating subsequent eligibility. This prepared-state audit isolates offers and does not model play difficulty. Repeat comparisons match the same slot and actual category in consecutive intermissions. Expected repeats sum the conditional probability of the previous identity in the current pool after applying rarity weights and earlier slot removals.

| Category | Draws | Eligible options | Same-slot repeats | Expected |
| --- | ---: | ---: | ---: | ---: |
| Placement | 2,700 | 14–18, mean 16.75 | 90 / 1,950 | 97.74 |
| Rack | 1,500 | 1–2, mean 1.40 | 516 / 1,050 | 520.49 |
| Enchantment | 1,200 | 5 | 186 / 900 | 180.00 |

Every one of the 1,200 generated sets advanced reward RNG, reproduced from the same input state, and survived checkpoint round-trip. There were 300 category fallbacks, typically extra rack slots exhausting the eligible rack pool. Two consecutive ordered identity sets repeated in 900 transitions. A conditional estimate using the observed slot categories was 0.93. That estimate ignores complete-set changes in the fallback path and compares identity, excluding Monogram's parameter. Reserve Rack appeared 767 times and Steward 733 times. No reseeding, stale stage cache or distribution defect was found. Preserve the current weights and legitimate repeating identities. Broader rack category diversity remains a post-freeze design question, not a change in this build.

The historical alpha.5 reference (Extended, Normal, seed 1118934078) ended at Stage 7 with 1,039 points, a best move of 99, four Revelation uses and one Amplification. It recorded selected rewards only and cannot reconstruct what was offered.

Opt-in report schema 2 exposes already-generated sets with stage, generation reason, IDs, categories, rarity, level, Monogram consonant, effective pool counts and weights when captured, and shop purchases and selected rewards. Historical offers without reason/pool details are labeled legacy. The export excludes target instance IDs, hidden RNG state and future order. It writes locally only on explicit player action.

## Audio, records and final acceptance

The soundtrack and existing synthesized cues remain. Unverified WAVs stay out of the archive. Graphical fixtures exercise scores, records, settings, and the actual local PNG renderer. The optional final-board render in the share image is deferred.

| Card groups | Disposition |
| --- | --- |
| M5.2a/c, M5.6b, M5.7a/e, M5.8a/c | Previously completed |
| M5.9b/c | Implemented, graphical/source verification recorded. Human counter visibility remains a playtest item |
| M5.1a–d, M5.2b, M5.5a/b | Core presentation implemented. Remaining visual polish, illustrations, animation review and accessibility checks are open |
| M5.3a–d, M5.6a/d | Audio implemented with cleared soundtrack and synthesized fallback. Human packaged listening and supplied WAV rights remain open |
| M5.4a/b, M5.5c/d, M5.6f, M5.7h, M5.8h | Earlier-version delivery or design superseded by M5.9. Outstanding verification consolidated in M5.9d |
| M5.6c/e | Fullscreen and embedded Windows icon implemented. Packaged interactive toggle and Explorer/taskbar confirmation remain |
| M5.7b/c/d/f/g, M5.8b/e/f/g | Implemented features exercised in fixtures. Full packaged timing, PNG, reward/shop, solver play and record persistence remain open |
| M5.7i/j, M5.8d | Experimental deferrals. NEXI implementation is dormant and True Wildcards remain excluded |
| M5.9a/d | In progress. Novice and full packaged Standard/Extended playthrough, listening and final human acceptance outstanding |

Build alpha.6 using python tools/build_closed_alpha.py --freeze. Private source checkpoint is separate from the player archive. Do not open M6 until the remaining acceptance evidence is recorded and the user authorizes it.

The alpha.6 archive remains frozen. The later M5.10 work order explicitly lifts its feature freeze for Ascension only. See [Infinite mode](INFINITE_MODE.md) for the alpha.7 rules and outstanding acceptance.
