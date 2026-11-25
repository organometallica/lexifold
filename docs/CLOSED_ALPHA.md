# Closed alpha 0.1.0-alpha.1

This is a private Windows x64 ZIP for invited playtesters. It is a portable, unsigned release-mode export with the existing offline gameplay, a Quick Start panel and opt-in local reports. Sharing the ZIP is a separate action.

## Release record

- Shareable archive: builds/distribution/0.1.0-alpha.1/Lexifold-0.1.0-alpha.1-Windows-x64.zip
- Size: 39,683,145 bytes
- Archive SHA-256: 19a475a45f9e26f066bceffe0c9c55227ecfcdc4ca92a402cd814f3d830e3060
- Git base: e501b66dcb706c2a565d002e80781c5538f3f620
- Exact build input SHA-256: 229e5f11866ce6196c6185a79f050567b0bd9d15cbf80d6ab56bd1a75c9df7e4
- Godot: 4.7.2.stable.official.ed1daf0bf with matching standard Windows x64 release template

The alpha changes are an uncommitted overlay on the Git base. The adjacent SOURCE_CHECKPOINT_PRIVATE.zip preserves the exact inputs, including that overlay, for local rebuilds. Share the player archive only. Asset directories contain unused audio and were excluded because the alpha has no runtime references to them. The compiled game includes the SCOWL lexicon and redistribution notices. LICENSES.txt combines the bundled engine's MIT and component notices with the pinned SCOWL notices.

## Rebuild

Use the verified Godot console executable, matching templates, Git and Python. In a fresh workspace with a copy of the build script, run:

    python tools/build_closed_alpha.py --source <path-to-SOURCE_CHECKPOINT_PRIVATE.zip>

The builder stages exact inputs and refuses to reuse the release directory. The ZIP contains Lexifold.exe, BUILD_INFO.json, START_HERE.txt, PLAYTEST_FEEDBACK.txt, KNOWN_ISSUES.txt and LICENSES.txt. Player reports show the run's active configuration hashes, including draw and effect manifests. They omit raw words, rack contents, candidate hints, machine names and full saves. Review and Save local report are explicit actions. There is no upload path.


## Verification on November 24, 2026

The ZIP passed CRC validation and inspection. Extracted the exact shareable ZIP outside the repository, launched the Windows executable with a fresh user profile and Godot removed from PATH, and verified clean exit after 120 frames. The packaged renderer initialized Compatibility OpenGL on the Windows development workstation. Export inspection confirmed that fixture data and unused audio were excluded and the build metadata and dictionary notices were included.

The full headless regression passed 912 checks, including 11 for Quick Start, report privacy, and explicit local saving. Three rendered source suites passed 245 checks for expansion and terminal flows, solver and hint adoption, and Quick Start and report export. The packaged interactive walkthrough could not be completed because automatic UI permission review timed out. Progression, rewards, Blessings, Revelation, resume, victory and defeat are covered by source fixtures rather than fresh end-to-end play within the extracted release. A separate machine without the development environment has yet to be tested.

A rebuild succeeded from the private source archive and pinned toolchain. The rebuilt EXE hash differed from the original. The release ZIP is preserved at the recorded checksum, and the input checkpoint supports rebuilding the same versioned source. Byte-for-byte export reproducibility is unverified.
