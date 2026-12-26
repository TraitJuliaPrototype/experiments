# Oracles: edge

Heads: julia 89c4464655 (wt/edge-julia) TraitWorld 4e093c2 experiments cf375c872+dirty vanilla 45b6d15e34

Run: 5c872+dirty vanilla 45b6d15e34 | suites | # oracles edge 2026-12-25T23:55:04+01:00 csp14c02 job 4164004 load 81.37 85.00 85.64 | julia 89c4464655 (wt/edge-julia) TraitWorld 4e093c2 experiments cf375c872+dirty vanilla 45b6d15e34 | scan | # oracles edge 2026-12-25T23:55:06+01:00 csp14c05 job 4164003 load 39.99 44.30 39.17 | julia 89c4464655 (wt/edge-julia) TraitWorld 4e093c2 experiments cf375c872+dirty vanilla 45b6d15e34 | mbuilds | 23:58:04 all done (178 s) | 00:02:09 all done (693 s) | 00:02:41 all done (457 s) | 00:05:22 all done (886 s) | 00:08:59 all done (836 s) | 00:11:42 all done (998 s)

```
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 14691 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0) (998 s)
```

## scan: KNOWN(E-615)

- 2 known; 998 s; logs `/p/projects/coen/julia-trait-bound/wt/edge-root/experiments/implementation/oracle-runs/edge/scan*`
- heads of this verdict: julia 89c4464655 TraitWorld 4e093c2 experiments cf375c872+dirty
- corpus: phiscan: 14691 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0)
- table: phiscan: 5730 codes, 0 sites (0 disjoint, 0 wider), 64 tested, 48 optional (exit 0)
- report: phiscan: 9875 codes, 0 sites (0 disjoint, 0 wider), 70 tested, 49 optional (exit 0)
- plot: phiscan: 7000 codes, 0 sites (0 disjoint, 0 wider), 56 tested, 46 optional (exit 0)
- ode: phiscan: 11679 codes, 2 sites (0 disjoint, 2 wider), 91 tested, 46 optional (exit 0)
- lib: phiscan: 3450 codes, 0 sites (0 disjoint, 0 wider), 83 tested, 58 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`

