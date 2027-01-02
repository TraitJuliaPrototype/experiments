# Oracles: openfix

Heads: julia c871c0bf98 (wt/result-julia) TraitWorld e790344 experiments 2b01256a1+dirty vanilla 45b6d15e34

Run: /result-julia) TraitWorld e790344 experiments 5b1b20c28+dirty vanilla 45b6d15e34 | gates corpus lib | 08:08:05 all done (929 s) | # oracles openfix 2027-01-02T08:08:45+01:00 csp14c02 job 4248994 load 33.21 43.78 45.19 | julia c871c0bf98 (wt/result-julia) TraitWorld e790344 experiments 2b01256a1+dirty vanilla 45b6d15e34 | record | # oracles openfix 2027-01-02T08:09:46+01:00 csp14c02 job 4248995 load 29.69 40.87 44.10 | julia c871c0bf98 (wt/result-julia) TraitWorld e790344 experiments 2b01256a1+dirty vanilla 45b6d15e34 | suites base mbuilds | 08:13:54 all done (309 s) | 08:18:20 all done (514 s)

```
KNOWN(E-373)                 suites   2 known; tde (TDE aecc5dc): exit 0 |TraitDifferentialEquations tests passed (330 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (246 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (184 s)
```

## suites: KNOWN(E-373)

- 2 known; 330 s; logs `/p/projects/coen/julia-trait-bound/wt/noread-root/experiments/implementation/oracle-runs/openfix/suites*`
- heads of this verdict: julia c871c0bf98 TraitWorld e790344 experiments 2b01256a1+dirty
- tde (TDE aecc5dc): exit 0 |TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport 15b52db): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## base: KNOWN(304)

- 2 known; 246 s; logs `/p/projects/coen/julia-trait-bound/wt/noread-root/experiments/implementation/oracle-runs/openfix/base*`
- heads of this verdict: julia c871c0bf98 TraitWorld e790344 experiments 2b01256a1+dirty
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## mbuilds: PASS

- no failing item; 184 s; logs `/p/projects/coen/julia-trait-bound/wt/noread-root/experiments/implementation/oracle-runs/openfix/mbuilds*`
- heads of this verdict: julia c871c0bf98 TraitWorld e790344 experiments 2b01256a1+dirty
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

