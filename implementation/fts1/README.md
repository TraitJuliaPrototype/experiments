# FT-S1: soundness at the rule (W-192)

Stage FT-S1 of W-192: item (1) of the order of [the Fable review of 2026-12-11](../../../writeup/reviews/2026-12-11-fully-typed-fable.md)
§5 (the user accepted it, 2026-12-12): uniform dispatch and builtins at open values (findings 1, 2); rule 10 judged at
the module's end by the package check's walk (findings 3, 4, 5; FT-6d's choice 2 overturned; T-187); one walk read from
the check's own inference (GT-39, proposal (a)); the must-refuse corpus as a tool ([`../must-refuse/`](../must-refuse/README.md)).
Then [the Opus review of FT-S1](../../../writeup/reviews/2026-12-12-fts1.md) (merge after changes) and the main session's
decisions on it, applied. By one Opus agent; no further agent.

**Merged** (fast-forward): julia `next` f961bb34bd, TraitWorld `unified` d0428e1, the gates' branch `fts1` into
experiments `main`. The trees of the stage: `wt/fts1-julia`, `wt/fts1-tw`, `wt/fts1-root` (a root of its own for
`run_all.sh`, its `experiments` the gates' worktree), `wt/fts1-tde` (the ODE port with the library at `wt/fts1-tw`).

## What each rule now does

The rule text is in the references: [traits §6.8](../../../writeup/reference/traits.md#68-who-may-add-a-method) (rule 10),
[§14.1](../../../writeup/reference/traits.md#141-the-opaque-stand-in) (the stand-in, uniform dispatch, default deny),
[§14.3](../../../writeup/reference/traits.md#143-the-package-check) (the edit), [compiler §2.7](../../../writeup/reference/compiler.md#27-fully-typed-mode)
and §10.1; the composing argument's lemma in [the design note](../../../writeup/plans/2026-12-09-fully-typed-packages.md#lemma-uniform-dispatch).
In short:
- **The walk is default deny at an open value.** It follows a call by its callee's type (a function, a closure, a callable
  struct, a keyword call's sorter, a constructor), `invoke` at its signature, a splat whose tuples' types are known, a call
  at a union per member, every method at an abstract argument (at most 32), and a value known by its trait at its box. A
  call settled by its declaration (an operation, a declared function) is followed where one method takes it, else left to
  the declaration. Whatever else it cannot follow or compare is a fault in the module's own code: a call it cannot type or
  list, a builtin that calls a function, a branch or a value folded at the stand-in with no reading where nothing is known
  (the method's own reading at `typeintersect(G, m.sig)`), a folded value that reaches a call and is no type test, a test it
  cannot narrow to (`isa` too), a test past its two levels of narrowing, a test at a place's variable, a walk past its
  bound.
- **Uniform dispatch:** a further method where nothing is known of the variables, the package's own or of its own function,
  ambiguous ones included, is a test by dispatch narrowed to the type it asks (each variable alone first; a family at fresh
  stand-ins; an exact binding to the type itself where it is a declared type, else a fault).
- **Builtins:** one that only raises at the stand-in and may return at the bound is a fault.
- **Rule 10** at the module's end by the walk; every fault of a reading counts for `Union{}` (`:vacuous`); in a fully typed
  module its verdicts are package check faults; a later method re-judges what rested on its function (the package's own
  functions, the residual's Base calls, every callee the walk met), never deleting another module's method.
- **The edit** is keyed on the function's owner: the owner's entries that reached the function are checked again; a plain
  module's pirate is reported to it, naming both methods.
- **The cost:** the walk reads from the check's own inference; one readings object per package check memoizes each walked
  instance, the readings where nothing is known and the raise test; an entry's narrowed branches of one level are one
  closed check.
- **Base's undeclared functions stay rule 14's residual** (T-193; corpus row X14, its expected failure).

## The changes

- **Julia** (f961bb34bd, merged): `ClosedCheck(…; unopt = true)`, `closed_keep_unopt!` (`Compiler/src/types.jl`,
  `typeinfer.jl`); `jl_module_being_defined` (`src/toplevel.c`, `julia_internal.h`); the static check of GC roots over
  `toplevel.c`: 0 findings (`logs/sagc-toplevel.log`). Inventory rows 290, 291.
- **TraitWorld** (c6a4d07 to d0428e1, merged): `src/standin.jl`, `src/package.jl`, `src/declared.jl`, `src/implement.jl`,
  `src/surface.jl`, `src/errors.jl` (`_callform` at a callable struct); `test/declsigs.jl`. Where each rule is in the code:
  [the build note](../../../writeup/record/build-notes/traits.md), §6.8 and §14.
- **Gates:** `n97_rule10_check_signature` (H's `conv` at `Yours`: `:vacuous`, `r.within == 0`). No other gate changed.
- **The corpus:** the review's 17 rows merged (`fts1-review` 44bdfb6); X16 and X17 expect the pirate's report (`expect =
  :report`); X14 is T-193's expected failure (`deviation`); row V3 (the review's P4, `check = (:verdict, …)`).

## Costs

E-578 ([the registry](../../../writeup/record/experiments.md), §7): a package's precompile with and without the check, as
E-577; both settings in one job on one compute node, two runs each, 4 cores.

| Library | Node, load | `TableCore` without / with (control with) | `ODECore` without / with (control with) | Narrowed branches (`ODECore`) | Log |
|---|---|---|---|---|---|
| d2d6fe9 (before the review: no family narrowing) | csp14c02, 91 | 3.5 / 10.7, 10.4 s (14.2, 14.7) | 6.3 / 54.8, 54.5 s (82.1, 84.5) | 32 | `logs/gt39-*-r1.txt` |
| dce931b (the stage as first reported) | csp14c03, 63 | 3.5 / 10.8, 10.9 s (14.6, 14.6) | 6.4 / 88.6, 89.1 s (83.4, 83.2) | 59 | `logs/gt39-*-r3.txt` |
| bfefd9f (default deny, memos 2 and 3) | csp14c02, 102 | 4.0 / 15.5, 13.2 s (16.2, 16.2) | 6.8 / 103.2, 101.1 s (88.2, 91.2) | 153 | `logs/gt39-*-r4.txt` |
| 870822f (every method at an abstract argument; a trait's value at its box) | one node, alone | 3.7 / 12.0, 11.8 s | 6.7 / 104.9, 102.1 s | 152 | `logs/gt39-*-fts1-r7.txt` |
| **d0428e1** (batching 1: an entry's branches of one level in one closed check) | **csp14c01, 90** | **3.3 / 11.5, 11.5 s (13.7, 13.8)** | **6.0 / 84.2, 85.3 s (85.7, 83.4)** | **152** | `logs/gt39-*-r9.txt` |

- **Default deny refuses more, and costs what it checks:** `ODECore`'s narrowed branches go from 59 to 152.
- **The memos and the batched branches pay for it:** the check costs what the control's did (×13.9 against ×13.6);
  `TableCore` ×3.3 against ×4.6.
- **What remains:** one closed check per entry's level, each re-inferring the frames it shares with the entry; the image
  (`ODECore` 7.23 MB with the check, control 5.99, without 3.85), not examined.

## What default deny refused in the ports

Neither a port nor a demonstrator has a module in a fully typed mode, so their suites and trimmed builds see only the plain
path. Their checks, run as in E-578 (`JULIA_TW_PACKAGE_CHECK`, warn mode), against the control:
- `TableCore`: 3 of 21 entries not fully typed, the same 3.
- `ODECore`: 56 of 128 against 55. Two entries were newly refused on the way and were walk defects, fixed at the walk:
  - `enter_callbacks!` (methods at a trait's value, read at the set instead of at its box);
  - a method at an abstract argument whose `spec_types` hold free variables (now walked from its match).

  One stays, a true finding: `VectorContinuousCallback(…, ::Integer)`'s keyword body, now walked, compares the `Integer`
  argument with `1`. At a fresh subtype of `Integer` Base's `>=` raises, and rule 7's raise test refuses it. The design's
  answer is the port's: bound it by `IntegerLike` (Base's trait). Correct Julia that the abstract bound's rule refuses:
  porting guidance for FT-7.
- `enter_callbacks!(::EnteredCallbacks, ::EnteredCallbacks)` shows a second finding of the same kind, passing now that the
  box is read: the entry lets its two arguments' parameters differ while the callee asks them equal. At the box it
  resolves; a port would tie them in the signature.

## Results

### 2026-12-12, after the review: on the `fts1` trees (library d0428e1), then merged

Compute nodes, QoS standby.

| Run | What | Result | Log |
|---|---|---|---|
| corpus | the must-refuse corpus, 39 rows, on the current heads | 5 of 39 (R1, R2, V2 refused; P1, P2 hold) | `../must-refuse/logs/run-heads-r3.log` |
| corpus | the same on d0428e1 | **38 of 39, X14 the expected failure of T-193**; each refusal for its row's reason (`-v`) | `../must-refuse/logs/run-fts1-r10.log` |
| r1, r2 | the gates n81 to n89, n93 to n98, n36, n79, n80 | r1: n82 to n85, n93 failed (a trait operation at a family's type called several methods "cannot tell apart"); a call settled by its declaration left to it: r2 all pass | `logs/gates-r1.log`, `logs/gates-r2.log` |
| all4 | every gate | **134 of 134, stage gates 9 of 9** | `logs/gates-all4.log` |
| libeach | the library's 26 files | 26 of 26 | `logs/libeach-r3.log` |
| r1 | the ODE port's suite; the forks' session check; the four programs trimmed | **pass; pass; 0 errors each, each output (and PNG) the session's**; 4.5, 7.2, 6.8, 6.5 MB | `logs/suites-r1.log`, `logs/m-builds-r1.log` |
| m1 | `julia-next` rebuilt at f961bb34bd | built, 888 s (every image stage: `toplevel.c` changed) | `logs/build-m1.out` |
| m1 | on the merged heads (`m-smoke.sh`): the corpus, gates n97, n83, n36, the library's files | **38 of 39 and X14's expected failure; 3 of 3; 26 of 26** | `logs/merged-m1.log` |

## The choices

Each is mine, made while building; the two reviews' verdicts are applied (the Opus review of FT-S1, §3; its addendum
names each). As they stand:
1. **Uniform dispatch** at a call whose further methods are the package's own or of its own function (the review's key);
   Base's undeclared functions are rule 14's residual (T-193).
2. **A test by dispatch** narrows each variable alone first, then all at once; a covariant binding as a subtype, an invariant
   one exactly; a family at fresh stand-ins; two levels, a test past them a fault.
3. **An exact binding** narrows to the type itself where it is a declared type, else a fault (rebuilt).
4. **An unfollowable test** (`isa` or dispatch) is a fault (the proposal adopted).
5. **The builtin test** at the generalized arguments, with the walk's interpreter.
6. **`Union{}` at a reading** within only where the reading has no fault (every fault counted).
7. **When rule 10 runs:** the module's end; after the definition otherwise; a refusal after the end deletes the method of
   the same module only.
8. **In a fully typed module** rule 10's verdicts are package check faults.
9. **The reach:** the package's own functions, the residual's Base calls, every callee the walk met at an open value; a cut
   at 2000 instances notes the method under `:any` (judged again at every later method).
10. **Readings reused** where the meeting is the method's own signature; a kept form inferred itself.
11. **A plain package pays the free judgement** at its end.
12. **`ClosedCheck.unopt`** and **13. `jl_module_being_defined`**, as built.
14. **On applying the review:** a call settled by its declaration is followed where one method takes it, else left to the
    declaration (the boundary pass's rule; without it default deny refused the gates' trait operations at a family's
    type); a method at an abstract argument is walked from its match; a value known by its trait is taken at its box (the
    check signature's convention; without it `ODECore`'s `enter_callbacks!` was refused); a newcomer refused by another
    module's re-judgement raises `DeclarationError` naming both methods, deleting nothing.

None departs from a rule of the reviews.

## Earlier results

### 2026-12-12, before the review: on the `fts1` trees (library c6a4d07 to dce931b)

Compute nodes, QoS standby.

| Run | Library | What | Result | Log |
|---|---|---|---|---|
| b1 | — | build | `BUILD EXIT 0`, 888 s | `logs/build-b1.out`, `wt/fts1-julia/tw-build.log` |
| corpus | heads 3d2513c | the must-refuse corpus, 21 rows | 5 of 21 (R1, R2, V2 refused; P1, P2 hold) | `../must-refuse/logs/run-heads-r2.log` |
| corpus | dce931b | the must-refuse corpus, 21 rows | **21 of 21**, each refusal for its row's reason | `../must-refuse/logs/run-fts1-r5.log` |
| s1, s2 | c6a4d07, ac38c14 | n97, n83, n36 and nine more | n97 (the gate's expectation), n83 (an edit met rule 10 before its package check), n36 (`_rule10_pend!`'s closure) failed, then pass | `logs/gates-s1.log`, `logs/gates-s2.log` |
| all1 | (edited during the run) | every gate | dry run: 133 of 134, 9 of 9 | `logs/gates-all1.log` |
| all2 | ecfe5f4 | every gate | 133 of 134, 9 of 9: n72, whose environment's manifest the gates' worktree lacked (passes alone on both builds, `logs/n72-both.log`) | `logs/gates-all2.log` |
| all3 | dce931b | every gate | 133 of 134, stage gates 9 of 9: n72 again (its environment's `Project.toml` was missing too); with every ignored `.toml` copied in, n72 passes through the runner (n72b): **134 of 134, 9 of 9** | `logs/gates-all3.log`, `logs/gates-n72b.log` |
| libeach | dce931b | the library's 26 files, each in a process of its own | 26 of 26 | `logs/libeach-s4.log` |
| s2 | ecfe5f4 | the ODE port's suite; the forks' session check; the four programs trimmed | pass; pass; 0 errors each, each output (and PNG) the session's | `logs/suites-s2.log` |
| s3 | dce931b | the same | **pass; pass; 0 errors each, each output (and PNG) the session's**; 4.5, 7.2, 6.8, 6.5 MB | `logs/suites-s3.log`, `logs/tde-s3.log`, `logs/forks-s3.log`, `logs/m-builds-s3.log` |

## How to run

All on a compute node (`tools-local/onnode.sh`, QoS standby), after `source env.sh`; `ulimit -c 0`.

| Script | What |
|---|---|
| `seed.sh <built tree> <new tree>` | seed a julia worktree with a built tree's products (the playbook §9) |
| `gates.sh <label> [pattern…]` | the gates on the stage's trees with the stage's gates (`TW_ROOT=wt/fts1-root`) |
| `gt39.sh <tag> [heads\|fts1…]`, `gt39.jl` | E-578: the package check's precompile cost, `TableCore` and `ODECore`, each setting with its own depot and environments |
| `suites.sh <label> [tde forks mbuilds]`, `m-builds.sh` | the ODE port's suite (`wt/fts1-tde`, a worktree of the port whose manifest names `wt/fts1-tw`), the forks' session check (`env-forks`), the four programs trimmed (`env-demo`), each with a depot of its own |
| `diag_n97g.jl`, `diag_env.jl`, `diag_ec.jl` | the diagnoses of this stage: gate n97's `G` against `check_declared`; the bindings of a generalized call; ODECore's `enter_callbacks!` shape through the dispatch test |
| `../must-refuse/run.jl` | the corpus |
