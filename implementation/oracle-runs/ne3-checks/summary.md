# Oracles: ne3-checks

Heads: julia f5889f50ce (wt/ne3-julia) TraitWorld 3acafae experiments b1c625bb vanilla 45b6d15e34

Run: # oracles ne3-checks 2026-12-20T10:18:16+01:00 csp14c02 job 4092920 load 3.13 2.92 3.01 | julia f5889f50ce (wt/ne3-julia) TraitWorld 3acafae experiments b1c625bb vanilla 45b6d15e34 | corpus gates lib | 10:29:02 all done (646 s)

```
KNOWN(C-184, T-193, T-195, T-200) corpus   5 known; rows: 98 of 103 pass; 5 expected failures of a deviation row (exit 0) (92 s)
FAIL                         gates    1 unexpected; gates in force and stage gates: 169 passed, 2 failed, 0 skipped (long) (554 s)
KNOWN(309)                   lib      1 known; files: 25 passed, 1 failed of 26 (111 s)
```

## corpus: KNOWN(C-184, T-193, T-195, T-200)

- 5 known; 92 s; logs `/p/projects/coen/julia-trait-bound/wt/ne3-exp/implementation/oracle-runs/ne3-checks/corpus*`
- rows: 98 of 103 pass; 5 expected failures of a deviation row (exit 0)
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-193 (1): `X14 XFAIL (T-193)`
- Known, T-195 (1): `Z9 XFAIL (T-195)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`

## gates: FAIL

- 1 unexpected; 554 s; logs `/p/projects/coen/julia-trait-bound/wt/ne3-exp/implementation/oracle-runs/ne3-checks/gates*`
- gates in force and stage gates: 169 passed, 2 failed, 0 skipped (long)
- **Unexpected (1):**
  - `FAIL n36_library_deep.jl (exit 1)`
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## lib: KNOWN(309)

- 1 known; 111 s; logs `/p/projects/coen/julia-trait-bound/wt/ne3-exp/implementation/oracle-runs/ne3-checks/lib*`
- files: 25 passed, 1 failed of 26
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

