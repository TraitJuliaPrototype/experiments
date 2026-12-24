# Oracles: sc2

Heads: julia 308e704cce (wt/chk4-julia) TraitWorld 8a2a157 experiments 47a48daf vanilla 45b6d15e34

Run: 94 load 77.73 76.24 66.49 | julia 308e704cce (wt/chk4-julia) TraitWorld 8a2a157 experiments 47a48daf vanilla 45b6d15e34 | lib mbuilds | # oracles sc2 2026-12-24T20:07:32+01:00 csp14c04 job 4158895 load 73.33 79.51 56.33 | julia 308e704cce (wt/chk4-julia) TraitWorld 8a2a157 experiments 47a48daf vanilla 45b6d15e34 | gates | # oracles sc2 2026-12-24T20:07:32+01:00 csp14c04 job 4158896 load 73.33 79.51 56.33 | julia 308e704cce (wt/chk4-julia) TraitWorld 8a2a157 experiments 47a48daf vanilla 45b6d15e34 | suites corpus | 20:08:36 all done (94 s) | 20:14:03 all done (390 s) | 20:19:14 all done (701 s)

```
KNOWN(E-373)                 suites   2 known; tde (TDE 7096a3a): exit 0 |TraitDifferentialEquations tests passed (202 s)
KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247) corpus   119 known; rows: 365 of 484 pass; 119 expected failures of a deviation row (exit 0) (701 s)
```

## suites: KNOWN(E-373)

- 2 known; 202 s; logs `/p/projects/coen/julia-trait-bound/wt/sc2-root/experiments/implementation/oracle-runs/sc2/suites*`
- heads of this verdict: julia 308e704cce TraitWorld 8a2a157 experiments 47a48daf
- tde (TDE 7096a3a): exit 0 |TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## corpus: KNOWN(450, 455, 484, C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206, T-208, T-215, T-246, T-247)

- 119 known; 701 s; logs `/p/projects/coen/julia-trait-bound/wt/sc2-root/experiments/implementation/oracle-runs/sc2/corpus*`
- heads of this verdict: julia 308e704cce TraitWorld 8a2a157 experiments 47a48daf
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

