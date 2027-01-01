# Oracles: result

Heads: julia d2df52a4d2 (wt/result-julia) TraitWorld 4040613 experiments f0b8a4ad8 vanilla 45b6d15e34

Run: # oracles result 2027-01-01T18:30:34+01:00 csp14c04 job 4240634 load 58.29 55.31 49.43 | julia d2df52a4d2 (wt/result-julia) TraitWorld 4040613 experiments f0b8a4ad8 vanilla 45b6d15e34 | record | # oracles result 2027-01-01T18:30:34+01:00 csp14c05 job 4240635 load 22.84 21.85 20.14 | julia d2df52a4d2 (wt/result-julia) TraitWorld 4040613 experiments f0b8a4ad8 vanilla 45b6d15e34 | corpus gates lib suites mbuilds base scan sagc | 18:38:59 all done (505 s) | 18:41:20 all done (646 s)

```
KNOWN(455, C-184, T-200, T-285) corpus   5 known; rows: 479 of 484 pass; 5 expected failures of a deviation row (227 s)
KNOWN(289, 670)              gates    2 known; gates in force and stage gates: 352 passed, 2 failed, 0 skipped (long) (642 s)
PASS                         lib      files: 29 passed, 0 failed of 29 (95 s)
FAIL                         suites   1 unexpected; tde (TDE aecc5dc): exit 0 |TraitDifferentialEquations tests passed (419 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (226 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (259 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 11684 codes, 0 sites (0 disjoint, 0 wider), 81 tested, 90 optional (exit 0) (646 s)
PASS                         sagc     14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0) (268 s)
```

## corpus: KNOWN(455, C-184, T-200, T-285)

- 5 known; 227 s; logs `/p/projects/coen/julia-trait-bound/wt/result-root/experiments/implementation/oracle-runs/result/corpus*`
- heads of this verdict: julia d2df52a4d2 TraitWorld 4040613 experiments f0b8a4ad8
- rows: 479 of 484 pass; 5 expected failures of a deviation row
- Known, 455 (1): `K40 XFAIL (455)`
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`
- Known, T-285 (1): `P1 XFAIL (T-285)`

## gates: KNOWN(289, 670)

- 2 known; 642 s; logs `/p/projects/coen/julia-trait-bound/wt/result-root/experiments/implementation/oracle-runs/result/gates*`
- heads of this verdict: julia d2df52a4d2 TraitWorld 4040613 experiments f0b8a4ad8
- gates in force and stage gates: 352 passed, 2 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## lib: PASS

- no failing item; 95 s; logs `/p/projects/coen/julia-trait-bound/wt/result-root/experiments/implementation/oracle-runs/result/lib*`
- heads of this verdict: julia d2df52a4d2 TraitWorld 4040613 experiments f0b8a4ad8
- files: 29 passed, 0 failed of 29

## suites: FAIL

- 1 unexpected; 419 s; logs `/p/projects/coen/julia-trait-bound/wt/result-root/experiments/implementation/oracle-runs/result/suites*`
- heads of this verdict: julia d2df52a4d2 TraitWorld 4040613 experiments f0b8a4ad8
- tde (TDE aecc5dc): exit 0 |TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 1 | check_session: FAIL (session_check.jl in /p/projects/coen/julia-trait-bound/wt/result-root/experiments/implementation/oracle-runs/result/env/forks exited 1; no digests; errors 19, 0 expected)
- nd (ndport 15b52db): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- **Unexpected (1):**
  - `forks exit 1: check_session: FAIL (session_check.jl in /p/projects/coen/julia-trait-bound/wt/result-root/experiments/implementation/oracle-runs/result/env/forks exited 1; no digests; errors 19, 0 expected) `
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 226 s; logs `/p/projects/coen/julia-trait-bound/wt/result-root/experiments/implementation/oracle-runs/result/mbuilds*`
- heads of this verdict: julia d2df52a4d2 TraitWorld 4040613 experiments f0b8a4ad8
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: KNOWN(304)

- 2 known; 259 s; logs `/p/projects/coen/julia-trait-bound/wt/result-root/experiments/implementation/oracle-runs/result/base*`
- heads of this verdict: julia d2df52a4d2 TraitWorld 4040613 experiments f0b8a4ad8
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(E-615)

- 2 known; 646 s; logs `/p/projects/coen/julia-trait-bound/wt/result-root/experiments/implementation/oracle-runs/result/scan*`
- heads of this verdict: julia d2df52a4d2 TraitWorld 4040613 experiments f0b8a4ad8
- corpus: phiscan: 11684 codes, 0 sites (0 disjoint, 0 wider), 81 tested, 90 optional (exit 0)
- table: phiscan: 7193 codes, 0 sites (0 disjoint, 0 wider), 70 tested, 85 optional (exit 0)
- report: phiscan: 11392 codes, 0 sites (0 disjoint, 0 wider), 76 tested, 100 optional (exit 0)
- plot: phiscan: 8198 codes, 0 sites (0 disjoint, 0 wider), 68 tested, 95 optional (exit 0)
- ode: phiscan: 12824 codes, 2 sites (0 disjoint, 2 wider), 103 tested, 129 optional (exit 0)
- lib: phiscan: 4835 codes, 0 sites (0 disjoint, 0 wider), 78 tested, 93 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:350 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:350 | φ :: Type{<:Integer} | value :(%10) :: A`

## sagc: PASS

- no failing item; 268 s; logs `/p/projects/coen/julia-trait-bound/wt/result-root/experiments/implementation/oracle-runs/result/sagc*`
- heads of this verdict: julia d2df52a4d2 TraitWorld 4040613 experiments f0b8a4ad8
- 14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0)

