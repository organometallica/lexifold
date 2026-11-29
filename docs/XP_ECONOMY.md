# Run-local XP

Freshly configured roguelike runs enable the alpha.4 economy. Earlier checkpoints resume their original reward policy. New economy checkpoints use schema 3. Schemas 1 and 2 are still accepted. Alpha.3 cannot read economy checkpoints.

A successful stage awards floor(100 × (confirmed score − target) / target) XP. A miss or exact target earns zero. Gold does not cap XP. Final stage awards are recorded without opening another intermission. Spending never subtracts score or Insight.

Stage results precede The Exchange and a single reward choice. A purchase checks revision, affordability, stock and eligibility before publishing a checkpoint. Reopening the shop leaves stock and offers intact. Stage stock uses a stage-indexed RNG derived from the run seed. Rerolls advance reward RNG without advancing tile draws.

Each baseline offer attempts a placement Boon, rack-economy Boon and eligible individual enchantment. Reserve Rack and Steward are the rack category. Every other existing Boon is placement/strategy, including Insight effects that support placement Blessings. The individual category is Gilded, Catalyst, Growth, Volatile and Resonant. Exclusions and upgrade limits apply. If an eligible category is exhausted, use an unused placement or rack candidate. Additional slots alternate placement and rack without replacing existing offers. Duplicate IDs are excluded.

Common/uncommon/rare weights are 60/30/10 at 100%, 50/35/15 at 120%, 35/40/25 at 150%, and 20/45/35 at 200% and above. Interpolate across whole percentage points and normalize within eligible Boon categories. Individual enchantments retain uniform selection. Rerolls use the same stage result.

The [M5.8 revision](M5_8_REBALANCE.md) defines versioned alpha.5 prices and the permanent-upgrade allowance.

Infinite uses the same surplus formula with exact wide scores and balances. Its economy effects have separate committed receipts and preserve the original overperformance-only rarity input. See [effect resolution](EFFECT_ARCHITECTURE.md).
