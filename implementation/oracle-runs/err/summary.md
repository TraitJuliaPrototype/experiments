# Oracles: err

Heads: julia 223f58fe67 (wt/err-julia) TraitWorld b627ed9 experiments 2770bf5c vanilla 45b6d15e34

Run: bf5c vanilla 45b6d15e34 | gates | # oracles err 2026-12-24T14:28:21+01:00 csp14c10 job 4155562 load 55.35 62.77 66.98 | julia 223f58fe67 (wt/err-julia) TraitWorld b627ed9 experiments 2770bf5c vanilla 45b6d15e34 | lib | # oracles err 2026-12-24T14:28:21+01:00 csp14c10 job 4155561 load 55.35 62.77 66.98 | julia 223f58fe67 (wt/err-julia) TraitWorld b627ed9 experiments 2770bf5c vanilla 45b6d15e34 | mbuilds | 14:29:52 all done (91 s) | 14:31:12 all done (171 s) | 14:35:40 all done (439 s) | 14:35:46 all done (445 s) | 14:39:52 all done (692 s) | 14:42:06 all done (826 s) | 14:43:54 all done (933 s)

```
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (265 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 13709 codes, 0 sites (0 disjoint, 0 wider), 92 tested, 35 optional (exit 0) (933 s)
```

## base: KNOWN(304)

- 2 known; 265 s; logs `/p/projects/coen/julia-trait-bound/wt/err-orc/wt/err-exp/implementation/oracle-runs/err/base*`
- heads of this verdict: julia 223f58fe67 TraitWorld b627ed9 experiments 2770bf5c
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(E-615)

- 2 known; 933 s; logs `/p/projects/coen/julia-trait-bound/wt/err-orc/wt/err-exp/implementation/oracle-runs/err/scan*`
- heads of this verdict: julia 223f58fe67 TraitWorld b627ed9 experiments 2770bf5c
- corpus: phiscan: 13709 codes, 0 sites (0 disjoint, 0 wider), 92 tested, 35 optional (exit 0)
- table: phiscan: 5540 codes, 0 sites (0 disjoint, 0 wider), 45 tested, 27 optional (exit 0)
- report: phiscan: 9606 codes, 0 sites (0 disjoint, 0 wider), 51 tested, 28 optional (exit 0)
- plot: phiscan: 6501 codes, 0 sites (0 disjoint, 0 wider), 36 tested, 25 optional (exit 0)
- ode: phiscan: 11749 codes, 2 sites (0 disjoint, 2 wider), 70 tested, 27 optional (exit 0)
- lib: phiscan: 2950 codes, 0 sites (0 disjoint, 0 wider), 76 tested, 37 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`

