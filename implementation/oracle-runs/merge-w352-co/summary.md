# Oracles: merge-w352-co

Heads: julia 89d9f2c4a3 (julia-next) TraitWorld f09d0c3 experiments c55c192f vanilla 45b6d15e34

Run: # oracles merge-w352-co 2026-12-23T02:03:53+01:00 csp14c08 job 4131503 load 71.65 72.96 74.44 | julia 89d9f2c4a3 (julia-next) TraitWorld f09d0c3 experiments c55c192f vanilla 45b6d15e34 | suites lib | # oracles merge-w352-co 2026-12-23T02:03:53+01:00 csp14c01 job 4131502 load 38.15 40.83 41.12 | julia 89d9f2c4a3 (julia-next) TraitWorld f09d0c3 experiments c55c192f vanilla 45b6d15e34 | mbuilds | 02:11:04 all done (431 s) | 02:11:21 all done (448 s)

```
KNOWN(309)                   lib      1 known; files: 25 passed, 1 failed of 26 (83 s)
KNOWN(E-373)                 suites   2 known; tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed  (431 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (448 s)
```

## lib: KNOWN(309)

- 1 known; 83 s; logs `implementation/oracle-runs/merge-w352-co/lib*`
- heads of this verdict: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments c55c192f
- files: 25 passed, 1 failed of 26
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## suites: KNOWN(E-373)

- 2 known; 431 s; logs `implementation/oracle-runs/merge-w352-co/suites*`
- heads of this verdict: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments c55c192f
- tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 448 s; logs `implementation/oracle-runs/merge-w352-co/mbuilds*`
- heads of this verdict: julia 89d9f2c4a3 TraitWorld f09d0c3 experiments c55c192f
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

