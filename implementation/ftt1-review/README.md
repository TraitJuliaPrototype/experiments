# The review of FT-T1: probes and rows

The probes of [the Opus review of FT-T1](../../../writeup/reviews/2026-12-13-ftt1.md) (writeup `main`), on the stage's
build: julia `wt/ftt1-julia` 1f234612ea, TraitWorld `wt/ftt1-tw` e9a1185. The rows U1 to U13 are in `../must-refuse/rows/`
on this branch (`../must-refuse/README.md` lists them).

## How to run

On a compute node, from the workspace root (each script sources `env.sh` and sets `ulimit -c 0`):

```
tools-local/onnode.sh -c 4 -t 0:40:00 -- bash wt/ftt1-review-exp/implementation/ftt1-review/review.sh <label> [rows] [probes] [walk]
tools-local/onnode.sh -c 4 -t 0:30:00 -- bash wt/ftt1-review-exp/implementation/ftt1-review/r2.sh <label>
tools-local/onnode.sh -c 4 -t 0:20:00 -- bash wt/ftt1-review-exp/implementation/ftt1-review/diag.sh diag_u2.jl <label>
```

`ROWS="U1 U2 …"` before `review.sh` picks the rows.

| Script | What |
|---|---|
| `review.sh` | the rows (`run.jl -v`); `probes.jl`; the membership walk at `using TraitWorld`, heads and stage, with `JULIA_MEMBERSHIP_LOG` (`logs/walk-*-<label>.txt`) |
| `probes.jl` | A: the state's type as a box's parameter; B: `ConvertsTo`'s law at `-0.0` and `NaN`; C: open issue 282 (c), the lookup at a value known by a set; D: the name check through a local module; E: the constructor's entries |
| `r2.sh` | rows U9 to U11; `diag_u8.jl` (U8's type at its first use); `diag_load.jl` (Julia's invalidation log during `using TraitWorld`, heads and stage) |
| `diag.sh`, `diag_u2.jl` | the `UndefRefError` at a method of Base's trait functions outside their unions (U2, U3), with its backtrace |

## Results (2026-12-13, csp14c01 and csp14c11, load 6 to 29 of 128, 4 cores)

| Log | What it holds |
|---|---|
| `logs/review-r7.log` | the rows U1 to U13 and T1 to T7: 14 of 20 pass; U2, U3 fail (an `UndefRefError` in the rule-10 message), U7 defines (its program meets a "no method"), U10 to U12 are refused (rule 13 at `Dynamic{IntegerLike}`); U8 and U12 as first written |
| `logs/review-r8.log` | U8 and U12 as committed: U8's type iterates through a box with no error; U12 refused by rule 13 alone |
| `logs/review-r1.log` | the first round of rows; the probes A to E; the walk's totals |
| `logs/walk-heads-r1.txt`, `logs/walk-ftt1-r1.txt` | one line per membership walked at the load: heads 57 memberships, 17,861 replays; stage 64, 29,981 |
| `logs/r2-r2.log` | U9 passes; U8's first use; the invalidations at the load (heads and stage the same, 43 method instances, none of TraitWorld) |
| `logs/diag_u2-d1.log` | the backtrace: `_verdict_message` reads `F.instance` of `Type{IteratorSize}` |
