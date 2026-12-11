# FT-6d: the decisions on the review of FT-6c's choices (W-192)

Stage FT-6d of W-192: the main session's decisions on [the Opus review of FT-6c's choices](../../../writeup/reviews/2026-12-11-ft6c-choices.md),
built and checked. The decision rows: [the decision log](../../../writeup/record/decisions.md) §12 (items 2 to 4) and §15 (item 1).

The trees: julia `wt/ft3-julia` on branch `ft6d` (from `next` 5698a45a0c), the library `wt/ft3-tw` on branch `ft6d` (from
TraitWorld `unified` 2b4243b); then both merged into `next` and `unified` (fast-forward) and the round run on `julia-next`
and `TraitWorld/`.

| Item | What | Commits | Shown by |
|---|---|---|---|
| 1 | the member hook never runs while the task holds a runtime lock: dispatch there reads a kept answer or notes the member for the queue, drained outside the lock before the code runs; `jl_switch` refuses a switch under a runtime lock (compiler §10.4) | julia c799ff701d | gates `n92b_member_generator_yield` (one and two threads), `n92_member_generator` |
| 2 | rule 10 judged at the check signature, both directions; a fault at the kept forms reported once (traits §6.8); T-185 retired | TraitWorld 0942c01 | gate `n97_rule10_check_signature`; `test/declsigs.jl`, `test/callable.jl` |
| 3 | open issue 278's reasoning corrected; gate n95's closed site named C-180's interim, a case at a foreign call's result added (traits §14.3, §14.4; compiler C-180) | — | gate `n95_abstract_residual` |
| 4 | rule 19 reads the type tests met in Julia's code; a package declaring a type under a tested type has the entry checked again (traits §14.4); open issue 279 closed, T-186 for what stays | TraitWorld 2db891e | gate `n96_tested_type_net` |

## How to run

All on a compute node (`tools-local/onnode.sh`, QoS standby), after `source env.sh`; `ulimit -c 0`.

| Script | What |
|---|---|
| `build.sh [tree]` | build a julia tree (default `wt/ft3-julia`) |
| `round.sh <label> [steps…]` | `JT=<julia tree> LIB=<library tree>`: build, n70 8×, the gates (or `sel` with `GATES='…'`), the library's files one by one, the ODE port's suite, the forks' session check, the four programs trimmed |
| `libsome.sh <julia tree> <library tree> file.jl…` | some of the library's test files, each in a process of its own (included into `Main`: `declared.jl`'s test at line 63 fails there on the unchanged library too; the round uses `../ft3/libtests.jl`) |
| `switchcost.jl` | the cost of `jl_switch`'s net: two tasks yielding to each other, ns per switch, `-t 1` |
| `diag/t185.jl` | rule 10 at the check signature, both directions (the review's probe 2) |
| `diag/n95site.jl` | which value no build follows a fully typed package can read at an abstract type (a `ccall` result, a task's result) |
| `diag/tests279.jl`, `tests279b.jl`, `tests279c.jl` | which type tests at an abstract type the package check meets in Base's code at a variable |

## Results

### 2026-12-11: on the `ft6d` trees (julia `wt/ft3-julia` c799ff701d, TraitWorld `wt/ft3-tw` 0942c01, 2db891e)

Compute nodes csp14c01, csp14c03, QoS standby.

| Run | What | Result | Log |
|---|---|---|---|
| b1 | build | `BUILD EXIT 0`, 899 s | `logs/round-b1.log` |
| n92b on `next` 5698a45a0c (the expected failure) | the expansion's cases, yield and fail | one thread: hangs (killed after 100 s); two threads: signal 11 in `jl_lock_frame_push`; the constant case passes on both heads, also with its method marked foldable: the compiler does not evaluate a call whose answer is about a set, so 2 (d)'s defect stays reasoned | `logs/n92b-julia-next-3.log`, `logs/n92b-old.log` |
| n92b on c799ff701d | yield, fail, constant, one and two threads | 6 of 6; the check after the expansion and before the code; a failed check raises twice, the generated code never runs | `logs/n92b-ft3-julia-3.log` |
| a net case (dropped) | a function marked foldable that yields, evaluated by inference under its lock | refused on both heads by the pure callback's flag that a constant's evaluation sets: no path from Julia code reaches the new net | `logs/n92b-old.log`, `logs/n92b-s2.log` |
| switch cost | `switchcost.jl`, `-t 1`, two alternating rounds | 543, 553 ns per switch with the net; 565, 553 without: no cost | `logs/switchcost.log` |
| s1 | gates n92, n70, n24, n90, n91, n93, n95, n96 | pass (n92b in an earlier form: its net case) | `logs/sel-s1.log` |
| t185 | `diag/t185.jl` | `mapt`, `mapd!` in enforce mode: 6 within, 0 faults; `conv`, `wrapv`, `pick` (narrowed at a subtype of `Integer`) disjoint; `apply1` reported once at definition | `logs/t185-a.log` |
| tests279 | `diag/tests279*.jl` | 46 common generic calls: no test at an abstract type met in Base's code; Base's methods at `Any` with `isa` at an abstract type: 25, all at `DataType`, `Union`, `UnionAll`, `Type` but `functionloc` (`Function`); a plain package's `x isa Number` is listed | `logs/tests279*.log` |
| lib | `declsigs.jl`, `callable.jl`, `fullytyped.jl` | pass | `logs/lib-t185-a.log` |
