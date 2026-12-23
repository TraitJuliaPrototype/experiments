# Oracles: m440r-fix

Heads: julia cbae4ae030 (wt/m440r-julia2) TraitWorld 4cdd2d5 experiments 6958a12a vanilla 45b6d15e34

Run: t/m440r-julia2) TraitWorld 4cdd2d5 experiments 6958a12a vanilla 45b6d15e34 | corpus sagc base lib suites mbuilds | # oracles m440r-fix 2026-12-23T06:45:47+01:00 csp14c06 job 4133422 load 70.09 63.85 45.52 | julia bdfe9113c9 (wt/m440r-julia2) TraitWorld 4cdd2d5 experiments 6958a12a vanilla 45b6d15e34 | gates | 06:55:01 all done (554 s) | 07:00:10 all done (864 s) | # oracles m440r-fix 2026-12-23T07:16:55+01:00 csp14c03 job 4133752 load 73.93 73.09 73.30 | julia cbae4ae030 (wt/m440r-julia2) TraitWorld 4cdd2d5 experiments 6958a12a vanilla 45b6d15e34 | gates sagc corpus | 07:27:54 all done (659 s)

```
KNOWN(289)                   gates    1 known; gates in force and stage gates: 209 passed, 1 failed, 0 skipped (long) (659 s)
PASS                         sagc     7 files against 89d9f2c4a3: checked: 7 files; findings: 0 (exit 0) (236 s)
KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215) corpus   51 known; rows: 222 of 273 pass; 51 expected failures of a deviation row (exit 0) (132 s)
```

## gates: KNOWN(289)

- 1 known; 659 s; logs `/p/projects/coen/julia-trait-bound/wt/m440r-oexp/implementation/oracle-runs/m440r-fix/gates*`
- heads of this verdict: julia cbae4ae030 TraitWorld 4cdd2d5 experiments 6958a12a
- gates in force and stage gates: 209 passed, 1 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## sagc: PASS

- no failing item; 236 s; logs `/p/projects/coen/julia-trait-bound/wt/m440r-oexp/implementation/oracle-runs/m440r-fix/sagc*`
- heads of this verdict: julia cbae4ae030 TraitWorld 4cdd2d5 experiments 6958a12a
- 7 files against 89d9f2c4a3: checked: 7 files; findings: 0 (exit 0)

## corpus: KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215)

- 51 known; 132 s; logs `/p/projects/coen/julia-trait-bound/wt/m440r-oexp/implementation/oracle-runs/m440r-fix/corpus*`
- heads of this verdict: julia cbae4ae030 TraitWorld 4cdd2d5 experiments 6958a12a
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

