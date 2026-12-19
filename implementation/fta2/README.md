# fta2: move 2's probe, the stand-in's two forms (E-645)

The question ([the design](../../../writeup/plans/2026-12-19-fta2-bounds-check.md), on branch `fta2-writeup`; the review of
the architecture §5.3): is the stand-in of a bounded variable in the bounds check a concrete type made opaque by the
transfer functions (form A), or a fresh trait under its bound (form B)? The stop rule (the design §6) was committed with
E-645's row before the run.

## What is here

- `BoundsProbe.jl`: the bounds check, built only as far as the probe needs. An interpreter of the compiler's
  (`BoundsInterp <: AbstractInterpreter`) that wraps a package check's `NativeInterpreter`, in Julia code, no runtime
  change. Its overrides: the lookup under the bound (`find_method_matches`), the table of builtins (`builtin_tfunction`,
  `abstract_call_builtin` for a test's branch), no evaluation at a stand-in (`concrete_eval_eligible`). Form A asks the
  lookup at a type variable under the stand-in's bound; form B makes each stand-in a fresh trait (`@trait SB_k <: X`,
  `All{S, SB_k}` under an abstract type) and asks Julia's own lookup in the could-join mode. The fourth change, opt-in
  (`FTA2_NARROW=1`): `conditional_change` keeps a branch's refinement at a stand-in to a type under its bound.
- `probe.jl`: the rows, `TableCore`, probe 3's harness. `rows/`: H1 (a test by methods) and G1 (a generated function),
  written for the probe; the corpus has no row for either.
- `probe.sh` (the probe), `baseline.sh` (the present check through the corpus runner, `corpus_run.jl`, a copy of
  `../must-refuse/run.jl` that reads its rows' directory from `CORPUS_DIR`).

## How to run

```
tools-local/onnode.sh -c 4 -t 0:28:00 -m 24G -- wt/fta2-exp/implementation/fta2/probe.sh <label> [rows|diag|tablecore|cost]...
tools-local/onnode.sh -c 4 -t 0:28:00 -m 24G -- env FTA2_NARROW=1 wt/fta2-exp/implementation/fta2/probe.sh <label>n ...
tools-local/onnode.sh -c 4 -t 0:20:00 -m 16G -- wt/fta2-exp/implementation/fta2/baseline.sh
```
`FTA2_ROWS=A1,D1` runs those rows; `FTA2_DEBUG=1` prints each lookup at an open value.

## Results, 2026-12-19

julia `w197` d5d6167518 (`wt/w197-julia`, read-only), TraitWorld 47e4f2b (`wt/fta2-tw`), `TableCore` from TraitTables
e1ec1f4; compute node csp14c01, load 21 to 28 of 128, 4 cores, QoS standby; one run each.

### (1) The rows

12 rows, one per way a type is told apart, and 3 that must pass. A row is refused by the pass alone: no walk, no second
reading, no rule 10 at the module's end.

| Row | Way | A | B | the present check |
|---|---|---|---|---|
| A1 | dispatch at a concrete type | refused | refused | refused |
| A3 | dispatch at `Type{T}` | refused | **defines** | refused |
| A5 | dispatch at an abstract family | refused | refused | refused |
| X6 | dispatch at a splat | refused | refused | refused |
| E | a field of the stand-in | refused | refused | refused |
| R1 | a folded branch, `fieldcount(T)` | refused | refused | refused |
| R2 | layout, `isbitstype(T)` | refused | refused | refused |
| X9 | reflection into a value | refused | refused | refused |
| H1 | a test by methods, `applicable` | refused | refused | refused |
| G1 | a generated function | refused | refused | refused |
| D1 | narrowing by `isa`, then a field | refused (its reason only with the fourth change) | refused without the fourth change, by another call; **defines** with it | refused |
| B2 | an abstract bound, a helper's second method | refused | **defines** | refused |
| P1, P2, N1 | must pass | pass, pass, pass | pass, pass, **N1 refused** | pass |

- Counts: `grep 'rows refused' logs/probe-r1.log` (A 12, B 10 of 12) and `logs/probe-r1n.log` (with the fourth change).
  The present check: `logs/baseline-present.log` (`rows: 13 of 13 pass`, `rows: 2 of 2 pass`). The present check's
  entries without its walk refuse 0 of 12, with it 10 (`rows refused` line: rule 10 at the module's end not counted there).
- D1 under A without the fourth change: refused for "returns Any" (`grep '  D1 A faults' logs/probe-r1.log`), from a field
  read of the stand-in inside Base's `getproperty`: the branch was read at the stand-in, not at `Wrap`. With it:
  "returns `U`, outside the declared `T`", the row's reason (`logs/probe-r1n.log`).
- Why B leaves rows: `grep '^could_join\|^Tuple' logs/probe-r1.log`. The could-join lookup keeps `hh(::Int)` at a fresh
  trait, not `kk(::Type{Int})` at `Type{SB}` nor `vv(::Vector{Int})` at `Vector{SB}`: an invariant position meets only
  equal types (A3). Under an abstract bound the stand-in `All{U, SB}` meets no type under `U` that is not a member, so
  `isa` folds to `false` (D1 with the fourth change) and `tom(::Feet)` is dropped (B2). N1: `a + b` at two values of
  `SB` has no same-type entry, and the static parameter `T` is `Type{<:SB}`: the one type all values share is lost.

### (2) `TableCore`

`grep '^TableCore' logs/probe-r2n.log` and the per-entry lines above it. 21 entries.

| | present | A | B |
|---|---|---|---|
| entries that pass | 18 | 15 | 16 |
| of the present's 18, still pass | | 14 | 15 |

The present's passes each form refuses, each explained:
- `rows`, `sortby` (both forms; `describe` too, refused by the present for another reason): "left to dispatch" at
  `take(::Compiled{<:Column}, …)`. **The probe's verdict, not the form:** the probe reads calls left to dispatch from the
  lookup, and lacks compiler §2.7's function barrier (a call at a value known by its set is one a program's build branches
  over the members at). True for no type.
- `nrow` (A): the operation `nrows` at the union of the members assumed at `Table.cols`. **The probe:** its split of the
  module's own function is built for a call without a union only. True for no type.
- `floats(c, skip)` (both): `Float64(x)` at an unbounded cell type: raises at `T = String`. **True for some type**
  (E-571's fault); the present check reports the same call at `floats(c)` (`TableCore.jl:109`). Porting cost.
- `floats(c)` passes under both forms where the present refuses it: the probe attributes a callee's fault to the callee's
  entry only.

### (3) The cost, probe 3's harness

`grep '^trivial\|^typical' logs/probe-r3n.log`; the pass's share: the indented lines above each.

| Entries | plain inference, ms/entry | present check | A | B |
|---|---|---|---|---|
| trivial K=10 | 0.055 | 10.9 (×198) | 4.6 (×84) | 7.8 (×142) |
| trivial K=40 | 0.033 | 3.8 (×114) | 2.3 (×69) | 2.6 (×77) |
| typical K=10 | 0.111 | 53.5 (×483) | 17.0 (×153) | 24.0 (×217) |
| typical K=40 | 0.088 | 37.4 (×426) | 9.0 (×103) | 10.8 (×123) |

A and B "again" (a fresh module of the same entries, the callees' code kept under the form's owner). The pass is 330 of
361 ms at typical K=40 under A; the check signatures 22 ms. The pass still infers Base's code at the stand-in (the
migration's step 1: no stop at another owner's function yet) and keeps no code between checks: what step 4 and step 5
change was not measured.

### (4) The code

`BoundsProbe.jl` is 632 lines with both forms. Form A's own part: the generalization and the narrowed signature, about
70 lines. Form B's: the fresh traits and the could-join lookup, about 40 lines, but it would need a runtime change for
B to hold: could-join at invariant and `Type{}` positions and under `All{…}`, and a trait that is one member for
same-type operations and static parameters.

### The stop rule (the design §6)

- **K1:** B meets it (A3, B2 not refused). A meets it without the fourth change (D1 refused for another reason); with
  it, A refuses all 12 for their reasons.
- **K2:** neither form refuses a `TableCore` entry that no type fails, apart from the probe's own reading (the function
  barrier, a split at a union), each named above.
- **K3:** both forms meet it as measured: 69 to 153 times plain inference (A), 77 to 217 (B), against the present
  check's 114 to 483 on the same node.
