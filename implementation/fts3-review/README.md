# The review of FT-S3: probes and rows

The probes of [the Opus review of FT-S3](../../../writeup/reviews/2026-12-12-fts3.md) (writeup `main`), on the stage's build:
julia `wt/fts3-julia` 48533642e9, TraitWorld `wt/fts3-tw` 6bf33de. The rows Z5 to Z10 are in `../must-refuse/rows/`
on this branch; `../must-refuse/run_ctl.jl` runs the corpus with the check that stops at a declaration off
(`TraitWorld._MODULAR[] = false`).

## How to run

On a compute node, from the workspace root (each script sources `env.sh` and sets `ulimit -c 0`):

```
tools-local/onnode.sh -c 4 -t 0:40:00 -- bash wt/fts3-review-exp/implementation/fts3-review/rows.sh <label> [row ids…]
tools-local/onnode.sh -c 4 -t 0:40:00 -- bash wt/fts3-review-exp/implementation/fts3-review/warm.sh <label>
tools-local/onnode.sh -c 4 -t 0:30:00 -- bash wt/fts3-review-exp/implementation/fts3-review/timed.sh <label>
```

| Script | What |
|---|---|
| `rows.sh` | the rows Z1 to Z10 with the stop on and off; then `probe_surface.jl` (what the name check of `surface = TraitBase` admits) |
| `warm.sh` | Z7n alone in its process, both settings; E-581's profile with the check run once first (`profile_warm.jl`) |
| `timed.sh`, `timed.jl` | the package check three times in one session: wall, GC and compile time, no profiler |

## Results (2026-12-12, csp14c01 and csp14c02, load 95 of 128, 4 cores)

- Rows (`logs/rows-r2.log`): Z5b, Z6, Z7, Z8b and Z10 define with the stop on and are refused with it off; Z9 defines in
  both; Z5, Z7n (alone, `logs/warm-w1.log`) and Z8 are refused in both.
- Probe W (`logs/timed-t1.log`): `TableCore`'s check 13.2 s, then 2.2 s and 2.1 s; `ODECore`'s 101.8 s, then 56.1 s.
- The warm profile (`logs/profile-warm-*-fts3-w1.txt`): Base, Core and the standard libraries 48 % (`TableCore`) and 41 %
  (`ODECore`) of the sampled check; bookkeeping 2 % and 0.4 %. Its wall times are not usable (the review, §5).
