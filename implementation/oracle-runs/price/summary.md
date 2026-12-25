# Oracles: price

Heads: julia a6b536ed0e (wt/price-julia) TraitWorld 5df2936 experiments 9c38109f+dirty vanilla 45b6d15e34

Run: csp14c07 job 4162312 load 18.33 15.96 14.40 | julia a6b536ed0e (wt/price-julia) TraitWorld 5df2936 experiments 9c38109f+dirty vanilla 45b6d15e34 | record | # oracles price 2026-12-25T17:51:05+01:00 csp14c07 job 4162313 load 21.59 16.68 14.64 | julia a6b536ed0e (wt/price-julia) TraitWorld 5df2936 experiments 9c38109f+dirty vanilla 45b6d15e34 | sagc | 17:52:37 all done (99 s) | 17:53:53 all done (172 s) | 17:54:51 all done (226 s) | 17:55:21 all done (258 s) | 17:58:14 all done (434 s) | 18:00:35 all done (578 s) | 18:03:35 all done (759 s) | 18:04:42 all done (818 s) | 18:06:15 all done (913 s)

```
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 14698 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0) (913 s)
```

## scan: KNOWN(E-615)

- 2 known; 913 s; logs `/p/projects/coen/julia-trait-bound/wt/price-root/experiments/implementation/oracle-runs/price/scan*`
- heads of this verdict: julia a6b536ed0e TraitWorld 5df2936 experiments 9c38109f+dirty
- corpus: phiscan: 14698 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0)
- table: phiscan: 5743 codes, 0 sites (0 disjoint, 0 wider), 61 tested, 48 optional (exit 0)
- report: phiscan: 9805 codes, 0 sites (0 disjoint, 0 wider), 67 tested, 49 optional (exit 0)
- plot: phiscan: 6912 codes, 0 sites (0 disjoint, 0 wider), 56 tested, 46 optional (exit 0)
- ode: phiscan: 12241 codes, 2 sites (0 disjoint, 2 wider), 90 tested, 48 optional (exit 0)
- lib: phiscan: 3454 codes, 0 sites (0 disjoint, 0 wider), 83 tested, 58 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`

