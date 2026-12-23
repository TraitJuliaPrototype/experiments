# Oracles: m440r-merge

Heads: julia 619a51ffc1 (wt/m440r-julia) TraitWorld 4cdd2d5 experiments 6958a12a vanilla 45b6d15e34

Run: c1 (wt/m440r-julia) TraitWorld 4cdd2d5 experiments 6958a12a vanilla 45b6d15e34 | suites mbuilds lib | # oracles m440r-merge 2026-12-23T06:05:44+01:00 csp14c04 job 4132998 load 66.08 59.66 58.54 | julia 619a51ffc1 (wt/m440r-julia) TraitWorld 4cdd2d5 experiments 6958a12a vanilla 45b6d15e34 | corpus base scan record sagc | # oracles m440r-merge 2026-12-23T06:05:44+01:00 csp14c04 job 4132997 load 66.08 59.66 58.54 | julia 619a51ffc1 (wt/m440r-julia) TraitWorld 4cdd2d5 experiments 6958a12a vanilla 45b6d15e34 | gates | 06:14:25 all done (521 s) | 06:18:57 all done (793 s) | 06:19:21 all done (818 s)

```
KNOWN(E-373)                 suites   2 known; tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed  (403 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (415 s)
KNOWN(309)                   lib      1 known; files: 25 passed, 1 failed of 26 (84 s)
```

## suites: KNOWN(E-373)

- 2 known; 403 s; logs `/p/projects/coen/julia-trait-bound/wt/m440r-oexp/implementation/oracle-runs/m440r-merge/suites*`
- heads of this verdict: julia 619a51ffc1 TraitWorld 4cdd2d5 experiments 6958a12a
- tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 415 s; logs `/p/projects/coen/julia-trait-bound/wt/m440r-oexp/implementation/oracle-runs/m440r-merge/mbuilds*`
- heads of this verdict: julia 619a51ffc1 TraitWorld 4cdd2d5 experiments 6958a12a
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## lib: KNOWN(309)

- 1 known; 84 s; logs `/p/projects/coen/julia-trait-bound/wt/m440r-oexp/implementation/oracle-runs/m440r-merge/lib*`
- heads of this verdict: julia 619a51ffc1 TraitWorld 4cdd2d5 experiments 6958a12a
- files: 25 passed, 1 failed of 26
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

