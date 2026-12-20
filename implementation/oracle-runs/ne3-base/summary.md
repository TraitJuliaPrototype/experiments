# Oracles: ne3-base

Heads: julia f5889f50ce (wt/ne3-julia) TraitWorld 97924bc+dirty experiments b1c625bb vanilla 45b6d15e34

Run: # oracles ne3-base 2026-12-20T09:54:08+01:00 csp14c01 job 4092743 load 20.07 18.35 13.99 | julia f5889f50ce (wt/ne3-julia) TraitWorld 97924bc+dirty experiments b1c625bb vanilla 45b6d15e34 | base | 09:58:27 all done (259 s)

```
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (259 s)
```

## base: KNOWN(304)

- 2 known; 259 s; logs `/p/projects/coen/julia-trait-bound/wt/ne3-exp/implementation/oracle-runs/ne3-base/base*`
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

