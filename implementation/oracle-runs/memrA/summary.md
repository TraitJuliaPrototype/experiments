# Oracles: memrA

Heads: julia 66b587267b (wt/memr-julia) TraitWorld 60ffa2a experiments d7a71f562+dirty vanilla 45b6d15e34

Run: t/memr-julia) TraitWorld 60ffa2a experiments d7a71f562+dirty vanilla 45b6d15e34 | mbuilds | # oracles memrA 2026-12-26T08:33:29+01:00 csp14c06 job 4165843 load 52.33 46.26 43.43 | julia 66b587267b (wt/memr-julia) TraitWorld 60ffa2a experiments d7a71f562+dirty vanilla 45b6d15e34 | scan sagc | # oracles memrA 2026-12-26T08:33:29+01:00 csp14c07 job 4165845 load 40.54 39.41 36.86 | julia 66b587267b (wt/memr-julia) TraitWorld 60ffa2a experiments d7a71f562+dirty vanilla 45b6d15e34 | corpus | 08:36:24 all done (175 s) | 08:40:36 all done (427 s) | 08:43:33 all done (604 s) | 08:49:46 all done (977 s)

```
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 14680 codes, 0 sites (0 disjoint, 0 wider), 100 tested, 55 optional (exit 0) (977 s)
PASS                         sagc     14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0) (294 s)
```

## scan: KNOWN(E-615)

- 2 known; 977 s; logs `/p/projects/coen/julia-trait-bound/wt/memr-root/experiments/implementation/oracle-runs/memrA/scan*`
- heads of this verdict: julia 66b587267b TraitWorld 60ffa2a experiments d7a71f562+dirty
- corpus: phiscan: 14680 codes, 0 sites (0 disjoint, 0 wider), 100 tested, 55 optional (exit 0)
- table: phiscan: 6011 codes, 0 sites (0 disjoint, 0 wider), 64 tested, 48 optional (exit 0)
- report: phiscan: 10151 codes, 0 sites (0 disjoint, 0 wider), 70 tested, 49 optional (exit 0)
- plot: phiscan: 7010 codes, 0 sites (0 disjoint, 0 wider), 56 tested, 46 optional (exit 0)
- ode: phiscan: 11699 codes, 2 sites (0 disjoint, 2 wider), 91 tested, 46 optional (exit 0)
- lib: phiscan: 3466 codes, 0 sites (0 disjoint, 0 wider), 81 tested, 58 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:335 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:335 | φ :: Type{<:Integer} | value :(%10) :: A`

## sagc: PASS

- no failing item; 294 s; logs `/p/projects/coen/julia-trait-bound/wt/memr-root/experiments/implementation/oracle-runs/memrA/sagc*`
- heads of this verdict: julia 66b587267b TraitWorld 60ffa2a experiments d7a71f562+dirty
- 14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0)

