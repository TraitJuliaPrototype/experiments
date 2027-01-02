# Oracles: merge5

Heads: julia c871c0bf98 (wt/result-julia) TraitWorld 21849c1 experiments b7bb8b7fc+dirty vanilla 45b6d15e34

Run: julia) TraitWorld 21849c1 experiments b7bb8b7fc+dirty vanilla 45b6d15e34 | gates | # oracles merge5 2027-01-02T01:34:26+01:00 csp14c10 job 4245813 load 24.01 25.59 34.69 | julia c871c0bf98 (wt/result-julia) TraitWorld 21849c1 experiments b7bb8b7fc+dirty vanilla 45b6d15e34 | lib suites mbuilds base scan | # oracles merge5 2027-01-02T01:34:26+01:00 csp14c11 job 4245814 load 17.46 43.30 47.52 | julia c871c0bf98 (wt/result-julia) TraitWorld 21849c1 experiments b7bb8b7fc+dirty vanilla 45b6d15e34 | corpus record sagc | 01:39:02 all done (276 s) | 01:45:02 all done (636 s) | 01:48:24 all done (839 s)

```
FAIL                         gates    1 unexpected; gates in force and stage gates: 370 passed, 2 failed, 0 skipped (long) (839 s)
```

## gates: FAIL

- 1 unexpected; 839 s; logs `/p/projects/coen/julia-trait-bound/wt/result-root/experiments/implementation/oracle-runs/merge5/gates*`
- heads of this verdict: julia c871c0bf98 TraitWorld 21849c1 experiments b7bb8b7fc+dirty
- gates in force and stage gates: 370 passed, 2 failed, 0 skipped (long)
- **Unexpected (1):**
  - `FAIL n430_a_place_that_holds_a_type.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`
- Exceptions that matched nothing (stale?): 289 `^FAIL n75_load_compiles\.jl \(exit 1\)$`

