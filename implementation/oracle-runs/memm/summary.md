# Oracles: memm

Heads: julia e846fe6e54 (wt/mem-julia) TraitWorld 272ff7a experiments d0a6506dd vanilla 45b6d15e34

Run: d vanilla 45b6d15e34 | suites | # oracles memm 2026-12-26T03:04:01+01:00 csp14c10 job 4164722 load 22.72 8.05 5.69 | julia e846fe6e54 (wt/mem-julia) TraitWorld 272ff7a experiments d0a6506dd vanilla 45b6d15e34 | corpus | # oracles memm 2026-12-26T03:04:01+01:00 csp14c10 job 4164723 load 22.72 8.05 5.69 | julia e846fe6e54 (wt/mem-julia) TraitWorld 272ff7a experiments d0a6506dd vanilla 45b6d15e34 | gates | 03:07:02 all done (181 s) | 03:10:00 all done (359 s) | 03:11:32 all done (451 s) | 03:16:01 all done (720 s) | 03:18:09 all done (848 s) | 03:19:01 all done (900 s) | 03:19:40 all done (943 s)

```
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 14697 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0) (943 s)
PASS                         sagc     14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0) (258 s)
```

## scan: KNOWN(E-615)

- 2 known; 943 s; logs `/p/projects/coen/julia-trait-bound/wt/mem-root/experiments/implementation/oracle-runs/memm/scan*`
- heads of this verdict: julia e846fe6e54 TraitWorld 272ff7a experiments d0a6506dd
- corpus: phiscan: 14697 codes, 0 sites (0 disjoint, 0 wider), 102 tested, 55 optional (exit 0)
- table: phiscan: 6007 codes, 0 sites (0 disjoint, 0 wider), 64 tested, 48 optional (exit 0)
- report: phiscan: 10147 codes, 0 sites (0 disjoint, 0 wider), 70 tested, 49 optional (exit 0)
- plot: phiscan: 7006 codes, 0 sites (0 disjoint, 0 wider), 56 tested, 46 optional (exit 0)
- ode: phiscan: 11696 codes, 2 sites (0 disjoint, 2 wider), 91 tested, 46 optional (exit 0)
- lib: phiscan: 3454 codes, 0 sites (0 disjoint, 0 wider), 83 tested, 58 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:335 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:335 | φ :: Type{<:Integer} | value :(%10) :: A`

## sagc: PASS

- no failing item; 258 s; logs `/p/projects/coen/julia-trait-bound/wt/mem-root/experiments/implementation/oracle-runs/memm/sagc*`
- heads of this verdict: julia e846fe6e54 TraitWorld 272ff7a experiments d0a6506dd
- 14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0)

