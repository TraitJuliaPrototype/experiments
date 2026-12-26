# Oracles: turn-off

Heads: julia a15ed941b3 (wt/turn-julia) TraitWorld bfcd0d7 experiments 9fcfc1c76+dirty vanilla 45b6d15e34

Run: # oracles turn-off 2026-12-26T10:23:04+01:00 csp14c06 job 4166349 load 53.91 57.44 59.33 | julia a15ed941b3 (wt/turn-julia) TraitWorld bfcd0d7 experiments 9fcfc1c76+dirty vanilla 45b6d15e34 | corpus gates lib suites mbuilds base scan sagc | # oracles turn-off 2026-12-26T10:23:09+01:00 csp14c07 job 4166351 load 24.28 22.28 25.46 | julia a15ed941b3 (wt/turn-julia) TraitWorld bfcd0d7 experiments 9fcfc1c76+dirty vanilla 45b6d15e34 | record | 10:36:37 all done (808 s) | 10:43:48 all done (1244 s)

```
FAIL                         corpus   7 unexpected; rows: 364 of 484 pass; 113 expected failures of a deviation row (162 s)
FAIL                         gates    1 unexpected; gates in force and stage gates: 327 passed, 4 failed, 0 skipped (long) (1244 s)
PASS                         lib      files: 29 passed, 0 failed of 29 (149 s)
KNOWN(E-373)                 suites   2 known; tde (TDE edea15c): exit 0 |TraitDifferentialEquations tests passed (504 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (174 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (255 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 14715 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0) (935 s)
PASS                         sagc     14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0) (281 s)
```

## corpus: FAIL

- 7 unexpected; 162 s; logs `/p/projects/coen/julia-trait-bound/wt/turn-root/experiments/implementation/oracle-runs/turn-off/corpus*`
- heads of this verdict: julia a15ed941b3 TraitWorld bfcd0d7 experiments 9fcfc1c76+dirty
- rows: 364 of 484 pass; 113 expected failures of a deviation row
- **Unexpected (7):**
  - `M24 FAIL`
  - `M25 FAIL`
  - `M26 FAIL`
  - `M28 FAIL`
  - `M29 FAIL`
  - `M30 FAIL`
  - `M31 FAIL`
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
- Known, T-247 (58): `CB1 XFAIL (T-247)`; `CB4 XFAIL (T-247)`; `CB12 XFAIL (T-247)` …
- Exceptions that matched nothing (stale?): T-247 `^M40 XFAIL \(T-247\)$`; T-247 `^M41 XFAIL \(T-247\)$`; T-247 `^M42 XFAIL \(T-247\)$`; T-247 `^CD11 XFAIL \(T-247\)$`; T-247 `^CD12 XFAIL \(T-247\)$`; T-247 `^CF8 XFAIL \(T-247\)$`

## gates: FAIL

- 1 unexpected; 1244 s; logs `/p/projects/coen/julia-trait-bound/wt/turn-root/experiments/implementation/oracle-runs/turn-off/gates*`
- heads of this verdict: julia a15ed941b3 TraitWorld bfcd0d7 experiments 9fcfc1c76+dirty
- gates in force and stage gates: 327 passed, 4 failed, 0 skipped (long)
- **Unexpected (1):**
  - `FAIL n83_package_check.jl (exit 1)`
- Known, 1051 (1): `FAIL n343_members_of_types_made_at_run_time.jl (exit 1)`
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## lib: PASS

- no failing item; 149 s; logs `/p/projects/coen/julia-trait-bound/wt/turn-root/experiments/implementation/oracle-runs/turn-off/lib*`
- heads of this verdict: julia a15ed941b3 TraitWorld bfcd0d7 experiments 9fcfc1c76+dirty
- files: 29 passed, 0 failed of 29
- Exceptions that matched nothing (stale?): 309 `^FAIL declsigs\.jl \(exit 1\)$`

## suites: KNOWN(E-373)

- 2 known; 504 s; logs `/p/projects/coen/julia-trait-bound/wt/turn-root/experiments/implementation/oracle-runs/turn-off/suites*`
- heads of this verdict: julia a15ed941b3 TraitWorld bfcd0d7 experiments 9fcfc1c76+dirty
- tde (TDE edea15c): exit 0 |TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 174 s; logs `/p/projects/coen/julia-trait-bound/wt/turn-root/experiments/implementation/oracle-runs/turn-off/mbuilds*`
- heads of this verdict: julia a15ed941b3 TraitWorld bfcd0d7 experiments 9fcfc1c76+dirty
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: KNOWN(304)

- 2 known; 255 s; logs `/p/projects/coen/julia-trait-bound/wt/turn-root/experiments/implementation/oracle-runs/turn-off/base*`
- heads of this verdict: julia a15ed941b3 TraitWorld bfcd0d7 experiments 9fcfc1c76+dirty
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(E-615)

- 2 known; 935 s; logs `/p/projects/coen/julia-trait-bound/wt/turn-root/experiments/implementation/oracle-runs/turn-off/scan*`
- heads of this verdict: julia a15ed941b3 TraitWorld bfcd0d7 experiments 9fcfc1c76+dirty
- corpus: phiscan: 14715 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0)
- table: phiscan: 6013 codes, 0 sites (0 disjoint, 0 wider), 64 tested, 48 optional (exit 0)
- report: phiscan: 10153 codes, 0 sites (0 disjoint, 0 wider), 70 tested, 49 optional (exit 0)
- plot: phiscan: 7012 codes, 0 sites (0 disjoint, 0 wider), 56 tested, 46 optional (exit 0)
- ode: phiscan: 11701 codes, 2 sites (0 disjoint, 2 wider), 91 tested, 46 optional (exit 0)
- lib: phiscan: 3468 codes, 0 sites (0 disjoint, 0 wider), 83 tested, 58 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:335 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:335 | φ :: Type{<:Integer} | value :(%10) :: A`

## sagc: PASS

- no failing item; 281 s; logs `/p/projects/coen/julia-trait-bound/wt/turn-root/experiments/implementation/oracle-runs/turn-off/sagc*`
- heads of this verdict: julia a15ed941b3 TraitWorld bfcd0d7 experiments 9fcfc1c76+dirty
- 14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0)

