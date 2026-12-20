# Oracles: ne4-checks

Heads: julia f5889f50ce (wt/ne3-julia) TraitWorld 4e64f3d experiments ddb373e9 vanilla 45b6d15e34

Run: # oracles ne4-checks 2026-12-20T11:26:15+01:00 csp14c01 job 4093263 load 15.29 10.58 9.97 | julia f5889f50ce (wt/ne3-julia) TraitWorld 4e64f3d experiments ddb373e9 vanilla 45b6d15e34 | gates lib base | 11:35:45 all done (570 s)

```
KNOWN(289)                   gates    1 known; gates in force and stage gates: 170 passed, 1 failed, 0 skipped (long) (570 s)
KNOWN(309)                   lib      1 known; files: 25 passed, 1 failed of 26 (97 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (267 s)
```

## gates: KNOWN(289)

- 1 known; 570 s; logs `/p/projects/coen/julia-trait-bound/wt/ne4-exp/implementation/oracle-runs/ne4-checks/gates*`
- gates in force and stage gates: 170 passed, 1 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## lib: KNOWN(309)

- 1 known; 97 s; logs `/p/projects/coen/julia-trait-bound/wt/ne4-exp/implementation/oracle-runs/ne4-checks/lib*`
- files: 25 passed, 1 failed of 26
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

## base: KNOWN(304)

- 2 known; 267 s; logs `/p/projects/coen/julia-trait-bound/wt/ne4-exp/implementation/oracle-runs/ne4-checks/base*`
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

