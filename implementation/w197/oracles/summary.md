# Oracles: oracles

Heads: julia d5d6167518 (wt/w197-julia) TraitWorld 175795a experiments a4cbad1e vanilla 45b6d15e34

Run: # oracles w197 2026-12-19T19:33:30+01:00 csp14c01 job 4088038 load 17.08 15.74 14.62 | julia d5d6167518 (wt/w197-julia) TraitWorld 175795a experiments a4cbad1e vanilla 45b6d15e34 | corpus gates lib suites | 19:42:23 all done (533 s)

```
KNOWN(C-184, T-193, T-195, T-200) corpus   5 known; rows: 98 of 103 pass; 5 expected failures of a deviation row (exit 0) (74 s)
FAIL                         gates    1 unexpected; gates in force and stage gates: 165 passed, 2 failed, 0 skipped (long) (459 s)
KNOWN(309)                   lib      1 known; files: 25 passed, 1 failed of 26 (97 s)
KNOWN(E-373)                 suites   2 known; tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed  (419 s)
```

## corpus: KNOWN(C-184, T-193, T-195, T-200)

- 5 known; 74 s; logs `/p/projects/coen/julia-trait-bound/wt/w197-exp/implementation/w197/oracles/corpus*`
- rows: 98 of 103 pass; 5 expected failures of a deviation row (exit 0)
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-193 (1): `X14 XFAIL (T-193)`
- Known, T-195 (1): `Z9 XFAIL (T-195)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`

## gates: FAIL

- 1 unexpected; 459 s; logs `/p/projects/coen/julia-trait-bound/wt/w197-exp/implementation/w197/oracles/gates*`
- gates in force and stage gates: 165 passed, 2 failed, 0 skipped (long)
- **Unexpected (1):**
  - `FAIL n36_library_deep.jl (exit 1)`
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## lib: KNOWN(309)

- 1 known; 97 s; logs `/p/projects/coen/julia-trait-bound/wt/w197-exp/implementation/w197/oracles/lib*`
- files: 25 passed, 1 failed of 26
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## suites: KNOWN(E-373)

- 2 known; 419 s; logs `/p/projects/coen/julia-trait-bound/wt/w197-exp/implementation/w197/oracles/suites*`
- tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

