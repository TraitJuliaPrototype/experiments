# Oracles: merge6

Heads: julia c871c0bf98 (wt/result-julia) TraitWorld ec2d7dd experiments 869ce8f02+dirty vanilla 45b6d15e34

Run: esult-julia) TraitWorld ec2d7dd experiments 869ce8f02+dirty vanilla 45b6d15e34 | corpus | # oracles merge6 2027-01-02T01:57:44+01:00 csp14c11 job 4245952 load 19.22 22.84 32.74 | julia c871c0bf98 (wt/result-julia) TraitWorld ec2d7dd experiments 869ce8f02+dirty vanilla 45b6d15e34 | record | # oracles merge6 2027-01-02T01:57:44+01:00 csp14c11 job 4245950 load 19.22 22.84 32.74 | julia c871c0bf98 (wt/result-julia) TraitWorld ec2d7dd experiments 869ce8f02+dirty vanilla 45b6d15e34 | gates | 01:59:57 all done (133 s) | 02:02:46 all done (302 s) | 02:05:57 all done (496 s) | 02:11:39 all done (835 s)

```
FAIL                         gates    1 unexpected; gates in force and stage gates: 370 passed, 2 failed, 0 skipped (long) (835 s)
```

## gates: FAIL

- 1 unexpected; 835 s; logs `/p/projects/coen/julia-trait-bound/wt/result-root/experiments/implementation/oracle-runs/merge6/gates*`
- heads of this verdict: julia c871c0bf98 TraitWorld ec2d7dd experiments 869ce8f02+dirty
- gates in force and stage gates: 370 passed, 2 failed, 0 skipped (long)
- **Unexpected (1):**
  - `FAIL n86_base_declared.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`
- Exceptions that matched nothing (stale?): 289 `^FAIL n75_load_compiles\.jl \(exit 1\)$`

