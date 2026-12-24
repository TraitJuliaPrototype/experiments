# Oracles: sc2

Heads: julia 308e704cce (wt/chk4-julia) TraitWorld 5512e09 experiments 194f68be+dirty vanilla 45b6d15e34

Run: 108.48 | julia 308e704cce (wt/chk4-julia) TraitWorld 5512e09 experiments 194f68be+dirty vanilla 45b6d15e34 | lib mbuilds | # oracles sc2 2026-12-24T19:42:10+01:00 csp14c02 job 4158754 load 44.37 41.67 41.34 | julia 308e704cce (wt/chk4-julia) TraitWorld 5512e09 experiments 194f68be+dirty vanilla 45b6d15e34 | suites corpus | # oracles sc2 2026-12-24T19:42:10+01:00 csp14c04 job 4158756 load 20.73 19.56 22.35 | julia 308e704cce (wt/chk4-julia) TraitWorld 5512e09 experiments 194f68be+dirty vanilla 45b6d15e34 | gates | 19:44:50 all done (161 s) | 19:49:37 all done (447 s) | 19:54:21 all done (731 s)

```
FAIL                         suites   1 unexpected; tde (TDE 7096a3a): exit 1 | (291 s)
KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247) corpus   119 known; rows: 365 of 484 pass; 119 expected failures of a deviation row (exit 0) (731 s)
```

## suites: FAIL

- 1 unexpected; 291 s; logs `/p/projects/coen/julia-trait-bound/wt/sc2-root/experiments/implementation/oracle-runs/sc2/suites*`
- heads of this verdict: julia 308e704cce TraitWorld 5512e09 experiments 194f68be+dirty
- tde (TDE 7096a3a): exit 1 |
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- **Unexpected (1):**
  - `tde exit 1:  `
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## corpus: KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247)

- 119 known; 731 s; logs `/p/projects/coen/julia-trait-bound/wt/sc2-root/experiments/implementation/oracle-runs/sc2/corpus*`
- heads of this verdict: julia 308e704cce TraitWorld 5512e09 experiments 194f68be+dirty
- rows: 365 of 484 pass; 119 expected failures of a deviation row (exit 0)
- Known, 450 (1): `K42 XFAIL (450)`
- Known, 455 (1): `K40 XFAIL (455)`
- Known, 484 (5): `K43 XFAIL (484)`; `K44 XFAIL (484)`; `K45 XFAIL (484)` …
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-193 (1): `X14 XFAIL (T-193)`
- Known, T-195 (1): `Z9 XFAIL (T-195)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`
- Known, T-203 (1): `RS5 XFAIL (T-203)`
- Known, T-204 (1): `Q20 XFAIL (T-204)`
- Known, T-205 (2): `RV2 XFAIL (T-205)`; `RV2B XFAIL (T-205)`
- Known, T-206 (1): `RV6 XFAIL (T-206)`
- Known, T-208 (7): `E7A2 XFAIL (T-208)`; `E7A3 XFAIL (T-208)`; `E7A5 XFAIL (T-208)` …
- Known, T-215 (28): `K11 XFAIL (T-215)`; `K13 XFAIL (T-215)`; `K14 XFAIL (T-215)` …
- Known, T-246 (3): `M12 XFAIL (T-246)`; `M16 XFAIL (T-246)`; `M17 XFAIL (T-246)`
- Known, T-247 (64): `CB1 XFAIL (T-247)`; `CB4 XFAIL (T-247)`; `CB12 XFAIL (T-247)` …

