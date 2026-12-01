# Lexifold development log

## 2026-11-23 · M0 Foundation

- Added the Godot Compatibility startup scene, typed domain models, headless runner, Windows x64 export preset and development documentation. Used the built-in `SceneTree` runner to keep the toolchain dependency-free.
- Found Git 2.56.1.windows.1 and standard Godot 4.7.2 stable on Windows. The repository started on an unborn `master` with the design and agent instructions present.
- The standard export templates were absent from the regular Godot profile. Downloaded the official template archive into ignored `.local/`, matched its SHA-256 against the [published release assets](https://github.com/godotengine/godot-builds/releases/expanded_assets/4.7.2-stable), and extracted the Windows x64 templates to an isolated APPDATA directory for verification.
- Started the ESDB/SCOWL redistribution review. The upstream notice permits distribution of derived word lists with copyright and permission notices. Additional notices can apply depending on the options or data distributed. Pin the candidate release, review the exact terms for the selected US-English extraction, and ship its required notices with the generated artifact. [Upstream Copyright](https://raw.githubusercontent.com/en-wl/wordlist/v2/Copyright).

### Verification on Windows

| Command | Result |
| --- | --- |
| `git status --short --branch` | No commits on `master`. Existing design documents preserved. |
| `godot_console --version` | `4.7.2.stable.official.ed1daf0bf` |
| `godot_console --headless --editor --import --path .` | Exit 0. |
| `godot_console --headless --path . --script res://tests/run.gd` | Exit 0, 17 checks passed. |
| `godot_console --headless --path . --script res://tests/run.gd -- --self-test-failure` | Exit 1, with one intentional failed assertion. |
| `godot_console --headless --path . --quit` | Exit 0. |
| `godot_console --path . --quit-after 120` | Exit 0, OpenGL Compatibility initialized. |
| `godot_console --headless --path . --export-release "Windows Desktop" builds/windows/Lexifold.exe` | Exit 0 with pinned Windows templates in isolated APPDATA. |
| `Start-Process -FilePath builds/windows/Lexifold.exe -ArgumentList '--quit-after','120' -WindowStyle Hidden -Wait -PassThru` | Exit 0. Packaged runtime logged OpenGL Compatibility initialization. |

The initial parse failure came from naming an enum after the built-in `Plane` type. Renaming it to `PlacementPlane` fixed the model tests. Godot needed its normal Windows cache and certificate access for a clean verification run. The final export preset includes the include filter key required by the exporter.

### Open work

- M0 remains open at the mobile export gate. Android SDK/JDK and ADB were not found on this host. The iOS smoke test requires a macOS/Xcode host and signing setup. Android and iOS device boots remain unverified.
- M1 starts with versioned rules and the lexicon pipeline. The prototype currently has no production dictionary or playable turn loop.

## 2026-11-23 · M1 prerequisite check

Re-ran the M0 import, test and startup commands listed above on Godot 4.7.2. All exited 0 with regular Windows cache and certificate access. The existing suite reported 17 passed and 0 failed.

The GDD §14 M0 gate still requires Android and iOS packaged boots. The Windows host has no configured Android SDK/JDK or detected Android or iOS test device, and the iOS check requires a macOS/Xcode signing environment. M1 implementation is pending those prerequisite checks.


## 2026-11-23 · Authorized M0 gate revision and M1 Rules

The user authorized removing Android and iOS package boots from the M0 exit criteria. Initial mobile package and device smoke checks are deferred until after M2. Comprehensive mobile compatibility, touch, responsive layout and physical-device testing is due in M4. Each mobile release requires successful platform package verification. Android SDK/JDK and a test device, and macOS/Xcode, signing and an iOS test device, are dependencies for those checks. The Windows foundation satisfies the revised M0 gate.

- **M1.1 Rules and lexicon.** Added JSON rules and the reproducible SCOWL 2020.12.07 US-English pipeline. The pinned archive hash and generated 77,058-word manifest were verified. Redistribution notices accompany the data.
- **M1.2 Spatial and lexical evaluator.** Added sparse-board queries, bounds and reconstruction, draft validation and canonical three-axis maximal runs. Negative coordinates, integer edge wrapping, out-of-plane invalid words and two-letter secondary scoring are covered.
- **M1.3 Scoring.** Added structured word, length, rack-clearance, Junction and Nexus events, with persistent one-time masks. The test fixture scores CAT/BAT/MAP at 5/10/22. The live seeded demo uses two blanks in BAT and scores 5/6/22.
- **M1.4 Supply and turn state.** Added versioned distribution, opening rack policy, stable RNG streams, draw/refill, exchange, pass, rotation, stage results and a Practice cap. The M1 interface stops at the reward boundary for M3 integration.
- **M1.5 Transactions and checkpoints.** Added revision-checked Confirm, detached state views, deterministic checkpoints and a seeded CLI demo. Snapshot round trips preserve subsequent draws and scoring. Explicit checkpoints replace files through a temporary sibling. Automatic per-action saves, backup recovery, migrations, reward offers, tools and upgrade content remain M3 work.

The GDD calls for four interstage reward choices in Standard, with up to three offers at each boundary. M1 carries the boundary state; M3 will generate and persist the offers. Practice uses the same final-stage exception and ends at turn 30.

### Final verification on Windows

Ran the Godot commands from a fresh workspace-local copy with no import cache.

| Command | Result |
| --- | --- |
| `python tools/generate_lexicon.py .local/scowl.zip` | Exit 0. Output SHA-256 `8906cab865fcaa583cc6a5ee70b8a990d36a6fee5221c943fb0d0855d84a8ad3`. |
| `godot_console --version` | `4.7.2.stable.official.ed1daf0bf`. |
| `godot_console --headless --editor --import --path .` | Exit 0, no engine errors. |
| `godot_console --headless --path . --script res://tests/run.gd` | Exit 0, 93 passed and 0 failed, including all 17 foundation checks. |
| `godot_console --headless --path . --script res://tests/run.gd -- --self-test-failure` | Exit 1, exactly one intentional failure. |
| `godot_console --headless --path . --script res://tools/simulate.gd` | Exit 0 twice, identical output hashes, two unchanged-state rejections, three legal turns and total 33. |
| `godot_console --headless --path . --quit` | Exit 0. |
| `godot_console --path . --quit-after 120` | Exit 0, OpenGL Compatibility initialized. |
| `godot_console --headless --path . --export-release "Windows Desktop" builds/windows/Lexifold.exe` | Exit 0. The pack contains the dictionary, notice and rules. |
| `Start-Process -FilePath builds/windows/Lexifold.exe -ArgumentList '--quit-after','120' -WindowStyle Hidden -Wait -PassThru` | Packaged Windows x64 startup exited 0. |

M1 is ready for M2 interaction work. Android and iOS package and device results are still unverified. Git remains on an unborn branch with no commits created.


## 2026-11-23 · M2 Windows spatial prototype

Added a playable Practice menu and scene, orthographic slice placement and orbitable cube inspection. The UI uses detached engine state, stable rack instance IDs and the existing shared evaluator and controller for preview and Confirm. Draft edits, rack order, camera state and selection are local presentation state. Stage boundaries carry Practice forward to the engine's turn cap for usability testing.

The slice supports positive and negative coordinates, anchor picking, parallel slices, visible draft and error marks, rack selection and reordering, blank assignment, undo/clear, and scoring details. The overview supports orbit, pan, zoom, fit and cube-to-slice selection. Added restart and menu confirmations, pass/exchange controls, reduced camera motion, compact preview details, and developer-only seed, fixture, coordinate and state inspection. Developer fixtures include a small line, a branching Nexus, a dense word square, and a 210-cube synthetic volume.

Found and fixed an M1 issue where the empty-board slice fallback returned an untyped array. For the UI runner, pointer events are submitted in viewport-local coordinates so headless display size does not affect input injection. Reviewed rendered captures of the opening preview, branching overview and 210-cube overview.

### Windows verification

| Command | Result |
| --- | --- |
| `godot_console --headless --editor --import --path .` | Exit 0, no errors. |
| `godot_console --headless --path . --script res://tests/run.gd` | 93 passed, 0 failed. |
| `godot_console --headless --path . --script res://tests/interaction.gd --quit-after 1000` | 58 passed, 0 failed. |
| `godot_console --path . --resolution 1280x800 --script res://tests/interaction.gd --quit-after 1200 -- --capture` | OpenGL Compatibility, 61 passed, 0 failed, including three captures. |
| `godot_console --path . --resolution 960x540 --script res://tests/interaction.gd --quit-after 1200` | OpenGL Compatibility, 60 passed, 0 failed, including collapsible details and persistent Confirm. |
| `godot_console --headless --path . --export-release "Windows Desktop" builds/m2-windows/Lexifold.exe` | Exit 0 with pinned Windows export templates. Verified fixture JSON is in the pack. |
| `Start-Process -FilePath builds/m2-windows/Lexifold.exe -ArgumentList '--quit-after','120' -WindowStyle Hidden -Wait -PassThru` | Packaged boot succeeded and initialized OpenGL Compatibility. |

The interaction suite plays CAT, BAT and MAP with mouse and keyboard events, rejects a reversed word, verifies cancellation and repeated Confirm, and checks camera rotation, occupied cubes, slices, blank dialogs, checkpoints remaining unchanged during draft edits, exchange, restart, return to menu, and injected touch and controller placement. The actual Windows renderer ran the graphical suites. Device input and playtest outcomes require human checks.

Android SDK/JDK, Android device access, and macOS/Xcode, signing and iOS device access were unavailable. Android and iOS package and boot status remain unverified. Touch and gamepad checks in this milestone used injected events. Physical touch, controller and Steam Deck verification remain pending. The Windows executable is ready for observed human playtesting before M3 starts.


## 2026-11-23 · Authorized M2.1 spatial interaction and usability revision

### Playtest defect

The player opened with SHOE and tried SOAR below its S on the next XZ turn. A minimal reproduction before the fix placed SHOE at (0,0,0), (1,0,0), (2,0,0), (3,0,0). The attempted O, A, R cells were (0,0,-1), (0,0,-2), (0,0,-3). The picks were correct. The UI submitted +X, its initial direction for XZ, and the explicit-axis evaluator correctly produced two NON_COLLINEAR issues for that draft. The HUD rendered both copies.

Manual drafts now infer a legal axis from their provisional coordinates. For a single cube, the selected direction wins if legal, with fallback to the other legal axis when it yields a valid move. The HUD deduplicates issue text while retaining coordinate-level diagnostics. The reported cells now infer Z and read RAOS under the unchanged positive-axis rule. With O, A, R at z=1,2,3 from S at z=0, the same workflow previews SOAR for +9. The second playtest should assess whether presenting the positive vertical axis downward would improve familiarity while preserving canonical reading.

### Implemented revisions

- Unified click, native drag and dedicated word entry through one provisional draft and the existing evaluator. Word entry reuses committed faces, allocates distinct rack IDs and blanks, and reports missing or conflicting faces. Escape restores the prior draft.
- Added face-on opening, angled orthographic construction after the opening word, interruptible full inspection and labeled turn transitions. The main and mini viewports share the detached engine snapshot and each owns its camera and axis gizmo.
- Added persistent desktop minimap, upcoming-plane preview, expand, fit, explicit one-shot picking and a compact-layout collapse control.
- Added compact rack tiles with letter/value hierarchy, point values on relevant cube faces, geometric junction marks and a persistable value preference. Added Active only, Ghost others and Show all with Ghost others as the default.
- Extended the deterministic fixture set with a two-axis board, extended branches and the SHOE/SOAR rack. The existing line, Nexus, dense and 210-cube fixtures remain available.

### Verification

| Command | Result |
| --- | --- |
| `godot_console --headless --editor --import --path .` | Exit 0. |
| `godot_console --headless --path . --script res://tests/run.gd` | 93 passed, 0 failed. |
| `godot_console --headless --path . --script res://tools/simulate.gd` | Exit 0, deterministic demo total 33. |
| `godot_console --headless --path . --script res://tests/spatial_revision.gd` | 40 passed, 0 failed, including the reported coordinates and all six legal plane/axis combinations. |
| `godot_console --headless --path . --script res://tests/interaction.gd --quit-after 1200` | 91 passed, 0 failed. Headless drag checks exercise the drop callbacks. |
| `godot_console --path . --resolution 1280x800 --script res://tests/interaction.gd --quit-after 1500 -- --capture` | 101 passed, 0 failed. Native Windows drag starts, drops, moves and returns were exercised in the rendered scene. |
| `godot_console --path . --resolution 960x540 --script res://tests/interaction.gd --quit-after 1500` | 97 passed, 0 failed, including the compact layout. |
| `godot_console --headless --path . --export-release "Windows Desktop" builds/m2.1-windows/Lexifold.exe` | Exit 0, fixture JSON included. |
| `Start-Process -FilePath builds/m2.1-windows/Lexifold.exe -ArgumentList '--quit-after','120' -WindowStyle Hidden -Wait -PassThru` | Packaged boot exit 0, OpenGL Compatibility initialized. |

Visually inspected rendered SOAR, branching and dense-board captures for labels, ghosting, preview score, board depth and minimap layout. Captures are under `builds/m2.1-windows/screenshots/`. Rendered gameplay verification used scripted input. The second human evaluation, physical touch/controller and mobile export checks remain pending. M3 requires explicit human approval after the second evaluation.



## 2026-11-24 | M2.3 interaction refinement and feedback

The third human playtest finished Practice and confirmed that the developing board is enjoyable. Feedback identified JULY rejection, directional typing friction, dense depth ambiguity, a disappearing minimap arrow, and weak score and completion cues.

- The bundled lexicon contains neither JULY nor YLUJ. The local pinned SCOWL archive contains July in final/english-upper.35. The generator imports only lowercase regular English/American word categories. The lexicon and both-direction policy are unchanged. An otherwise legal reversed JULY produces only INVALID_WORD, and known intent displays JULY.
- The minimap used the main camera basis as its rotation source. Main presets could change or collapse the projected arc. The map now uses canonical current and next plane bases, its independent camera, and a fallback for short projected arcs.
- Added screen-relative arrow direction, Alt+arrow cursor navigation, presentation-only Shuffle, default Show All, depth guides, physical run links and a depth-independent drop footprint. Drops use the same active-plane cell as the displayed coordinate. Committed-cube clicks remain depth-ranked and respect draft protection. The preset icons show the same Nexus from three angles.
- Configured score-effect tiers and a short tile-settle/score-transfer animation before the existing turn rotation. Score is committed once before animation. Interrupting the animation synchronizes the display from authoritative state. Practice remains untimed with the documented 30-turn cap. The results panel keeps the completed structure available to inspect.
- Deferred assisted draws, Insight/Blessings/Boons, a legal-move solver and projection mechanics to DESIGN_BACKLOG.md. No M3 implementation.

### Verification

Godot 4.7.2 stable on Windows. Resource import via `godot_console --headless --editor --import --path .` succeeded. The following commands all completed successfully.

| Command | Result |
| --- | --- |
| `godot_console --headless --path . --script res://tests/run.gd` | 93 passed. |
| `godot_console --headless --path . --script res://tests/spatial_revision.gd` | 86 passed. |
| `godot_console --headless --path . --script res://tools/simulate.gd` | Seeded demo total 33. |
| `godot_console --headless --path . --script res://tests/interaction.gd --quit-after 2500` | 131 passed. |
| `godot_console --path . --max-fps 120 --resolution 1280x720 --script res://tests/interaction.gd --quit-after 2500 -- --capture` | 146 passed, captures produced. |
| `godot_console --path . --max-fps 120 --resolution 1920x1080 --script res://tests/interaction.gd --quit-after 2500` | 135 passed. |
| `godot_console --path . --max-fps 120 --resolution 960x540 --script res://tests/interaction.gd --quit-after 2500` | 137 passed. |
| `godot_console --headless --path . --export-release "Windows Desktop" builds/m2.3-windows/Lexifold.exe` | Export succeeded, feedback JSON included. |
| `Start-Process -FilePath builds/m2.3-windows/Lexifold.exe -ArgumentList '--quit-after','120' -WindowStyle Hidden -Wait -PassThru` | Packaged desktop boot exited 0. |

Reviewed rendered captures for the projected target, dense board, high-score preview and Practice completion. Automated native drag-and-drop, continuous dense orbit and resize exercised the Windows renderer. Subjective usability needs another human playtest. Physical mobile and device verification remain deferred.


## 2026-11-24 | M3.0 final interface refinements and run design review

The M2.3 human evaluation supports proceeding to design review. M3.0 ships the two authorized UI changes. Visibility is a three-option control with a persisted, exclusive selection, check-mark affordance and F4 keyboard entry. Run score has a separate header badge, larger tiered preview type, static reduced-motion cues and procedural energy accents. The already-committed score increments visually as its flight reaches the badge, pulses on receipt and synchronizes if interrupted. The engine's existing turn transition, scoring and RNG remain unchanged.

The initial design pass covered the visible portion of the attachment. The full brief arrived afterward and the review continuation below records the completed proposal.

### Verification

Before editing, `godot_console --headless --path . --script res://tests/{run,spatial_revision,interaction}.gd --quit-after 2500` (run separately per script) passed 93, 86 and 131 checks respectively. The seeded demo reported 33 points.

| Final command | Result |
| --- | --- |
| `godot_console --headless --editor --import --path .` | Exit 0. |
| `godot_console --headless --path . --script res://tests/run.gd` | 93 passed. |
| `godot_console --headless --path . --script res://tests/spatial_revision.gd` | 86 passed. |
| `godot_console --headless --path . --script res://tools/simulate.gd` | Total 33. |
| `godot_console --headless --path . --script res://tests/interaction.gd --quit-after 2500` | 138 passed. |
| `godot_console --path . --max-fps 120 --resolution 1280x720 --script res://tests/interaction.gd --quit-after 2500 -- --capture` | 155 passed. |
| `godot_console --path . --max-fps 120 --resolution 960x540 --script res://tests/interaction.gd --quit-after 2500` | 144 passed. |
| `godot_console --headless --path . --export-release "Windows Desktop" builds/m3.0-windows/Lexifold.exe` | Windows x64 export succeeded. |
| `Start-Process -FilePath builds/m3.0-windows/Lexifold.exe -ArgumentList '--quit-after','120' -WindowStyle Hidden -Wait -PassThru` | Packaged boot exit 0 on Godot 4.7.2 Compatibility. |

Reviewed rendered ordinary and +69 previews and a mid-transfer frame. The scripted rendered run checks an intermediate count, badge pulse, interruption without duplicate scoring, keyboard visibility, and saved preference reload. Physical mobile verification remains deferred. The new build and screenshots are in builds/m3.0-windows/.

### Full M3.0 brief continuation

The complete brief authorized completing the systems proposal. [Roguelike systems design](ROGUELIKE_DESIGN.md) now specifies the candidate Standard rules, finite-bag sampler, shared Insight economy, catalogs, effect ledger, search protocol, progression UX and paired-seed balance evaluation. It records the conflicts with the existing GDD and the decisions requiring approval. The roadmap splits implementation into M3.1-M3.4 and requires another human evaluation before M4. Perspective mechanics remain in the backlog. This continuation did not change gameplay source or test assertions.

Verification used Godot 4.7.2 and workspace-local APPDATA. The initial restricted run could not write user data and failed two checkpoint and two preference assertions. With writable APPDATA, all headless suites passed. The sandbox also blocked native cursor warping in three drag scenarios. Repeating the same rendered tests outside the sandbox passed without changes to the tests. The initial sandboxed import/export reported an editor safe-save warning; the unrestricted import then exited cleanly.

| Command (Godot console, project root) | Results |
| --- | --- |
| `--headless --editor --import --path .` | Exit 0 with no reported errors on unrestricted retry. |
| `--headless --path . --quit` | Exit 0. |
| `--headless --path . --script res://tests/run.gd --quit-after 2500` | 93 passed, 0 failed. |
| `--headless --path . --script res://tests/spatial_revision.gd --quit-after 2500` | 86 passed, 0 failed. |
| `--headless --path . --script res://tests/interaction.gd --quit-after 2500` | 138 passed, 0 failed. |
| `--path . --max-fps 120 --resolution 1280x720 --script res://tests/interaction.gd --quit-after 2500 -- --capture` | 155 passed, 0 failed. |
| `--path . --max-fps 120 --resolution 960x540 --script res://tests/interaction.gd --quit-after 2500` | 144 passed, 0 failed. |
| `--headless --path . --script res://tools/simulate.gd` | Exit 0, total 33. |
| `--headless --path . --export-release "Windows Desktop" builds/m3.0-windows/Lexifold.exe` | Exit 0 with matching local templates. Regenerated Windows x64 package. |
| `Start-Process -FilePath builds/m3.0-windows/Lexifold.exe -ArgumentList '--quit-after','120' -WindowStyle Hidden -Wait -PassThru` | Exit 0. |

Reviewed captured Windows renderer frames for the +69 QUIZZES preview and in-flight score transfer (badge at 67 en route to 69). Ordinary CAT and selector captures are also available in the build's screenshots directory. Rendered verification was scripted. The packaged verification was a boot smoke, and physical mobile checks remain deferred. M3.1 awaits explicit approval. No Git commit was created.


## 2026-11-24 | M3.1 Standard progression, tile economy and spatial planning

Standard offers an explicit seed and Easy, Normal or Hard difficulty. The five-stage flow shows stage and run score separately, retains board and scheduled rotation, resets the stage exchange, and supports defeat, victory and abandonment. Standard actions autosave before presentation. Restore accepts the last valid backup when the primary is damaged and preserves unreadable checkpoints until the player moves them. The deterministic draw-policy JSON uses approved provisional strengths, finite supply and a separate reward stream. Practice and the historical demonstration retain legacy draws and the existing turn cap.

Rack drops reorder visual IDs with a live insertion preview. Sort and Shuffle are cosmetic. Keyboard entry resolves duplicate letters using authoritative order. The letter finder indexes committed cubes, highlights both viewports and protects drafts during explicit slice navigation.

The user-supplied brief and its resend both ended mid-sentence in B2. Implementation and verification cover the visible brief and the approved M3.1 roadmap. Future reward/effect systems, Revelation, comprehensive platform verification and production target tuning remain outside this delivery. A full human victory at the production targets has yet to be verified.

### Verification

Commands ran at the project root with Godot 4.7.2 and a writable workspace-local APPDATA profile. Rendered checks used the native Windows pointer. Before editing, the existing headless suites passed 93, 86 and 138 checks.

| Command using godot_console | Result |
| --- | --- |
| `--headless --editor --import --path .` | Exit 0, no errors reported. |
| `--headless --path . --quit` | Exit 0. |
| `--headless --path . --script res://tests/run.gd --quit-after 2500` | 93 passed, 0 failed. |
| `--headless --path . --script res://tests/spatial_revision.gd --quit-after 2500` | 86 passed, 0 failed. |
| `--headless --path . --script res://tests/interaction.gd --quit-after 2500` | 138 passed, 0 failed. |
| `--headless --path . --script res://tests/standard_run.gd --quit-after 2500` | 217 passed, 0 failed. |
| `--headless --path . --script res://tools/simulate.gd` | Exit 0, 33 points. |
| `--path . --max-fps 120 --resolution 1280x720 --script res://tests/standard_run.gd --quit-after 2500 -- --capture` | 221 passed, 0 failed. |
| `--path . --max-fps 120 --resolution 960x540 --script res://tests/interaction.gd --quit-after 2500` | 144 passed, 0 failed. |
| `--headless --path . --export-release "Windows Desktop" builds/m3.1-windows/Lexifold.exe` | Exit 0, verified inclusion of the draw configuration. |
| `Start-Process -FilePath builds/m3.1-windows/Lexifold.exe -ArgumentList '--quit-after','120' -WindowStyle Hidden -Wait -PassThru` | Packaged boot exit 0. |

The rendered smoke tested CAT followed by stage defeat on production targets, checkpoint recovery, native rack dragging and the finder on a dense board. The victory path was exercised through five stages at fixture targets. Reviewed renderer captures are in builds/m3.1-windows/screenshots/. No Git commit was created.


### Full M3.1 brief continuation

The complete brief arrived after the initial delivery and supersedes the truncated-brief limitation above. Added a versioned stage manifest with independent allowances and targets, layered confirmed/projected stage progress, a once-per-stage target celebration, expanded result statistics and a local checkpointed action journal. Added deterministic draw simulation and the [balance report](M3_1_BALANCE.md). The production targets and draw weights are the approved provisional settings. No scoring rules were changed.

Before edits the headless suites passed 93, 86, 138 and 217 checks. Final verification used the writable local Godot profile, and the rendered runs used the native Windows pointer.

| Command using godot_console | Final result |
| --- | --- |
| --headless --editor --import --path . | Exit 0, no engine errors in import log. |
| --headless --path . --quit | Exit 0. |
| --headless --path . --script res://tests/run.gd --quit-after 2500 | 93 passed, 0 failed. |
| --headless --path . --script res://tests/spatial_revision.gd --quit-after 2500 | 86 passed, 0 failed. |
| --headless --path . --script res://tests/interaction.gd --quit-after 2500 | 138 passed, 0 failed. |
| --headless --path . --script res://tests/standard_run.gd --quit-after 2500 | 234 passed, 0 failed. |
| --path . --max-fps 120 --resolution 1280x720 --script res://tests/standard_run.gd --quit-after 2500 -- --capture | 242 passed, 0 failed. |
| --path . --max-fps 120 --resolution 960x540 --script res://tests/interaction.gd --quit-after 2500 | 144 passed, 0 failed. |
| --headless --path . --script res://tools/simulate_draws.gd | 300,000 rack samples and zero accounting failures. Two runs produced byte-identical output. |
| --headless --path . --export-release "Windows Desktop" builds/m3.1-windows/Lexifold.exe | Exit 0. Verified both Standard manifests in the package. |
| Packaged executable with --quit-after 120 | Boot exit 0. |

Reviewed rendered target-crossing and victory captures. The score heading and confirmed meter now synchronize during the award transfer. Scripted tests verify the first-crossing cue, later placements without a repeated cue, transfer interruption, and preservation of the board across progression. Actual captures include a production-target defeat and a five-stage victory with reduced fixture targets. Human tuning at the production targets and physical mobile verification remain open. No Git commit was created. M3.2 awaits explicit authorization.


## 2026-11-24 | M3.2 roguelike effects and stage mastery

New Standard runs now carry Insight, current-turn Blessings, permanent unique Boons and tile enchantments. The content manifest records confirmed costs, parameters and exact crown thresholds. Existing M3.1 checkpoints resume and replay with their previous policy. Practice behavior is unchanged. A draft uses the same scoring evaluator as Confirm. The controller applies Growth and resource receipts transactionally and seals offers at the successful nonfinal boundary. Stage result acknowledgment and reward acquisition are separate revision-checked actions. The local action journal records recovery, spend, acquisition and scoring effects.

The HUD presents the Insight pool, confirmed and projected mastery, and tier-specific first-crossing feedback. Stage Complete and Stage Failed block ordinary actions until deliberately acknowledged. Eligible enchantment choices require an explicit tile selection. Finder matches use two contrasting frames with a slower pulse and a static reduced-motion treatment.

### Verification

Baseline headless suites passed 93, 86, 138 and 234 checks before edits. Final checks used Godot 4.7.2 with the workspace-local profile and native pointer access for rendered interaction.

| Command using godot_console | Result |
| --- | --- |
| --headless --editor --import --path . | Exit 0, no engine errors in log. |
| --headless --path . --quit | Exit 0. |
| --headless --path . --script res://tests/run.gd --quit-after 2500 | 93 passed, 0 failed. |
| --headless --path . --script res://tests/spatial_revision.gd --quit-after 2500 | 86 passed, 0 failed. |
| --headless --path . --script res://tests/interaction.gd --quit-after 2500 | 138 passed, 0 failed. |
| --headless --path . --script res://tests/standard_run.gd --quit-after 2500 | 234 passed, 0 failed, explicitly using the M3.1 fixture policy. |
| --headless --path . --script res://tests/roguelike.gd --quit-after 2500 | 116 passed, 0 failed. |
| --path . --max-fps 120 --resolution 1280x720 --script res://tests/roguelike.gd --quit-after 2500 -- --capture | 123 passed, 0 failed. |
| --path . --max-fps 120 --resolution 960x540 --script res://tests/interaction.gd --quit-after 2500 | 144 passed, 0 failed. |
| --headless --path . --export-release "Windows Desktop" builds/m3.2-windows/Lexifold.exe | Exit 0. Verified roguelike content is in the export. |
| Packaged executable with --quit-after 120 | Boot exit 0. |

Reviewed actual Windows frames for crown feedback, finder, Stage Complete and sealed offers. Rendered verification used deterministic scripted interactions. The five-stage victory and persistent board passed using reduced fixture targets. Human balance and completion at production targets remain to be verified. Keep targets unchanged while evaluating whether multiplier combinations or recovery incentives dominate. Mobile, controller adaptation, Revelation, full solver simulation and projected words remain deferred. No Git commit was created. M3.3 awaits explicit authorization.


## 2026-11-24 | M3.3 solver, Revelation and strategy comparison

New Standard runs use a cancellable detached placement solver, cached availability and paid Revelation tied to a validated, saved hint. The compact HUD lists owned Boons and the Powers dialog shows each Blessing's core effect and cost. Compaction explains qualifying perpendicular contacts with a concrete four-point example. Score rows attach exact phase-local effect deltas to internal diagnostics. The authorized internal [word-bonus specification](internal/WORD_BONUS.md) records the dictionary audit and rounding policy. Existing saved runs keep their prior policy.

The [solver reference](SOLVER.md) records the finite search-space proof and stop conditions. The [balance report](M3_3_BALANCE.md) records a 144-run paired matrix, 24 focused experimental runs and nine-trial fixture benchmarks. The traced rerun of Normal resource seed 10003 matched the original checkpoint fingerprint. No release targets or weights changed.

### Verification

The existing headless suites ran before editing. Final validation used Godot 4.7.2 with the workspace-local profile and native pointer access for rendered interaction.

| Command using godot_console | Result |
| --- | --- |
| --headless --editor --import --path . | Exit 0, no engine errors. |
| --headless --path . --quit | Exit 0. |
| --headless --path . --script res://tests/run.gd --quit-after 2500 | 93 passed, 0 failed. |
| --headless --path . --script res://tests/spatial_revision.gd --quit-after 2500 | 86 passed, 0 failed. |
| --headless --path . --script res://tests/interaction.gd --quit-after 2500 | 138 passed, 0 failed. |
| --headless --path . --script res://tests/standard_run.gd --quit-after 2500 | 234 passed, 0 failed. |
| --headless --path . --script res://tests/roguelike.gd --quit-after 2500 | 116 passed, 0 failed. |
| --headless --path . --script res://tests/solver.gd --quit-after 2500 | 151 passed, 0 failed. |
| --path . --max-fps 120 --resolution 1280x720 --script res://tests/solver.gd --quit-after 2500 -- --capture | 157 passed, 0 failed. |
| --path . --max-fps 120 --resolution 960x540 --script res://tests/solver.gd --quit-after 2500 | 151 passed, 0 failed. |
| --path . --max-fps 120 --resolution 960x540 --script res://tests/interaction.gd --quit-after 2500 | 144 passed, 0 failed. |
| --headless --path . --script res://tools/simulate_runs.gd -- --probe=0 --budget=30000 --limit=4 | 683 validated moves before budget exhaustion. Exported four candidate breakdowns to the local console log. |
| --headless --path . --export-release "Windows Desktop" builds/m3.3-windows/Lexifold.exe | Exit 0. Verified solver and score configuration were included. |
| Package executable with --quit-after 120 | Boot exit 0. |

Reviewed actual game captures at 1280×720. The initial screenshots exposed a stretched Powers dialog and an off-slice hint that displaced the rack. Confined the dialog to a wrapping scroll container and put the hint in the move-preview panel. The rerun covered native board interactions, orbit during a 210-cube background search, deliberate slice navigation, a certified stall and an incomplete result. Verification was scripted on Windows. Full human play, mobile verification, continuous frame profiling and M3.4 balance integration remain open. No Git commit was made.


## 2026-11-24 | M3.4 run formats, expanded strategy and performance

Standard maintains five six-turn stages and the prior targets. Classic keeps M3.3 rewards and reproduces the prior checkpoint fingerprint. Extended adds three six-turn stages and appends unassisted draw strengths. Its experimental targets are 175/185/195. The new catalog contains eight effects, with level-two upgrades on High Rise, Gravity Well and Crossroads. Expanded offers sample eligible rarity tiers with relative weights 60/30/10. Reward eligibility, controller revision and content-matched restores preserve the effects and levels. Existing Frontier parameters are unchanged.

The [format specification](M3_4_EXTENDED.md), [Boon inventory](internal/BOON_CATALOG.md), [balance report](M3_4_BALANCE.md) and [performance report](M3_4_PERFORMANCE.md) distinguish shipped mechanics, experiment settings and suggested future adjustments. Simulations ran a 216-run paired matrix and 42 focused runs. A controlled 12-pair Frontier comparison kept the future pool identical. Classic replay reproduced the M3.3 Normal resource seed 10003. Extended Easy architect seed 10002 reproduced a production-target victory at 48 turns. The 336-cube rendering fixture revealed hidden-face annotation overhead. The targeted change reduced main-view labels to 876 and retained exposed, ghost-slice, hint and tentative annotations.

### Verification

The existing headless suites passed before editing. Final checks ran on Godot 4.7.2 with a writable local profile and native input for rendered tests.

| Command using godot_console | Result |
| --- | --- |
| --headless --editor --import --path . | Exit 0, no script or engine errors in log. |
| --headless --path . --quit | Exit 0. |
| --headless --path . --script res://tests/run.gd --quit-after 2500 | 93 passed, 0 failed. |
| --headless --path . --script res://tests/spatial_revision.gd --quit-after 2500 | 86 passed, 0 failed. |
| --headless --path . --script res://tests/interaction.gd --quit-after 2500 | 138 passed, 0 failed. |
| --headless --path . --script res://tests/standard_run.gd --quit-after 2500 | 234 passed, 0 failed. |
| --headless --path . --script res://tests/roguelike.gd --quit-after 2500 | 116 passed, 0 failed. |
| --headless --path . --script res://tests/solver.gd --quit-after 2500 | 151 passed, 0 failed. |
| --headless --path . --script res://tests/expansion.gd --quit-after 2500 | 83 passed, 0 failed. |
| --path . --max-fps 120 --resolution 1280x720 --script res://tests/expansion.gd --quit-after 2500 -- --capture | 89 passed, 0 failed. |
| --path . --max-fps 120 --resolution 1280x720 --script res://tests/solver.gd --quit-after 2500 | 151 passed, 0 failed. |
| --path . --max-fps 120 --resolution 960x540 --script res://tests/interaction.gd --quit-after 2500 | 144 passed, 0 failed. |
| --headless --path . --script res://tools/simulate_runs.gd -- --format=extended --bench | Nine trials per fixture. 336-cube run incomplete at 478 ms median. |
| --headless --path . --export-release "Windows Desktop" builds/m3.4-windows/Lexifold.exe | Exit 0. Verified the expansion manifest was included. |
| Packaged executable with --quit-after 120 | Boot exit 0. |

Reviewed actual game captures of the dense board, Stage 6 reward/upgrade modal, and Extended victory. Desktop verification was scripted. The victory and defeat screenshots use a synthetic board and prepared stage totals. Production-target victories were verified in headless simulations. Sustained profiling on lower-spec hardware, human Extended length and difficulty evaluation, mobile device checks, and complete controller adaptation remain open. No Git commit was made. M4 awaits explicit authorization.


## 2026-11-24 | M4.0 closed alpha distribution

Created an unsigned Windows x64 release ZIP for private sharing with a dedicated export feature, player guidance, feedback questionnaire, known limitations, build identity and redistributed engine and dictionary notices. Added inspect-before-save local playtest reports to the main menu, Pause, and run results. The report uses an allowlist and never writes or transmits data until the player explicitly saves locally. Full replay or snapshot attachment is deferred.

- Built on Godot 4.7.2 with the pinned standard template using python tools/build_closed_alpha.py. Exported source identity and kept a separate local source archive. A rebuild using --source succeeded and produced a different binary hash.
- Ran godot_console --headless --path . --script res://tests/<suite>.gd --quit-after 2500 for run, spatial_revision, interaction, standard_run, roguelike, solver, expansion and playtest_report. Results were 93, 86, 138, 234, 116, 151, 83 and 11 passed with zero failures.
- Ran the expansion, solver and playtest_report suites in the Windows renderer at 1280x720. Results were 83, 151 and 11 passed with zero failures.
- Verified package contents, ZIP CRCs, and startup/exit of the extracted release outside the project under a fresh profile, with Godot absent from PATH. Automatic permission-review timeouts prevented the interactive packaged walkthrough. Full gameplay flows were verified in source suites. Other machines, mobile, controller and touch verification remain open.

See [closed alpha release record](CLOSED_ALPHA.md) for exact archive path, size, hashes and rebuild command. No source commit, push or external distribution was made during this task.

### Milestone 4 cross-platform development

- M4.1 added UI actions, independent Practice checkpoints, persisted reduced motion, and suspend/resume gesture and solver cancellation.
- M4.2 added controller construction/rack/HUD focus, rack reordering, proportional camera controls, and an accessible blank picker. The previous L3 rack-focus and X undo bindings are retained.
- M4.3 added native rack and draft touch dragging, shared offset targets, second-finger cancellation, and compact landscape layout behavior.
- M4.4 added Linux, Android and iOS presets. Windows export succeeded; the other export attempts reported missing dependencies. Desktop fixture captures and limitations are recorded in [Cross-platform development](CROSS_PLATFORM.md).
- Before the changes, all 912 existing checks passed. The added platform interaction suite passed 16 headless checks and 20 graphical checks including four captures. Commands and export blockers are listed in the cross-platform guide.

### M5 presentation playtest

- M5.1 introduced the shared graphite and cyan theme and updated construction accents while retaining the established tile silhouette and value typography.
- M5.2 added original cube branding, an independent title fixture, new-run disclosure, validated continue, Settings and Credits.
- M5.3 added persistent audio buses, the attributed music loop, and gameplay cues. Exported builds use synthesized cues pending source WAV provenance.
- M5.4 added optional first Standard run callouts, persistence, skipping and replay.
- M5.5 introduced brief committed tile settling and explicit intersection accents in the existing score sequence. No changes to gameplay scoring or RNG.
- Baseline 928 checks passed. Final headless regression 940 checks passed. The graphical presentation suite captured title, configuration, settings and guided gameplay. The separately versioned alpha.2 ZIP launched from a clean Windows extraction and exited normally. See the presentation guide for open acceptance checks.

### 2026-11-28 | M5.6 distribution feedback

Added configurable two-turn and final-turn urgency, persisted windowed/borderless fullscreen with F11, independent Music and Sound Effects gain/mute, stronger synthesized effects, and original Windows branding. Preserved the prior alpha archive and music loop. Hoarder is an isolated headless fixture with +2 per successful held stage and a provisional +16 cap. Ordinary rewards are unchanged. Transposition is deferred pending versioned bag provenance. Design-only concepts are recorded in TILE_ECONOMY_DESIGN.md.

Baseline 940 checks passed. Revised full headless suite passed 946 checks, including the Hoarder fixture. The graphical presentation suite passed 31 checks and captured Settings and both urgency states. The Windows PE resource inspection confirmed the original icon artwork. A fresh extraction of 0.1.0-alpha.3 launched in fullscreen and exited successfully. Human listening, interactive packaged F11/settings, Explorer/taskbar inspection, and physical controller/touch verification remain open.

Player ZIP: builds/distribution/0.1.0-alpha.3/Lexifold-0.1.0-alpha.3-Windows-x64.zip (41,403,269 bytes).
ZIP SHA-256: F88D7850221D01B182F357697D6AD4CBC21DC56DEB1D2EBC403D9D71A4076C8F.
Base: 1dece04976605e5107fb9702871af08dc8c0f8ee plus a private source snapshot with SHA-256 identity 3e5ccc22ba79cd7d3d0ff9c19559dfa571c3202ccd97acf7fd927a0c53b4d2cb.

### M5.7 alpha.4 Windows playtest

Implemented dedicated configuration and opening keyboard selection, playable-turn clocks and terminal summaries, local PNG export, movable companion urgency, categorized offers, and a checkpoint-backed run XP shop. The adaptive reward curve and catalog are documented in XP_ECONOMY.md and SHOP_CATALOG.md. Catalyst is supported through tagged undrawn recipes; True Wildcards and user-facing Hoarder acquisition are open.

Headless regression passed 974 checks on the first integrated sweep, with five added XP edge checks then passing for a combined 979. Windows graphical fixtures passed 38 presentation and 32 economy checks. The graphical fixtures captured configuration, the companion, intermission, shop, and terminal summary, and saved the sample PNG. Clean extraction of alpha.4 launched and exited using the Windows renderer. A full interactive packaged run, listening review and physical device verification remain open.

Paired solver probe: seeds 10000 and 10001 on Easy, Normal and Hard per format; greedy search, 10,000-node budget, equal paired seeds. XP policy tries extra slots, amplifier, letter and Catalyst packs at each intermission. Standard baseline 5/6 wins, mean 1,077; XP 6/6, mean 1,918. Extended baseline 2/6, mean 1,740; XP 6/6, mean 3,095. XP runs spent 390 in Standard and 495 in Extended, with considerable surplus. This sample suggests snowball risk and does not establish human difficulty or isolate which upgrade caused it. Raw logs are under builds/m57.

Player ZIP: builds/distribution/0.1.0-alpha.4/Lexifold-0.1.0-alpha.4-Windows-x64.zip (41,427,310 bytes).
ZIP SHA-256: 589C968C5D1F59CE761404227274480EDFE53D43A22253556282552909839182.
Git base 1dece04976605e5107fb9702871af08dc8c0f8ee. Private source snapshot identity b902c7b63e26549fe6226750a7e23dd63db157950231e40f533400d7f20e586c. Previous packages preserved. No upload or M6 work.

### M5.8 alpha.5 Windows playtest

Revised shop prices and one shared permanent purchase per intermission, explicit reward lock and next-stage action, and independent Revelation/Amplification escalation. Prior saved runs retain their earlier policy and reward screen. Added Monogram for revised Standard/Extended, NEXI, and independent local Records. The production lexicon and the engine accepted the ERR fixture with two simultaneous two-letter crosses. Exact reported screenshot coordinates were unavailable.

The headless regression suite passed 1,002 checks across 13 suites, including 23 alpha.5 checks. The Windows graphical alpha.5 fixture passed 35 checks with 3–6 cards, card inspection without acquisition, shop, personal best, Records and final-turn NEXI captures. Final clean-extracted Windows binary launched graphically and exited successfully. No full packaged run, manual listening, or physical touch/controller testing was performed.

Paired simulation used seed 10000 on Easy, Normal and Hard in both formats, resource strategy and 10,000-node search budget, with an amplifier/slots/letter pack/Catalyst purchase order. All 12 runs won. Standard mean score fell 1,526 → 1,390 and XP spent rose 390 → 835 per run. Extended mean score fell 2,637 → 2,425 and XP spent rose 495 → 1,255. Extended Amplification use fell from five to four per run. Standard bought two extra offer slots per revised run versus three in the reference. The small combined-policy probe cannot isolate causal effects or establish human difficulty. Logs are in builds/m58.

Windows ZIP: builds/distribution/0.1.0-alpha.5/Lexifold-0.1.0-alpha.5-Windows-x64.zip (41,448,945 bytes).
ZIP SHA-256: 505E3D313889FF6CC228A53D3008ABBC91CF10A403E15DD125D8964029D64CD8.
Git base e2264ec8d2f3f7ef5ad950322cfd42127a2e1e03. Private source snapshot identity 50fd8a6de074835ca198737f7ad492ed7755d6cdbdfcee49e67ecb12557345fd. No public upload, source push, or M6 work.

### M5.9 alpha.6 feature-frozen Windows playtest

Alpha.6 adds anchored onboarding callouts and the lower-left stage countdown, and disables NEXI without deleting its implementation. The reward audit covered 1,200 generated sets across 300 seeds, with deterministic replay and save round-trip throughout. No generator or weighting defect was identified. Diagnostic schema 2 adds generated choices and observed pool/weight metadata. See M5_9_CLOSEOUT.md for repetition rates and outstanding card dispositions.

The final source passes 1,009 headless checks. Graphical source verification passed 56 presentation, 34 XP and 35 alpha.5 fixture checks. Captures cover six countdown states, opening and rotation guidance, intermission/reward and shop screens, Records and a locally rendered share PNG. A clean-extracted pre-layout alpha.6 was driven through New Run on an isolated Windows profile, where direct keyboard entry drafted a valid BAN without clicking the grid. That interaction exposed a tooltip covering the opening entry row. Changed placement to reserve that row and the confirmation score panel, recaptured the graphical fixture and rebuilt. Final extraction launched graphically and exited cleanly. No complete human run or packaged listening pass was performed. Supplied unverified WAVs remain excluded. The headless dense-board fixture reported 0.214 ms preview and 6.939 ms p95 frame interval; these are workstation test timings, not physical device measurements.

Player ZIP: builds/distribution/0.1.0-alpha.6/Lexifold-0.1.0-alpha.6-Windows-x64.zip (41,458,259 bytes).
ZIP SHA-256: EAC1845ED72889D54D2CCA2541692BD3594BE2F019997BC9CEBAC57FD01345AC.
Git base: e2264ec8d2f3f7ef5ad950322cfd42127a2e1e03. Private source snapshot identity: 62c955399bd9f748ecf87f54aa7d75fb4c1ba65bb6066601374ee5c2e496ad4a.
Earlier archives were preserved and the package was not uploaded. M5 human acceptance remains open. M6 not started.


### M5.10 alpha.7 Ascension

Alpha.6 and its private input snapshot were verified and preserved. The pre-change run passed 1,009 checks. Infinite adds generated stages and retirement, exact scoring and XP, 79 new Boons and five individual enchantments, variable rack capacity, committed growth, bounded copy and repeat scoring, deliberate sacrifice and Abbreviation. The package keeps the finite modes and original finite manifests. See [the Ascension verification report](M5_10_ASCENSION.md) for build identity, catalog, comparisons, and remaining acceptance.

Verification ran godot_console --headless --path . --script tests/<suite>.gd for run, spatial_revision, interaction, standard_run, roguelike, solver, expansion, playtest_report, platform_interaction, presentation, hoarder_fixture, xp_economy, alpha5 and ascension. Total 1,136 passed. Headless startup exited successfully. The graphical Ascension fixture and clean-extraction package startup passed. Package generation used python tools/build_closed_alpha.py --ascension. Trello tracks the implemented waves and the remaining advanced mechanics and verification. No source commit or publication was made for this work order.


### M5.10.1 alpha.8 Infinite calibration

The released alpha.7 baseline passed 1,136 headless checks. New Infinite runs now use ascension-v2. Comparative runs covered the original curve plus three progressively steeper profiles on four paired Normal seeds. Nine additional starting builds used two paired seeds and a Stage 50 horizon. The calibrated organic runs reached Stage 13. The strongest controlled start reached Stage 20 at 0.73× target. The report audit identified strong XP feedback and legitimate linear growth. No Boon values or shop rules changed. See [the simulation study](BALANCE_CALIBRATION.md), [exact targets](INFINITE_TARGET_AUDIT.md) and [Boon scaling](BOON_SCALING_AUDIT.md).

Checkpoint compatibility preserves alpha.7 profiles and all finite formats. Report schema 3 adds progression data, phase-level scoring attribution, exact XP, persistent state and multiplier fractions for newly recorded receipts. The report remains local and voluntary. The regression suite passed 1,148 checks across 14 suites, including 19 report and 131 Ascension checks. Commands used godot_console --headless --path . --script tests/<suite>.gd and godot_console --headless --path . --quit. The packaged alpha.8 Windows executable passed clean extraction, graphical startup and clean exit using an isolated writable profile. Human pacing and physical devices remain unverified.

Player ZIP: builds/distribution/0.1.0-alpha.8/Lexifold-0.1.0-alpha.8-Windows-x64.zip (41,500,824 bytes).
ZIP SHA-256: 067ae2165b158cda4e4f3f6cf7e09541718d570e56b95144af849db91e12bda6.
Git base: 37717919ffe76078789edde1d33f0b016f76a37a. Private source tree digest: a07ebd681c2def5ab0ff76f5f28936e128861f26fda8acda3dcf3c80760c411b.
Reproduce with python tools/build_closed_alpha.py --calibration. Alpha.7 was preserved. Gameplay feature freeze reinstated. M6 has not started.

The graphical report suite also passed all 19 checks at 1280 × 720. Two final-source simulations of Normal seed 10002 reproduced a Stage 13 result, 7,360 score and identical checkpoint digest. The editor repeated the existing safe-save and Windows semver resource warnings during export. The executable used the full prerelease version in its bundled metadata and emitted no errors on clean startup.

## 2026-11-30 — M4.A Android private alpha.9

- Read the supplied six-page Android layout reference and used its board-first hierarchy, accessible turn counter and full-screen rewards/Exchange as direction. Retained the source gameplay rules, solver, save format and balance.
- Provisioned a project-local OpenJDK 17 and Android SDK after license authorization. Exported ARM64 and x86_64 alpha.9 APKs with the pinned Godot 4.7.2 debug template, along with a paired Windows export. The first import/export exposed the required ETC2/ASTC texture setting, which is now part of the project. APK identity, ABI, signature and resource checks passed.
- Added phone Board tools, responsive rack and turn status, tablet sidebar, offset touch drop, camera takeover when a second contact interrupts a drag, system Back, and destination-selected JSON/PNG exports. Reward selection and Exchange retain the same offers and target. Wide Revelation scores use shared formatting.
- Ran the project import, final headless regression suite (1,177 checks), `godot_console --headless --path . --script tests/expansion.gd`, `godot_console --path . --resolution 1600x900 --script tests/ascension.gd -- --capture` (142 checks), and clean Windows ZIP extraction/startup. Built with `python -B tools/build_closed_alpha.py --mobile-pair` and `python -B tools/build_android.py --sdk .local/m4a-toolchain/sdk`, then repeated the Android command with `--emulator`.
- Verified Android gameplay, force-stop recovery, reward selection, shop purchase, Stage 100 render and completion, JSON and PNG export on the x86_64 Android 15 AVD. Captured real phone/tablet viewport and intermission screenshots. Physical ARM64, audio and sustained performance checks remain open. [Artifacts, device matrix and measurements](ANDROID_VERIFICATION.md).

## 2026-12-01 — M4.A.1 Android handheld alpha.10

- Recorded the developer’s initial qualitative AYN Thor playtest of alpha.9. Implemented contextual controller focus, standard A/B menu bindings, guarded Y adopt/confirm, deadzone/repeat behavior, direction picker and touch arbitration. Revelation adopts into the shared editable draft. It neither spends Insight again nor scores until confirmation.
- Promoted Burnout from Uncommon to Rare in Infinite catalog v2. Applied a narrow old-hash migration that preserves sealed choices and random streams. [Controlled score, XP and rarity-weight results](BALANCE_BURNOUT.md) document the large early contribution and existing decay.
- Baseline 1,177 checks passed. Final 1,220 checks passed across 16 suites. The new graphical fixture ran 45 checks. Ran Godot headless import/startup and godot_console --headless --path . --script tests/handheld_refinement.gd. The alpha.10 Windows ZIP passed graphical startup and clean exit after extraction outside the source tree.
- Built Windows with python -B tools/build_closed_alpha.py --mobile-pair, then used python -B tools/build_android.py --sdk .local/m4a-toolchain/sdk for ARM64 and repeated with --emulator. Verified the Android signature matches alpha.9 and installed alpha.10 over alpha.9 on the x86_64 AVD. Verified retained saves, Stage 101 resume, background/foreground, the direction hold gesture, and separate Revelation adoption and confirmation. [Full results, artifacts and screenshots](ANDROID_VERIFICATION.md#m4a1-update).
- Preserved alpha.9. Private alpha.10 hardware retest and complete controller playthrough remain open. No platform expansion or release beyond this work order.

## 2026-12-01 — Alpha.11 controller playtest follow-up

Addressed reported focus gaps on the title, in blank assignment, and in Blessings. Back now follows the active dialog or title panel. Board A arms the cell and enters the rack. Rack A places a draft tile, advances the cursor and restores board focus. The left stick moves the board cursor, the D-pad chooses signed writing direction, and the shoulder buttons retain slice selection. Focused rack tiles enlarge within their layout, show a high-contrast outline and respect Reduced Motion. Controls display button glyphs when the controller is active.

The baseline passed 1,220 checks. The final headless suite passed 1,245 checks across 17 suites. Godot import and startup passed. The 1280×720 graphical run of tests/controller_flow.gd passed 26 checks with a rack capture. Used the documented Python mobile pair and Android build commands to produce alpha.11. The Windows ZIP launched from clean extraction. The x86_64 Android emulator upgraded from alpha.10, preserved persisted data, and resumed Stage 101. ARM64 signing matches alpha.10. Further physical handheld verification remains open.
