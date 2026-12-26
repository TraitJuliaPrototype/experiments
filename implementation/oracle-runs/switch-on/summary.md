# Oracles: switch-on

Heads: julia 0b4faef7e2 (wt/price-julia) TraitWorld f90d5c6 experiments 72bd6af3f+dirty vanilla 45b6d15e34

Run: # oracles switch-on 2026-12-26T02:24:10+01:00 csp14c05 job 4164590 load 64.75 62.68 56.31 | julia 0b4faef7e2 (wt/price-julia) TraitWorld f90d5c6 experiments 72bd6af3f+dirty vanilla 45b6d15e34 | gates lib corpus | 03:24:12 all done (3602 s)

```
FAIL                         gates    8 unexpected; gates in force and stage gates: 297 passed, 10 failed, 0 skipped (long) (1478 s)
FAIL                         lib      1 unexpected; files: 27 passed, 2 failed of 29 (157 s)
FAIL                         corpus   100 unexpected; (exit 124) (3601 s)
```

## gates: FAIL

- 8 unexpected; 1478 s; logs `/p/projects/coen/julia-trait-bound/wt/switch-root/experiments/implementation/oracle-runs/switch-on/gates*`
- heads of this verdict: julia 0b4faef7e2 TraitWorld f90d5c6 experiments 72bd6af3f+dirty
- gates in force and stage gates: 297 passed, 10 failed, 0 skipped (long)
- **Unexpected (8):**
  - `FAIL n101_trait_base_surface.jl (exit 1)`
  - `FAIL n103_surface_first_tier.jl (exit 1)`
  - `FAIL n170_bounds_asks_noted.jl (exit 1)`
  - `FAIL n213_chained_variables.jl (exit 1)`
  - `FAIL n79_no_method_fails.jl (exit 1)`
  - `FAIL n81_declared_signature.jl (exit 1)`
  - `FAIL n83_package_check.jl (exit 1)`
  - `FAIL n97_rule10_check_signature.jl (exit 1)`
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## lib: FAIL

- 1 unexpected; 157 s; logs `/p/projects/coen/julia-trait-bound/wt/switch-root/experiments/implementation/oracle-runs/switch-on/lib*`
- heads of this verdict: julia 0b4faef7e2 TraitWorld f90d5c6 experiments 72bd6af3f+dirty
- files: 27 passed, 2 failed of 29
- **Unexpected (1):**
  - `FAIL fullytyped.jl (exit 1)`
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## corpus: FAIL

- 100 unexpected; 3601 s; logs `/p/projects/coen/julia-trait-bound/wt/switch-root/experiments/implementation/oracle-runs/switch-on/corpus*`
- heads of this verdict: julia 0b4faef7e2 TraitWorld f90d5c6 experiments 72bd6af3f+dirty
- (exit 124)
- **Unexpected (100):**
  - `A1 FAIL`
  - `A2 FAIL`
  - `A3 FAIL`
  - `A4 FAIL`
  - `A5 FAIL`
  - `A6 FAIL`
  - `B2 FAIL`
  - `C2 FAIL`
  - `C FAIL`
  - `CB2 FAIL`
  - `CB3 FAIL`
  - `CB5 FAIL`
  - `CB6 FAIL`
  - `CB7 FAIL`
  - `CB8 FAIL`
  - `CB9 FAIL`
  - `CB10 FAIL`
  - `CB11 FAIL`
  - `CB13 FAIL`
  - `CB14 FAIL`
  - `CB16 FAIL`
  - `CB18 FAIL`
  - `CB20 FAIL`
  - `CB22 FAIL`
  - `CB27 FAIL`
  - `CB28 FAIL`
  - `CB29 FAIL`
  - `CB30 FAIL`
  - `CB31 FAIL`
  - `CB32 FAIL`
  - `CB33 FAIL`
  - `CB34 FAIL`
  - `CB35 FAIL`
  - `CB36 FAIL`
  - `CB38 FAIL`
  - `CB39 FAIL`
  - `CB40 FAIL`
  - `CB42 FAIL`
  - `CB43 FAIL`
  - `CB45 FAIL`
  - … 60 more in `corpus.fails`
- Known, T-208 (5): `E7A2 XFAIL (T-208)`; `E7A3 XFAIL (T-208)`; `E7A5 XFAIL (T-208)` …
- Known, T-247 (48): `CB1 XFAIL (T-247)`; `CB4 XFAIL (T-247)`; `CB12 XFAIL (T-247)` …
- Exceptions that matched nothing (stale?): T-200 `^N13 XFAIL \(T-200\)$`; T-200 `^N14 XFAIL \(T-200\)$`; T-193 `^X14 XFAIL \(T-193\)$`; C-184 `^Y6 XFAIL \(C-184\)$`; T-203 `^RS5 XFAIL \(T-203\)$`; T-204 `^Q20 XFAIL \(T-204\)$`; T-205 `^RV2 XFAIL \(T-205\)$`; T-205 `^RV2B XFAIL \(T-205\)$`; T-206 `^RV6 XFAIL \(T-206\)$`; T-195 `^Z9 XFAIL \(T-195\)$`; T-208 `^RX3 XFAIL \(T-208\)$`; T-208 `^RX3B XFAIL \(T-208\)$`; T-215 `^K1 XFAIL \(T-215\)$`; T-215 `^K3 XFAIL \(T-215\)$`; T-215 `^K5 XFAIL \(T-215\)$`; T-215 `^K6 XFAIL \(T-215\)$`; T-215 `^K7 XFAIL \(T-215\)$`; T-215 `^K9 XFAIL \(T-215\)$`; T-215 `^K11 XFAIL \(T-215\)$`; T-215 `^K13 XFAIL \(T-215\)$`; T-215 `^K14 XFAIL \(T-215\)$`; T-215 `^K15 XFAIL \(T-215\)$`; T-215 `^K16 XFAIL \(T-215\)$`; T-215 `^K17 XFAIL \(T-215\)$`; T-215 `^K18 XFAIL \(T-215\)$`; T-215 `^K19 XFAIL \(T-215\)$`; T-215 `^K21 XFAIL \(T-215\)$`; T-215 `^K22 XFAIL \(T-215\)$`; T-215 `^K23 XFAIL \(T-215\)$`; T-215 `^K25 XFAIL \(T-215\)$`; T-215 `^K26 XFAIL \(T-215\)$`; T-215 `^K27 XFAIL \(T-215\)$`; T-215 `^K28 XFAIL \(T-215\)$`; T-215 `^K29 XFAIL \(T-215\)$`; T-215 `^K34 XFAIL \(T-215\)$`; T-215 `^K35 XFAIL \(T-215\)$`; T-215 `^K37 XFAIL \(T-215\)$`; T-215 `^K38 XFAIL \(T-215\)$`; T-215 `^K39 XFAIL \(T-215\)$`; 455 `^K40 XFAIL \(455\)$`; 450 `^K42 XFAIL \(450\)$`; 484 `^K43 XFAIL \(484\)$`; 484 `^K44 XFAIL \(484\)$`; 484 `^K45 XFAIL \(484\)$`; 484 `^K46 XFAIL \(484\)$`; 484 `^K47 XFAIL \(484\)$`; T-246 `^M12 XFAIL \(T-246\)$`; T-246 `^M16 XFAIL \(T-246\)$`; T-246 `^M17 XFAIL \(T-246\)$`; T-247 `^M40 XFAIL \(T-247\)$`; T-247 `^M41 XFAIL \(T-247\)$`; T-247 `^M42 XFAIL \(T-247\)$`; T-247 `^CB49 XFAIL \(T-247\)$`; T-247 `^CB54 XFAIL \(T-247\)$`; T-247 `^CB76 XFAIL \(T-247\)$`; T-247 `^CB85 XFAIL \(T-247\)$`; T-247 `^CB86 XFAIL \(T-247\)$`; T-247 `^CB96 XFAIL \(T-247\)$`; T-247 `^CD11 XFAIL \(T-247\)$`; T-247 `^CD12 XFAIL \(T-247\)$`; T-247 `^CF5 XFAIL \(T-247\)$`; T-247 `^CF8 XFAIL \(T-247\)$`; T-247 `^CF9 XFAIL \(T-247\)$`; T-247 `^CF18 XFAIL \(T-247\)$`; T-247 `^Z6 XFAIL \(T-247\)$`; T-215 `^M44 XFAIL \(T-215\)$`

