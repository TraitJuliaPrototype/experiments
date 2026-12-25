# Oracles: price

Heads: julia 0b4faef7e2 (wt/price-julia) TraitWorld 4e093c2 experiments df0f1f38+dirty vanilla 45b6d15e34

Run: ne (258 s) | 20:40:39 all done (400 s) | # oracles price 2026-12-25T20:43:49+01:00 csp14c06 job 4162998 load 56.67 52.35 45.63 | julia 0b4faef7e2 (wt/price-julia) TraitWorld 4e093c2 experiments df0f1f38+dirty vanilla 45b6d15e34 | suites | 20:43:49 all done (0 s) | # oracles price 2026-12-25T20:43:58+01:00 csp14c06 job 4163001 load 54.53 51.97 45.55 | julia 0b4faef7e2 (wt/price-julia) TraitWorld 4e093c2 experiments df0f1f38+dirty vanilla 45b6d15e34 | suites | 20:46:10 all done (734 s) | 20:46:50 all done (172 s) | 20:47:45 all done (819 s) | 20:48:39 all done (883 s) | 20:49:07 all done (902 s)

```
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 14691 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0) (902 s)
```

## scan: KNOWN(E-615)

- 2 known; 902 s; logs `/p/projects/coen/julia-trait-bound/wt/price-root/experiments/implementation/oracle-runs/price/scan*`
- heads of this verdict: julia 0b4faef7e2 TraitWorld 4e093c2 experiments df0f1f38+dirty
- corpus: phiscan: 14691 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0)
- table: phiscan: 5730 codes, 0 sites (0 disjoint, 0 wider), 64 tested, 48 optional (exit 0)
- report: phiscan: 9875 codes, 0 sites (0 disjoint, 0 wider), 70 tested, 49 optional (exit 0)
- plot: phiscan: 7000 codes, 0 sites (0 disjoint, 0 wider), 56 tested, 46 optional (exit 0)
- ode: phiscan: 11677 codes, 2 sites (0 disjoint, 2 wider), 91 tested, 46 optional (exit 0)
- lib: phiscan: 3450 codes, 0 sites (0 disjoint, 0 wider), 83 tested, 58 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`

