# Oracles: fast2

Heads: julia fb7cd8f45d (wt/price-lab) TraitWorld 4e093c2 experiments de3ee4551 vanilla 45b6d15e34

Run: lla 45b6d15e34 | mbuilds | # oracles fast2 2026-12-26T00:47:12+01:00 csp14c07 job 4164232 load 32.80 11.17 6.63 | julia fb7cd8f45d (wt/price-lab) TraitWorld 4e093c2 experiments de3ee4551 vanilla 45b6d15e34 | suites | # oracles fast2 2026-12-26T00:47:12+01:00 csp14c07 job 4164231 load 32.80 11.17 6.63 | julia fb7cd8f45d (wt/price-lab) TraitWorld 4e093c2 experiments de3ee4551 vanilla 45b6d15e34 | record | 00:50:11 all done (179 s) | 00:53:30 all done (381 s) | 00:54:45 all done (453 s) | 00:58:43 all done (693 s) | 01:00:54 all done (822 s) | 01:02:12 all done (902 s) | 01:02:38 all done (928 s)

```
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 14691 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0) (928 s)
```

## scan: KNOWN(E-615)

- 2 known; 928 s; logs `/p/projects/coen/julia-trait-bound/wt/fast-root/experiments/implementation/oracle-runs/fast2/scan*`
- heads of this verdict: julia fb7cd8f45d TraitWorld 4e093c2 experiments de3ee4551
- corpus: phiscan: 14691 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0)
- table: phiscan: 5730 codes, 0 sites (0 disjoint, 0 wider), 64 tested, 48 optional (exit 0)
- report: phiscan: 9875 codes, 0 sites (0 disjoint, 0 wider), 70 tested, 49 optional (exit 0)
- plot: phiscan: 7000 codes, 0 sites (0 disjoint, 0 wider), 56 tested, 46 optional (exit 0)
- ode: phiscan: 11677 codes, 2 sites (0 disjoint, 2 wider), 91 tested, 46 optional (exit 0)
- lib: phiscan: 3450 codes, 0 sites (0 disjoint, 0 wider), 83 tested, 58 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:335 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:335 | φ :: Type{<:Integer} | value :(%10) :: A`

