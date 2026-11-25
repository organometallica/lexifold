# M3.4 run format and reward specification

| Menu choice | Stages | Turns | Stage targets | Catalog |
| --- | ---: | ---: | --- | --- |
| Standard (default) | 5 | 30 | 40 / 65 / 90 / 125 / 165 | Expanded |
| Extended (experimental) | 8 | 48 | 40 / 65 / 90 / 125 / 165 / 175 / 185 / 195 | Expanded |
| Classic (M3.3 rules) | 5 | 30 | 40 / 65 / 90 / 125 / 165 | Original |

Each stage allows six turns. Easy, Normal and Hard keep their existing terminology and first five stage draw profiles. Extended appends three unassisted stages. No fresh opening rack, reward stream, board reset or Insight reset occurs at Stage 6. Base Insight recovery remains two at each qualified nonfinal boundary, with provision for eligible owned effects. Final qualification yields victory with no final reward or recovery. Earlier saves retain their exact Classic catalog and prior score policy.

Extended target values are new and provisional. A pilot used 185/205/225 and found only one Stage 8 arrival in 72 bounded runs. We dropped the new targets to a gentler +10 per stage above Stage 5, keeping original targets intact. This tests longer builds without making late-stage scoring grow exponentially. The [balance report](M3_4_BALANCE.md) records residual uncertainty. Extended remains an explicit playtest option.

## Offers and upgrades

Classic preserves uniform sampling of original unowned Boons and eligible enchantments. Expanded formats use three ordered preferences: new Boon, upgrade if eligible, and enchantment if eligible. Missing categories fall back to unused choices from the other pools. Each Boon draw first chooses a nonempty eligible tier with relative weights 60 Common, 30 Uncommon and 10 Rare. It then selects uniformly within that tier without replacement. An eligible upgrade is precisely one level above the current owned level. A maxed Boon never re-enters the pool. Enchantments retain uniform selection and require choosing an eligible unenchanted nonblank rack tile.

The rank labels describe specialization and are provisional. Crowns remain informational. Offers, upgrade levels, first-success flags and resource capacity are serialized. Checkpoints are matched to format by rule and stage hashes before resume. No separate save slots or shop were added. See the [internal catalog](internal/BOON_CATALOG.md) for all 19 effects.
