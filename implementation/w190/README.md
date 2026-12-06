# W-190: fully typed mode, strict mode and the build's check agree

The work after the question of how fully typed mode and strict mode relate (2026-12-06): traits T-100, T-109, T-112,
T-122, T-129 and compiler C-103. Each probe runs on a compute node (`tools-local/onnode.sh`).

- `t100_probe.jl`: four plain callees of a method in fully typed mode, each with a call a build refuses. Does
  `@enforce_fully_typed` raise, does `fully_typed` report? Before `nodyncall` was read from the optimized code, the
  fourth (a value typed `Any` passed to a method with one method that specializes) did not raise; the build's check
  refused it, as vanilla Julia leaves the call to dispatch.
- `t100_probe2.jl`: the four again, and an operation on a value known by its trait past the split's candidates, one
  member's method leaving a call to dispatch.
- `t100_typed.jl`: `code_typed` of the fourth case, on `next` and on vanilla v1.13.2: both leave `hh(::Any)` dynamic.
- E-558 (registry): strict mode's cost at TraitTables with TraitCSV's load once the kept instances answer.

## Results (2026-12-06)

| probe | before | after |
|---|---|---|
| `t100_probe.jl` f1–f3 | raise, reported | raise, reported |
| `t100_probe.jl` f4 | reported, not raised | raises, reported |
| `t100_probe2.jl` `through5` | — | raises, reported |

E-558 (`e558.sh`, `logs/e558.log`, a compute node at load 41–45 of 128): TraitTables with TraitCSV load in
257.7–259.5 ms without strict mode and 302.1–307.2 ms with it (+17 %; E-516 +40 %). Counted in a separate strict
load: the 25 checked calls are all answered by their kept instances, none inferred again.
