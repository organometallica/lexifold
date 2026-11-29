# M5.10 Ascension verification

The M5.10 work order authorizes the final major gameplay expansion. Alpha.6 and its private source checkpoint were verified and preserved before implementation.

## Results

- Infinite is the default New Run format. It continues after each qualified six-turn stage until defeat or confirmed retirement. Classic, Standard, Extended, Practice and Tutorial remain available.
- The Infinite reward pool contains 109 distinct player rewards. The [catalog](BOON_CATALOG.md) includes all 150 numbered and 32 additional concept dispositions. [Effect resolution](EFFECT_ARCHITECTURE.md) covers persistence, copies, repeats and sacrifices.
- The packaged curve was exercised with the same three Normal seeds in Extended, Infinite baseline and Infinite expanded. The packaged expanded rules reached Stage 14 and a total of 8,055. A separate shallower curve reached Stage 17 and 12,374. The largest organic moves were 324 under the packaged curve and 343 under the shallower curve. See [the balance probe](BALANCE_ASCENSION.md).
- A synthetic Stage 50 preview committed 3.60 × 10³⁷ on a 730-cube board. Synthetic Stage 101 entered Stage 102 using the ordinary reward flow with exact XP and save/resume. The Stage 20 fixture verifies guaranteed fallback rewards when both Boon categories exhaust their ordinary pools.
- 1,136 headless checks passed with no failures across 14 suites. The Windows graphical Ascension fixture passed 138 checks. It generated actual captures of the default format, opening, Stage 50, rewards, retirement, records, and the share image. No human end-to-end alpha.7 run or physical-device test was performed.

The 730-cube Windows graphical fixture used a GeForce RTX 4090 Laptop GPU with OpenGL Compatibility. The final render probe ran at 1920 × 1080. Frame-interval p95 was 14.2 ms, initial UI setup 49.3 ms, and preview 1.31 ms. The checkpoint was 176,444 bytes before the placement. These timings include test harness and workstation scheduling overhead.

## Distribution

Windows x64 ZIP: builds/distribution/0.1.0-alpha.7/Lexifold-0.1.0-alpha.7-Windows-x64.zip (41,496,997 bytes).

ZIP SHA-256: e929a6633b147b7eb8b4c495a47207bd316113d750ff1d27f56979f7103e31dc.

Git base: e2264ec8d2f3f7ef5ad950322cfd42127a2e1e03. The working tree contains prior and current local changes. The private source checkpoint identifies the exact export inputs by content digest c1268c2b1ddde49441ef316964a8dc790d0892b1ec7d2d83d389355a796ad255.

The archive contains Lexifold.exe, BUILD_INFO.json, START_HERE.txt, PLAYTEST_FEEDBACK.txt, KNOWN_ISSUES.txt, and LICENSES.txt. ZIP integrity verification passed. The executable launched in Compatibility OpenGL from a clean extraction outside the repository with isolated app data and exited with code 0. It loaded the packaged main scene and produced no runtime errors. The graphical gameplay checks ran from source. An initial export with a fresh Godot profile lacked its templates. The successful export used the established matching templates. Godot emitted editor safe-save and semantic-version resource warnings during export. The package uses the full alpha version in its bundled metadata.

## Reproduction

- Headless checks: godot_console --headless --path . --script tests/ascension.gd and the existing suites in the development log.
- Capture: godot_console --path . --resolution 1920x1080 --script tests/ascension.gd -- --capture.
- Package: python tools/build_closed_alpha.py --ascension.

## Open acceptance

Persistent wildcards, fusion, virtual gaps, projected words, and geometric closure require coordinated validator, input, solver, and save semantics. The catalog tracks these and other deferred effects. The sample confirms deeper seeded progression through the expanded catalog. Organic scientific-notation builds and sustained Stage 20+ play remain unverified. Human alpha.7 acceptance, fuller late-game balance testing, manual audio review, and M4 physical-device verification remain open. M6 has not started.
