# Oracles: m510r-fix

Heads: julia c7ca8b0cfd (wt/m510r-julia) TraitWorld e5e2a9a experiments d2cb692e vanilla 45b6d15e34

Run: # oracles m510r-fix 2026-12-23T11:36:01+01:00 csp14c03 job 4136043 load 44.55 44.97 46.49 | julia c7ca8b0cfd (wt/m510r-julia) TraitWorld e5e2a9a experiments d2cb692e vanilla 45b6d15e34 | gates lib sagc | 11:45:00 all done (539 s)

```
KNOWN(289)                   gates    1 known; gates in force and stage gates: 225 passed, 1 failed, 0 skipped (long) (539 s)
KNOWN(309)                   lib      1 known; files: 25 passed, 1 failed of 26 (90 s)
PASS                         sagc     11 files against 89d9f2c4a3: checked: 11 files; findings: 0 (exit 0) (243 s)
```

## gates: KNOWN(289)

- 1 known; 539 s; logs `/p/projects/coen/julia-trait-bound/wt/m510r-exp/implementation/oracle-runs/m510r-fix/gates*`
- heads of this verdict: julia c7ca8b0cfd TraitWorld e5e2a9a experiments d2cb692e
- gates in force and stage gates: 225 passed, 1 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## lib: KNOWN(309)

- 1 known; 90 s; logs `/p/projects/coen/julia-trait-bound/wt/m510r-exp/implementation/oracle-runs/m510r-fix/lib*`
- heads of this verdict: julia c7ca8b0cfd TraitWorld e5e2a9a experiments d2cb692e
- files: 25 passed, 1 failed of 26
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## sagc: PASS

- no failing item; 243 s; logs `/p/projects/coen/julia-trait-bound/wt/m510r-exp/implementation/oracle-runs/m510r-fix/sagc*`
- heads of this verdict: julia c7ca8b0cfd TraitWorld e5e2a9a experiments d2cb692e
- 11 files against 89d9f2c4a3: checked: 11 files; findings: 0 (exit 0)

