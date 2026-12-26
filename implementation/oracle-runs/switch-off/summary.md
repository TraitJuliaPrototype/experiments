# Oracles: switch-off

Heads: julia 0b4faef7e2 (wt/price-julia) TraitWorld f90d5c6 experiments 72bd6af3f+dirty vanilla 45b6d15e34

Run: # oracles switch-off 2026-12-26T01:56:23+01:00 csp14c07 job 4164561 load 12.27 17.81 16.17 | julia 0b4faef7e2 (wt/price-julia) TraitWorld f90d5c6 experiments 72bd6af3f+dirty vanilla 45b6d15e34 | suites mbuilds record base scan sagc lib corpus | 02:24:04 all done (1661 s) | # oracles switch-off 2026-12-26T02:24:09+01:00 csp14c06 job 4164591 load 66.80 69.40 70.73 | julia 0b4faef7e2 (wt/price-julia) TraitWorld f90d5c6 experiments 72bd6af3f+dirty vanilla 45b6d15e34 | gates | 02:48:02 all done (1433 s)

```
FAIL                         gates    1 unexpected; gates in force and stage gates: 304 passed, 3 failed, 0 skipped (long) (1433 s)
```

## gates: FAIL

- 1 unexpected; 1433 s; logs `/p/projects/coen/julia-trait-bound/wt/switch-root/experiments/implementation/oracle-runs/switch-off/gates*`
- heads of this verdict: julia 0b4faef7e2 TraitWorld f90d5c6 experiments 72bd6af3f+dirty
- gates in force and stage gates: 304 passed, 3 failed, 0 skipped (long)
- **Unexpected (1):**
  - `FAIL n170_bounds_asks_noted.jl (exit 1)`
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

