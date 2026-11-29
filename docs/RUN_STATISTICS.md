# Run statistics and share images

The desktop UI accumulates monotonic active time over playable segments. It excludes pause, settings, suspension, rotation, scoring animation and intermissions. A turn's total is stored at placement or pass. Pass time contributes to active time and is excluded from placement averages. Exchange, editing and camera navigation do not reset the turn clock. Pending playable time checkpoints on pause, suspension and normal close. Abrupt termination can lose time since the last checkpoint. Offline time is excluded.

Statistics use committed physical word events. Longest spelling breaks equal-length ties lexicographically and retains physical cube count independently. Older saves without timing show unavailable or partial data. Detailed historical effect breakdowns are incomplete where old receipts lack sources.

Save Share Image renders a branded 1080×1350 PNG from a captured summary. It includes run results, build, difficulty, stages, timing, selected Boon names and spatial counts. It excludes seed and diagnostics. Files are stored locally in user://share_images. Live board rendering and operating-system/social sharing remain future items.

Terminal Standard results created in alpha.5 can appear in [local Records](LOCAL_RECORDS.md).

Infinite records rank by stage reached, stages cleared, then exact score. Retired runs appear separately from defeat. Last-eight crown summaries keep long results compact. Exported PNGs include reached and cleared stage counts and the best placement, with exact-number scientific formatting. See [Infinite mode](INFINITE_MODE.md).

Alpha.8 distinguishes original and calibrated Infinite records. Opt-in report schema 3 includes the active profile, stage contribution totals keyed by effect, applied multiplier fractions recorded in placement events, persistent Boon values, and exact score/XP. It also includes shop and reroll spending, taken levels, and sanitized historical offers. Contributions are local scoring-phase deltas, without back-attributing later amplification. Older journal actions may lack multiplier fractions introduced by the schema. Report export excludes raw words, rack contents, tile targets, and solver candidates.
