# Legal placement search and Revelation

## Candidate generation

The production lexicon contains 77,058 accepted spellings. The solver uses a sorted packed array of distinct physical spellings, including reversals. It narrows index intervals by binary search on each next character. This replaces the proposed per-node trie with a compact index and avoids building hundreds of thousands of GDScript dictionary nodes. Each worker reads the same compiled index and rule resources. Scene objects stay on the main thread.

For each legal axis, enumerate starts by walking backward from every committed anchor, including anchors on other eligible parallel slices. The number of empty cells back to the anchor cannot exceed rack capacity. The longest dictionary spelling bounds both the walk and each subsequent search path. On an empty board, the origin takes the place of an anchor. A start cannot have an occupied predecessor. Traversal walks existing letters or consumes unique rack IDs, branching over alphabet letters for a blank. Non-prefixes end immediately. Cached perpendicular word checks reject impossible faces on both remaining axes, including runs outside the active plane. Emit only if the next cell is free or outside coordinate bounds, the word is complete, and the path contains both an anchor and a new cube. Every emitted draft is scored and validated by the authoritative placement evaluator.

An exhaustive run visits every possible primary geometry because any legal maximal word contains the origin or a committed anchor and cannot require more empty cells than the rack supplies. No visual or camera bounds apply. The sorted orientation index visits each physical spelling once for a given axis, start and ordered rack assignment. Opposite readings of the same physical run do not create duplicate placements. Distinct physical tile IDs and blank assignments remain distinct. Two different primary axes can represent distinct scoring choices. Independent brute-force length-three span and rack-assignment fixtures verify completeness, including negative coordinates, alternated slices, blanks and out-of-plane crosses.

## Operations and guarantees

| Mode | Stopping condition |
| --- | --- |
| Any | First legal candidate or exhausted scan |
| Useful | Highest score among the first eight legal candidates for Revelation, or the available prefix on budget exhaustion |
| Multiple / Agent | Requested number of legal candidates or exhausted scan |
| High score | Keep the requested best scoring candidates observed across the node budget |
| Exhaustive | Visit every admissible path if the budget allows. A zero result limit retains every move for tiny oracle tests. |

Traversal and score ties use stable axis, coordinate, face and rack-ID ordering. Search consumes no gameplay RNG. FOUND may carry a partial candidate set. EXHAUSTIVE_NONE requires a completed scan. INCOMPLETE, CANCELLED and INVALIDATED do not certify a stall. Scores are globally optimal only if the candidate scan completes. Retention limits do not affect the independent count returned by a completed exhaustive scan.

## Desktop integration

Standard searches a detached position on one cancellable Godot Thread. Worker cancellation is checked every 64 work units. The main thread polls completion, joins only completed jobs during play and cancels/joins on scene exit. Availability caches the current controller and authoritative revision. Position, rack, plane, powers, reward changes and resource transactions advance that revision. Camera, rack display order, minimap, finder and draft edits do not. The ordinary indicator reports existence, a certified stall or incompleteness. It exposes neither candidate counts nor word identities. Development tools read timings and candidate data locally.

Revelation costs 2 Insight and takes no turn. Its bounded request searches for a useful candidate, revalidates the draft at the original revision on the main thread and persists the payment and hint together. Starting or canceling a search is free. A stale revision, missing candidate, invalid target, incompatible draft or failed save causes no charge. The purchased hint is reusable that turn with no further cost, including after save/reload. A committed turn or a rack/ability change clears the hint. No refund follows dismissal. A parallel-slice hint offers deliberate navigation, and Adopt creates an ordinary validated draft without committing. Availability remains advisory, so even a certified stall can be followed by recovery actions or Pass.

See [M3.3 balance report](M3_3_BALANCE.md) for actual timings and scope of verification.
