# Oracles: turn-on

Heads: julia a15ed941b3 (wt/turn-julia) TraitWorld bfcd0d7 experiments 2167d76df vanilla 45b6d15e34

Run:  | julia 28f089f07e (wt/turn-julia) TraitWorld 740adf1 experiments a8c4cda50+dirty vanilla 45b6d15e34 | gates lib corpus | # oracles turn-on 2026-12-26T09:43:02+01:00 csp14c06 job 4166225 load 61.67 63.44 59.39 | julia a15ed941b3 (wt/turn-julia) TraitWorld 3e0a69d experiments 9e10132dc+dirty vanilla 45b6d15e34 | gates lib corpus | # oracles turn-on 2026-12-26T10:07:19+01:00 csp14c06 job 4166299 load 47.47 50.79 56.51 | julia a15ed941b3 (wt/turn-julia) TraitWorld bfcd0d7 experiments 2167d76df vanilla 45b6d15e34 | corpus gates lib suites mbuilds base scan record sagc | 10:07:31 all done (1469 s)

```
PASS                         gates    gates in force and stage gates: 42 passed, 0 failed, 0 skipped (long) (1469 s) [heads: julia a15ed941b3 TraitWorld 3e0a69d experiments 9e10132dc+dirty]
FAIL                         lib      1 unexpected; files: 27 passed, 2 failed of 29 (150 s) [heads: julia a15ed941b3 TraitWorld 3e0a69d experiments 9e10132dc+dirty]
FAIL                         corpus   1 unexpected; rows: 479 of 484 pass; 4 expected failures of a deviation row (126 s) [heads: julia a15ed941b3 TraitWorld 3e0a69d experiments 9e10132dc+dirty]
```

## gates: PASS

- no failing item; 1469 s; logs `/p/projects/coen/julia-trait-bound/wt/turn-root/experiments/implementation/oracle-runs/turn-on/gates*`
- heads of this verdict: julia a15ed941b3 TraitWorld 3e0a69d experiments 9e10132dc+dirty (**differ from the run's: julia a15ed941b3 TraitWorld bfcd0d7 experiments 2167d76df**)
- gates in force and stage gates: 42 passed, 0 failed, 0 skipped (long)
- Exceptions that matched nothing (stale?): 289 `^FAIL n75_load_compiles\.jl \(exit 1\)$`; 670 `^FAIL n130_box_member_session\.jl \(exit 1\)$`; 1051 `^FAIL n343_members_of_types_made_at_run_time\.jl \(exit 1\)$`

## lib: FAIL

- 1 unexpected; 150 s; logs `/p/projects/coen/julia-trait-bound/wt/turn-root/experiments/implementation/oracle-runs/turn-on/lib*`
- heads of this verdict: julia a15ed941b3 TraitWorld 3e0a69d experiments 9e10132dc+dirty (**differ from the run's: julia a15ed941b3 TraitWorld bfcd0d7 experiments 2167d76df**)
- files: 27 passed, 2 failed of 29
- **Unexpected (1):**
  - `FAIL surface.jl (exit 1)`
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## corpus: FAIL

- 1 unexpected; 126 s; logs `/p/projects/coen/julia-trait-bound/wt/turn-root/experiments/implementation/oracle-runs/turn-on/corpus*`
- heads of this verdict: julia a15ed941b3 TraitWorld 3e0a69d experiments 9e10132dc+dirty (**differ from the run's: julia a15ed941b3 TraitWorld bfcd0d7 experiments 2167d76df**)
- rows: 479 of 484 pass; 4 expected failures of a deviation row
- **Unexpected (1):**
  - `P1 FAIL`
- Known, 455 (1): `K40 XFAIL (455)`
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`
- Exceptions that matched nothing (stale?): T-193 `^X14 XFAIL \(T-193\)$`; T-203 `^RS5 XFAIL \(T-203\)$`; T-204 `^Q20 XFAIL \(T-204\)$`; T-205 `^RV2 XFAIL \(T-205\)$`; T-205 `^RV2B XFAIL \(T-205\)$`; T-206 `^RV6 XFAIL \(T-206\)$`; T-195 `^Z9 XFAIL \(T-195\)$`; T-208 `^RX3 XFAIL \(T-208\)$`; T-208 `^RX3B XFAIL \(T-208\)$`; T-208 `^E7A2 XFAIL \(T-208\)$`; T-208 `^E7A3 XFAIL \(T-208\)$`; T-208 `^E7A5 XFAIL \(T-208\)$`; T-208 `^E7A6 XFAIL \(T-208\)$`; T-208 `^E7A7 XFAIL \(T-208\)$`; T-215 `^K1 XFAIL \(T-215\)$`; T-215 `^K3 XFAIL \(T-215\)$`; T-215 `^K5 XFAIL \(T-215\)$`; T-215 `^K6 XFAIL \(T-215\)$`; T-215 `^K7 XFAIL \(T-215\)$`; T-215 `^K9 XFAIL \(T-215\)$`; T-215 `^K11 XFAIL \(T-215\)$`; T-215 `^K13 XFAIL \(T-215\)$`; T-215 `^K14 XFAIL \(T-215\)$`; T-215 `^K15 XFAIL \(T-215\)$`; T-215 `^K16 XFAIL \(T-215\)$`; T-215 `^K17 XFAIL \(T-215\)$`; T-215 `^K18 XFAIL \(T-215\)$`; T-215 `^K19 XFAIL \(T-215\)$`; T-215 `^K21 XFAIL \(T-215\)$`; T-215 `^K22 XFAIL \(T-215\)$`; T-215 `^K23 XFAIL \(T-215\)$`; T-215 `^K25 XFAIL \(T-215\)$`; T-215 `^K26 XFAIL \(T-215\)$`; T-215 `^K27 XFAIL \(T-215\)$`; T-215 `^K28 XFAIL \(T-215\)$`; T-215 `^K29 XFAIL \(T-215\)$`; T-215 `^K34 XFAIL \(T-215\)$`; T-215 `^K35 XFAIL \(T-215\)$`; T-215 `^K37 XFAIL \(T-215\)$`; T-215 `^K38 XFAIL \(T-215\)$`; T-215 `^K39 XFAIL \(T-215\)$`; 450 `^K42 XFAIL \(450\)$`; 484 `^K43 XFAIL \(484\)$`; 484 `^K44 XFAIL \(484\)$`; 484 `^K45 XFAIL \(484\)$`; 484 `^K46 XFAIL \(484\)$`; 484 `^K47 XFAIL \(484\)$`; T-246 `^M12 XFAIL \(T-246\)$`; T-246 `^M16 XFAIL \(T-246\)$`; T-246 `^M17 XFAIL \(T-246\)$`; T-247 `^M40 XFAIL \(T-247\)$`; T-247 `^M41 XFAIL \(T-247\)$`; T-247 `^M42 XFAIL \(T-247\)$`; T-247 `^CB1 XFAIL \(T-247\)$`; T-247 `^CB4 XFAIL \(T-247\)$`; T-247 `^CB12 XFAIL \(T-247\)$`; T-247 `^CB15 XFAIL \(T-247\)$`; T-247 `^CB17 XFAIL \(T-247\)$`; T-247 `^CB19 XFAIL \(T-247\)$`; T-247 `^CB23 XFAIL \(T-247\)$`; T-247 `^CB24 XFAIL \(T-247\)$`; T-247 `^CB25 XFAIL \(T-247\)$`; T-247 `^CB26 XFAIL \(T-247\)$`; T-247 `^CB37 XFAIL \(T-247\)$`; T-247 `^CB44 XFAIL \(T-247\)$`; T-247 `^CB49 XFAIL \(T-247\)$`; T-247 `^CB54 XFAIL \(T-247\)$`; T-247 `^CB63 XFAIL \(T-247\)$`; T-247 `^CB64 XFAIL \(T-247\)$`; T-247 `^CB65 XFAIL \(T-247\)$`; T-247 `^CB66 XFAIL \(T-247\)$`; T-247 `^CB67 XFAIL \(T-247\)$`; T-247 `^CB68 XFAIL \(T-247\)$`; T-247 `^CB70 XFAIL \(T-247\)$`; T-247 `^CB71 XFAIL \(T-247\)$`; T-247 `^CB76 XFAIL \(T-247\)$`; T-247 `^CB78 XFAIL \(T-247\)$`; T-247 `^CB79 XFAIL \(T-247\)$`; T-247 `^CB80 XFAIL \(T-247\)$`; T-247 `^CB82 XFAIL \(T-247\)$`; T-247 `^CB83 XFAIL \(T-247\)$`; T-247 `^CB85 XFAIL \(T-247\)$`; T-247 `^CB86 XFAIL \(T-247\)$`; T-247 `^CB87 XFAIL \(T-247\)$`; T-247 `^CB89 XFAIL \(T-247\)$`; T-247 `^CB90 XFAIL \(T-247\)$`; T-247 `^CB93 XFAIL \(T-247\)$`; T-247 `^CB96 XFAIL \(T-247\)$`; T-247 `^CD1 XFAIL \(T-247\)$`; T-247 `^CD3 XFAIL \(T-247\)$`; T-247 `^CD4 XFAIL \(T-247\)$`; T-247 `^CD5 XFAIL \(T-247\)$`; T-247 `^CD6 XFAIL \(T-247\)$`; T-247 `^CD7 XFAIL \(T-247\)$`; T-247 `^CD11 XFAIL \(T-247\)$`; T-247 `^CD12 XFAIL \(T-247\)$`; T-247 `^CD16 XFAIL \(T-247\)$`; T-247 `^CD21 XFAIL \(T-247\)$`; T-247 `^CD22 XFAIL \(T-247\)$`; T-247 `^CE1 XFAIL \(T-247\)$`; T-247 `^CE2 XFAIL \(T-247\)$`; T-247 `^CE10 XFAIL \(T-247\)$`; T-247 `^CE16 XFAIL \(T-247\)$`; T-247 `^CE20 XFAIL \(T-247\)$`; T-247 `^CF3 XFAIL \(T-247\)$`; T-247 `^CF5 XFAIL \(T-247\)$`; T-247 `^CF8 XFAIL \(T-247\)$`; T-247 `^CF9 XFAIL \(T-247\)$`; T-247 `^CF18 XFAIL \(T-247\)$`; T-247 `^CF21 XFAIL \(T-247\)$`; T-247 `^CF22 XFAIL \(T-247\)$`; T-247 `^CF23 XFAIL \(T-247\)$`; T-247 `^CF25 XFAIL \(T-247\)$`; T-247 `^Z6 XFAIL \(T-247\)$`; T-215 `^M44 XFAIL \(T-215\)$`

