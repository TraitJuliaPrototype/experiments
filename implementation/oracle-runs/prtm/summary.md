# Oracles: prtm

Heads: julia 308e704cce (wt/chk4-julia) TraitWorld d6c1e96 experiments bf5f8dcd vanilla 45b6d15e34

Run: .49 | julia 308e704cce (wt/chk4-julia) TraitWorld d6c1e96 experiments a73f5b4e vanilla 45b6d15e34 | record | # oracles prtm 2026-12-24T19:28:05+01:00 csp14c02 job 4158670 load 39.13 40.47 41.89 | julia 308e704cce (wt/chk4-julia) TraitWorld d6c1e96 experiments a73f5b4e vanilla 45b6d15e34 | suites | 19:34:29 all done (384 s) | 19:42:11 all done (850 s) | 19:44:19 all done (978 s) | # oracles prtm 2026-12-24T19:45:36+01:00 csp14c03 job 4158782 load 90.62 100.13 104.91 | julia 308e704cce (wt/chk4-julia) TraitWorld d6c1e96 experiments bf5f8dcd vanilla 45b6d15e34 | suites | 19:48:27 all done (171 s)

```
KNOWN(E-373)                 suites   2 known; tde (TDE 7096a3a): exit 0 |TraitDifferentialEquations tests passed (171 s)
```

## suites: KNOWN(E-373)

- 2 known; 171 s; logs `/p/projects/coen/julia-trait-bound/wt/prt-root/experiments/implementation/oracle-runs/prtm/suites*`
- heads of this verdict: julia 308e704cce TraitWorld d6c1e96 experiments bf5f8dcd
- tde (TDE 7096a3a): exit 0 |TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

