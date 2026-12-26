# Oracles: turn-off

Heads: julia a15ed941b3 (wt/turn-julia) TraitWorld bf7c70a experiments 7c7e8ef36+dirty vanilla 45b6d15e34

Run: 6 | julia a15ed941b3 (wt/turn-julia) TraitWorld 5634778 experiments 65108b58b+dirty vanilla 45b6d15e34 | gates lib corpus | # oracles turn-off 2026-12-26T10:51:15+01:00 csp14c11 job 4166442 load 4.42 4.87 2.57 | julia a15ed941b3 (wt/turn-julia) TraitWorld bf7c70a experiments 7c7e8ef36+dirty vanilla 45b6d15e34 | gates lib corpus | # oracles turn-off 2026-12-26T10:56:25+01:00 csp14c05 job 4166452 load 40.11 40.51 40.15 | julia a15ed941b3 (wt/turn-julia) TraitWorld bf7c70a experiments 7c7e8ef36+dirty vanilla 45b6d15e34 | suites base mbuilds | 11:06:53 all done (628 s) | 11:11:58 all done (1243 s)

```
KNOWN(1051, 289, 670)        gates    3 known; gates in force and stage gates: 328 passed, 3 failed, 0 skipped (long) (1243 s)
PASS                         lib      files: 29 passed, 0 failed of 29 (167 s)
KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247) corpus   116 known; rows: 368 of 484 pass; 116 expected failures of a deviation row (188 s)
```

## gates: KNOWN(1051, 289, 670)

- 3 known; 1243 s; logs `/p/projects/coen/julia-trait-bound/wt/turn-root/experiments/implementation/oracle-runs/turn-off/gates*`
- heads of this verdict: julia a15ed941b3 TraitWorld bf7c70a experiments 7c7e8ef36+dirty
- gates in force and stage gates: 328 passed, 3 failed, 0 skipped (long)
- Known, 1051 (1): `FAIL n343_members_of_types_made_at_run_time.jl (exit 1)`
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## lib: PASS

- no failing item; 167 s; logs `/p/projects/coen/julia-trait-bound/wt/turn-root/experiments/implementation/oracle-runs/turn-off/lib*`
- heads of this verdict: julia a15ed941b3 TraitWorld bf7c70a experiments 7c7e8ef36+dirty
- files: 29 passed, 0 failed of 29
- Exceptions that matched nothing (stale?): 309 `^FAIL declsigs\.jl \(exit 1\)$`

## corpus: KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247)

- 116 known; 188 s; logs `/p/projects/coen/julia-trait-bound/wt/turn-root/experiments/implementation/oracle-runs/turn-off/corpus*`
- heads of this verdict: julia a15ed941b3 TraitWorld bf7c70a experiments 7c7e8ef36+dirty
- rows: 368 of 484 pass; 116 expected failures of a deviation row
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
- Known, T-247 (61): `CB1 XFAIL (T-247)`; `CB4 XFAIL (T-247)`; `CB12 XFAIL (T-247)` …
- Exceptions that matched nothing (stale?): T-247 `^CD11 XFAIL \(T-247\)$`; T-247 `^CD12 XFAIL \(T-247\)$`; T-247 `^CF8 XFAIL \(T-247\)$`

