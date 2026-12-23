# Oracles: m368r-fix

Heads: julia 36e188a0a2 (wt/m368r-julia2) TraitWorld 4cdd2d5 experiments d83c326f+dirty vanilla 45b6d15e34

Run: # oracles m368r-fix 2026-12-23T05:10:11+01:00 csp14c03 job 4132673 load 55.61 56.73 57.16 | julia 36e188a0a2 (wt/m368r-julia2) TraitWorld 4cdd2d5 experiments d83c326f+dirty vanilla 45b6d15e34 | corpus lib base sagc | # oracles m368r-fix 2026-12-23T05:10:11+01:00 csp14c01 job 4132672 load 46.99 40.92 37.71 | julia 36e188a0a2 (wt/m368r-julia2) TraitWorld 4cdd2d5 experiments d83c326f+dirty vanilla 45b6d15e34 | gates | 05:19:20 all done (549 s) | 05:19:57 all done (586 s)

```
KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215) corpus   51 known; rows: 222 of 273 pass; 51 expected failures of a deviation row (exit 0) (120 s)
KNOWN(309)                   lib      1 known; files: 25 passed, 1 failed of 26 (93 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (275 s)
PASS                         sagc     6 files against 89d9f2c4a3: checked: 6 files; findings: 0 (exit 0) (218 s)
```

## corpus: KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215)

- 51 known; 120 s; logs `/p/projects/coen/julia-trait-bound/wt/m368r-exp/implementation/oracle-runs/m368r-fix/corpus*`
- heads of this verdict: julia 36e188a0a2 TraitWorld 4cdd2d5 experiments d83c326f+dirty
- rows: 222 of 273 pass; 51 expected failures of a deviation row (exit 0)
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
- Known, T-215 (27): `K11 XFAIL (T-215)`; `K13 XFAIL (T-215)`; `K14 XFAIL (T-215)` …

## lib: KNOWN(309)

- 1 known; 93 s; logs `/p/projects/coen/julia-trait-bound/wt/m368r-exp/implementation/oracle-runs/m368r-fix/lib*`
- heads of this verdict: julia 36e188a0a2 TraitWorld 4cdd2d5 experiments d83c326f+dirty
- files: 25 passed, 1 failed of 26
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## base: KNOWN(304)

- 2 known; 275 s; logs `/p/projects/coen/julia-trait-bound/wt/m368r-exp/implementation/oracle-runs/m368r-fix/base*`
- heads of this verdict: julia 36e188a0a2 TraitWorld 4cdd2d5 experiments d83c326f+dirty
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## sagc: PASS

- no failing item; 218 s; logs `/p/projects/coen/julia-trait-bound/wt/m368r-exp/implementation/oracle-runs/m368r-fix/sagc*`
- heads of this verdict: julia 36e188a0a2 TraitWorld 4cdd2d5 experiments d83c326f+dirty
- 6 files against 89d9f2c4a3: checked: 6 files; findings: 0 (exit 0)

