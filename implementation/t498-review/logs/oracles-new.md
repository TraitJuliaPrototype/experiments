# Oracles: oracles

Heads: julia 0086605708 (wt/m368-julia) TraitWorld 136e80d experiments 833c6ab1 vanilla 45b6d15e34

Run: # oracles t498r 2026-12-23T07:47:16+01:00 csp14c10 job 4133930 load 23.04 16.81 11.23 | julia 0086605708 (wt/m368-julia) TraitWorld 136e80d experiments 833c6ab1 vanilla 45b6d15e34 | corpus gates | 07:55:54 all done (518 s)

```
KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215) corpus   51 known; rows: 222 of 273 pass; 51 expected failures of a deviation row (exit 0) (107 s)
KNOWN(289)                   gates    1 known; gates in force and stage gates: 203 passed, 1 failed, 0 skipped (long) (518 s)
```

## corpus: KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215)

- 51 known; 107 s; logs `/p/projects/coen/julia-trait-bound/wt/t498r-exp/implementation/t498-review/out/oracles/corpus*`
- heads of this verdict: julia 0086605708 TraitWorld 136e80d experiments 833c6ab1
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

## gates: KNOWN(289)

- 1 known; 518 s; logs `/p/projects/coen/julia-trait-bound/wt/t498r-exp/implementation/t498-review/out/oracles/gates*`
- heads of this verdict: julia 0086605708 TraitWorld 136e80d experiments 833c6ab1
- gates in force and stage gates: 203 passed, 1 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

