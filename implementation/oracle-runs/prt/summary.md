# Oracles: prt

Heads: julia 308e704cce (wt/chk4-julia) TraitWorld abfb221 experiments 3fb4d2cc+dirty vanilla 45b6d15e34

Run: 308e704cce (wt/chk4-julia) TraitWorld abfb221 experiments 3fb4d2cc+dirty vanilla 45b6d15e34 | lib | 18:47:14 all done (100 s) | 18:52:54 all done (441 s) | # oracles prt 2026-12-24T18:55:28+01:00 csp14c02 job 4158334 load 42.36 42.59 40.82 | julia 308e704cce (wt/chk4-julia) TraitWorld abfb221 experiments 3fb4d2cc+dirty vanilla 45b6d15e34 | mbuilds | # oracles prt 2026-12-24T18:55:28+01:00 csp14c03 job 4158335 load 89.88 93.35 93.37 | julia 308e704cce (wt/chk4-julia) TraitWorld abfb221 experiments 3fb4d2cc+dirty vanilla 45b6d15e34 | suites | 18:58:25 all done (177 s) | 19:02:18 all done (410 s)

```
FAIL                         suites   1 unexpected; tde (TDE 21797a5): exit 1 |ERROR: LoadError: Some tests did not pass: 7 passed, 3 failed, 0 errored, 0 broken. (410 s)
```

## suites: FAIL

- 1 unexpected; 410 s; logs `/p/projects/coen/julia-trait-bound/wt/prt-root/experiments/implementation/oracle-runs/prt/suites*`
- heads of this verdict: julia 308e704cce TraitWorld abfb221 experiments 3fb4d2cc+dirty
- tde (TDE 21797a5): exit 1 |ERROR: LoadError: Some tests did not pass: 7 passed, 3 failed, 0 errored, 0 broken.
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- **Unexpected (1):**
  - `tde exit 1: ERROR: LoadError: Some tests did not pass: 7 passed, 3 failed, 0 errored, 0 broken. `
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

