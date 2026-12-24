# Oracles: rep

Heads: julia 62d9fc68ef (wt/ops-julia2) TraitWorld 2c0ffdd experiments 838296b7 vanilla 45b6d15e34

Run: 14c03 job 4152928 load 80.39 44.62 28.66 | julia 62d9fc68ef (wt/ops-julia2) TraitWorld 2c0ffdd experiments 838296b7 vanilla 45b6d15e34 | lib | # oracles rep 2026-12-24T11:18:29+01:00 csp14c10 job 4152926 load 54.36 51.25 50.90 | julia 62d9fc68ef (wt/ops-julia2) TraitWorld 2c0ffdd experiments 838296b7 vanilla 45b6d15e34 | gates | # oracles rep 2026-12-24T11:18:29+01:00 csp14c10 job 4152927 load 54.36 51.25 50.90 | julia 62d9fc68ef (wt/ops-julia2) TraitWorld 2c0ffdd experiments 838296b7 vanilla 45b6d15e34 | corpus | 11:19:55 all done (87 s) | 11:23:59 all done (330 s) | 11:24:03 all done (334 s)

```
FAIL                         gates    1 unexpected; gates in force and stage gates: 252 passed, 3 failed, 0 skipped (long) (334 s)
```

## gates: FAIL

- 1 unexpected; 334 s; logs `/p/projects/coen/julia-trait-bound/wt/rep-root/wt/rep-exp/implementation/oracle-runs/rep/gates*`
- heads of this verdict: julia 62d9fc68ef TraitWorld 2c0ffdd experiments 838296b7
- gates in force and stage gates: 252 passed, 3 failed, 0 skipped (long)
- **Unexpected (1):**
  - `FAIL n36_library_deep.jl (exit 1)`
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

