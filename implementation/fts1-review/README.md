# The review of FT-S1: probes (2026-12-12)

The probes of [the Opus review of FT-S1](../../../writeup/reviews/2026-12-12-fts1.md), which is their write-up (its §7
holds the output). Branch `fts1-review` of the experiments repository; not merged.

- `rows/`: 22 probe rows in the format of [the must-refuse corpus](../must-refuse/README.md). The 17 that find a hole
  are rows of the corpus too (X1 to X10, X12, X14 to X18, X21); X8c, X11, X13, X19, X20 held.
- `run.jl`: the corpus's runner over `rows/`. `probes.jl`: P1 to P3 (`is_declared_type`, a refused redefinition after
  the end, rule 10's re-judgement in `Main`). `diag.jl`: the package check's report for chosen rows, and P4 (choice 6
  in a plain module). `profile_odecore.jl`: a sampling profile of ODECore's package check, by level of narrowing.

## How to run

On a compute node, from the workspace root:

```
tools-local/onnode.sh -c 4 -t 0:45:00 -- bash <this dir>/run.sh rows|probes|diag|profile <tag>
```

`rows` and `probes` run on FT-S1's trees and on the current heads; `diag` and `profile` on FT-S1's only (their heads
run exits 1 by design). Logs: `logs/<what>-<setting>-<tag>.log`.

## Results

### 2026-12-12

| Run | FT-S1 (julia f961bb34bd, TraitWorld dce931b) | Heads (julia 8bc956f80f, TraitWorld 3d2513c) | Log |
|---|---|---|---|
| rows r3 | 5 of 22 | 4 of 22 | `logs/rows-*-r3.log` |
| probes r1 | P3: 18.7 ms per `show` definition in `Main` | 1.6 ms | `logs/probes-*-r1.log` |
| profile r3 | ODECore's check: 39.4 % the entries, 59.5 % narrowed branches (node load 91 of 128) | — | `logs/profile-fts1-r3.log` |
