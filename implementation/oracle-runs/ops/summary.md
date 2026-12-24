# Oracles: ops

Heads: julia d571894a89 (wt/ops-julia2) TraitWorld 6771fe5 experiments aeb49eb8 vanilla 45b6d15e34

Run: # oracles ops 2026-12-24T04:59:31+01:00 csp14c15 job 4145798 load 44.59 42.40 50.65 | julia d571894a89 (wt/ops-julia2) TraitWorld 6771fe5 experiments aeb49eb8 vanilla 45b6d15e34 | gates lib suites corpus mbuilds base | 05:09:39 all done (608 s)

```
KNOWN(289)                   gates    1 known; gates in force and stage gates: 249 passed, 1 failed, 0 skipped (long) (306 s)
KNOWN(309)                   lib      1 known; files: 27 passed, 1 failed of 28 (102 s)
KNOWN(E-373)                 suites   2 known; tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed  (455 s)
KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247) corpus   77 known; rows: 306 of 383 pass; 77 expected failures of a deviation row (exit 0) (274 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (153 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (278 s)
```

## gates: KNOWN(289)

- 1 known; 306 s; logs `/p/projects/coen/julia-trait-bound/wt/ops-root/wt/ops-exp/implementation/oracle-runs/ops/gates*`
- heads of this verdict: julia d571894a89 TraitWorld 6771fe5 experiments aeb49eb8
- gates in force and stage gates: 249 passed, 1 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## lib: KNOWN(309)

- 1 known; 102 s; logs `/p/projects/coen/julia-trait-bound/wt/ops-root/wt/ops-exp/implementation/oracle-runs/ops/lib*`
- heads of this verdict: julia d571894a89 TraitWorld 6771fe5 experiments aeb49eb8
- files: 27 passed, 1 failed of 28
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## suites: KNOWN(E-373)

- 2 known; 455 s; logs `/p/projects/coen/julia-trait-bound/wt/ops-root/wt/ops-exp/implementation/oracle-runs/ops/suites*`
- heads of this verdict: julia d571894a89 TraitWorld 6771fe5 experiments aeb49eb8
- tde (TDE 21797a5): exit 0 | Testing TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## corpus: KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247)

- 77 known; 274 s; logs `/p/projects/coen/julia-trait-bound/wt/ops-root/wt/ops-exp/implementation/oracle-runs/ops/corpus*`
- heads of this verdict: julia d571894a89 TraitWorld 6771fe5 experiments aeb49eb8
- rows: 306 of 383 pass; 77 expected failures of a deviation row (exit 0)
- Known, 450 (1): `K42 XFAIL (450)`
- Known, 455 (1): `K40 XFAIL (455)`
- Known, 484 (5): `K43 XFAIL (484)`; `K44 XFAIL (484)`; `K45 XFAIL (484)` …
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-193 (1): `X14 XFAIL (T-193)`
- Known, T-195 (1): `Z9 XFAIL (T-195)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`
- Known, T-203 (1): `RS5 XFAIL (T-203)`
- Known, T-204 (1): `Q20 XFAIL (T-204)`
- Known, T-205 (2): `RV2 XFAIL (T-205)`; `RV2B XFAIL (T-205)`
- Known, T-206 (1): `RV6 XFAIL (T-206)`
- Known, T-208 (7): `E7A2 XFAIL (T-208)`; `E7A3 XFAIL (T-208)`; `E7A5 XFAIL (T-208)` …
- Known, T-215 (28): `K11 XFAIL (T-215)`; `K13 XFAIL (T-215)`; `K14 XFAIL (T-215)` …
- Known, T-246 (3): `M12 XFAIL (T-246)`; `M16 XFAIL (T-246)`; `M17 XFAIL (T-246)`
- Known, T-247 (22): `CB1 XFAIL (T-247)`; `CB4 XFAIL (T-247)`; `CB12 XFAIL (T-247)` …

## mbuilds: PASS

- no failing item; 153 s; logs `/p/projects/coen/julia-trait-bound/wt/ops-root/wt/ops-exp/implementation/oracle-runs/ops/mbuilds*`
- heads of this verdict: julia d571894a89 TraitWorld 6771fe5 experiments aeb49eb8
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: KNOWN(304)

- 2 known; 278 s; logs `/p/projects/coen/julia-trait-bound/wt/ops-root/wt/ops-exp/implementation/oracle-runs/ops/base*`
- heads of this verdict: julia d571894a89 TraitWorld 6771fe5 experiments aeb49eb8
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

