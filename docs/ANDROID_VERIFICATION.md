# Android alpha.9 verification

## Artifact identity

| Item | Value |
| --- | --- |
| ARM64 APK | `builds/distribution/0.1.0-alpha.9/android/Lexifold_0.1.0-alpha.9_Android_arm64.apk` |
| APK size | 30,595,519 bytes |
| APK SHA-256 | `ffe113679e0016dbf7c9fa70ae7823b4fdb2f28b5fbddcb682c31bc4b7b028e2` |
| Windows comparison ZIP | `builds/distribution/0.1.0-alpha.9/Lexifold-0.1.0-alpha.9-Windows-x64.zip` |
| Windows size and SHA-256 | 41,518,157 bytes. `659140d93c151907c0253d5184425915d4a97c489fd5f9f1d3053c45e7b5ca19` |
| Base Git revision | `a569b41d5fc73e4e3d8cb8e35c0b771160e93bc1` |
| Shared source checkpoint SHA-256 | `3b5d47d2a7374589d5214f4b8174e0a446c121b84ab8e95e45a3e486ddb19176` |
| APK metadata | `org.organometallica.lexifold`, version `0.1.0-alpha.9` / code 9, API 24 min and 36 target, debug-signed arm64-v8a |

Git identifies the base. The private checkpoint captures the actual source used, including M4.A changes. Godot import, resource presence, ABI and signature verification passed for both APKs. The ARM64 APK still needs an ARM64 runtime.

## Verification matrix

| Target | Environment and build | Verified | Pending |
| --- | --- | --- | --- |
| Android emulator phone | Android 15 API 35 AOSP x86_64, 2400×1080 landscape, NVIDIA-backed Compatibility, alpha.9 x86_64 | Installed and launched. Seed 68 Infinite opened, selected and dragged tiles, previewed CAT, confirmed 5 points, recovered the board, rack and XZ after Home and force-stop. Back paused and returned from Exchange. Real Android file picker saved report JSON and result PNG. Six-card reward fixture supported selection, a 25 XP purchase and reward lock-in. Completed synthetic Stage 100, locked in a reward, advanced to Stage 101, and orbited the preserved board. | Physical gestures, audio listening, complete uninterrupted run, more densities and Android versions. |
| Android emulator tablet | Same AVD, 1600×1200 landscape at 160 dpi | Resized active game, kept persistent minimap, rack, HUD and preview accessible. Captured the same restored CAT board. | Dedicated tablet installation and full interaction pass. |
| Windows | Windows development host, NVIDIA RTX 4090 Laptop GPU, alpha.9 x64 | Shared headless suite, graphical large-board fixture, packaged ZIP extraction and graphical startup. The package exited cleanly. | Independent machine and full packaged interaction playthrough. |
| ARM64 phone and tablet | Unavailable | Export, embedded resources, offline permissions and signature checked. | Installation, update, gestures, cutouts, audio, standby, performance and retention checks. |
| iOS and iPadOS | macOS, Xcode, signing and devices unavailable | Separate unchanged backlog. | All packaging and platform verification. |

The private APK is available for a first controlled ARM64 smoke test. Full private-playtest acceptance and production release remain open. The emulator APK is a separate runtime artifact from the ARM64 APK and uses the same source checkpoint.

## Screenshots

Android runtime captures, with a synthetic intermission fixture for the rewards and Exchange.

- [Phone with CAT preview](screenshots/android/phone-placement.png)
- [Tablet gameplay and minimap](screenshots/android/tablet.png)
- [Six rewards and selected enchantment](screenshots/android/rewards.png)
- [Exchange](screenshots/android/exchange.png)
- [Synthetic Stage 100](screenshots/android/stage-100.png)

## Tests and performance

The pre-change regression suite passed 1,148 checks. The final suite passed 1,177 checks in 15 suites, including 29 Android port checks. The graphical Ascension fixture passed 142 checks, including its extra rendering checks. Windows replay matched the emulator’s seed-68 CAT checkpoint across 13 deterministic fields, including board, rack, bag, draw and reward RNG, plane, score history, and content hashes. The deterministic fixtures cover phone/tablet arrangement, safe margins, tile ownership, draft cancellation, lifecycle, three to six reward cards, target retention and document errors. Android's file picker saved a 2,394-byte schema 3 report and a 73,393-byte 1080×1350 image. Both were retrieved from Downloads and checked. The emulator created a local record file on retirement and it remained present after restarting.

Emulator cold activity start was 483–600 ms in this sample. PSS (proportional set size) was 245,290 KiB after the opening placement. One-shot PSS on synthetic Stages 20 and 50 was 275,119 and 314,841 KiB, respectively. Stage 100 reached 409,911 KiB after verifying the loaded board. Synthetic CAT grids for these snapshots held 216, 729, and 1,728 cubes and saved as 56,684, 175,708, and 407,536 bytes, respectively. Some scripted taps needed repeating on the dense emulator board. Physical interaction timing remains open. The dense geometry stresses rendering and persistence and does not represent board growth from legal play. Stage 100 displayed a run score of about 6.33 × 10³².

On Windows, the 336-cube headless fixture recorded 0.230 ms for preview, 6.893 ms median and 6.928 ms p95 frame intervals and an 82,060-byte save. The separate 730-cube Stage 50 graphical fixture recorded 51.543 ms for initial UI, 1.365 ms for preview, 15.996 ms median and 16.657 ms p95 frame intervals while orbiting both cameras, and a 176,444-byte save. These single-host measurements do not establish phone frame pacing, input latency, thermal behavior, or battery performance. Android frame pacing and solver cost under sustained play still need instrumentation on hardware.

## Physical playtest checklist

- Install and update the ARM64 APK through normal Android prompts. Record Android version, device, resolution, build ID and available storage.
- Play on a phone and tablet. Check cutouts, text and target sizes, screen scaling, reward scrolling, Exchange purchase and large Boon collections.
- Place using tap and drag in all planes. Move and return a draft tile, reorder the rack, and switch to pinch or pan mid-drag. Check that Confirm stays visible and the footprint agrees with the drop.
- Verify a full touch-only run including Revelation, Blessings, a reward target, the next stage and the run summary. Confirm reduced motion and tile values.
- Background during a draft and immediately after a confirmed placement. Force-stop during a pending reward, then resume. Compare board, score, XP, offers, rack and saved records.
- Toggle music and sound effects separately. Listen across Home, focus loss, and resume. Test local JSON and PNG export, cancellation and retrieval.
- Inspect Stage 20, 50 and 100 boards with map open and closed. Report frame pacing, responsiveness, memory pressure and heat. Keep the report local unless you choose to share it.

## M4.A.1 update

The developer reported an initial physical alpha.9 playtest on an AYN Thor. General gameplay worked as expected and felt smooth. Controller usability, direction selection, Revelation visibility, and early Burnout strength prompted this follow-up. This was qualitative feedback. No frame timings or other physical performance measurements were provided.

| Environment | Alpha.10 result |
| --- | --- |
| Android 15 x86_64 emulator | Installed build code 10 over alpha.9 with adb install -r. Run save, records and settings were byte-identical immediately after updating. Continued to the saved 1,728-cube Stage 101 board and used Home/foreground, camera presets and slice/cell navigation. Opened the wheel with a stationary touch from the running APK and selected −Y. A seed-68 paid hint fixture showed Adopt Word with Board tools closed, then Confirm word with an editable draft. The separate confirmation scored CAT once for five points and left Insight unchanged. |
| Windows | Extracted and launched the packaged comparison ZIP outside the repository using a writable profile. The Compatibility renderer initialized and startup/exit were clean. A graphical desktop handheld fixture passed 45 checks, including two screenshot checks. |
| Physical ARM64 | APK signing certificate matches alpha.9. The updated APK needs AYN Thor and additional physical-device testing. No physical alpha.10 test was performed here. |

The full headless suite passed 1,220 checks across 16 suites. The focused fixture covers touch hold timing and cancellation, camera/drag exclusion, cursor repeat and deadzone, input switching, controller disconnect state, dialog isolation, separate adoption and confirmation, and controller activation of a reward and an Exchange purchase. Controller events were injected through Godot. Physical controller-only New Run through retirement and external reconnect remain the next checks.

- [Android direction wheel](screenshots/android/alpha10-direction-wheel.png)
- [Android Revelation preview with Adopt Word](screenshots/android/alpha10-revelation.png)
- [Android adopted draft with Confirm word](screenshots/android/alpha10-adopted-draft.png)

| Artifact | Identity |
| --- | --- |
| ARM64 APK | builds/distribution/0.1.0-alpha.10/android/Lexifold_0.1.0-alpha.10_Android_arm64.apk, 30,603,711 bytes |
| ARM64 SHA-256 | 26d3a669b06bc4a80385e9c8ecadcfe756bf8236ab29066427737eed806429db |
| Windows ZIP | builds/distribution/0.1.0-alpha.10/Lexifold-0.1.0-alpha.10-Windows-x64.zip, 41,528,711 bytes |
| Windows SHA-256 | d2a08cf45e65f04c5dd232191ec5a81d18eef99180d01a761935db467a404c0c |
| Git base and shared source digest | a5b511e89ea858a0962212ad1ff9928da2838c87 and 58e9c3751e481365e94f1d78cc51324d7939ee02595343168b21d83ac33e1bc5 |
| Platform metadata | org.organometallica.lexifold, version 0.1.0-alpha.10, code 10, min API 24, target API 36, same private debug signer as alpha.9 |

The local packages are separate from the alpha.9 public release. For handheld retesting, update a previous same-signature installation, resume a saved run, then try controller-only New Run, placement, reward selection, shopping, and retirement. Use an integrated and a removable controller where available. Repeat on Windows and Steam Deck where available. Check short taps, holds, drag, multi-touch, then switching devices mid-draft. Verify both activation buttons with separate press/release cycles.

## Alpha.11 controller follow-up

| Environment | Verified |
| --- | --- |
| Godot headless and Windows graphical fixture | 1,245 headless checks passed in 17 suites. The graphical controller fixture passed 26 checks, including a capture of rack focus. The fixture injects controller events to verify title navigation and Back, blank OK and Cancel, Blessings movement, draft placement, and the disappearance of controller glyphs after switching input. |
| Android 15 x86_64 emulator | Alpha.11 (code 11) installed over alpha.10. The save, records and settings were byte-identical after update. The title loaded and Continue Run restored Stage 101. |
| Packaged Windows | The paired ZIP passed integrity, clean extraction, graphical startup and exit. |
| Physical AYN Thor | The alpha.10 feedback guided the changes. Alpha.11 still needs physical controller verification. |

The ARM64 file is builds/distribution/0.1.0-alpha.11/android/Lexifold_0.1.0-alpha.11_Android_arm64.apk (30,615,999 bytes, SHA-256 99e95b70233a416b8d27a587fbf54de8566eba5c4f600c8cabf6418dde8508dc). The certificate matches alpha.10. The Windows file is builds/distribution/0.1.0-alpha.11/Lexifold-0.1.0-alpha.11-Windows-x64.zip (41,537,295 bytes, SHA-256 dcaa851b3a7841913654e83bba06104958cfab69e6ff810a5474c39866a3eda9). Both use a private source checkpoint with digest 7bdcf0a2d1b228549bebbb1dc1cf4596c1655df0631800bbc137aeece5dd2f42 built from Git base bdd793ad165286dc4af8897c62806110eee300bd.
