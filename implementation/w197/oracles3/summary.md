# Oracles: oracles3

Heads: julia d5d6167518 (wt/w197-julia) TraitWorld c5445ac experiments a4cbad1e vanilla 45b6d15e34

Run: # oracles w197c 2026-12-19T19:51:35+01:00 csp14c01 job 4088095 load 15.12 16.75 16.48 | julia d5d6167518 (wt/w197-julia) TraitWorld c5445ac experiments a4cbad1e vanilla 45b6d15e34 | corpus suites | 19:54:03 all done (148 s)

```
KNOWN(C-184, T-193, T-195, T-200) corpus   5 known; rows: 98 of 103 pass; 5 expected failures of a deviation row (exit 0) (64 s)
KNOWN(E-373)                 suites   2 known; tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed  (148 s)
```

## corpus: KNOWN(C-184, T-193, T-195, T-200)

- 5 known; 64 s; logs `/p/projects/coen/julia-trait-bound/wt/w197-exp/implementation/w197/oracles3/corpus*`
- rows: 98 of 103 pass; 5 expected failures of a deviation row (exit 0)
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-193 (1): `X14 XFAIL (T-193)`
- Known, T-195 (1): `Z9 XFAIL (T-195)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`

## suites: KNOWN(E-373)

- 2 known; 148 s; logs `/p/projects/coen/julia-trait-bound/wt/w197-exp/implementation/w197/oracles3/suites*`
- tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

