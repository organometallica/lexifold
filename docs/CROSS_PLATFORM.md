# Milestone 4 cross-platform development

This development build uses Godot 4.7.2 stable and Compatibility rendering. It is separate from the closed alpha. Gameplay rules and the checkpoint format are unchanged.

## M4.1 — Shared actions and recovery

The screen translates device input into the same gameplay actions and draft operations. The evaluator and run controller remain authoritative. Camera and draft operations never award score or consume game RNG. When the application loses focus or backgrounds, the screen cancels pointer gestures and pending solver work, and synchronizes any animated score to committed state. Resuming refreshes the active screen. Committed transactions save at the existing checkpoint boundary, independent of animations and termination.

Normal Practice started from the menu has its own user:// checkpoint and Resume Practice entry. Developer fixtures are ephemeral. Standard checkpoints still preserve the bag, both RNG streams, inventory, pending Blessings and stage or reward transitions. The existing codec and temporary-file/backup recovery apply to both modes. Uncommitted placements and presentation settings are separate from the saved run. Reduced motion is stored in the local settings file.

## M4.2 — Controller

| Input | Action |
| --- | --- |
| D-pad or left stick on the board | Move the placement cursor |
| Left stick click | Toggle between rack and board |
| D-pad left/right in the rack | Navigate tiles |
| D-pad up/down in the rack | Move the highlighted tile one slot |
| A | Select rack tile, select/place on board, or activate focused UI control |
| B | Deselect tile, remove draft tile under cursor, clear draft, or return from HUD focus |
| X / Y | Undo / confirm from construction |
| LB / RB | Previous / next occupied slice |
| Right stick | Orbit; hold right stick click to pan |
| LT / RT | Zoom |
| View / Back | Toggle HUD focus. Use D-pad and A to navigate buttons, including Axis, camera presets, finder, powers, and hint controls |
| Menu | Pause |

The structure map can receive focus and then use the same analog camera controls independently. A letter picker supports blank assignment without text input. Mouse and keyboard retain the usual direct entry, placement and navigation controls. The controller path was exercised with injected events. Full runs on controller hardware remain open.

## M4.3 — Touch and adaptive layout

Tap selects rack tiles and construction cells; tap a visible committed cube to select its slice under the same draft protection as desktop. Drag a rack or provisional tile to use native tile movement. The board target and footprint share the same offset above the finger. Rack rearrangement shows insertion feedback. A second finger cancels tile placement. Drag the board to orbit; use two fingers to pan and pinch in the same gesture. The structure map has its own camera. Touch uses the usual UI buttons for powers, rewards, filters and confirmation. Assign blanks through the letter picker. Physical-keyboard typing remains available; ordinary touch placement needs no virtual keyboard.

The desktop arrangement stays in place at roomier sizes. The canvas expands to the available aspect ratio. Compact mode shortens the sidebar, starts with detailed preview and map collapsed, and hides the supplementary cursor caption. Rack actions can wrap and camera buttons have 44-unit targets. The gameplay container uses the mobile safe area when the platform reports it. Landscape remains the supported design direction. Further physical checks are needed for thumb reach, on-device scaling, cutouts, system interruptions, and readability.

## M4.4 — Exports

With Godot 4.7.2 and matching templates installed, create the output directories and run from the project root:

```powershell
godot --headless --editor --import --path .
godot --headless --path . --export-release "Windows Desktop" builds/m4/windows/Lexifold.exe
godot --headless --path . --export-release "Linux Desktop" builds/m4/linux/Lexifold.x86_64
godot --headless --path . --export-debug "Android Development" builds/m4/android/Lexifold.apk
```

- Linux requires the matching x86_64 debug/release templates. Copy the executable to a Linux or Steam Deck environment, grant execute permission and launch it there. Native Linux and Windows under Proton need separate results.
- Android requires matching Godot Android templates, an OpenJDK 17 installation and Godot-compatible Android SDK tools. Configure Java and Android SDK paths in Godot. Install the development APK with adb and record device, graphics backend and Android version. Configure release signing only when producing a release package.
- For iOS/iPadOS, use the same source revision on a Mac with Godot 4.7.2, matching iOS templates, Xcode and an Apple development team. Fill in the team and provisioning settings locally, export an Xcode project using iOS Development, then build and sign in Xcode for physical device testing. Keep credentials outside source control.

| Environment | OS / hardware | Resolution / input | Export, install and launch | Gameplay and recovery |
| --- | --- | --- | --- | --- |
| Windows workstation | Windows build 26200, RTX 4090 Laptop GPU | Graphical fixture requests 1280×720, 1280×800, 1024×768, 896×414; synthetic input | 0.1.0-dev x86_64 export, headless startup, and graphical startup passed; portable executable | Regression suite and graphical layout fixture; physical controller and full packaged run pending |
| Linux / Steam Deck | Unavailable | Handheld-sized Windows simulation only | Export blocked by missing Linux templates | Native startup, full controller run, resume, and performance pending |
| Android | Android 15 AOSP x86_64 AVD | Android phone- and tablet-sized landscape viewports | Alpha.9 x86_64 installed and launched. ARM64 signed and verified offline. | Opening, recovery, rewards/Exchange, late-stage and file export smoke passed in emulator. Physical ARM64 pending. See [M4.A results](ANDROID_VERIFICATION.md). |
| iOS / iPadOS | Windows host; Mac and devices unavailable | Tablet-sized Windows simulation only | Export blocked by missing iOS templates; signing and device deployment pending | Install, touch run, safe area, background/resume, and performance pending |

### Measurements and reproducible fixtures

```powershell
godot --headless --path . --script tests/platform_interaction.gd
godot --path . --script tests/platform_interaction.gd -- --capture
godot --headless --path . --script tests/expansion.gd
```

The expansion stress fixture reported a 6.899 ms median frame interval and 6.912 ms p95, 26.446 ms initial UI setup, 3.550 ms orbit/finder operation, 0.463 ms move preview, 108.6 MB process peak and an 82,060-byte save. These headless workstation timings do not measure GPU frame rate, physical input latency, or mobile performance. Solver timing and large-board overlay behavior have existing dedicated regression suites. Cold startup, minimap-only overhead, and physical-device frame pacing still need measurement.

No platform release readiness is inferred from synthetic input or desktop captures. Full controller-only and touch-only Standard runs, including rewards, Blessings and end screens, still require manual verification. The closed alpha remains a separate distribution.

## Handheld follow-up

Alpha.10 uses the same gamepad routing for Android integrated and external controllers, Windows and Steam Deck-compatible mappings. The prior alpha.9 saw an initial developer-reported AYN Thor playtest. Physical confirmation of the updated controls remains open. See [the current controller mapping](ANDROID_INPUT.md#alpha10-handheld-controls) and [M4.A.1 verification](ANDROID_VERIFICATION.md#m4a1-update).
