# Oracles: open

Heads: julia c871c0bf98 (wt/result-julia) TraitWorld a4800b6 experiments 653249961+dirty vanilla 45b6d15e34

Run: wt/result-julia) TraitWorld a4800b6 experiments 653249961 vanilla 45b6d15e34 | gates corpus lib | 05:18:44 all done (855 s) | # oracles open 2027-01-02T05:24:17+01:00 csp14c05 job 4247448 load 28.09 24.87 20.01 | julia c871c0bf98 (wt/result-julia) TraitWorld a4800b6 experiments 653249961+dirty vanilla 45b6d15e34 | suites base scan sagc mbuilds | # oracles open 2027-01-02T05:24:17+01:00 csp14c05 job 4247447 load 28.09 24.87 20.01 | julia c871c0bf98 (wt/result-julia) TraitWorld a4800b6 experiments 653249961+dirty vanilla 45b6d15e34 | record | 05:29:24 all done (307 s) | 05:32:40 all done (503 s)

```
KNOWN(E-373)                 suites   2 known; tde (TDE aecc5dc): exit 0 |TraitDifferentialEquations tests passed (233 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (246 s)
KNOWN(E-615)                 scan     2 known; corpus: phiscan: 11396 codes, 0 sites (0 disjoint, 0 wider), 60 tested, 88 optional (exit 0) (249 s)
PASS                         sagc     14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0) (257 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (169 s)
```

## suites: KNOWN(E-373)

- 2 known; 233 s; logs `/p/projects/coen/julia-trait-bound/wt/noread-root/experiments/implementation/oracle-runs/open/suites*`
- heads of this verdict: julia c871c0bf98 TraitWorld a4800b6 experiments 653249961+dirty
- tde (TDE aecc5dc): exit 0 |TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport 15b52db): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## base: KNOWN(304)

- 2 known; 246 s; logs `/p/projects/coen/julia-trait-bound/wt/noread-root/experiments/implementation/oracle-runs/open/base*`
- heads of this verdict: julia c871c0bf98 TraitWorld a4800b6 experiments 653249961+dirty
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: KNOWN(E-615)

- 2 known; 249 s; logs `/p/projects/coen/julia-trait-bound/wt/noread-root/experiments/implementation/oracle-runs/open/scan*`
- heads of this verdict: julia c871c0bf98 TraitWorld a4800b6 experiments 653249961+dirty
- corpus: phiscan: 11396 codes, 0 sites (0 disjoint, 0 wider), 60 tested, 88 optional (exit 0)
- table: phiscan: 6865 codes, 0 sites (0 disjoint, 0 wider), 58 tested, 81 optional (exit 0)
- report: phiscan: 11058 codes, 0 sites (0 disjoint, 0 wider), 64 tested, 82 optional (exit 0)
- plot: phiscan: 7856 codes, 0 sites (0 disjoint, 0 wider), 56 tested, 79 optional (exit 0)
- ode: phiscan: 12418 codes, 2 sites (0 disjoint, 2 wider), 91 tested, 79 optional (exit 0)
- lib: phiscan: 4519 codes, 0 sites (0 disjoint, 0 wider), 66 tested, 92 optional (exit 0)
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:351 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:351 | φ :: Type{<:Integer} | value :(%10) :: A`

## sagc: PASS

- no failing item; 257 s; logs `/p/projects/coen/julia-trait-bound/wt/noread-root/experiments/implementation/oracle-runs/open/sagc*`
- heads of this verdict: julia c871c0bf98 TraitWorld a4800b6 experiments 653249961+dirty
- 14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0)

## mbuilds: PASS

- no failing item; 169 s; logs `/p/projects/coen/julia-trait-bound/wt/noread-root/experiments/implementation/oracle-runs/open/mbuilds*`
- heads of this verdict: julia c871c0bf98 TraitWorld a4800b6 experiments 653249961+dirty
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

