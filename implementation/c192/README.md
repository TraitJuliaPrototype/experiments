# C-192: a split's branch inlined with more than one return (E-614)

The priority stage for [compiler C-192](../../../writeup/reference/compiler.md#deviations) (W-192, before FT-A3 step
(c); the review of stage fc1, F15). **Status: stopped at the stop rule, before any fix.** The first probe (q1) found the
same hole in session code that runs: a G1 violation in a session. The brief says to report that at once, before fixing.

## How to run

    tools-local/onnode.sh -c 2 -t 0:20:00 -- bash experiments/implementation/c192/run.sh <label> <julia tree> q1_session.jl

`run.sh` uses the stage's depot (`wt/c192-depot`) in front of the workspace's, the library `TraitWorld` (`PROJ=stub` for
the stub library, `PROJ=none` for none), and writes `logs/<probe>-<label>.log`.

## The runs

| Date | Probe | Build | Result |
|---|---|---|---|
| 2026-12-19 | q1 (`q1_session.jl`), log `logs/q1_session-next.log` | julia `next` 9f91f7c2b1 (`julia-next`), TraitWorld `unified` 929d206; csp14c01, one thread, one run | **(a)** a further argument declared abstract, the member `mst1(::MA1, s) = s > 0 ? 1 : 2.0`: the caller's code holds `φ (1, 2.0) :: Float64` and no check; `opa(Meas1[MA1()], 1.0)` returns `2.0` (plain Julia's answer `1`; the design's `TypeError`); `opa2` returns `2.5`. **(b)** an operation's own `where` variable, the member `owop1(::OWB1, d) = d > 0 ? "s" : 1.0`: `φ ("s", 1.0) :: Union{Float64, Int64}`, no check; `opb(OW1[OWB1()], 1)` returns `"s"` under the declared `Union{Float64, Int64}`. **(c)** the control, one return outside (`mst1(::MC1, s) = 1`, a linear body): `typeassert`, `TypeError`. |

## What q1 shows

- **A session inlines a split's leaf branch** (compiler §7.2), and a leaf can have two returns: `s > 0 ? 1 : 2.0` calls
  only the intrinsic `lt_float`.
- **The inliner types the value that joins the returns by the call's type,** the declared result, so
  `ir_inline_unionsplit!` sees it within the declaration and puts no `typeassert`.
- **A trait's member reaches this in a session** wherever its check does not infer its result at the call's types:
  a further argument declared abstract (traits §5.10), an operation's own `where` variable (gate n35's shapes).
- **What runs:** (a) a value of the declared type with the wrong bits. The `Int` constant 1 enters a phi typed
  `Float64`; the compiled code returns the other incoming value, 2.0, also for the argument that takes the branch to 1.
  (b) a `String` under `Union{Float64, Int64}`: a type confusion.
- **So it breaks G1 in a session:** the answer is neither Julia's (`1`, `"s"`) nor an error.

## The rule that produces it, and where the pattern occurs (reading of julia 9f91f7c2b1)

**The rule:** the inliner takes the call's type as a bound on the inlined body's returns. In plain Julia that holds,
since the call's type is inferred from the callee. At a call whose type is a declared result, it does not hold: the
declared result is asserted after the call, not inferred from the member's code.

**The place that makes it:**
- `ir_inline_item!` (`Compiler/src/ssair/inlining.jl`), the path for a body of more than one block: the phi that joins
  the returns is `NewInstruction(pn, argextype(SSAValue(idx), compact), …)`, typed by the call's type.
- The path for one block (`linear_inline_eligible`) types the returned value by its own type: it is right.

**The callers that pass a call whose type is a declared result:** `ir_inline_unionsplit!` with `fallback_rt !== nothing`.
- An operation's split in a session, plain or fully typed. A branch is inlined where it is a leaf and the split has a
  pointer. Where the split has no pointer, every case the inliner takes is inlined: no table (the function's type not
  concrete or a kind; more than six further arguments), or a case that does not narrow the value to a concrete type.
  q1 (a), (b).
- The same split in the package check and the build's check in a session (p13 of the review: `φ ("one", %28) :: Int64`).
- A closed build's split over every member (p14: the binary prints `write returned 1 (Int64)` where the session returns
  `"one"`).
- A closed build's split of a `Callable{A, S}` (`kind = IR_FLAG_TRUSTED_CALLABLE`): the box's check
  (`Core._callable_result`) is skipped the same way. Reading only; no probe yet.
- **Each kind of case result is the same path:** the instance's code, a constant's frame (`resolve_todo` on a
  `ConstPropResult`), the semi-concrete code (`semiconcrete_result_item`). Each is an `InliningTodo` inlined by
  `ir_inline_item!`.

**Not affected (reading):**
- the single case (`handle_single_case!`): only with `fallback_rt === nothing`, where the call's type is the case's
  inferred result;
- an `InvokeCase` in a split: typed by the instance's result;
- a `ConstantCase`: its value;
- the pointer's branch and the table's: the target asserts its result (`Base._SplitTarget`);
- the fallback: asserted.

The record (`split_result_flags`) already reads such a case's result (`ir_result_type`), so it flags the shape. The
build's verifier reads only the checks the inliner inserts, so it names nothing.

## The proposed fix (not built)

- `ir_inline_item!` takes the type of the value that joins the returns. A plain call passes the call's type, as now,
  so plain Julia's code does not change.
- `ir_inline_unionsplit!` at a declared result (`fallback_rt !== nothing`) passes the join of the body's returns
  (`ir_result_type(case.ir)`, or the join of the phi's incoming values). Its tests against `fallback_rt` then see the real
  result, and insert exactly what they insert for a case not inlined: `typeassert`, `Core._callable_result`,
  `Core._declared_wider` or `Core._declared_disjoint`.
- The join of the split stays typed by the declared result, after the checks.
- No rule of a reference changes: compiler §7.2 and §7.6 already say what the fix makes the code do.

## The exact next steps (after the main session's decision)

1. **The fix** in `wt/c192-julia` (branch `c192` off `next` 9f91f7c2b1; seeded from `julia-next` by `wt/c192-seed.sh`;
   `seedcheck.sh --fix` done, 17 manifests fixed). Commit, then build
   (`tools-local/onnode.sh -c 32 -t 1:00:00 -- tools-local/build.sh wt/c192-julia`). Run `seedcheck.sh julia-next` after.
2. **The scan tool** (E-615, `experiments/implementation/c192/scan/`): in optimized code, a phi whose type does not hold
   the join of its incoming values' types. That is the invariant the defect breaks, in any code, a session's or a
   build's. Run it over the corpus's checks, the gates' sessions and the demonstrators' checks, on 9f91f7c2b1 and on the
   fix.
3. **Gate n117:** q1 (a), (b) in a session; p14's program as a trimmed build (the output equals the session's, or the
   build refuses or asserts); a `Callable` split in a build; a constant-propagated and a semi-concrete case with two
   returns. Each also checks the optimized code: no phi typed narrower than its values. It must fail on 9f91f7c2b1 and
   pass on the fix.
4. **The checks** (E-616): the must-refuse corpus; all gates, the stage gates, n108 to n116; the four trimmed builds
   (`w158/m-builds.sh`); the library's files, the ODE port's suite, the forks' session check, NetworkDynamics' subset;
   Base's inlining and inference tests against vanilla.
5. **`ODECore`'s two record-only lines** (`parameters_at`, `parameter_values`): rechecked on the fix.
6. **Retire C-192 and C-193** in one commit; correct n116's comment on `Wide116` if the fix changes what it asserts.
