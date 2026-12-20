# w352: no code resting on a failed member runs; a set's method's entry exact at the set's positions (findings 352, 357; E-706 to E-708)

The stage that fixes finding 352, a wrong value in a session (the triaged class: `1.5` returned by code inferred `Int64`
after the member's check failed), and narrows the cache invariant's form (finding 357, a cost). From the recheck of stage
w336b (`writeup/reviews/2026-12-20-w336b.md`, findings 1 and 2; its probes in [`../w336b-review/`](../w336b-review/README.md))
and stage w336b's own record of 352 ([`../w336b/README.md`](../w336b/README.md) §2, `dbg/thunk.jl`). Written while the
design documents are paused (`CLAUDE.md`): no reference, open issue, registry row or evidence row; the findings and the
rule choices are in §8 and §9.

- **Where 352 was** (§2): a top-level block with a loop is compiled as a thunk. Its inference emits the block and every
  callee it reaches to the JIT (`add_codeinsts_to_jit!`), and only then the queue's drain runs the member's check. The
  failure ends the callees' code, but not the block's: `invalidate_code_instance` returns at once for code with no method,
  so `member_end_resting_code` left the block's code valid. The compile's second inference found it in the block's cache,
  its drain failed nothing, and it was handed out; `jl_invoke` ran the module emitted before the drain, with `1.5` folded
  in. A block also keeps no edges (Julia stores none for top-level code), so the test for code resting on ended code
  misses a use the block folded through a callee (`func2`).
- **The fix** (julia `w352` 21ea90d40f off `next` 4d0484c6b0; `src/gf.c`, `src/toplevel.c`), §3: the compile hands out no
  code that rests on code a failed check ended; top-level code is ended by its own range, wherever its compile's queue
  failed a use, and inferred again from a copy of its source kept while the member hook is installed. 357: the entry of a
  method at a set is the call's own types at the set's positions only.
- **Status:** built and checked; stopped before the merge, for the review. Gates n142 to n144 fail on `next` and pass on
  the fix (§6). TraitWorld unchanged: `unified` 6243555, read from the detached worktree `wt/w352-tw` (the workspace's
  `TraitWorld` checkout moved to fcf25c3 during the stage).

## How to run

From the workspace root, `source env.sh`, on a compute node (`tools-local/onnode.sh -c 4 -m 24G -t 0:45:00 -- …`):

    bash experiments/implementation/w352/session.sh <label> <julia tree> <library tree> [way ...]   # E-706, logs/p352-<label>.log
    bash experiments/implementation/w352/p357.sh <label> <julia tree> <library tree>               # E-707, logs/p357-<label>.log
    bash experiments/implementation/w352/gates.sh <label> <julia tree> <library tree>              # n142 to n144, logs/gates-<label>.log
    bash experiments/implementation/w352/costab.sh <label> <tree A> <tree B> <library tree> [K]    # E-708, logs/costab-<label>.log
    bash experiments/implementation/w352/blocks.sh <label> <tree A> <tree B> <library tree> [K]    # E-708, logs/blocks-<label>.log
    experiments/tools/oracles/oracles.sh <julia tree> <label> [--quick]                          # OUT=…/w352/oracles-*, LIB=wt/w352-tw

- `prog/p352.jl <way>`: each way in a process of its own, its statements at top level as in the REPL. `session.sh` also
  runs `PkgW352` (`prog/pkgs/`, written to an image in the label's depot, then `prog/pkg352.jl` twice), the review's
  `../w336-review/prog/nsp347.jl nspfirst` twice, and stage w336b's `../w336b/dbg/thunk.jl` ways (`dbg<way>`).
- `prog/p357.jl`: the entries of a set's method with an unspecialized argument, at 200 `Val` types.
- `dbg/`: the runtime's trace used to locate 352 (`dbg/trace.patch` on `next`, a debugging build only;
  `dbg/tracefull.sh`, `dbg/tracethunk.sh`; logs `logs/tracefull-*.log`, `logs/tracethunk-*.log`).
- The builds named: `next` 4d0484c6b0 (`julia-next`); the fix 21ea90d40f (`wt/w352-julia`, branch `w352`; its logs say
  `4d0484c6b0*`, the build made before the commit from the same source). The trace logs are from debugging builds of
  the same tree: `trace` (the trace patch and 357's change), `fix1` to `fix3` (the fix as it was built up, §2).

## 1. The probe table (E-706)

`FW{P}` is a member of `Grow` whose `gsz` returns `1.5` where `::Int` is declared (its check fails); `GW{P}` passes.
`nsp(@nospecialize(x::Grow))` is inferred `Int64`; `nspf(n) = nsp(FW(n))`; `run1` catches and prints. "Compiled block": a
top-level block with a loop, compiled as a thunk and inferred before it runs. `logs/p352-next.log`, `logs/p352-fix.log`
(grep `p352: <way>:`, `variants: nspfirst:`, `thunk <way>:`).

| Case | The rule | `next` 4d0484c6b0 | The fix |
|---|---|---|---|
| `thunk`: the first use in a compiled block, twice | FW's `ImplementError`, first call and again | `1.5`, `1.5` | raises, raises |
| `thunkfunc`: the review's `func()` (a loop, then `run1(nspf, 3)`) called from a compiled block | the same | `1.5`, `1.5` | raises, raises |
| `thunkspec`: the same at a specialized method `nsf(x::Grow)` | the same | `1.5`, `1.5` | raises, raises |
| `thunkunboxed`: a caller `nsp(FW(n)) + 1` | the same; never a value of the failed member | `2.5`, `2.5` | raises, raises |
| `thunkconst`: a folded caller `constg() = constf() = nspf(3)` in a compiled block, caught there | the same | raises, raises | raises, raises |
| `thunkfunc2`: stage w336b's `func2` (a loop, then `nspf(3)`, no `try`) in a compiled block | the same, uncaught | prints `1.5`, `1.5` | raises uncaught |
| `second`: `thunkfunc`'s block, then an interpreted statement (`func()`, `invokelatest(func)`), then a second compiled block | every statement raises | `1.5`; raises; raises | raises; raises; raises |
| `direct`: `func()` compiled by dispatch from an interpreted statement | raises | raises, raises | raises, raises |
| `directconst`: the folded caller compiled by dispatch | raises | raises, raises | raises, raises |
| `latest`: `Base.invokelatest(func)` | raises | raises, raises | raises, raises |
| `init`: `PkgW352`'s `__init__` (`func()` twice, a compiled block evaluated there), then `func()` and `invokelatest(func)` | raises; GW `2` | raises everywhere; GW `2` | the same |
| `thunkctl`, `directctl`, the package's `funcg`: the controls, GW | `2` | `2`, `2` | `2`, `2` |
| `nsp347.jl nspfirst` (the review's case), two processes | raises; no cache entry | `1.5`, `1.5`; no entry | raises, raises; no entry |
| `dbg/thunk.jl` `loop`, `loopnoinline`, `func`, `funca`, `functhen` | raises | `1.5` each (`functhen`'s next statement raises) | raises each |
| `dbg/thunk.jl` `func2` | raises | `1.5`, `1.5` | raises uncaught |
| `dbg/thunk.jl` `plain` (interpreted) | raises | raises | raises |

In the `init` case the package's calls are checked at dispatch on both builds (`member checks: by the queue 0, at
dispatch 5`; finding 360).

## 2. Where it was

On `next` 4d0484c6b0 (`dbg/trace.patch`; `logs/tracefull-trace-thunkfunc.log`, `logs/tracefull-fix2-thunkfunc2.log`):

- **The block is compiled before its check.** `jl_toplevel_eval_flex` infers a block with a loop (`jl_type_infer`) and
  then invokes it. Inference (`typeinf_ext_toplevel`) emits the block's code and every code it reaches by `:invoke` to
  the JIT (`add_codeinsts_to_jit!`; each such instance's `invoke` is `jl_fptr_wait_for_compiled`) before it returns; the
  member noted while inferring `nsp(FW{Int64})` is checked by the drain after it (`jl_type_infer_policy`). `nspf`'s code
  is a constant `1.5` (`rettype_const=1.5000000000000000`, `logs/trace-trace-thunkfunc.log`, the first trace, whose
  printing of the instance overflowed the stack), and the callers fold it.
- **The failure did not end the block's code.** The drain fails FW, ends `nspf`'s code and, by backedges, `run1`'s and
  `func`'s (`[41095:41094]`). The block's code rests on them (`trace infer-drain again 1 ended 1`), so
  `member_end_resting_code` is called on it, but `invalidate_code_instance` returns at once for code whose instance has no
  method (`if (!jl_is_method(replaced_mi->def.method)) return; // shouldn't happen`): the block's range stays `[41123:-1]`.
- **The second inference handed it out.** `again` makes `jl_type_infer_policy` infer the block again; `typeinf_ext` finds
  the block's code in its cache, valid, and returns it; that pass's drain fails nothing (`again 0 ended 1`), so the code
  that rests on ended code is returned. `jl_invoke` finds it (`run-wait <thunk>`), compiles the module emitted before the
  drain, and runs it: `1.5`, and `1.5` again in the same block.
- **Top-level code keeps no edges.** Ending the block's code is not enough: Julia infers a block once, from a source its
  inference consumes (`retrieve_code_info`: "Inference may corrupt the src"; a second inference raised a `TypeError` in
  `InferenceState`, `logs/tracefull-fix1-thunkfunc.log`), and stores no edges for it (`finishinfer!`: "don't add
  backedges to toplevel method instance"). In `thunkfunc2` the block's only edges are `answer` and `say` at `Float64`
  (`trace   edge-other`): the use folded through `func2` leaves no trace, and `member_code_ended` answers no.
- **Only top-level code.** A function compiled by dispatch (`direct`, `latest`, `directconst`, `init`) was already
  ended with its callers and inferred again: its edges are stored, and its instance has a method. The reviewer's other
  questions: no native code of a method links an ended callee after the fix of the block (the old modules stay emitted,
  reached only from ended code); the code pointer kept outside its range was the block's own, in the block's cache.

## 3. The fix

julia `w352` 21ea90d40f, off `next` 4d0484c6b0; `src/gf.c`, `src/toplevel.c`. The rule of compiler §10.4 (a member whose
check fails is never used through the trait), with the rule choice of §9.

- **`member_end_resting_code` ends top-level code** by its own range (no method, no backedges): `[min:min-1]`.
- **The compile hands out no code that rests on ended code** (`jl_type_infer_policy`, after the drain): where the code
  it inferred rests on code a failed check ended (`member_code_ended`: its range or an edge's is empty), whichever drain
  ended it (this one, or an earlier one: `member_ended_any`), the code is ended and the compile infers again.
- **Top-level code** is ended wherever its compile's queue failed a use or waited for another task's checks (it keeps no
  edges, so what it folded is not recorded). It is not inferred again there; `jl_toplevel_eval_flex` infers the block
  again from a copy of its source (`jl_copy_ast`), taken before the first inference while the member hook is installed,
  until its code stands.
- **Plain code:** with no trait package loaded the hook is not installed: no copy is taken, no drain fails, and
  `member_ended_any` stays 0; a block is inferred once, as before. Each outermost inference reads one more flag.
- **357** (`cache_method`, `member_cache_sig`): where Julia would cache a call wider than its types (its compileable
  signature, with guards where another method meets it), the entry of a method at a set keeps the call's own types at each
  position whose declared type names a set (a variable's bounds and a vararg's element included) and takes Julia's types
  at the others. A vararg tail folded by Julia and typed by a set keeps the call's types throughout; the box's constructor
  too. The match's static parameters are the call's (Julia's condition for widening), so the entry serves only calls whose
  member pairs are this call's, all passed.

## 4. 357's entries (E-707)

`prog/p357.jl` (`logs/p357-next.log`, `logs/p357-fix.log`): 200 dynamic calls at 200 `Val` types.

| Method | `next` | The fix |
|---|---|---|
| `fs(x::Grow, @nospecialize(y))` (beside `fs(::Grow, ::Int)`) at GW | 200 entries | 1, `Tuple{typeof(fs), GW{Int64}, Any}` |
| `fs(GW, 5)` (the `Int` method, Julia's guard); `fs(FW, …)`; `fs(GV, Val(1))` | `3`; raises twice; `1` | `3`; raises twice; `1`, an entry of its own |
| `fv(v::Vector{<:Grow}, @nospecialize(y))` at `[GW]`; `fv([FW], …)` | 200 entries; raises | 1, `Tuple{typeof(fv), Vector{GW{Int64}}, Any}`; raises |
| `vs(x::Grow, ys...)` (the control: Julia caches it exact) | 200; raises at FW | 200; raises at FW |
| `fp(x, @nospecialize(y))`, no set (the control) | 1 | 1 |

## 5. The costs (E-708)

Both programs alternate the two builds process by process on one node (csp14c01, 4 cores; the node's load 61 to 67
from other jobs), K = 5 rounds, TraitWorld 6243555; `next` is `julia-next` 4d0484c6b0, the fix `wt/w352-julia` 21ea90d40f
(its logs `4d0484c6b0*`). Minimum to maximum over the rounds.

**357** (`costab.sh`, the review's `../w336b-review/prog/invariant.jl cost`; `logs/costab-ab.log`, grep `fs(::Grow`):
4,000 dynamic calls at 4,000 `Val` types never seen, then the same calls again (ms), and 2,000 calls at the failed member.

| Case | `next` | The fix |
|---|---|---|
| `fs(x::Grow, @nospecialize(y))`, first / again | 42.33–43.34 / 0.48–0.71 | 26.15–27.10 / 0.17–0.19 |
| live entries of `fs` | 4,000 | 1 |
| `vs(x::Grow, ys...)`, first / again (entries 4,000 on both) | 36.66–37.08 / 0.95–1.28 | 39.19–40.22 / 1.07–1.38 |
| `fp(x, @nospecialize(y))`, no set, first / again | 0.22–0.23 / 0.19–0.20 | 0.21 / 0.18–0.19 |
| a failed member's call in a loop, ns per call | 4,239–4,412 | 4,249–4,443 |

- `fs` is back at the review's figure for `w336` before the invariant (26.19–26.37 / 0.19–0.20,
  `../w336b-review/logs/costab-ab.log`): one entry per member type, the hits 2.6 to 3.7 times faster than on `next`.
- `vs` takes the same path on both builds after its first miss (Julia caches it exact: the could-join guard lookup
  gives up, and the instance keeps `cache_with_orig`), yet differs by about 8 %; the review saw builds differ on `vs` the
  other way (`w336` 38.04–42.51 against 35.33–36.49). Not located; no profile was taken.

**352's fix at top-level blocks** (`blocks.sh`, `prog/blocks.jl`; `logs/blocks-ab.log`, grep `blocks:`): 300 blocks with
a loop, each compiled as a thunk, evaluated one after another (ms); no member fails, so nothing is inferred again.

| Case | `next` | The fix |
|---|---|---|
| `plain` (no trait package: no hook, no copy) | 933.8–944.2 | 920.1–930.7 |
| `lib` (beside the library: a copy of each block's source) | 938.5–947.1 | 922.1–942.7 |

- **Plain code:** none of the fix runs but one flag read per outermost inference; the two builds are within a few
  percent, the fix the faster. The copy of a block's source (`jl_copy_ast`) is not seen beside the library.
- **What a failure costs:** a block whose compile's queue fails a use is inferred twice (C-201); a function's compile
  infers again as on `next`. Not timed: a failure is a first use's error path.
- **The stop rule** (plain code pays): not met.

## 6. The gates

In `../gates/`, run by `gates.sh` from this tree (`logs/gates-next.log`, `logs/gates-fix.log`):

| Gate | What it pins | `next` 4d0484c6b0 | The fix |
|---|---|---|---|
| `n142_member_failed_in_compile_session` | 352's cases in a session: `thunk`, `thunkfunc`, `second` (every statement), the review's `nsp347.jl nspfirst` raise FW's `ImplementError`, first call and again | FAIL: `1.5`, `1.5` | PASS (4 s) |
| `n143_member_cache_set_positions` | 357: `fs(x::Grow, @nospecialize(y))` at GW over 200 types keeps 1 entry `Tuple{typeof(fs), GW{Int64}, Any}`; `fv` 1; `fs(GW, 5)` takes the `Int` method; FW raises; GV has an entry of its own; the controls `vs` (200) and `fp` (1) as on `next` | FAIL: 200 entries | PASS (2 s) |
| `n144_member_failed_in_compile_variants` | 352's variants raise (`thunkspec`, `thunkunboxed`, `thunkconst`, `direct`, `directconst`, `latest`, `thunkfunc2` uncaught, the package's `__init__` from its image); the controls return `2` | FAIL: `1.5`, `2.5` | PASS (21 s) |

A first version of `n144` failed on the fix on two faults of its own (it read the child's stdout only, and matched the
package's message past the 60 characters `run1` keeps); both logs are of the corrected gate.

## 7. The oracles

`experiments/tools/oracles/oracles.sh` from this tree, `LIB=wt/w352-tw` (TraitWorld 6243555), gates n142 to n144 among
the gates in force:

- **The quick run** (`oracles-quick/summary.md`, 525 s; experiments 40575b99 with this directory uncommitted): corpus KNOWN
  (180 of 190); gates FAIL: `n144` alone, run before the gate's own two faults were corrected (§6; n75 known, 289); record
  KNOWN(299, 308, T-207) with 707 lines; sagc PASS (`gf.c`, `toplevel.c`: 0 findings).
- **The full matrix** (`oracles-full/summary.md`, 830 s, 16 cores; experiments 3128a994): corpus KNOWN (180 of 190); gates
  KNOWN(289), 182 passed and 1 failed (`n75`; n142 to n144 pass); lib KNOWN(309), 25 of 26; suites KNOWN(E-373), the ODE
  port's suite passes; the four trimmed builds PASS (0 errors, outputs and PNGs equal); base KNOWN(304), every count as
  on stage w336b (`Compiler/inference` 1,846 passed, 10 broken; `subtype` 317,568; `core` 7,354,041); scan KNOWN(301,
  E-615); record KNOWN(299, 308, T-207) with 707 lines; sagc PASS (0 findings). No new `FAIL`.

## 8. Findings

- **352** (fixed on this branch; compiler C-199): code compiled in the compile whose queue fails a member ran in the
  statement that compiled it. A compiled top-level block was emitted with its callees before the drain; the failure
  could not end the block's code (`invalidate_code_instance` ignores code with no method), and the compile's second
  inference returned it from the block's cache. Fixed (§3): no compile hands out code resting on ended code; top-level
  code is ended wherever its compile's queue failed a use and inferred again from a copy of its source. Every case of §1
  raises the member's `ImplementError`, the controls return `2`.
- **357** (fixed on this branch): the entry of a method at a set is the call's own types at the set's positions only;
  `fs(x::Grow, @nospecialize(y))` keeps one entry per member type (1 at GW over 200 types, against 200 on `next`), its
  costs in §5.
- **359** (recorded; the pattern behind 352): Julia infers a top-level block once, from a source its inference consumes,
  and stores no edges for it, and `invalidate_code_instance` ignores code with no method. Any rule that ends code by its
  edges, or ends and infers code again, misses top-level code unless the block's source is kept: this stage keeps a copy
  while the member hook is installed. No other ending of the design was probed at a block.
- **360** (recorded, no wrong value): at a package's `__init__`, the members are checked at dispatch, not by the queue
  (`member checks: by the queue 0, at dispatch 5`, `logs/p352-next.log` and `-fix.log`, `init`), on both builds; the
  inference of `__init__`'s code notes no member, the compiled block evaluated there included. Not located; every call
  raises as the rule says.
- **361** (recorded, no case): `jl_fptr_wait_for_compiled` and `jl_fptr_const_return` refuse ended code only after the
  task waited for a check; on one thread, ended code that is called still runs. After the fix no path hands such code
  out (§2), so no case reaches it; a check there would be a second guard, at the cost of a load per first run.
- **C-201** (deviation, over-eager): a top-level block whose compile's queue failed any use, or waited for another task's
  checks, is ended and inferred again whether or not it rests on the failure (Julia keeps no edges for a block). Its first
  module stays emitted in the JIT, unreached.

## 9. Rule choices

- **The compile hands out no code that rests on a failed member** (mine, this stage; compiler §10.4 as it stands, made
  precise for a compile): where a compile's queue fails a member, the code that compile inferred with the member's use
  resolved is ended in every world before it runs, with every code that rests on it, and the compile infers again; the
  code it hands out never rests on code a failed check ended, whichever drain ended it. Top-level code, which keeps no
  edges and is inferred once from a source its inference consumes, is ended wherever its compile's queue failed a use,
  and is inferred again from a copy of its source kept while a trait package is loaded. What users see: the use raises
  the member's `ImplementError` in the statement whose compile failed the check, as in every later one (a block that
  returned `1.5` on `next` raises).
- **The cache invariant's form** (mine, this stage; replaces stage w336b's choice "the call's own types at every
  position"): the entry of a method at a set is the call's own types at each position whose declared type names a set,
  and as wide as Julia makes it at the others, with Julia's guards; the box's constructor, and a vararg tail typed by a
  set, keep the call's own types throughout. What users see: no value changes; a set's method with an argument it does
  not specialize keeps one entry per member type, not per call type.

## Dated results

| Date | Build | Result |
|---|---|---|
| 2026-12-20 | `next` 4d0484c6b0 | the probe table of §1: compiled blocks return `1.5` (`thunkunboxed` `2.5`), first call and again; functions compiled by dispatch raise; `fs` keeps 4,000 entries; n142 to n144 FAIL |
| 2026-12-20 | debugging builds of `wt/w352-julia` (`logs/p352-fix1.log` to `-fix3.log`, the trace logs) | `fix1` (the block's code ended, inferred again in place): inference of the consumed source raised a `TypeError`, the blocks still `1.5`; `fix2` (inferred again from a copy): every case raises but `func2` (the block keeps no edges); `fix3`: every case raises |
| 2026-12-20 | julia `w352` 21ea90d40f (logs `4d0484c6b0*`) | every case of §1 raises, the controls `2`; `fs` 1 entry, its first calls 26.15–27.10 ms against 42.33–43.34; 300 blocks within a few percent; n142 to n144 PASS; the full oracles: every verdict PASS or known, 182 gates passed (n75 known), sagc PASS |
