# Oracles: chk1

Heads: julia 989ee30f56 (wt/ftb-julia2) TraitWorld a431829 experiments f8daf63b vanilla 45b6d15e34

Run:  01:21:49 all done (151 s) | # oracles chk1 2026-12-24T01:22:45+01:00 csp14c16 job 4142662 load 35.36 34.84 41.92 | julia 989ee30f56 (wt/ftb-julia2) TraitWorld a431829 experiments f8daf63b vanilla 45b6d15e34 | scan | # oracles chk1 2026-12-24T01:22:46+01:00 csp14c13 job 4142661 load 28.37 24.87 31.40 | julia 989ee30f56 (wt/ftb-julia2) TraitWorld a431829 experiments f8daf63b vanilla 45b6d15e34 | record | 01:22:59 all done (221 s) | 01:23:08 all done (230 s) | 01:23:44 all done (266 s) | 01:23:58 all done (281 s) | 01:26:17 all done (420 s) | 01:27:56 all done (310 s) | 01:29:35 all done (410 s)

```
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 13400 codes, 0 sites (0 disjoint, 0 wider), 88 tested, 34 optional (exit 0) (410 s)
```

## scan: KNOWN(E-615)

- 2 known; 410 s; logs `/p/projects/coen/julia-trait-bound/wt/chk1-root/wt/chk1-exp/implementation/oracle-runs/chk1/scan*`
- heads of this verdict: julia 989ee30f56 TraitWorld a431829 experiments f8daf63b
- corpus: phiscan: 13400 codes, 0 sites (0 disjoint, 0 wider), 88 tested, 34 optional (exit 0)
- table: phiscan: 5015 codes, 0 sites (0 disjoint, 0 wider), 29 tested, 25 optional (exit 0)
- report: phiscan: 9026 codes, 0 sites (0 disjoint, 0 wider), 35 tested, 26 optional (exit 0)
- plot: phiscan: 6237 codes, 0 sites (0 disjoint, 0 wider), 31 tested, 24 optional (exit 0)
- ode: phiscan: 10691 codes, 2 sites (0 disjoint, 2 wider), 65 tested, 25 optional (exit 0)
- lib: phiscan: 2878 codes, 0 sites (0 disjoint, 0 wider), 74 tested, 37 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:333 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:333 | φ :: Type{<:Integer} | value :(%10) :: A`
- Exceptions that matched nothing (stale?): 301 `^scan (table|report): check \| disjoint \| MethodInstance for readtable\(::String, ::UInt8, ::Vector\{CSVColumn\}\) \| stmt [0-9]+ CSVCore\.jl:131 \|`

