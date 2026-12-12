# FT-S1: soundness at the rule (W-192)

Stage FT-S1 of W-192: item (1) of the order of [the Fable review of 2026-12-11](../../../writeup/reviews/2026-12-11-fully-typed-fable.md)
§5 (the user accepted it, 2026-12-12): uniform dispatch and builtins at open values (findings 1, 2); rule 10 judged at
the module's end by the package check's walk (findings 3, 4, 5; FT-6d's choice 2 overturned; T-187); one walk read from
the check's own inference (GT-39, proposal (a)); the must-refuse corpus as a tool
([`../must-refuse/`](../must-refuse/README.md)). By one Opus agent; no further agent.

**Not merged.** A rule's change is reviewed before its merge (the review, §5). The branches:

| Repository | Tree | Branch | Head | From |
|---|---|---|---|---|
| julia | `wt/fts1-julia` | `fts1` | f961bb34bd | `next` 8bc956f80f |
| TraitWorld | `wt/fts1-tw` | `fts1` | dce931b | `unified` 3d2513c |
| experiments (the gates) | `wt/fts1-root/experiments` | `fts1` | 312b90b (gate n97) | `main` 61aef6b |

`wt/fts1-root` is a root of its own for `run_all.sh` (`TW_ROOT`): its `experiments` is the worktree above, every other
entry a symbolic link into the workspace, the experiments repository's untracked manifests copied in.

## What each rule now does

**Uniform dispatch at open values** (traits §14.1; findings 1, 5). In the walk of the package check, a call that takes
an open value at a function the check settles by following it (the package's own: an owner-only function, a
constructor by its type, an undeclared function of the package; not an operation nor a declared function, which their
declarations type and rule 10 holds) is compared with the same call where nothing is known of the variables
(`_generalize`). Each further method that may take it there is a type test by dispatch: the variable it binds is
narrowed to the type the method's signature asks, as an `isa` is, and the entry is checked again there.
- A variable is read alone first (only its stand-in generalized, the others kept), so a method that relates two
  arguments (`f(a::EC{U,T,P}, b::EC{U,T,P})`) narrows the second to `EC{Opaque{1}, Float64, Opaque{2}}`; where no
  variable alone narrows, all at once.
- A binding in a covariant position narrows to a subtype; in an invariant one (`Type{T}`, `Vector{T}`) to the type
  exactly.
- A family narrows at fresh stand-ins for its parameters: an abstract one (`AbstractVector`) to a stand-in under its
  instance, a concrete one (`Pair`) to its instance. An `isa` test at a family narrows the same way now (it was listed
  "not followed").
- A test by dispatch the check cannot follow (`Tuple`, which no stand-in stands under) is a fault, and so is a method
  that narrows no variable.
- It holds in every frame the walk follows, Base's too (`map(helper, v)`), since the callee is the package's.
- After the module's end, a method of the package's function checks again the entries whose check reached that
  function (by the closed check's edges), not the new method alone (T-180, the part that a later method changes).

**Builtins at open values** (traits §14.1; finding 2). In the module's own code a builtin whose call only raises at the
stand-in (`getfield(x, 1)`: the stand-in has no field) and may return at the bound (its transfer function at the
arguments generalized) is a fault, as a function's call is.

**Rule 10 judged at the module's end, by the package check's walk** (traits §6.8; findings 3, 4).
- At a definition only the cheap rules run: the method lies within a declared signature; only the owner defines it
  where the declaration fixes its arguments.
- The result is judged at the end of the method's module, in the world of that end, while the module is open
  (`jl_module_being_defined`); after the end, or in a module that never ends (`Main`), after the definition, with the
  method in the table. In `@enforce_fully_typed` a verdict that is not within then refuses the method, which goes.
- Where the declared result names a variable, the judgement is the package check's walk of the method at its meeting's
  check signature: narrowing at every type test met in the package's own code, a callee's too (T-187), and at every
  test by dispatch. Each reading's result is judged against the declared result at its stand-ins; the worst reading is
  the verdict: disjoint, vacuous, wider, within. A wider narrowed branch is refused in enforce mode (FT-6d's choice 2
  overturned).
- A reading whose result is `Union{}` is within only where it raises on purpose: no fault of that reading makes it
  raise (a "no method", a call or builtin that only raises at the open value, a closed build's refusal, a test by
  dispatch it cannot narrow). Otherwise it is `:vacuous`, acted on as `:wider`.
- Where the declared result names no variable, inference at the meeting with its variables free, as FT-6d built it
  (the review endorsed it), now in the world of the module's end.
- In a fully typed module the verdicts are faults of the package check's report (`rule 10: …`), so a refusal is the
  module's `PackageCheckError`; in a plain module a disjoint verdict is reported where its author sees it, as before.
- A method defined after the end judges again every method whose judgement rested on the function it adds a method to
  (the judgement's edges).
- `check_declared(M)` is that pass, for any module, its results in one package check.

**One walk read from the check's own inference** (GT-39, proposal (a)). The closed check keeps the typed code as
written of each frame at a stand-in, before the optimizer (`ClosedCheck(…; unopt = true)`, compiler §2.7); the walk
reads its stand-in readings there and reads apart only where the check made no frame at that instance. The readings at
the generalized signature share one interpreter per check (only their top frame is read). ODECore: 2,379 readings from
the check, 74 apart.

## The changes

- **Julia** (`fts1`, f961bb34bd): `Compiler/src/types.jl`, `typeinfer.jl` (`ClosedCheck.unopt`, `closed_keep_unopt!`
  after `type_annotate!`); `src/toplevel.c`, `julia_internal.h` (`jl_module_being_defined`, read under
  `jl_modules_mutex`). The static check of GC roots over `toplevel.c`: 0 findings (`logs/sagc-toplevel.log`).
- **TraitWorld** (`fts1`): `src/standin.jl` (the walk's readings, `_dispatch_follows`, `_dispatch_tests`,
  `_dispatch_binding`, `_generalize_one`, `_builtin_may_return_at_bound`, a family's narrowing); `src/package.jl`
  (`_check_methods`: readings, results, tags, the meeting's signature, the reach; an unfollowed test by dispatch a
  fault; `_package_check_edit` with the entries that reached the function); `src/declared.jl` (`_declared_cheap`,
  `_judge_results`, `_rule10_at_end`, `_rule10_after_definition`, `_RULE10_PENDING`, `_RULE10_REACH`, the verdict
  `:vacuous`); `src/implement.jl` (the hooks; `_infer_new_method` notes its edges); `src/surface.jl`
  (`check_fully_typed(…; rule10, reach)`); `test/declsigs.jl` (`vconv` at `Yours` is vacuous, no longer within).
- **Gates** (experiments `fts1`): `n97_rule10_check_signature` (H's `conv` at `Yours`: `:vacuous`, `r.within == 0`).
  The gate pinned the vacuous pass the review names (§5). No other gate changed.

## Costs

E-578 ([the registry](../../../writeup/record/experiments.md), §7): a package's precompile with and without the check,
as E-577; both settings on one compute node, one after the other, two runs each, 4 cores (r3: csp14c03, load 63 of 128).

| Package | Without the check | With: julia `next` + TraitWorld `unified` (control) | With: FT-S1 | Narrowings (FT-S1) | Log |
|---|---|---|---|---|---|
| `TableCore` (21 entries) | 3.2 to 3.5 s | 14.6, 14.6 s (×4.5) | 10.8, 10.9 s (×3.1) | 5 | `logs/gt39-tables-*-r3.txt` |
| `ODECore` (128 entries) | 6.4 to 6.6 s | 83.4, 83.2 s (×12.6) | 88.6, 89.1 s (×13.6) | 59 | `logs/gt39-odecore-*-r3.txt` |

Earlier library heads of the stage (load about 91 of 128, each with its control on the same node): d2d6fe9 (no family
narrowing) `TableCore` 10.7, 10.4 s and `ODECore` 54.8, 54.5 s, 32 narrowings (r1); ecfe5f4 (an abstract family narrowed)
10.9, 11.2 s and 66.2, 66.2 s, 50 narrowings (r2); the control 14.1 to 14.9 s and 82.1 to 87.9 s in both.
- **Reading the walk from the check's own inference pays:** at d2d6fe9, with 32 narrowings, `ODECore`'s check costs two
  thirds of the control's; the walk reads 1,582 of its readings from the check, 53 apart.
- **The narrowings the fixes add cost what they check:** each narrowed branch is one more closed check of the entry and
  its walk. The family narrowings (an abstract family, then a concrete one) take `ODECore` from 32 to 59 narrowings and
  its readings from 1,635 to 3,728; the check's factor ends where the control's is (×13.6 against ×12.6), not
  multiplied. `TableCore` (5 narrowings) stays at two thirds of the control's.
- **Where the rest goes, not profiled:** the count of closed checks per narrowed branch, each made apart, is the
  candidate (the proposal below); a profile decides before it is built.
- **The image** grows with the check: `ODECore` 3.84 to 6.63 MB (the control 5.97 MB), as E-577 found; not examined
  here.

## Results

### 2026-12-12: on the `fts1` trees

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

## The choices, for the review

Each is mine, made while building. None is in a reference yet (step 5 of the brief).

1. **Where uniform dispatch is asked.** At a call the check settles by following (the package's own function, a
   constructor), in any frame the walk follows. Not at Base's undeclared functions: those calls stay rule 14's residual
   ("rests on Base's `f`"), listed, and a more specific method Base already has is not narrowed; not at a declared
   function or an operation, typed by its declaration (rule 10's job). *Why:* these are exactly the calls the boundary
   pass lets through "followed at the open type" (`package.jl`, `CC.is_owner_only`); elsewhere another rule answers.
   *Open:* Base's existing methods at a residual call are a hole of the same kind (`something(x)` beside
   `something(::Some)`); the residual names them as unchecked until Base declares the function (rule 22).
2. **What a test by dispatch narrows to.** The type the method asks of the variable, read for each variable alone
   first; a covariant binding as a subtype, an invariant one exactly; a family at fresh stand-ins. One variable per
   narrowing, two levels deep (the walk's existing depth).
3. **A method that binds a variable to an abstract type exactly** (`Vector{Any}`, `Type{Number}`) narrows nothing: it
   takes the call only at an instance at a type no declaration admits (rule 6). *Why:* the composing argument's third
   lemma (instantiation only at declared types, the review's §5) and finding 6's reading (b) for rule 18 ("a program
   that puts a type that is no declared type … answers for the calls at it"). *For the review:* that sentence is item
   (2) of the order, not decided; if (a) is chosen instead, this choice still holds (an unbounded variable then calls
   nothing).
4. **A test by dispatch that cannot be followed is a fault** (`Tuple`; a method that narrows no variable). An `isa` test
   that cannot be followed is still only listed ("not followed"), as before. *Proposal:* make that a fault too, for
   the same reason; not done here, since it changes what passes beyond findings 1 to 4.
5. **The builtin test** reads the builtin's transfer function at the generalized arguments (a stand-in at its bound).
6. **`Union{}` at a reading** is within only where no fault of that reading makes it raise; else `:vacuous`. *Why not the
   review's literal test* (the whole method "may return at the bound"): it refuses a correct method whose returning
   path is a narrowed branch (corpus row P1: `T === Int ? m.v : error(…)`); the per-call raise test of rule 7, which
   the reading's faults carry, decides the same cases without that false refusal.
7. **When rule 10 runs.** At the module's end while it is open; after the definition otherwise; the cheap rules before
   the method exists. A refusal after the end deletes the method (as an edit's package check does); during a
   precompile the error fails the precompile.
8. **In a fully typed module rule 10's verdicts are package check faults** (`SurfaceFault` of rule 10), so enforce mode
   refuses the module at its end with every fault in one report, not the method at its definition.
9. **A later method judges again what rested on its function**: the methods whose rule 10 judgement reached it (the
   free judgement's frame edges and the code they hold; the walk's closed check edges), and the entries whose package
   check reached it (T-180's part that a later method changes). Not every entry of the module.
10. **Readings reused.** Rule 10 reads an entry's own readings where its meeting is the method's own signature; other
    meetings (an owner's wider method, an internal declared function's method) get one more package check per package,
    without the boundary pass. A method whose check signature selects another method (a kept form beside the method
    as written) is inferred itself at its check signature, not narrowed (as FT-6d did).
11. **The plain module's cost.** Base's declarations name no variable, so a plain package pays only the free judgement,
    moved from each definition to its module's end (the same count of inferences, now with every callee defined).
12. **The walk's readings from the check** (a Julia change, `ClosedCheck.unopt`): only frames at a stand-in, not a
    constant's frame; the last round's frame where the check infers again.
13. **`jl_module_being_defined`** (a Julia change): the runtime's own table of modules being evaluated, read under its
    lock, instead of a guess in the library (a module loaded from an image, an anonymous `Module()`).

## Proposals (rules beyond what the review says; not decided)

- **An abstract bound** (the review's finding 4, third bullet: a fault, "or the reference states why a fresh subtype
  stands for every subtype"). With uniform dispatch and builtins, a fresh subtype of `S` stands for every subtype as
  far as the package's own functions, builtins and type tests reach: each method at a subtype is narrowed (corpus row
  B2 is refused this way), a field read raises at the stand-in and is a fault. What it does not cover is the same as
  for an open variable: Base's undeclared functions at it (rule 14's residual). *Proposal:* the reference states this
  as the reason, and the abstract bound stays allowed; the alternative (a fault) would refuse 525 of 805 surface
  methods of the DataFrames fork's kind (the design §5) for a hole that is the residual's, not the bound's.
- **An `isa` test the check cannot follow is a fault** (choice 4), as a test by dispatch is.
- **Narrowed branches in one closed check** (GT-39): the narrowed readings of one depth, for every entry, as entries of
  one closed check, instead of one check each. Not built: it changes `_walk_and_narrow!`'s recursion, and a profile of
  `ODECore`'s check should first show that the closed checks per branch are where its time goes.

## What is left

- T-180 stays for what a later method changes beyond the reached entries (a new entry's interaction with an old one's
  existential places).
- Base's existing methods at a residual call (choice 1).
- The corpus's missing rows (its README): finding 6's cases, `unwrap`'s object, a package extension's method, composed
  instances.
- Step 5 (after the review): the references' rule text (traits §6.8, §14.1, §14.3, compiler §2.7), the lemma of
  uniform dispatch in the design note, decision rows, retired rows (T-189 to T-192, T-187; T-180 narrowed), Julia
  change rows, `state.md`, W-192's row, the review's addendum.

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
