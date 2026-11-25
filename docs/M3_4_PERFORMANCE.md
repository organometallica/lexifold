# M3.4 late-run performance

The 3,000-node Extended matrix peaked at 134 cubes and a 141,572-byte checkpoint. The small higher-budget upgrade cohort peaked at 159 cubes and 162,000 bytes. These actual boards are sparse. The rendered stress fixture deliberately fills all 336 cells in an 8×7×6 volume, corresponding to the upper bound from seven new cubes over 48 placements. It isolates rendering and navigation costs rather than representing a legally played sculpture.

Windows, Godot 4.7.2 Compatibility, RTX 4090 Laptop GPU, 1280×720 at max 120 FPS. The scripted sample orbited the main view and map over 20 frames with letter finder active. Setup and score preview were timed separately. The preview used an added, isolated legal CAT anchor fixture. These are short workstation observations.

| Measure | Before occluded-label change | After |
| --- | ---: | ---: |
| Dense board setup | 54.4 ms | 26.3 ms |
| Median scripted frame | 15.5 ms | 8.3 ms |
| Scripted p95 frame | 58.9 ms | 30.1 ms |
| Process static peak | 184.2 MB | 119.3 MB |
| Legal preview | 0.217 ms | 0.204 ms |

The main view formerly constructed 6,048 labels for the opaque dense fixture, including faces against other opaque cubes. It now constructs 876, preserving exposed faces, annotations next to hidden/translucent slices, tentative cubes and hint styling. Finder activation plus an orbit update took 3.3 ms after the change. The dense synthetic checkpoint weighed 82,060 bytes without a full action history. Memory metrics are process-wide, and short frame samples do not establish sustained FPS or mobile performance.

Using Any search and 75,000 nodes over nine trials, the 210-cube fixture was incomplete at 473 ms median and 477 ms maximum. The 336-cube fixture was incomplete at 478 ms median and 485 ms maximum. The UI's existing detached worker and cancellation preserve interactive input. The package keeps the same desktop work budget. Longer-running mobile, reduced-hardware and continuous-frame profiles remain open.

Reproduce the search data with:

    godot --headless --path . --script res://tools/simulate_runs.gd -- --format=extended --bench

Reproduce the Windows smoke with:

    godot_console --path . --max-fps 120 --resolution 1280x720 --script res://tests/expansion.gd --quit-after 2500 -- --capture
