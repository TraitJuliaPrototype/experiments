# Oracles: bin

Heads: julia 62d9fc68ef (wt/ops-julia2) TraitWorld 7c6168e experiments b1760b8b vanilla 45b6d15e34

Run: 5.81 24.80 | julia 62d9fc68ef (wt/ops-julia2) TraitWorld 7c6168e experiments b1760b8b vanilla 45b6d15e34 | gates | # oracles bin 2026-12-24T14:49:30+01:00 csp14c03 job 4155722 load 83.12 83.85 83.28 | julia 62d9fc68ef (wt/ops-julia2) TraitWorld 7c6168e experiments b1760b8b vanilla 45b6d15e34 | mbuilds | # oracles bin 2026-12-24T14:49:30+01:00 csp14c03 job 4155721 load 83.12 83.85 83.28 | julia 62d9fc68ef (wt/ops-julia2) TraitWorld 7c6168e experiments b1760b8b vanilla 45b6d15e34 | lib | 14:51:25 all done (115 s) | 14:51:42 all done (133 s) | 14:52:17 all done (167 s) | 14:55:36 all done (367 s)

```
KNOWN(289, 670)              gates    2 known; gates in force and stage gates: 256 passed, 2 failed, 0 skipped (long) (367 s)
KNOWN(309)                   lib      1 known; files: 27 passed, 1 failed of 28 (115 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (167 s)
KNOWN(E-373)                 suites   2 known; tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed  (133 s)
```

## gates: KNOWN(289, 670)

- 2 known; 367 s; logs `/p/projects/coen/julia-trait-bound/wt/bin-exp/implementation/oracle-runs/bin/gates*`
- heads of this verdict: julia 62d9fc68ef TraitWorld 7c6168e experiments b1760b8b
- gates in force and stage gates: 256 passed, 2 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## lib: KNOWN(309)

- 1 known; 115 s; logs `/p/projects/coen/julia-trait-bound/wt/bin-exp/implementation/oracle-runs/bin/lib*`
- heads of this verdict: julia 62d9fc68ef TraitWorld 7c6168e experiments b1760b8b
- files: 27 passed, 1 failed of 28
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## mbuilds: PASS

- no failing item; 167 s; logs `/p/projects/coen/julia-trait-bound/wt/bin-exp/implementation/oracle-runs/bin/mbuilds*`
- heads of this verdict: julia 62d9fc68ef TraitWorld 7c6168e experiments b1760b8b
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## suites: KNOWN(E-373)

- 2 known; 133 s; logs `/p/projects/coen/julia-trait-bound/wt/bin-exp/implementation/oracle-runs/bin/suites*`
- heads of this verdict: julia 62d9fc68ef TraitWorld 7c6168e experiments b1760b8b
- tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

