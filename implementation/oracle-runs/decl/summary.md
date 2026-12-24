# Oracles: decl

Heads: julia 50efc20728 (wt/decl-julia) TraitWorld 5757180 experiments 686a1d1c+dirty vanilla 45b6d15e34

Run: decl 2026-12-24T22:29:22+01:00 csp14c02 job 4159661 load 66.51 62.90 62.85 | julia 50efc20728 (wt/decl-julia) TraitWorld 5757180 experiments 686a1d1c+dirty vanilla 45b6d15e34 | lib | # oracles decl 2026-12-24T22:29:22+01:00 csp14c02 job 4159659 load 66.51 62.90 62.85 | julia 50efc20728 (wt/decl-julia) TraitWorld 5757180 experiments 686a1d1c+dirty vanilla 45b6d15e34 | suites | 22:31:19 all done (117 s) | 22:32:12 all done (171 s) | 22:33:39 all done (258 s) | 22:35:37 all done (375 s) | 22:37:15 all done (474 s) | 22:41:12 all done (711 s) | 22:43:23 all done (842 s) | 22:44:57 all done (936 s)

```
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 14120 codes, 0 sites (0 disjoint, 0 wider), 93 tested, 46 optional (exit 0) (936 s)
```

## scan: KNOWN(E-615)

- 2 known; 936 s; logs `/p/projects/coen/julia-trait-bound/wt/decl-root/experiments/implementation/oracle-runs/decl/scan*`
- heads of this verdict: julia 50efc20728 TraitWorld 5757180 experiments 686a1d1c+dirty
- corpus: phiscan: 14120 codes, 0 sites (0 disjoint, 0 wider), 93 tested, 46 optional (exit 0)
- table: phiscan: 5865 codes, 0 sites (0 disjoint, 0 wider), 42 tested, 38 optional (exit 0)
- report: phiscan: 9937 codes, 0 sites (0 disjoint, 0 wider), 48 tested, 39 optional (exit 0)
- plot: phiscan: 6807 codes, 0 sites (0 disjoint, 0 wider), 37 tested, 36 optional (exit 0)
- ode: phiscan: 12191 codes, 2 sites (0 disjoint, 2 wider), 71 tested, 38 optional (exit 0)
- lib: phiscan: 3397 codes, 0 sites (0 disjoint, 0 wider), 80 tested, 49 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`

