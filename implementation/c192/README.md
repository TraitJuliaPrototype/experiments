# C-192 and C-193: a split's branch inlined with more than one return (E-614 to E-616)

The priority stage for [compiler C-192 and C-193](../../../writeup/reference/compiler.md#deviations) (W-192, before
FT-A3 step (c); the review of stage fc1, F15).

- **The defect:** where the inliner inlines a member's body with more than one return as a branch of a split at a
  declared result, the value that joins the returns was typed by the call's declared result. The split then saw it as
  within the declaration, and put no check: no `typeassert`, `Core._callable_result`, `Core._declared_wider` or
  `Core._declared_disjoint`.
- **Where it ran:** in a closed build and its check (C-192, §7.6), and in a session, where a leaf branch is inlined
  (C-193, §7.2). A binary and a session returned a wrong value of the declared type (`2.0` where Julia returns `1`), or
  a value outside it (`"s"` under `Union{Float64, Int64}`), without an error.
- **The fix** (julia `c192` 6e824067fa): the join of the body's returns types that value at a declared result.
- **Status:** built and checked; waits for its Opus review before the merge.

## How to run

All on compute nodes (`tools-local/onnode.sh`), from the workspace root:

    bash experiments/implementation/c192/run.sh <label> <julia tree> <probe.jl>      # q1 to q7 (PROJ=none, stub, an env)
    bash experiments/implementation/c192/scan.sh <label> [corpus table report plot ode lib]   # the phi scan (JT, DEPOT)
    bash experiments/implementation/c192/check.sh <label> corpus lib all 'wt:n11[6-8]_*'     # corpus, library, gates
    bash experiments/implementation/c192/mbuilds.sh <label>                          # the four trimmed builds
    bash experiments/implementation/c192/suites.sh <label> [tde forks nd]            # the ports' suites
    bash experiments/implementation/c192/base_tests.sh fix:wt/c192-julia next:julia-next vanilla:julia-vanilla
    bash experiments/implementation/c192/odecore.sh <label>                          # ODECore's check, reader 4 (JT, DEPOT)

The julia tree defaults to `wt/c192-julia`; `JT=julia-next` is the base (`next` 9f91f7c2b1). Depots `wt/c192-depot*`.
The programs of gate n118 are in `prog/`.

## 1. The rule that produced it, and where the pattern occurs

**The rule:** the inliner took the call's type as a bound on the inlined body's returns.
- In plain Julia that holds: the call's type is inferred from the callee, so it bounds every return.
- At a call typed by a declared result it does not: the declared result is a promise about the call, checked after it
  (compiler §7.1, §7.4), not a fact about the member's code.

**The place:** `ir_inline_item!` (`Compiler/src/ssair/inlining.jl`), on the path for a body of more than one block:
`NewInstruction(pn, argextype(SSAValue(idx), compact), …)`. The path for one block types the returned value by its own
type and was right.

**The callers that pass a call typed by a declared result:** `ir_inline_unionsplit!` with `fallback_rt !== nothing`,
three kinds of split, three kinds of case result:
- an operation's split in a session, plain or fully typed: a leaf branch, inlined where the split has a pointer; any
  branch the inliner takes where it has none (q1 (a), (b));
- the same split in the package check, the build's check and a closed build (q3, p14 of the review);
- a closed build's split of a `Callable{A, S}`: the box's check skipped the same way (q2 (b)). A session does not split
  such a call: it is the dynamic call and the box's check (q2 (a));
- the case result: the instance's code (q3 `Inst3`), a constant's frame (`Prop3`), the semi-concrete code (`Semi3`), a
  disjoint result (`Disj3`). Each is an `InliningTodo` inlined by `ir_inline_item!`.

**Not affected (reading, and the scan):** the single case (`handle_single_case!`, only without a declared result), an
`InvokeCase` (typed by the instance's result), a `ConstantCase`, the pointer's and the table's branches (the target
asserts), the fallback (asserted).

## 2. The fix

julia `c192` 6e824067fa, `Compiler/src/ssair/inlining.jl`:
- `ir_inline_item!` takes `join_rt`, the type of the value that joins the returns. `nothing` keeps the call's type: a
  call with no declared result. Vanilla Julia makes no split at a declared result, so its code is unchanged. On this
  build, plain code's split at `IO` has the declared result `Any`: an inlined case's φ there is now typed by its returns,
  more precisely than `Any`, and no check is added.
- `ir_inline_unionsplit!` passes `ir_result_type(case.ir)` where the split has a declared result (`fallback_rt !==
  nothing`): the join of the body's returns, the function the record reads (`split_result_flags`). So the record and the
  build read the same result.
- Its existing tests then see the real result and insert what they insert for a case not inlined: `typeassert` in a
  session, `Core._callable_result` at a `Callable`, `Core._declared_wider` or `Core._declared_disjoint` in a build.
- The split's join stays typed by the declared result, after the checks.
- No rule of a reference changes.

## 3. The probes (E-614)

| Probe | What | `next` 9f91f7c2b1 | The fix 6e824067fa |
|---|---|---|---|
| q1 (a) | a session, a further argument declared abstract: `mst1(::MA1, s) = s > 0 ? 1 : 2.0` through the trait | `φ (1, 2.0) :: Float64`, no check; `opa(…, 1.0)` returns `2.0` (plain Julia `1`) | `φ :: Union{Float64, Int64}`, `typeassert`: `TypeError` |
| q1 (b) | a session, an operation's own `where` variable: `d > 0 ? "s" : 1.0` | returns `"s"` under `Union{Float64, Int64}` | `TypeError` |
| q1 (c) | the control, one return outside | `TypeError` | `TypeError` |
| q2 (a) | a session, a function known only as `Callable{Tuple{Float64}, Float64}` | the box's check: `TypeError` (not a split) | the same |
| q2 (b) | the build's check of the same call | `φ (1, 2.0) :: Float64`, no `_callable_result` | `φ :: Union{Float64, Int64}`, `_callable_result` |
| q3 | the build's check, a member of `IO` with two returns, by kind of case result | names nothing for `Inst3`, `Prop3`, `Semi3`, `Disj3` | `Inst3`, `Prop3`, `Semi3` asserted; `Disj3` disjoint |
| gate n118 | p14's program and q2's as trimmed binaries | `multi`: `write returned 1 (Int64)` where the session returns `"one"`, nothing named; `callable`: `call returned 2.0` where the session raises `TypeError` | `multi`: the verifier names `write(::S, ::UInt8)` asserted, the binary raises the announced `TypeError`; `callable`: both raise `TypeError` |

Logs: `logs/q*-next.log`, `logs/q*-fix.log`, `logs/n117_*`, `logs/n118_*`.

## 4. The phi scan (E-615)

**The tool** (`scan/phiscan.jl`, its driver `scan/run_scan.jl`, `scan.sh`): in optimized code, a φ whose type does not
hold an incoming value's type. That is the invariant C-192 and C-193 break, in any code.
- `scan_code(src)` reads one `CodeInfo`; `scan_check(mis)` every code the build's check of the entries makes
  (`Compiler.closed_check`); `scan_session(pred)` every specialization of the program's own methods, optimized again
  under the policy its code was compiled in.
- **The classes:**
  - `disjoint`: no value of the value's type is of the φ's type. No test can explain it.
  - `wider`: the value's type meets the φ's, and the code does not test the value.
  - `tested` (not counted as a site): the code tests the value (`isa`, `===`, a π). Vanilla Julia types a φ on an edge
    after such a test by the narrowed value, with no π on the edge.
  - `optional` (not counted): the value's type less `Nothing` and `Missing` is within the φ's. A test on another value
    that the path fixes (`x === nothing` on a φ of a φ).
- **What it cannot tell:** a `wider` site in Julia's own code may be inference's path-correlated typing. It is checked
  against vanilla Julia's code of the same instance (q5, q7). A defect whose value is tested elsewhere in the code would
  be classed `tested`.
- The session scan covers the program's own code: modules under `Main`, modules with no package, the workspace's
  packages. Not Core, Base, the compiler or the standard libraries, which the check scan reads where a build compiles
  them.

**The counts** (`logs/scan-*.log`; julia `next` 9f91f7c2b1 and the fix, TraitWorld 929d206, one run each):

| Target | Codes | Sites on `next` | Sites on the fix | The sites |
|---|---|---|---|---|
| q4: q3's four programs and q2's `PCall`, the build's check | 5,747 | 20 lines, 10 C-192 sites in the five programs' `main` (disjoint) | 0 C-192 sites | the rest: Base's `open_flags`, vanilla's (q5) |
| the must-refuse corpus: its session code and its programs' checks | 3,781 | 0 | 0 | — |
| the table program: session and check | 4,897 | 1 | 1 | `readtable`, open issue 301 |
| the report program | 8,909 | 1 | 1 | `readtable`, open issue 301 |
| the plot program | 6,120 | 0 | 0 | — |
| the ODE program | 11,410 | 2 | 2 | Base's `promote_type(::Type{Bool}, ::Type{<:Integer})` and its mirror: vanilla's (q7) |
| the library's 26 test files (session) | 2,734 | 0 | 0 | — |

- **On the corpus, the four demonstrators and the library's tests, the defect had no instance on `next`.** Its shape is
  rare: a member's body with two or more returns, one outside the declared result, inlined as a branch. The probes and
  gates n116 to n118 are where it shows.
- **The fix changes no site of these targets:** the sorted site lines are equal on both trees; only `tested` lines
  differ by a few, from the specializations a session made.
- **One site outside the inliner's declared-result path, a finding of its own:** `readtable` (TraitCSV) in the build's
  check of the table and report programs: a φ typed `CSVColumn` joins `nothing` on two edges (q6). Those edges branch to
  the `ArgumentError` the code throws, so no value outside the type is read; the invariant is broken all the same. The
  session's code of the same method has none. On `next` and on the fix alike. [Open issue 301](../../../writeup/open-issues.md#5-implementation-and-measurements).
- **The tool's first versions** (`logs/scan-*-next-v1.log`, `logs/v2/`) read Base's code as the program's (Base's parent
  module is `Main`) and had no `optional` class: 191 to 207 sites, all of them vanilla's correlated narrowing in Base
  and the compiler. Kept for the record; the counts above are the tool as committed.

## 5. The gates

- **n117** (`../gates/n117_inlined_branch_checked.jl`, TraitWorld): q1 (a), (b), (c) and the `Callable` control (d) in
  a session. Each call raises `TypeError` or returns plain Julia's value; each caller's optimized code joins no value of
  a type disjoint from the φ's. Fails on `next` 9f91f7c2b1 ("(a) opa: … not 2.0"), passes on the fix.
- **n118** (`../gates/n118_build_inlined_branch.jl`, no project): `prog/multi.jl` and `prog/callable.jl` built as
  trimmed binaries. Each binary with no argument and with one agrees with its session: the same output, the session's
  `TypeError`, or the build's assertion where the verifier named the result. The verifier names `write(::S, ::UInt8)`;
  the build's check joins no disjoint value. Fails on `next` (five failures), passes on the fix.
- **n116** flipped: `Wide116` (the instance's two returns) now must be named asserted by the build, as the record flags
  it. Its comment corrected. Fails on `next`, passes on the fix.

## 6. The checks (E-616)

| Check | On the fix | Log |
|---|---|---|
| the must-refuse corpus | 98 of 103 pass; X14, Y6, Z9, N13, N14 the expected failures | `logs/check-fix.log` |
| the library's 26 files | 26 passed | `logs/check-fix.log` |
| every gate in force (152) and the 9 stage gates; the stage's n116 (flipped), n117, n118 | 151 of 152 pass, `n75_load_compiles` failing as on `next` (open issue 289); the stage gates 9 of 9; n116 to n118 3 of 3 (each fails on `next`: `logs/check-gnext.log`) | `logs/check-fix.log`, `logs/check-gfix.log` |
| the four trimmed builds | 0 errors each; every output equal to the session's, PNGs equal; table 4,878,024, report 7,510,864, plot 7,123,416, ode 6,773,144 bytes (fc1's `m2` on 9f91f7c2b1: −5,784, −6,576, −7,336, −13,776, the order of two builds of the system image, open issue 292; not attributed); each verifier's output equal line for line to fc1's `m2` | `logs/m-builds-m1.log`, `logs/build/` |
| the ODE port's suite | passes, 36 test summaries, as on fc1's tree | `logs/tde-s1.log` |
| the forks' session check | passes: digests equal at 26 steps, 20 of 20 marks | `logs/forks-s1.log` |
| NetworkDynamics' subset | as on fc1's tree: its two known failures (`diffusion_test` 108 pass, 1 fail, 1 error, 24 broken; `inhomogeneous_test` 39, 0, 1, 12), the four other files pass | `logs/nd-s1.log` |
| Base's `Compiler/inline` against vanilla | 358 pass, 4 broken on the fix, on `next` and on vanilla | `logs/base-tests.out` |
| Base's `Compiler/inference` against vanilla | not a check of the fix: it runs out of memory on `next` 9f91f7c2b1 as on the fix (21.8 GB: killed at 459 s and 472 s; 64 GB: `next` killed at 1,295 s, the fix PENDING), where vanilla passes in 67 s (1,846 pass, 10 broken). [Open issue 302](../../../writeup/open-issues.md#5-implementation-and-measurements) | `logs/base-tests.out`, `logs/base-tests-m64.out` |
| `ODECore`'s two record-only lines | the same on the fix as on `next`: reader 4 [1,047, 5,439, 1,047, 0, 4,392], both lines record-only (§7) | `logs/odecore.out` |

The ODE program with callbacks (gate n74's `ode_cb`) was not built as a binary: the build script of the four takes the
apps of `w135/apps` only. Gate n74 runs its build's check in a session, which agrees with its build (E-565).

## 7. `ODECore`'s two record-only lines

- **The lines** (reader 4 of `ODECore`'s package check): `parameters_at(::ODESolution{…}, ::Float64)` statement 10
  (core.jl:1028) and `parameter_values(::ODESolution{…})` statement 3 (core.jl:1035), both `getfield(s, :prob).p`. The
  record flags each split asserted; the build names neither.
- **After the fix they are the same:** reader 4's totals and the two lines are equal on `next` and on the fix.
- **So they are not places the build failed to check.** With the fix, every inlined case of a split is read by its own
  returns, as the record reads it; a case the build runs whose result lay outside the declaration would now be asserted
  and named, and these are not. The record's flag comes from a result the build's code does not run there:
  `split_result_flags` reads a case's instance result beside the code the inliner inlines (the safe direction the rule
  states). Which of the two it is at these lines was not traced further.

## 8. Choices (mine)

- **The fix at `ir_result_type(case.ir)`,** not the join of the φ's incoming values after inlining: the record's
  function, so the record and the build read one result. Both are the join of the returns; the inlined body has no
  statements outside `ir.stmts` (the inliner asserts it).
- **A call with no declared result keeps the call's type** (`join_rt = nothing`), so code with no split at a declared
  result does not change: `Compiler/inline` as on vanilla.
- **The scan's classes** `tested` and `optional` are not counted as sites; each is listed in the logs. The scan reads
  the program's own code in a session and every code of a build's check.
- **C-193 recorded apart from C-192,** at §7.2: a session's rule, a deviation of its own; one fix retires both.
- **Gate n118's agreement** takes the build's assertion as agreement only where the verifier named the result
  (compiler §7.6: announced).

## The runs

| Date | Run | Build | Result |
|---|---|---|---|
| 2026-12-19 | q1 to q4 | `next` 9f91f7c2b1 | the hole in a session (q1) and in the build's check for each kind of case result and at `Callable` (q2, q3); stopped and reported before the fix |
| 2026-12-19 | q1 to q3, n116 to n118 | the fix 6e824067fa | every shape checked; the three gates pass (fail on `next`) |
| 2026-12-19 | the scan | both | §4 |
| 2026-12-19 | the checks | the fix | §6 |
