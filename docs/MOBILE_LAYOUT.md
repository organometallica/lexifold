# Android landscape layout

The Android presentation takes cues from the supplied Android layout reference. It keeps turns remaining legible beside the board and leaves the main construction area available during ordinary play. It keeps the established Lexifold palette, tile faces, navigation and score presentation.

- **Phone** below a 600 dp short edge. The rack and confirmation area share the bottom row. A concise validity or projected-score line stays visible. Board tools holds the map, letter finder and detailed move preview. Powers opens Blessings and acquired Boons.
- **Tablet** from a 600 dp short edge. The map and move preview return to the sidebar. The board and rack retain the desktop spatial layout with touch affordances.
- **Intermission** uses horizontally scrollable reward cards and a separate, vertically scrollable Exchange view. A check mark and detail panel identify the selected reward. Confirmation and targeting remain explicit. The implementation uses standard Godot controls and existing artwork rather than cloning illustration, spacing or exact proportions from the reference.

Profiles recompute on resize. Android safe display margins convert from physical pixels to viewport coordinates. Responsive controls preserve associated run state during changes. Reduced motion, contrast, tile values and UI scale use the shared settings. Portrait-native play, physical cutout fit, readability at system scaling extremes and reach on small hardware require further device testing.

[Actual Android emulator screenshots](ANDROID_VERIFICATION.md) show the phone, tablet, reward and Exchange states.

Alpha.10 places Adopt Word in the same dock position as Confirm word while a paid Revelation preview is displayed. The direction wheel overlays the selected cell within the construction safe area. Arrow choices show both the screen direction and the signed axis. The direction indicator stays above the board geometry.
