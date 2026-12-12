# The review of FT-S2 (W-192): probes

The probes of [the review of FT-S2](../../../writeup/reviews/2026-12-12-fts2.md), which is the write-up: findings U1 to U6,
the rows Y1 to Y6 and YK of the must-refuse corpus (`../must-refuse/rows/y*.jl`). The review's §7 holds the output.

## How to run

On a compute node, QoS standby (`run.sh` sources `env.sh` and sets `ulimit -c 0`):

```
tools-local/onnode.sh -c 4 -t 0:40:00 -- bash wt/fts2-review-exp/implementation/fts2-review/run.sh <tag> <fts2|heads> probes <groups…>
tools-local/onnode.sh -c 4 -t 0:30:00 -- bash wt/fts2-review-exp/implementation/fts2-review/run.sh <tag> <fts2|heads> rows <ids…>
tools-local/onnode.sh -c 4 -t 0:30:00 -- bash wt/fts2-review-exp/implementation/fts2-review/wide-run.sh <tag>
```

- `fts2`: julia `wt/fts2-julia`, TraitWorld `wt/fts2-tw`, depot `wt/fts2-depot`; `heads`: `julia-next`, `TraitWorld`, depot `wt/fts2-depot-heads`.
- `probes.jl` groups: B, B2 (a branch on `==` at an unbounded variable), L (declared signatures no method covers), Q (an
  operation's call outside its signature), R (a family's membership wider than its methods), K (no false refusal), E, E2,
  E3 (`Equatable`'s families; a box's `==`, `isequal`, `hash` against its object), P, P2 (a plain pirate of `==`).
- `wide-run.sh`: links and runs `prog/wide.jl` and `prog/wide2.jl` (the asserted branch, `Core._declared_wider`).

## Results (2026-12-12)

| Run | Build | Result | Log |
|---|---|---|---|
| rows r1, r2 | fts2 (0aaa0e079c, b4c2f37) | Y1 to Y4, Y6 holes; Y5 fails; YK, F6A, F6B pass | `logs/rows-fts2-r1.log`, `-r2.log` |
| rows r1 | heads (f961bb34bd, d0428e1) | Y1 to Y4, Y6 refused; Y5 fails; YK refused | `logs/rows-heads-r1.log` |
| probes r1 to r3 | fts2, heads | as the review's §7 | `logs/probes-*.log` |
| wide r1 | fts2 | `wide`: exit 0; `wide2`: `TypeError` in the binary, the session returns a `UInt64` | `logs/wide-r1.log` |
