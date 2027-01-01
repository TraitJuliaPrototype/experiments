# Oracles: btime

Heads: julia 4be04f48fe (wt/btime-julia) TraitWorld 703a44e experiments a480f26d1+dirty vanilla 45b6d15e34

Run: # oracles btime 2027-01-01T23:20:10+01:00 csp14c06 job 4244549 load 52.75 54.60 52.15 | julia 4be04f48fe (wt/btime-julia) TraitWorld 703a44e experiments a480f26d1+dirty vanilla 45b6d15e34 | mbuilds lib gates sagc | 23:32:06 all done (716 s)

```
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (207 s)
PASS                         lib      files: 29 passed, 0 failed of 29 (133 s)
FAIL                         gates    3 unexpected; gates in force and stage gates: 351 passed, 5 failed, 0 skipped (long) (716 s)
PASS                         sagc     14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0) (345 s)
```

## mbuilds: PASS

- no failing item; 207 s; logs `/p/projects/coen/julia-trait-bound/wt/btime-root/experiments/implementation/oracle-runs/btime/mbuilds*`
- heads of this verdict: julia 4be04f48fe TraitWorld 703a44e experiments a480f26d1+dirty
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## lib: PASS

- no failing item; 133 s; logs `/p/projects/coen/julia-trait-bound/wt/btime-root/experiments/implementation/oracle-runs/btime/lib*`
- heads of this verdict: julia 4be04f48fe TraitWorld 703a44e experiments a480f26d1+dirty
- files: 29 passed, 0 failed of 29

## gates: FAIL

- 3 unexpected; 716 s; logs `/p/projects/coen/julia-trait-bound/wt/btime-root/experiments/implementation/oracle-runs/btime/gates*`
- heads of this verdict: julia 4be04f48fe TraitWorld 703a44e experiments a480f26d1+dirty
- gates in force and stage gates: 351 passed, 5 failed, 0 skipped (long)
- **Unexpected (3):**
  - `FAIL n144_member_failed_in_compile_variants.jl (exit 1)`
  - `FAIL n246_build_two_roles.jl (exit 1)`
  - `FAIL n271_a_quick_binary.jl (exit 1)`
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## sagc: PASS

- no failing item; 345 s; logs `/p/projects/coen/julia-trait-bound/wt/btime-root/experiments/implementation/oracle-runs/btime/sagc*`
- heads of this verdict: julia 4be04f48fe TraitWorld 703a44e experiments a480f26d1+dirty
- 14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0)

