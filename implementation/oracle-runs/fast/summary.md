# Oracles: fast

Heads: julia 42026c5a6d (wt/price-lab) TraitWorld 4e093c2 experiments b09f04fe2 vanilla 45b6d15e34

Run: 5b6d15e34 | mbuilds | # oracles fast 2026-12-26T00:03:11+01:00 csp14c07 job 4164034 load 28.30 22.03 16.33 | julia 42026c5a6d (wt/price-lab) TraitWorld 4e093c2 experiments b09f04fe2 vanilla 45b6d15e34 | record sagc | # oracles fast 2026-12-26T00:03:11+01:00 csp14c07 job 4164033 load 28.30 22.03 16.33 | julia 42026c5a6d (wt/price-lab) TraitWorld 4e093c2 experiments b09f04fe2 vanilla 45b6d15e34 | corpus | 00:06:06 all done (175 s) | 00:09:08 all done (357 s) | 00:10:46 all done (456 s) | 00:14:44 all done (693 s) | 00:16:45 all done (814 s) | 00:18:14 all done (904 s) | 00:18:54 all done (944 s)

```
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 14691 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0) (944 s)
```

## scan: KNOWN(E-615)

- 2 known; 944 s; logs `/p/projects/coen/julia-trait-bound/wt/firstuse-exp/implementation/oracle-runs/fast/scan*`
- heads of this verdict: julia 42026c5a6d TraitWorld 4e093c2 experiments b09f04fe2
- corpus: phiscan: 14691 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0)
- table: phiscan: 5730 codes, 0 sites (0 disjoint, 0 wider), 64 tested, 48 optional (exit 0)
- report: phiscan: 9875 codes, 0 sites (0 disjoint, 0 wider), 70 tested, 49 optional (exit 0)
- plot: phiscan: 7000 codes, 0 sites (0 disjoint, 0 wider), 56 tested, 46 optional (exit 0)
- ode: phiscan: 11679 codes, 2 sites (0 disjoint, 2 wider), 91 tested, 46 optional (exit 0)
- lib: phiscan: 3450 codes, 0 sites (0 disjoint, 0 wider), 83 tested, 58 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:335 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:335 | φ :: Type{<:Integer} | value :(%10) :: A`

