# M3.1 tile-draw balance report

## Implemented playtest settings

The [Standard stage manifest](../data/standard_stages.json) sets Foundation, Expansion, Weave, Convergence and Nexus at six turns each, with targets **40 / 65 / 90 / 125 / 165**. Reaching a target early leaves the remaining turns playable. Confirm or Pass spends a turn. Once per stage, Exchange replaces up to seven selected rack tiles without spending a turn, drawing before returning their recipes. Qualified nonfinal stages continue after the result. The final qualified stage ends in victory. A missed target ends in defeat. The board, scores earned, bag and rotation schedule persist through qualified boundaries.

The [draw manifest](../data/standard_draws.json) sets Easy strength to 900/675/450/225/0, Normal to 450/338/225/113/0 and Hard to 0 throughout. The stage's strength applies from its first draw through the final turn's replenishment. The next strength starts after advancing. All modes use unassisted draws in stage five. Opening, ordinary replenishment and exchanges use the same finite sampler in Standard.

The integer vowel band is floor(2m/7) through ceil(4m/7) for the resulting partial rack size m. Candidate weight is floor(1024² / (1024 + strength × (2 × distance outside the vowel band + copies beyond the second))), clamped to 160–1024. Blanks occupy a slot and count as neither a vowel nor a consonant or repeated letter. Candidate mass equals the weight times its remaining recipe count. The sampler draws a bounded Park–Miller integer over the cumulative mass in A–Z then blank order. A new supply cycle starts only when a draw needs an empty bag. Newly drawn physical tiles always get new IDs, including returned recipes and refills. An already placed cube keeps its identity.

## Method

Run from the project root after import.

    godot --headless --path . --script res://tools/simulate_draws.gd

The utility calls the production sampler for 60 paired conditions, each using 5,000 seeds from 10000 through 14999. The 300,000 completed racks cover three difficulties, five stage strengths, and four starting contexts: empty, consonant-heavy BCD, vowel-heavy AEI, and two S tiles plus a blank. Each retained rack is removed from a fresh 100-recipe manifest before drawing. Seeds and retained racks are paired across settings. The emitted table includes the complete 0–7 vowel histogram, mean, no-vowel/no-consonant rates, repeats, triples, rare draw share (J/Q/X/Z) and the share of final racks with 2–4 vowels. Every sample checks recipe conservation, and every draw checks that exactly one recipe was removed. No dictionary search, pass-rate model or play-skill assumption is used. Late-stage rows compare weighting under controlled rack and supply conditions.

## Results

| Stage 1, empty start | Mean vowels | No vowels | No consonants | Repeated letter | Triple or more | Rare draw share | 2–4 vowels |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Easy | 2.9114 | 0.36% | 0.00% | 65.98% | 4.28% | 4.00% | 90.64% |
| Normal | 2.9236 | 0.76% | 0.06% | 65.78% | 5.76% | 4.07% | 86.18% |
| Hard | 2.9392 | 1.62% | 0.24% | 67.26% | 8.68% | 4.01% | 75.96% |

| Retained rack, stage 1 | Metric | Easy | Normal | Hard |
| --- | --- | ---: | ---: | ---: |
| BCD | No vowels | 1.22% | 3.22% | 9.78% |
| AEI | No consonants | 0.44% | 1.18% | 2.94% |
| SS + blank | Triples | 4.98% | 6.86% | 9.74% |

The empty-start 2–4 vowel rate decayed across stages from 90.64% to 75.96% on Easy (intermediate 88.84%, 86.18%, 82.00%) and from 86.18% to 75.96% on Normal (85.24%, 82.00%, 80.04%). Hard stayed at 75.96%. Stage five produced identical rows across the difficulties for each retained context. Finite accounting failures: **0**. Tests separately cover one-recipe exhaustion, an exchange crossing a refill, Hard's full first supply cycle and checkpoint-equivalent draws.

## Playtest recommendation

Keep these targets and weights as provisional defaults. Chance still produces outliers on Easy, and the second copy of a letter is deliberately unpenalized. Rare draw share depends on rack context because rare letters occupy nonvowel slots. Positive weights preserve availability and do not guarantee a draw. The observations measure rack composition. A legal-word search, distributions drawn from actual board play, player satisfaction, and the ability to win at production targets require separate measurement. Log where players pass, exchange or miss targets during the next human playtest. Full placement-based simulation remains M3.3.
