# Oracles: memrB-on

Heads: julia cad32da396 (wt/memr-juliab) TraitWorld 26920e2 experiments 45b2ae0ae+dirty vanilla 45b6d15e34

Run:  julia cad32da396 (wt/memr-juliab) TraitWorld 26920e2 experiments 45b2ae0ae+dirty vanilla 45b6d15e34 | corpus | # oracles memrB-on 2026-12-26T12:06:50+01:00 csp14c06 job 4166753 load 58.91 66.07 63.40 | julia cad32da396 (wt/memr-juliab) TraitWorld 26920e2 experiments 45b2ae0ae+dirty vanilla 45b6d15e34 | gates | # oracles memrB-on 2026-12-26T12:06:50+01:00 csp14c04 job 4166751 load 105.05 98.63 94.89 | julia cad32da396 (wt/memr-juliab) TraitWorld 26920e2 experiments 45b2ae0ae+dirty vanilla 45b6d15e34 | lib base | 12:11:50 all done (300 s) | 12:12:56 all done (366 s) | 12:46:43 all done (2393 s)

```
FAIL                         gates    1 unexpected; gates in force and stage gates: 329 passed, 3 failed, 0 skipped (long) (2393 s)
```

## gates: FAIL

- 1 unexpected; 2393 s; logs `/p/projects/coen/julia-trait-bound/wt/memr-root/experiments/implementation/oracle-runs/memrB-on/gates*`
- heads of this verdict: julia cad32da396 TraitWorld 26920e2 experiments 45b2ae0ae+dirty
- gates in force and stage gates: 329 passed, 3 failed, 0 skipped (long)
- **Unexpected (1):**
  - `FAIL n86_base_declared.jl (exit 124) (killed at the time limit (1800 s))`
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

