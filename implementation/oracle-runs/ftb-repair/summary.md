# Oracles: ftb-repair

Heads: julia 43a229c634 (wt/ftb-julia2) TraitWorld 5987069 experiments 712fa264+dirty vanilla 45b6d15e34

Run: 5987069 experiments 712fa264+dirty vanilla 45b6d15e34 | lib suites mbuilds | # oracles ftb-repair 2026-12-23T23:17:02+01:00 csp14c11 job 4141326 load 37.88 35.07 30.92 | julia 43a229c634 (wt/ftb-julia2) TraitWorld 5987069 experiments 712fa264+dirty vanilla 45b6d15e34 | corpus base | # oracles ftb-repair 2026-12-23T23:17:03+01:00 csp14c12 job 4141327 load 18.86 15.80 15.12 | julia 43a229c634 (wt/ftb-julia2) TraitWorld 5987069 experiments 712fa264+dirty vanilla 45b6d15e34 | scan record | 23:21:16 all done (254 s) | 23:21:25 all done (269 s) | 23:24:51 all done (468 s) | 23:26:57 all done (598 s)

```
KNOWN(309)                   lib      1 known; files: 27 passed, 1 failed of 28 (93 s)
KNOWN(E-373)                 suites   2 known; tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed  (440 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (158 s)
```

## lib: KNOWN(309)

- 1 known; 93 s; logs `/p/projects/coen/julia-trait-bound/wt/ftb-root/experiments/implementation/oracle-runs/ftb-repair/lib*`
- heads of this verdict: julia 43a229c634 TraitWorld 5987069 experiments 712fa264+dirty
- files: 27 passed, 1 failed of 28
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## suites: KNOWN(E-373)

- 2 known; 440 s; logs `/p/projects/coen/julia-trait-bound/wt/ftb-root/experiments/implementation/oracle-runs/ftb-repair/suites*`
- heads of this verdict: julia 43a229c634 TraitWorld 5987069 experiments 712fa264+dirty
- tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 158 s; logs `/p/projects/coen/julia-trait-bound/wt/ftb-root/experiments/implementation/oracle-runs/ftb-repair/mbuilds*`
- heads of this verdict: julia 43a229c634 TraitWorld 5987069 experiments 712fa264+dirty
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

