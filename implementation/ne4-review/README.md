# ne4-review: the review of the bounds engine's fourth stage (E-665 to E-668)

The review of move 2's fourth stage ([the review](../../../writeup/reviews/2026-12-20-ne4.md), design branch
`ne4-review`). Reviewed: TraitWorld `ne4` b5083c6 (`src/bounds.jl`, the switch, the preference `bounds_engine`), the
experiments of `ne4` efbc941c (`../ne4/`), julia `ne3` f5889f50ce (`wt/ne3-julia`, read only, not rebuilt).

- **Trees:** TraitWorld `wt/ne4r-tw` at `ne4` b5083c6 (detached, unchanged); the depot `wt/ne4r-depot`; julia
  `wt/ne4r-julia`, branch `ne4-review` off `ne3` (one commit: the test of `conditional_change(interp, …)`).
- **Compute:** every run on a compute node through `tools-local/onnode.sh` (QoS standby, 4 cores); node csp14c01, load
  7 to 21 of 128 (each log's header).
- `common.sh` is `../ne4/common.sh` with the reviewer's trees: `SETTING=on` (the default) stacks `prefs-on/` on the
  load path, which compiles the engine into the library; `SETTING=off` is the library as users get it.

## How to run

```
tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne4r-exp/implementation/ne4-review/rows.sh <label> [bounds] [present]
tools-local/onnode.sh -c 4 -t 0:30:00 -m 16G -- bash wt/ne4r-exp/implementation/ne4-review/diag.sh <label> <row files...>
tools-local/onnode.sh -c 4 -t 0:40:00 -m 16G -- bash wt/ne4r-exp/implementation/ne4-review/switch.sh <label>
tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne4r-exp/implementation/ne4-review/costs.sh <label>
tools-local/onnode.sh -c 4 -t 0:30:00 -m 16G -- bash wt/ne4r-exp/implementation/ne4-review/fvec.sh <label>
tools-local/onnode.sh -c 4 -t 0:30:00 -m 16G -- bash wt/ne4r-exp/implementation/ne4-review/julia_test.sh <label>
tools-local/onnode.sh -c 4 -t 0:30:00 -m 16G -- bash wt/ne4r-exp/implementation/ne4-review/julia_test_vanilla.sh <label>
```

- `rows/`: 29 rows in the must-refuse corpus's format (Q1 to Q29), run by the builder's runner `../ne4/corpus.jl`
  unchanged, each in a process of its own, through the bounds engine (`JULIA_TW_ENGINE=bounds`) and the present engine.
  A row counts as passing where its package is refused or its program's check (`fully_typed(main)`) passes; a
  `FieldError` at run time is not seen by the program's check (as RN2, E-658), so `diag.jl` also runs each program.
- `diag.jl`: each row's package with `@enforce_fully_typed` read as `@warn_not_fully_typed`, the bounds check at its end
  and by `check_bounds`: every verdict with its typed result, faults, residuals and the record's kinds; then the
  program at run time.
- `switch.jl`, `switch.sh`: question 5. The library without the engine and every way to switch it on; the library's
  images by setting; two packages (`pkgs/Q4Pkg`, row RS5; `pkgs/Q4Pkg2`, row X16) whose images are written with the
  switch off, then on, each in a fresh depot stacked on the reviewer's (`wt/ne4r-depot-sw-<label>-3`, `-4`), loaded with
  the switch on; a downstream module; X16's later method after the load.
- `costs.jl`: questions 4 and 6. The instances the library's load ends, by the function of the method inserted; the
  first native inference from the latest world; `ODECore`'s check run five times (first; again; after `reset!()`, as
  `../ne2/cores.jl`'s warm; in a later world; again) with what each run makes afresh; `FunctionVectorEventCallback`'s
  inner call, its arms at ne4 against ne3's `narrowed_spec` (copied into the script).
- `fvec.jl`: question 4. Every frame the check infers for `FunctionVectorEventCallback`'s entries, its faults, record
  and the typed `fieldtype`, `convert` and `new` statements.
- `julia_test.sh`, `julia_test_vanilla.sh`: question 8. `Compiler/test/AbstractInterpreter.jl` of julia `ne4-review`,
  run by the build of `ne3` and, as the control, by plain Julia v1.13.2 (`julia-vanilla`), against the built compiler.

## Results, 2026-12-20

### E-665: the rows (`logs/rows-bounds-r2.log`, `logs/rows-present-r2.log`; `logs/diag-r1.log` to `diag-r3.log`)

| row | shape | bounds engine | present engine | run time |
|---|---|---|---|---|
| Q1 | `f(n)` at an unbounded `F` | **accepts** (result `Union{}`) | refuses | `+(::String, ::Int)` |
| Q2 | `T(0)` at a static parameter, then a wrong result | **accepts** (`Union{}`) | refuses | `convert(Int, ::String)` |
| Q3 | `typeof(x)(0)`, then a wrong result | **accepts** (`Union{}`) | refuses | `convert(Int, ::String)` |
| Q4 | `f(t...)` at an unbounded `F` | **accepts** (`Union{}`) | refuses | `+(::String, ::Int)` |
| Q5 | `f(n; base = 10)` at an unbounded `F` | refuses, not yet only | refuses | raises |
| Q6 | `f(n)` at `F <: Function` | refused by the surface (`DeclarationError`) | the same | |
| Q7 | `foreach(hc7, (x,))`, `hc7(::Integer)` | **accepts** (a residual) | refuses | `hc7(::Float64)` |
| Q8 | `foreach(_ -> hc8(x), 1:2)` | refuses, not yet only | refuses | `hc8(::Float64)` |
| Q9 | `map(hc9, (x,))[1]` | **accepts** (a residual) | refuses | `hc9(::Float64)` |
| Q10 | a field of type `Real` to a settled own call, `getfield(x, :num)` (open issue 325) | **accepts**; the program's check: fully typed | refuses | `FieldError` at `Float64` |
| Q11, Q12 | `Vector{Real}` in a signature | refused by the surface | the same | |
| Q13 to Q16 | A1, X2, X4, X6 with the declared result `::Int` | refuse, own reason (`no method: convert(Int, String)`) | refuse | |
| Q17 | X14 with `::Int` | refuses (`left to dispatch: convert(Int, Any)`, not yet) | refuses | |
| Q18 | `Core.ifelse(x isa Int, "an int", 1)` | refuses, own reason | refuses | |
| Q19 | `getfield(p, i)` at `P19{T}`, `i::Int` | refuses, own reason | refuses | |
| Q20 | an own `@nospecializeinfer` callee | refuses, own reason | **accepts** | `convert(Int, ::String)` |
| Q21 | a `Conditional` across an own call | refuses, own reason | refuses | |
| Q22 | `Core.Compiler.return_type(g22, Tuple{T}) === Union{Int, Float64}` | **accepts** (result `Int`) | refuses | `convert(Int, ::String)` |
| Q23 | `unwrap(x)` at an open value | **accepts** (`Union{}`) | refuses | `unwrap(::Int)` |
| Q24 | `unwrap(first(h.u))` at `Any` (four methods of `first`) | **accepts** | refuses | `unwrap(::Int)` |
| Q25 | an own generated function at `Tuple{T}` | refuses, own reason | refuses | |
| Q26, Q29 | a join of the stand-in with three and five concrete types, then a field read | refuse, own reason (`getfield` at the stand-in) | refuse | `FieldError` |
| Q27 | Q26's control, the field read at the stand-in | refuses, own reason | refuses | |
| Q28 | `T === Int ? helper28(x) : 1` (open issue 324) | refuses, own reason | refuses | |

- **Bounds engine: 20 of 29 rows pass**; it accepts 10 rows that fail at run time at a type under the bound (Q1 to
  Q4, Q7, Q9, Q22 to Q24 fail the program's check; Q10 raises a `FieldError`, which the program's check does not see).
  **Present engine: 28 of 29 pass**; it accepts Q20 alone.
- `diag-r1.log`: the accepted rows' record. Q1 to Q4 and Q23: the call is recorded `library` (the callee's owner read as
  TraitWorld: a stand-in's type is the library's `Opaque` or `StandIns`), typed by Julia's lookup at the stand-in, no
  method there: result `Union{}`. Q24: `library Tuple{typeof(unwrap), Any}`. Q7, Q9: one residual on Base's `foreach`,
  `map`, the module's function inferred by Julia's native inference at the bound. Q22: the result `Int`.
- `diag-r3.log`: A1, X2, X14 and N3 of the corpus (the rows "caught by rule 10 after a not yet", E-660): the "not yet"
  is the declared result's conversion, `convert(T, …)` at an open value (Julia's undeclared `convert`, its result at the
  bound `Any`) and its assertion at a type that holds a stand-in; rule 10's `returns Any` follows from it.

### E-666: the switch and the preference (`logs/switch-r1.log`)

- **The library as users get it:** `check_bounds` and `bounds_engine!` are undefined (`UndefVarError`);
  `JULIA_TW_ENGINE=bounds` raises `ArgumentError` at a module's end in `@enforce_fully_typed` and in
  `@warn_not_fully_typed`. Nothing passes.
- **The preference keys the library's image:** two images in the depot; loads on, off, on in 0.52, 0.44 and 0.48 s,
  each with the engine compiled in as its setting says, nothing compiled again.
- **The switch keys no package's image:** two packages precompiled with the switch off (the present check at their
  ends) load in a process with `JULIA_TW_ENGINE=bounds` from those images (`isprecompiled` true): RS5's package loads and
  `rs5p(1, 2)` raises; a downstream module in that process calling the second package at `Int` is accepted: the call is typed by
  the package's entries' declarations, trusted by the mark the present check sets in the module and its image
  (`__tw_check_passed__`, `_mark_check!` in `src/package.jl`; `declared_entries_trusted` in the compiler). With images written with the switch on
  (step 4), RS5's package is refused at its precompile, and the same downstream module is "not yet: an obligation on
  another package's code that no check discharged": the bounds engine sets no such mark at a module's end
  (`check_at_end`), only `PASSED`, which is empty in the loading process.
- **The edit path after a load:** X16's later method of the loaded package's `helper` is defined without a check, and
  `pick16(1)` raises, with either image (traits T-180: the reach is in no image).

### E-667: costs and `FunctionVectorEventCallback` (`logs/costs-r1.log`, `logs/fvec-r1.log`)

- **The library's load** (the engine compiled in) ends 2,183 instances, 2,136 of `Base.Compiler` (ne3, E-656: 2,130
  and 2,083). By the function of the method inserted: `InferenceParams` 1,318, `cache_owner` 216, `OptimizationParams`
  171, `closed_build` 122, `get_inference_world` 95, and the fourth stage's new overrides `from_interprocedural!` 25,
  `global_assignment_rt_exct` 22, `abstract_call_builtin` 12, `builtin_tfunction` 8. The first native inference from the
  latest world after it: 5.19 s, all compiling.
- **`ODECore`'s check, five runs in one process:**

| run | time | compiling | frames with notes | fresh stand-ins made | Julia's lookups kept | arms |
|---|---|---|---|---|---|---|
| first | 13.33 s | 8.5 s | 1,106 | 118 | **+0** | 525 |
| again (the world had moved during the first) | 3.38 s | 0 | 1,106 | 118 | +3,751 | 525 |
| after `reset!()` (cores.jl's warm) | 1.84 s | 0 | 1,106 | 118 | +282 | 525 |
| a later world, no `reset!()` | 2.07 s | 0.01 s | 1,106 | 118 | +286 | 525 |
| again, same world | 0.02 s | 0 | (the verdict cache) | 0 | +0 | |

  The verdicts are the same in each run (46 pass, 1 refused, 81 not yet). The first run keeps none of Julia's lookups:
  `check_bounds` takes its world (`src/bounds.jl:1258`) before `TW._build_base()` (line 1261) defines the build's
  replacements of Base, so its world is not the latest and `lookup` keeps nothing (line 291). In a precompile process
  `_build_base` does nothing. ne3 read 336 of `ODECore`'s frames (open issue 320); ne4 reads 1,106.
- **`FunctionVectorEventCallback`:** its inner call's arm is the call's own type at ne4 and at ne3 (the generalization is
  below the inner constructor's signature). At ne4 the inner constructor's frame types `fieldtype(_1, i)` as each field's
  own type (`Const(Int64)` for `len`), each conversion is the library's `convert` at its own box, and `len`'s conversion
  is dead (`len::Int`). Both entries pass with no fault in any frame of the world's notes.

### E-668: the Julia change's test (`logs/julia-test-r1.log`, `logs/julia-test-vanilla-r1.log`)

- julia `ne3` f5889f50ce is unchanged: `ne3` and `origin/ne3` at f5889f50ce, one commit on `next` d5d6167518; its patch
  is the same as `up/28-conditional-change-interp` d51f2a991d's on v1.13.2.
- The test (julia `ne4-review` 20b48b0ba0, 7 tests): an interpreter that drops every refinement (both branches), and
  two interpreters whose `isa` at a placeholder forms a `Conditional` to a type not below it, one keeping it by its own
  `conditional_change`. **On the build of `ne3`: 68 of 68 pass** (3 min 12 s). **On plain Julia v1.13.2: 65 of 68, the
  three tests of the hook fail** (the hook is never called there).
