# FT-6c: the decisions on the review of 2026-12-11 (W-192)

Stage FT-6c of W-192: the main session's decisions on [the Opus review of 2026-12-11](../../../writeup/reviews/2026-12-11-gt40-c179-275-278.md)
(GT-40's decision, C-179's rule, open issues 275 and 278), built and checked. The decision rows: [the decision log](../../../writeup/record/decisions.md)
§7, §12, §15.

The trees: julia `wt/ft3-julia` on branch `ft6c` (from `next` 09dac375bd), the library `wt/ft3-tw` on branch `ft6c` (from
TraitWorld `unified` 455c975); then both merged into `next` and `unified` (fast-forward) and the round run on `julia-next`
and `TraitWorld/`.

| Item | What | Commits | Shown by |
|---|---|---|---|
| 1 | a closed build refuses a member by use whose method's result is disjoint from an operation's declared result, named; a wider one keeps the assertion (compiler §7.6) | julia df87a8d3cd | gate `n89_declared_disjoint` |
| 2 (a) | a member's use noted in every frame, the IR interpreter's against the enclosing frame's code (compiler §10.4) | julia 7c80175658 | gate `n90_member_irinterp` |
| 2 (b) | an ending of code not yet filled kept on the code and applied at its fill and update | julia 5698a45a0c | gate `n91_member_unfilled` |
| 2 (c) | the hook runs with a pure callback's restriction lifted; the queue drained everywhere but in a finalizer | julia 5698a45a0c | gate `n92_member_generator` |
| 2 (d) | the text: inference never calls the hook itself; code it evaluates dispatches as any code does | — | gate `n70_member_threads` (its constant case) |
| 3 | open issue 275 rejected; a `where` variable only a `Callable`'s inputs name, used as a value, reported where defined (traits §9) | TraitWorld a065e46, 2b4243b | `test/callable.jl`; gates n82 to n84 follow the design |
| 4 | open issue 278, the narrow reading: no method of another owner's function final in the package check (traits §14.3, §14.4); T-184 retired | julia 9262acc035, TraitWorld 8b01f2f | gate `n95_abstract_residual` |

## How to run

All on a compute node (`tools-local/onnode.sh`, QoS standby), after `source env.sh`; `ulimit -c 0`.

| Script | What |
|---|---|
| `build.sh [tree]` | build a julia tree (default `wt/ft3-julia`) |
| `round.sh <label> [steps…]` | `JT=<julia tree> LIB=<library tree>`: build, n70 8×, the gates (or `sel` with `GATES='…'`), the library's files one by one, the ODE port's suite, the forks' session check, the four programs trimmed |

## Results

### 2026-12-11: on the `ft6c` trees (julia `wt/ft3-julia` 5698a45a0c, TraitWorld `wt/ft3-tw`)

Compute nodes csp14c01, csp14c02, QoS standby, load 15 to 70.

| Round | What | Result | Log |
|---|---|---|---|
| s1 | the concerned gates | 9 of 15: n91 (its count: an earlier inference drained the notes), n92 (dispatch below), n95 (the gate's output hidden), n82 to n84 (`mymap` bound by `::Type{S}`: T-185) | `logs/sel-s1.log` |
| diag1 to diag3 | probes (`diag/`) | a generator's call at a value typed `Any` asks no hook in any compiled code, on `next` 09dac375bd too: the inliner splits it by `isa` at the set (C-190); rule 10's check reports a `Callable` method bound by another argument as `Any` at its kept forms (T-185, `diag/t185.jl`); rule 8 keeps an abstract type that is no trait inside a fully typed package | `logs/diag1.log` to `diag3.log` |
| s2, s3 | the changed gates, the library's files | n82 to n84 (the box at a stated signature), n91, n92 pass; n95: a residual listed, no finding with a method that only changes the result (rule 15) | `logs/sel-s2.log`, `sel-s3.log`, `libeach-s3.log` |
| diag `n95dbg3.jl` | six methods under the abstract type | the call stays dynamic; the package check refuses it; rule 19 reports the entry through the residual | — |

### 2026-12-11: the merged heads (julia `next` 5698a45a0c, TraitWorld `unified` 18959c6, then 2b4243b)

| Round | Check | Result | Log |
|---|---|---|---|
| m1 | build | `BUILD EXIT 0`, 920 s | `logs/round-m1.log` |
| m1 | the gates (TraitWorld 18959c6) | 128 of 130, stage gates 9 of 9: n36 (the new check outside the deep class), n95 (its session part loaded the package with six methods) | `logs/gates-m1.log` |
| m1 | gate n70 8×, its closures case 8× | 8 of 8, 8 of 8 | `logs/n70-m1.log` |
| m1 | the library's files (2b4243b) | 26 of 26 | `logs/libeach-m1.log` |
| m1 | the ODE port's suite | passes | `logs/tde-m1.log` |
| m1 | the forks' session check | pass | `logs/forks-m1.log` |
| m1 | the four programs trimmed | table, report, plot, ode: 0 errors each, each output (and PNG) the session's; 4.5, 7.2, 6.8, 6.5 MB, as FT-6b's m3 | `../w158/logs/m-builds-ft6c-m1.log` |
| m1 | static check of GC roots, `gf.c` | 0 findings | `logs/sagc-gf-m1.log` |
| m2 | the gates (TraitWorld 2b4243b) | **130 of 130, stage gates 9 of 9** | `logs/gates-m2.log` |
