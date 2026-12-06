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

GT-2's profile (`load_profile.sh <label> [K]`, `load_profile.jl`: a sampling profile at 250 µs of one load in K
fresh processes, strict mode off and on, by the outermost and innermost library frame and by the chain;
`logs/profile-a/`): strict mode's 185 samples (46 ms) are all in `_strict_at_load!`, in `apply_generic_reach`
under `_declared_result`, `_runtime_site` and the report: its load path ran through dispatch and was compiled at
each load. Compiled into the library's image (precompile statements in `src/TraitWorld.jl`, `contract`'s result
typed, a loop for a closure in `_declared_result`, `_kept_check_result` without the compiler's
`specialize_method`), E-558 again:

| run | without strict mode | with it | log |
|---|---|---|---|
| a: before | 257.7–259.5 ms | 302.1–307.2 ms (+17 %) | `logs/e558.log` |
| b: the first precompile statements | 246.5–253.4 ms | 274.7–277.5 ms (+10 %) | `logs/e558-b.log` |
| c: the typed `contract` result | 252.1–275.2 ms | 250.0–272.0 ms (noisy) | `logs/e558-c.log` |
| d: all of the load path | 256.0–260.4 ms | 258.0–260.9 ms (+0.5 %) | `logs/e558-d.log` |

## T-100's cycle, T-109's agreement, C-31's threads (2026-12-06, afternoon)

- `t100_cycle.jl`, `t100_cycle2.jl`: a method in fully typed mode and a plain method in one recursion cycle, the plain
  one passing a value typed `Any` to a method with one method that specializes. Before the fix the cycle did not raise,
  and `fully_typed` walked the parents' map of the cycle forever; after, both raise and report. The library's test:
  `test/fullytyped.jl` "a recursion cycle through plain code".
- `agree/compare.sh` (E-561): `fully_typed(main, (Vector{String},)).refusals` against a trimmed build's verifier
  errors, statement by statement. `compare.log` (the 8 programs of `w139/apps`) and `compare-w190apps.log` (the 5 of
  `agree/apps`): 13 of 13 the same.
- `t109_family.jl`, `t109_family2.jl`: a family's member that no image has checked, in the check and in a build. The
  closed check runs the member queue as the build's process does; `family_pass` and `family_fail` agree.
- C-31's threads: the gate `gates/n70_member_threads.jl` (two shapes, one and three threads) and the probes
  `n70b.jl` (closures spawned at top level) and `n70c.jl` (a function whose inferred result is a constant,
  run by two tasks). The chain of causes found, each by a trace: the session notes of the day.
