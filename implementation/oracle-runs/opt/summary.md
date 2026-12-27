# Oracles: opt

Heads: julia a7867d742d (wt/opt-julia) TraitWorld e5f10ba experiments 8e2db1796+dirty vanilla 45b6d15e34

Run: # oracles opt 2026-12-27T01:24:44+01:00 csp14c06 job 4169228 load 16.20 19.22 27.28 | julia a7867d742d (wt/opt-julia) TraitWorld e5f10ba experiments 8e2db1796+dirty vanilla 45b6d15e34 | corpus gates lib suites mbuilds base scan sagc | 01:34:49 all done (605 s)

```
KNOWN(455, C-184, T-200, T-285) corpus   5 known; rows: 479 of 484 pass; 5 expected failures of a deviation row (55 s)
FAIL                         gates    1 unexpected; gates in force and stage gates: 342 passed, 3 failed, 0 skipped (long) (595 s)
PASS                         lib      files: 29 passed, 0 failed of 29 (89 s)
KNOWN(E-373)                 suites   2 known; tde (TDE aecc5dc): exit 0 |TraitDifferentialEquations tests passed (161 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (122 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (250 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 11680 codes, 0 sites (0 disjoint, 0 wider), 81 tested, 74 optional (exit 0) (525 s)
PASS                         sagc     14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0) (266 s)
```

## corpus: KNOWN(455, C-184, T-200, T-285)

- 5 known; 55 s; logs `/p/projects/coen/julia-trait-bound/wt/opt-root/experiments/implementation/oracle-runs/opt/corpus*`
- heads of this verdict: julia a7867d742d TraitWorld e5f10ba experiments 8e2db1796+dirty
- rows: 479 of 484 pass; 5 expected failures of a deviation row
- Known, 455 (1): `K40 XFAIL (455)`
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`
- Known, T-285 (1): `P1 XFAIL (T-285)`

## gates: FAIL

- 1 unexpected; 595 s; logs `/p/projects/coen/julia-trait-bound/wt/opt-root/experiments/implementation/oracle-runs/opt/gates*`
- heads of this verdict: julia a7867d742d TraitWorld e5f10ba experiments 8e2db1796+dirty
- gates in force and stage gates: 342 passed, 3 failed, 0 skipped (long)
- **Unexpected (1):**
  - `FAIL n271_a_quick_binary.jl (exit 1)`
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## lib: PASS

- no failing item; 89 s; logs `/p/projects/coen/julia-trait-bound/wt/opt-root/experiments/implementation/oracle-runs/opt/lib*`
- heads of this verdict: julia a7867d742d TraitWorld e5f10ba experiments 8e2db1796+dirty
- files: 29 passed, 0 failed of 29

## suites: KNOWN(E-373)

- 2 known; 161 s; logs `/p/projects/coen/julia-trait-bound/wt/opt-root/experiments/implementation/oracle-runs/opt/suites*`
- heads of this verdict: julia a7867d742d TraitWorld e5f10ba experiments 8e2db1796+dirty
- tde (TDE aecc5dc): exit 0 |TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport 15b52db): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 122 s; logs `/p/projects/coen/julia-trait-bound/wt/opt-root/experiments/implementation/oracle-runs/opt/mbuilds*`
- heads of this verdict: julia a7867d742d TraitWorld e5f10ba experiments 8e2db1796+dirty
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: KNOWN(304)

- 2 known; 250 s; logs `/p/projects/coen/julia-trait-bound/wt/opt-root/experiments/implementation/oracle-runs/opt/base*`
- heads of this verdict: julia a7867d742d TraitWorld e5f10ba experiments 8e2db1796+dirty
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(E-615)

- 2 known; 525 s; logs `/p/projects/coen/julia-trait-bound/wt/opt-root/experiments/implementation/oracle-runs/opt/scan*`
- heads of this verdict: julia a7867d742d TraitWorld e5f10ba experiments 8e2db1796+dirty
- corpus: phiscan: 11680 codes, 0 sites (0 disjoint, 0 wider), 81 tested, 74 optional (exit 0)
- table: phiscan: 7184 codes, 0 sites (0 disjoint, 0 wider), 70 tested, 67 optional (exit 0)
- report: phiscan: 11383 codes, 0 sites (0 disjoint, 0 wider), 76 tested, 68 optional (exit 0)
- plot: phiscan: 8189 codes, 0 sites (0 disjoint, 0 wider), 68 tested, 65 optional (exit 0)
- ode: phiscan: 12817 codes, 2 sites (0 disjoint, 2 wider), 103 tested, 65 optional (exit 0)
- lib: phiscan: 4747 codes, 0 sites (0 disjoint, 0 wider), 78 tested, 77 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:335 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:335 | φ :: Type{<:Integer} | value :(%10) :: A`

## sagc: PASS

- no failing item; 266 s; logs `/p/projects/coen/julia-trait-bound/wt/opt-root/experiments/implementation/oracle-runs/opt/sagc*`
- heads of this verdict: julia a7867d742d TraitWorld e5f10ba experiments 8e2db1796+dirty
- 14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0)

