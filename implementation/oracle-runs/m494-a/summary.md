# Oracles: m494-a

Heads: julia 4cb65fabec (wt/m494-julia) TraitWorld 4cdd2d5 experiments 4e733527 vanilla 45b6d15e34

Run: # oracles m494-a 2026-12-23T06:52:36+01:00 csp14c04 job 4133533 load 93.46 92.18 88.61 | julia 4cb65fabec (wt/m494-julia) TraitWorld 4cdd2d5 experiments 4e733527 vanilla 45b6d15e34 | gates base lib | 07:01:42 all done (546 s)

```
KNOWN(289)                   gates    1 known; gates in force and stage gates: 207 passed, 1 failed, 0 skipped (long) (546 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (272 s)
KNOWN(309)                   lib      1 known; files: 25 passed, 1 failed of 26 (89 s)
```

## gates: KNOWN(289)

- 1 known; 546 s; logs `/p/projects/coen/julia-trait-bound/wt/m494-exp/implementation/oracle-runs/m494-a/gates*`
- heads of this verdict: julia 4cb65fabec TraitWorld 4cdd2d5 experiments 4e733527
- gates in force and stage gates: 207 passed, 1 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## base: KNOWN(304)

- 2 known; 272 s; logs `/p/projects/coen/julia-trait-bound/wt/m494-exp/implementation/oracle-runs/m494-a/base*`
- heads of this verdict: julia 4cb65fabec TraitWorld 4cdd2d5 experiments 4e733527
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## lib: KNOWN(309)

- 1 known; 89 s; logs `/p/projects/coen/julia-trait-bound/wt/m494-exp/implementation/oracle-runs/m494-a/lib*`
- heads of this verdict: julia 4cb65fabec TraitWorld 4cdd2d5 experiments 4e733527
- files: 25 passed, 1 failed of 26
- Known, 309 (1): `FAIL declsigs.jl (exit 1)`

