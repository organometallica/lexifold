# Lexifold

Lexifold is an offline, three-dimensional word-building roguelike. This development build offers Standard runs and the existing Practice sandbox. Play in an orthographic construction slice and inspect the growing structure in 3D.

## Setup

Use Git and [Godot 4.7.2 stable, standard edition](https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable). The Windows executable used for verification reports `4.7.2.stable.official.ed1daf0bf`. Use the matching standard **4.7.2.stable** export templates for platform builds. The editor, project and headless tests require no plugins, .NET, Python or platform SDKs.

Put the Godot executable on PATH or substitute its full path in the commands below. Use the console companion executable on Windows (for example, `godot_console` on this workstation) to see output and capture native exit codes reliably.

## Import, test and launch

Run these commands from the repository root on Windows, Linux or macOS. Import first on a fresh checkout or after adding global script classes.

```sh
godot --version
godot --headless --editor --import --path .
godot --headless --path . --script res://tests/run.gd
godot --headless --path . --quit
godot --path .
```

The GDScript runner starts without the main scene or a graphical interface. It reports assertion totals and exits with 0 on success or 1 on failure. The following command intentionally fails one check and should exit with 1.

```sh
godot --headless --path . --script res://tests/run.gd -- --self-test-failure
```

Add new test cases to the runner or call separate suite scripts from it. For an editor launch use `godot --editor --path .`.

## Play the desktop prototype

Run the project with Godot or open the Windows x64 executable in **builds/m3.4-windows/Lexifold.exe**. Choose **Start practice**. To reproduce the three-plane sequence, enable **Developer diagnostics**, select **Use CAT / BAT / MAP seed**, then start. Play CAT along +X through the origin, BAT along +Z through A, and MAP along +Y through A. BAT uses two blanks with this seed.

| Action | Controls |
| --- | --- |
| Choose a cell or slice | Click a cell or visible cube. Alt+arrows move the cursor. **[ / ]** step through occupied slices. |
| Place | Type letters directly on the construction board, drag a rack tile, or use click placement and **1-7**. |
| Change direction | After selecting a cell, **arrows** choose the screen-relative entry direction. **Tab** cycles the two axes and their signs. With a multi-tile draft, it reverses the current line. |
| Correct or cancel | Drag or click a draft tile to return it. **Backspace** undoes the latest edit or traversal. **Esc** cancels a draft and otherwise opens Pause. |
| Arrange rack | Drag within the rack to move a tile. **Sort** orders available tiles alphabetically. **Shuffle** or **Ctrl+S** randomizes the available display slots. Draft reservations stay attached to their tile IDs. |
| Find a board letter | Open **Find letter**. Choose a letter, browse matches with the arrows, and use **Go to** to select its slice. |
| Confirm, pass, exchange | **Enter**, **Ctrl+P**, **Ctrl+X** |
| Camera | Drag empty viewport space to orbit, middle-drag to pan, scroll to zoom. Use the illustrated buttons for presets and Fit. **Space** toggles isometric; **Ctrl+V** toggles face-on and angled views; **Ctrl+R** fits the board. |
| Structure map | Drag to orbit, scroll to zoom and use **Fit** to reframe. **Next** highlights the upcoming plane. **Pick** arms a single cube click. |

In Developer diagnostics, choose **ROSE** to reproduce keyboard traversal. Start two cells before S along Y, select the corresponding signed direction and type ROSE. Three rack instances are reserved. The board accepts a physical run with either valid reading. A run with two valid readings scores once.

Run the spatial and interaction checks after import.

```sh
godot --headless --path . --script res://tests/spatial_revision.gd
godot --headless --path . --script res://tests/interaction.gd
godot --headless --path . --script res://tests/standard_run.gd
godot --headless --path . --script res://tests/roguelike.gd
```

## Headless demo

Run after import.

```sh
godot --headless --path . --script res://tools/simulate.gd
```

The scripted seed plays CAT, BAT and MAP across XY, XZ and YZ. Two blanks in BAT score zero, so this run totals 33. The automated suite separately verifies unmodified totals of 5, 10 and 22. The demo also confirms that wrong-axis and overlapping drafts leave the saved state byte-for-byte identical.

## Offline dictionary

The bundled US-English lexicon uses SCOWL 2020.12.07 English and American word categories through size 60. The generator accepts lowercase ASCII words of length two or more, skips the names, uppercase, contractions and abbreviation categories, and filters SCOWL's two offensive lists and common plural forms. It sorts and deduplicates uppercase output. The production list contains 77,058 entries. The manifest pins the source archive SHA-256, output SHA-256 and count. [SCOWL release archive](https://sourceforge.net/projects/wordlist/files/SCOWL/2020.12.07/) · [Bundled redistribution notices](data/licenses/SCOWL.txt)

To regenerate, download the pinned SCOWL ZIP and run this command with Python 3.9 or later. Gameplay and tests use the generated file offline.

```sh
python tools/generate_lexicon.py path/to/scowl-2020.12.07.zip
```

The [roguelike design](docs/ROGUELIKE_DESIGN.md) describes the implemented Standard draw and stage rules and the planned reward mechanics.

## Draw balance

Run the sampled comparison with `godot --headless --path . --script res://tools/simulate_draws.gd`. See the [M3.1 balance report](docs/M3_1_BALANCE.md) for parameters, methodology and results.

## Platform exports

Install the pinned templates via **Editor > Manage Export Templates**. Write generated builds to `builds/`. Mobile package smoke checks are deferred until after M2. M4 covers physical-device compatibility, touch and responsive layouts. Package verification is required before release on each mobile platform. Android requires a configured SDK/JDK and a test device or emulator. iOS requires a macOS/Xcode host, a signing configuration and a device for the planned smoke check. See the [Android export guide](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html) and [iOS export guide](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html).


For the Windows x64 smoke build, create the output directory, export the release and boot it for 120 frames.

```powershell
New-Item -ItemType Directory -Force builds/m3.4-windows | Out-Null
godot_console --headless --path . --export-release "Windows Desktop" builds/m3.4-windows/Lexifold.exe
Start-Process -FilePath builds/m3.4-windows/Lexifold.exe -ArgumentList '--quit-after','120' -WindowStyle Hidden -Wait -PassThru | Select-Object ExitCode
```

See [Game design](docs/GAME_DESIGN.md), [Architecture](docs/ARCHITECTURE.md), [Roadmap](docs/ROADMAP.md) and [Development log](docs/DEVELOPMENT_LOG.md).


Practice ends after 30 turns and leaves the completed board available to inspect. Show All is the default visibility. Select a visible segment to change it, or press F4 and use Left/Right. Visibility is saved separately from the run. During a rack drag, the footprint and coordinate caption show where the tile will land. July is excluded by the pinned dictionary's uppercase category filter.

## Roguelike design review

Choose Easy, Normal or Hard and optionally enter a signed integer seed. Start Standard run begins a fresh five-stage attempt. Each stage has six turns. The Stage score resets on successful advancement and Run Score accumulates. Standard autosaves committed actions and resumes from its last valid checkpoint. Practice remains target-free. For a deterministic Standard smoke test on Normal, seed 68 opens with the letters for CAT. Place CAT along +X through the origin and pass the five remaining turns to inspect a stage shortfall and defeat.

The [roguelike systems design](docs/ROGUELIKE_DESIGN.md) and [staged roadmap](docs/ROADMAP.md) describe later Insight, effects and solver work. Use F4 to focus the visibility selector, then use arrows to choose among its three persistent display options.


## Standard powers and stage results

New Standard runs use Insight, Boons, Blessings and enchantments. Open **Powers** to see active Boons and the price and availability of each Blessing. Choose and confirm targets to spend Insight. A stage-result modal appears after the last turn. Acknowledge it, then select one sealed reward to proceed on a successful nonfinal stage. Bronze, Silver and Gold crowns mark 100%, 120% and 150% of the target. Existing M3.1 checkpoints resume and replay with their original rules. Practice uses its established rules.


## Hints and owned Boons

Owned Boons stay visible under the HUD. Select a chip to inspect the effect. Blessing buttons in **Powers** include a description and effective cost. **Reveal** will search for an ordinary legal draft and spend Insight only when it delivers one. An incomplete search leaves the run playable.

Run the solver fixture suite with `godot --headless --path . --script res://tests/solver.gd`. For development benchmarks and simulations see [Solver](docs/SOLVER.md) and [M3.3 balance](docs/M3_3_BALANCE.md).


## Run formats

The format selector defaults to **Standard · 5 stages** with the expanded catalog. Choose **Extended** for the experimental eight-stage run, or **Classic** to reproduce the M3.3 pool. Easy, Normal and Hard are available in each format. Resume keeps the format in which the run began. See the [format specification](docs/M3_4_EXTENDED.md) and [balance report](docs/M3_4_BALANCE.md). For stress-fixture measurements, see [late-run performance](docs/M3_4_PERFORMANCE.md).


The [closed alpha release record](docs/CLOSED_ALPHA.md) identifies the portable Windows archive and private source checkpoint. The closed-alpha preset hides developer controls and bundles player guidance and third-party notices.

See [Cross-platform development](docs/CROSS_PLATFORM.md) for controller mappings, touch gestures, Practice resume, export commands, and current device verification.

See [Presentation playtest](docs/PRESENTATION.md) for build and capture instructions, [audio credits](docs/AUDIO_ASSETS.md), and [guided first-run behavior](docs/ONBOARDING.md).

See the [alpha.3 feedback revision](docs/M5_6_FEEDBACK.md) for display controls and local build instructions.

Build alpha.4 with python tools/build_closed_alpha.py --xp. See the [XP economy](docs/XP_ECONOMY.md) and [shop catalog](docs/SHOP_CATALOG.md).

Build Windows alpha.5 with python tools/build_closed_alpha.py --records. See the [feedback revision](docs/M5_8_REBALANCE.md) and [Records](docs/LOCAL_RECORDS.md).

Build the feature-frozen alpha.6 with python tools/build_closed_alpha.py --freeze. See [M5.9 closeout](docs/M5_9_CLOSEOUT.md).

## Ascension playtest

Infinite is the default New Run format. Classic, Standard and Extended retain their earlier content and checkpoints. See [Infinite mode](docs/INFINITE_MODE.md), [the reward catalog](docs/BOON_CATALOG.md) and [the balance probe](docs/BALANCE_ASCENSION.md). Run godot_console --headless --path . --script tests/ascension.gd for the Ascension checks. Build alpha.7 locally with python tools/build_closed_alpha.py --ascension.

### Infinite calibration

New Infinite runs use the alpha.8 curve, with higher requirements from Stage 5. Existing Infinite saves continue on their original curve. See [target progression](docs/INFINITE_TARGET_AUDIT.md), [Boon scaling](docs/BOON_SCALING_AUDIT.md), and [calibration results](docs/BALANCE_CALIBRATION.md). Build the local alpha.8 package with python tools/build_closed_alpha.py --calibration.

## Android private playtest

Alpha.9 introduces a landscape Android layout with touch placement, a phone Board tools drawer, tablet sidebar and Android file-picker exports. See [Android build setup](docs/ANDROID_BUILD.md), [controls](docs/ANDROID_INPUT.md) and [verification, screenshots and artifacts](docs/ANDROID_VERIFICATION.md). Run the specific regression fixture with `godot --headless --path . --script tests/android_port.gd`. The Windows comparison package and Android packages use the same private source checkpoint. Physical phone and tablet validation remains open.

The local alpha.10 handheld update includes the [controller map and direction gesture](docs/ANDROID_INPUT.md#alpha10-handheld-controls), primary Revelation adoption, and [Burnout’s rarity correction](docs/BALANCE_BURNOUT.md). Verify the focused changes with godot --headless --path . --script tests/handheld_refinement.gd.

Alpha.11 updates [controller navigation and placement](docs/ANDROID_INPUT.md#alpha11-controller-follow-up), including the title, Blessings and blank assignment. Run the focused fixture with godot --headless --path . --script tests/controller_flow.gd.
