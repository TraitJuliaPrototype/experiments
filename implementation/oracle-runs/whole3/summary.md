# Oracles: whole3

Heads: julia b64539c18c (wt/whole-julia) TraitWorld d30f4a8 experiments 188e73b5 vanilla 45b6d15e34

Run: :45:28+01:00 csp14c10 job 4161858 load 18.96 8.03 9.02 | julia b64539c18c (wt/whole-julia) TraitWorld d30f4a8 experiments 188e73b5 vanilla 45b6d15e34 | corpus | # oracles whole3 2026-12-25T15:45:28+01:00 csp14c10 job 4161854 load 18.96 8.03 9.02 | julia b64539c18c (wt/whole-julia) TraitWorld d30f4a8 experiments 188e73b5 vanilla 45b6d15e34 | gates | 15:47:09 all done (103 s) | 15:48:26 all done (178 s) | 15:49:42 all done (254 s) | 15:49:50 all done (262 s) | 15:53:08 all done (462 s) | 15:54:39 all done (551 s) | 15:56:46 all done (678 s) | 15:59:10 all done (824 s) | 16:00:32 all done (904 s)

```
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 14689 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0) (904 s)
```

## scan: KNOWN(E-615)

- 2 known; 904 s; logs `/p/projects/coen/julia-trait-bound/wt/whole-root/experiments/implementation/oracle-runs/whole3/scan*`
- heads of this verdict: julia b64539c18c TraitWorld d30f4a8 experiments 188e73b5
- corpus: phiscan: 14689 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0)
- table: phiscan: 5728 codes, 0 sites (0 disjoint, 0 wider), 64 tested, 48 optional (exit 0)
- report: phiscan: 9873 codes, 0 sites (0 disjoint, 0 wider), 70 tested, 49 optional (exit 0)
- plot: phiscan: 6998 codes, 0 sites (0 disjoint, 0 wider), 56 tested, 46 optional (exit 0)
- ode: phiscan: 12107 codes, 2 sites (0 disjoint, 2 wider), 90 tested, 47 optional (exit 0)
- lib: phiscan: 3519 codes, 0 sites (0 disjoint, 0 wider), 93 tested, 58 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`

