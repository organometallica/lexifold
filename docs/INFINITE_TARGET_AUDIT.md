# Infinite progression curve audit

Targets are exact integers. Each generated stage applies an integer percentage to the prior target and rounds up. Percentages shown below are the actual consecutive increases after ceiling rounding. Both curves use six turns per stage.

The previous release uses the Extended targets through Stage 8. Calibration preserves Stages 1–4 exactly and first increases the requirement at Stage 5. The three revised profiles share Stages 1–4. The profile for a newly initialized Infinite run is fixed independently of the player's build, score, and recent results. Alpha.7 Infinite checkpoints remain pinned to their original stage manifest. Finite formats keep their original manifests.

| Ruleset | Stages 5–8 | Easy multipliers | Normal multipliers | Hard multipliers |
| --- | --- | --- | --- | --- |
| ascension-v1 | 165, 175, 185, 195 | 130% / 150% / 180% | 135% / 165% / 200% | 140% / 180% / 220% |
| ascension-v2 | 170, 190, 220, 260 | 135% / 160% / 190% | 140% / 175% / 215% | 145% / 190% / 235% |
| ascension-steep | 180, 210, 250, 305 | 140% / 170% / 200% | 150% / 190% / 230% | 155% / 205% / 250% |
| ascension-extreme | 190, 230, 280, 350 | 145% / 180% / 215% | 160% / 205% / 250% | 165% / 220% / 275% |

Multipliers apply to Stages 9–15, 16–25, and 26 onward. Only ascension-v2 is offered for new Infinite runs. Use the simulation tool's curve argument for other profiles.

## Exact targets through Stage 50

| Stage | Alpha.7 Easy | Alpha.7 Normal | Alpha.7 Hard | Alpha.8 Easy | Alpha.8 Normal | Alpha.8 Hard |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 40 (—) | 40 (—) | 40 (—) | 40 (—) | 40 (—) | 40 (—) |
| 2 | 65 (+62.5%) | 65 (+62.5%) | 65 (+62.5%) | 65 (+62.5%) | 65 (+62.5%) | 65 (+62.5%) |
| 3 | 90 (+38.5%) | 90 (+38.5%) | 90 (+38.5%) | 90 (+38.5%) | 90 (+38.5%) | 90 (+38.5%) |
| 4 | 125 (+38.9%) | 125 (+38.9%) | 125 (+38.9%) | 125 (+38.9%) | 125 (+38.9%) | 125 (+38.9%) |
| 5 | 165 (+32.0%) | 165 (+32.0%) | 165 (+32.0%) | 170 (+36.0%) | 170 (+36.0%) | 170 (+36.0%) |
| 6 | 175 (+6.1%) | 175 (+6.1%) | 175 (+6.1%) | 190 (+11.8%) | 190 (+11.8%) | 190 (+11.8%) |
| 7 | 185 (+5.7%) | 185 (+5.7%) | 185 (+5.7%) | 220 (+15.8%) | 220 (+15.8%) | 220 (+15.8%) |
| 8 | 195 (+5.4%) | 195 (+5.4%) | 195 (+5.4%) | 260 (+18.2%) | 260 (+18.2%) | 260 (+18.2%) |
| 9 | 254 (+30.3%) | 264 (+35.4%) | 273 (+40.0%) | 351 (+35.0%) | 364 (+40.0%) | 377 (+45.0%) |
| 10 | 331 (+30.3%) | 357 (+35.2%) | 383 (+40.3%) | 474 (+35.0%) | 510 (+40.1%) | 547 (+45.1%) |
| 11 | 431 (+30.2%) | 482 (+35.0%) | 537 (+40.2%) | 640 (+35.0%) | 714 (+40.0%) | 794 (+45.2%) |
| 12 | 561 (+30.2%) | 651 (+35.1%) | 752 (+40.0%) | 864 (+35.0%) | 1,000 (+40.1%) | 1,152 (+45.1%) |
| 13 | 730 (+30.1%) | 879 (+35.0%) | 1,053 (+40.0%) | 1,167 (+35.1%) | 1,400 (+40.0%) | 1,671 (+45.1%) |
| 14 | 949 (+30.0%) | 1,187 (+35.0%) | 1,475 (+40.1%) | 1,576 (+35.0%) | 1,960 (+40.0%) | 2,423 (+45.0%) |
| 15 | 1,234 (+30.0%) | 1,603 (+35.0%) | 2,065 (+40.0%) | 2,128 (+35.0%) | 2,744 (+40.0%) | 3,514 (+45.0%) |
| 16 | 1,851 (+50.0%) | 2,645 (+65.0%) | 3,717 (+80.0%) | 3,405 (+60.0%) | 4,802 (+75.0%) | 6,677 (+90.0%) |
| 17 | 2,777 (+50.0%) | 4,365 (+65.0%) | 6,691 (+80.0%) | 5,448 (+60.0%) | 8,404 (+75.0%) | 12,687 (+90.0%) |
| 18 | 4,166 (+50.0%) | 7,203 (+65.0%) | 12,044 (+80.0%) | 8,717 (+60.0%) | 14,707 (+75.0%) | 24,106 (+90.0%) |
| 19 | 6,249 (+50.0%) | 11,885 (+65.0%) | 21,680 (+80.0%) | 13,948 (+60.0%) | 25,738 (+75.0%) | 45,802 (+90.0%) |
| 20 | 9,374 (+50.0%) | 19,611 (+65.0%) | 39,024 (+80.0%) | 22,317 (+60.0%) | 45,042 (+75.0%) | 87,024 (+90.0%) |
| 21 | 14,061 (+50.0%) | 32,359 (+65.0%) | 70,244 (+80.0%) | 35,708 (+60.0%) | 78,824 (+75.0%) | 165,346 (+90.0%) |
| 22 | 21,092 (+50.0%) | 53,393 (+65.0%) | 126,440 (+80.0%) | 57,133 (+60.0%) | 137,942 (+75.0%) | 314,158 (+90.0%) |
| 23 | 31,638 (+50.0%) | 88,099 (+65.0%) | 227,592 (+80.0%) | 91,413 (+60.0%) | 241,399 (+75.0%) | 596,901 (+90.0%) |
| 24 | 47,457 (+50.0%) | 145,364 (+65.0%) | 409,666 (+80.0%) | 146,261 (+60.0%) | 422,449 (+75.0%) | 1,134,112 (+90.0%) |
| 25 | 71,186 (+50.0%) | 239,851 (+65.0%) | 737,399 (+80.0%) | 234,018 (+60.0%) | 739,286 (+75.0%) | 2,154,813 (+90.0%) |
| 26 | 128,135 (+80.0%) | 479,702 (+100.0%) | 1,622,278 (+120.0%) | 444,635 (+90.0%) | 1,589,465 (+115.0%) | 5,063,811 (+135.0%) |
| 27 | 230,643 (+80.0%) | 959,404 (+100.0%) | 3,569,012 (+120.0%) | 844,807 (+90.0%) | 3,417,350 (+115.0%) | 11,899,956 (+135.0%) |
| 28 | 415,158 (+80.0%) | 1,918,808 (+100.0%) | 7,851,827 (+120.0%) | 1,605,134 (+90.0%) | 7,347,303 (+115.0%) | 27,964,897 (+135.0%) |
| 29 | 747,285 (+80.0%) | 3,837,616 (+100.0%) | 17,274,020 (+120.0%) | 3,049,755 (+90.0%) | 15,796,702 (+115.0%) | 65,717,508 (+135.0%) |
| 30 | 1,345,113 (+80.0%) | 7,675,232 (+100.0%) | 38,002,844 (+120.0%) | 5,794,535 (+90.0%) | 33,962,910 (+115.0%) | 154,436,144 (+135.0%) |
| 31 | 2,421,204 (+80.0%) | 15,350,464 (+100.0%) | 83,606,257 (+120.0%) | 11,009,617 (+90.0%) | 73,020,257 (+115.0%) | 362,924,939 (+135.0%) |
| 32 | 4,358,168 (+80.0%) | 30,700,928 (+100.0%) | 183,933,766 (+120.0%) | 20,918,273 (+90.0%) | 156,993,553 (+115.0%) | 852,873,607 (+135.0%) |
| 33 | 7,844,703 (+80.0%) | 61,401,856 (+100.0%) | 404,654,286 (+120.0%) | 39,744,719 (+90.0%) | 337,536,139 (+115.0%) | 2,004,252,977 (+135.0%) |
| 34 | 14,120,466 (+80.0%) | 122,803,712 (+100.0%) | 890,239,430 (+120.0%) | 75,514,967 (+90.0%) | 725,702,699 (+115.0%) | 4,709,994,496 (+135.0%) |
| 35 | 25,416,839 (+80.0%) | 245,607,424 (+100.0%) | 1,958,526,746 (+120.0%) | 143,478,438 (+90.0%) | 1,560,260,803 (+115.0%) | 11,068,487,066 (+135.0%) |
| 36 | 45,750,311 (+80.0%) | 491,214,848 (+100.0%) | 4,308,758,842 (+120.0%) | 272,609,033 (+90.0%) | 3,354,560,727 (+115.0%) | 26,010,944,606 (+135.0%) |
| 37 | 82,350,560 (+80.0%) | 982,429,696 (+100.0%) | 9,479,269,453 (+120.0%) | 517,957,163 (+90.0%) | 7,212,305,564 (+115.0%) | 61,125,719,825 (+135.0%) |
| 38 | 148,231,008 (+80.0%) | 1,964,859,392 (+100.0%) | 20,854,392,797 (+120.0%) | 984,118,610 (+90.0%) | 15,506,456,963 (+115.0%) | 143,645,441,589 (+135.0%) |
| 39 | 266,815,815 (+80.0%) | 3,929,718,784 (+100.0%) | 45,879,664,154 (+120.0%) | 1,869,825,359 (+90.0%) | 33,338,882,471 (+115.0%) | 337,566,787,735 (+135.0%) |
| 40 | 480,268,467 (+80.0%) | 7,859,437,568 (+100.0%) | 100,935,261,139 (+120.0%) | 3,552,668,183 (+90.0%) | 71,678,597,313 (+115.0%) | 793,281,951,178 (+135.0%) |
| 41 | 864,483,241 (+80.0%) | 15,718,875,136 (+100.0%) | 222,057,574,506 (+120.0%) | 6,750,069,548 (+90.0%) | 154,108,984,223 (+115.0%) | 1,864,212,585,269 (+135.0%) |
| 42 | 1,556,069,834 (+80.0%) | 31,437,750,272 (+100.0%) | 488,526,663,914 (+120.0%) | 12,825,132,142 (+90.0%) | 331,334,316,080 (+115.0%) | 4,380,899,575,383 (+135.0%) |
| 43 | 2,800,925,702 (+80.0%) | 62,875,500,544 (+100.0%) | 1,074,758,660,611 (+120.0%) | 24,367,751,070 (+90.0%) | 712,368,779,572 (+115.0%) | 10,295,114,002,151 (+135.0%) |
| 44 | 5,041,666,264 (+80.0%) | 125,751,001,088 (+100.0%) | 2,364,469,053,345 (+120.0%) | 46,298,727,033 (+90.0%) | 1,531,592,876,080 (+115.0%) | 24,193,517,905,055 (+135.0%) |
| 45 | 9,074,999,276 (+80.0%) | 251,502,002,176 (+100.0%) | 5,201,831,917,359 (+120.0%) | 87,967,581,363 (+90.0%) | 3,292,924,683,572 (+115.0%) | 56,854,767,076,880 (+135.0%) |
| 46 | 16,334,998,697 (+80.0%) | 503,004,004,352 (+100.0%) | 11,444,030,218,190 (+120.0%) | 167,138,404,590 (+90.0%) | 7,079,788,069,680 (+115.0%) | 133,608,702,630,668 (+135.0%) |
| 47 | 29,402,997,655 (+80.0%) | 1,006,008,008,704 (+100.0%) | 25,176,866,480,018 (+120.0%) | 317,562,968,721 (+90.0%) | 15,221,544,349,812 (+115.0%) | 313,980,451,182,070 (+135.0%) |
| 48 | 52,925,395,779 (+80.0%) | 2,012,016,017,408 (+100.0%) | 55,389,106,256,040 (+120.0%) | 603,369,640,570 (+90.0%) | 32,726,320,352,096 (+115.0%) | 737,854,060,277,865 (+135.0%) |
| 49 | 95,265,712,403 (+80.0%) | 4,024,032,034,816 (+100.0%) | 121,856,033,763,288 (+120.0%) | 1,146,402,317,083 (+90.0%) | 70,361,588,757,007 (+115.0%) | 1,733,957,041,652,983 (+135.0%) |
| 50 | 171,478,282,326 (+80.0%) | 8,048,064,069,632 (+100.0%) | 268,083,274,279,234 (+120.0%) | 2,178,164,402,458 (+90.0%) | 151,277,415,827,566 (+115.0%) | 4,074,799,047,884,511 (+135.0%) |

## Display and economics

The score formatter switches at nine digits, or 100,000,000, uses three significant digits, and retains the exact value in state. On the calibrated curve the first target displayed scientifically is Stage 35 on Easy, 32 on Normal, and 30 on Hard. On the old curve it was Stage 38, 34, and 32 respectively. The late preview celebration from Stage 9 onward uses 75%, 130%, 220%, and 400% of the ceiling of the target divided by the turn allowance. Earlier previews retain the absolute 15, 25, 40, and 60-point tiers.

XP equals max(0, floor(100 × (score − target) / target)). Finishing on 2×, 10×, or 100× target generates 100, 900, or 9,900 XP before other sources. Exact XP storage has no numeric saturation, and rarity weights plateau at 100 surplus XP. The permanent shop upgrade allowance stays one per intermission, with finite permanent stock. Reroll price rises within the intermission and resets next stage. An earned income spike can fund many rerolls but each is a separate paid transaction. Compound Interest pays at most 35 XP per qualified stage.

## Growth envelope

Flat or triggered bonuses move the score intercept or slope. A Boon that adds a fixed quantity to future placement scores after each qualifying trigger grows linearly when trigger rate is fixed. If a build averages 180 stage points with no growth, it first falls below Normal alpha.8 at Stage 6. A model starting at 180 and gaining 60 stage points per stage first falls below it at Stage 12. These are arithmetic examples with fixed input, independent of word supply, reward eligibility, and solver choices.

A conditional ×2 raises one turn's score and does not carry to the next stage. Perpetual Recycling at its highest level compounds ×1.09 once per eligible stage. Arcane Circuit at its highest level compounds ×1.08 each turn with a successful Blessing and placement. Six qualifying turns give about ×1.587 per stage, before fixed-point rounding. Together with Recycling that gives about ×1.730. This is an upper envelope for those two sources under their trigger limits. It trails 1.75 and 2.15 growth on later Normal phases. Adding one maximum-level Assimilation sacrifice each stage would give about ×2.249 if valid targets remain available. That calculation assumes continuous access to qualifying Blessings and expendable, eligible Boons. It does not predict a sustainable player build.
