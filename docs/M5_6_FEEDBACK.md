# Distribution build 2 feedback revision

Alpha.2 feedback prioritized louder, clearer effects, visible late-stage pressure, fullscreen, independent audio controls, and original Windows branding. Alpha.3 preserves the soundtrack and scoring rules.

- Below target with two turns left, show Stage at Risk and points needed. One turn shows Final Turn. A valid draft can say it reaches target while the warning remains active until confirmation. Practice and terminal phases do not show urgency. Reduced motion fixes the warning outline and typography in place. Thresholds and animation timing are in data/stage_urgency.tres.
- Settings and F11 switch between windowed and borderless fullscreen on desktop. The windowed rectangle is remembered and clamped to the current work area on exit. Exclusive fullscreen is omitted.
- Master, Music and Sound Effects save separate levels. Independent Music and Sound Effects mutes retain their selected gains. Sound Effects drives both UI and gameplay buses. Current defaults are 80%, 45% and 82%.
- Export uses the original editable cube mark in assets/branding. The generated PNG is the Godot window icon. The Windows ICO contains 16, 24, 32, 48, 64, 128 and 256 pixel images. Regenerate with godot --headless --path . --script tools/build_app_icon.gd.
- Experimental rules and deferrals are in [Tile economy](TILE_ECONOMY_DESIGN.md). No ordinary reward changes.

Build with the pinned Godot and templates using python tools/build_closed_alpha.py --feedback. The script preserves earlier versions and produces separate player and private source ZIPs under builds/distribution/0.1.0-alpha.3. Share only the player ZIP when authorized.
