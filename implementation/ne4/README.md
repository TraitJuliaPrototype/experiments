# ne4: the bounds check made sound at its rules (E-660 to E-664)

Move 2's fourth stage ([the design](../../../writeup/plans/2026-12-19-fta2-bounds-check.md) §2, §3, §5; branch
`ne4-writeup`): the blockers of [the review of the new engine](../../../writeup/reviews/2026-12-20-new-engine.md),
each fixed at its rule.

- **julia** `ne3` f5889f50ce (`wt/ne3-julia`, read only): no change.
- **TraitWorld** `ne4` (`wt/ne4-tw`, off `ne3` a141563): `src/bounds.jl`, `src/TraitWorld.jl`, `src/package.jl`,
  `src/implement.jl`. The measured head: below, per run (each log's header).
- **The engine is compiled in only where TraitWorld's preference `bounds_engine = true` is set** (read at the library's
  compile time; it keys the library's image). `prefs-on/` is an environment stacked on the load path that sets it
  (`SETTING=on`, the default of `common.sh`); `SETTING=off` is the library as users get it. With the engine compiled in,
  the switch is unchanged: `JULIA_TW_ENGINE=bounds` or `bounds_engine!(true)`.

## How to run

```
tools-local/onnode.sh -c 4 -t 1:30:00 -m 24G -- bash wt/ne4-exp/implementation/ne4/corpus.sh <label> [bounds] [present]
tools-local/onnode.sh -c 4 -t 0:40:00 -m 16G -- bash wt/ne4-exp/implementation/ne4/probes.sh <label>     # ../ne-review/probes.jl
tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne4-exp/implementation/ne4/cores.sh <label>      # ../ne2/cores.jl
tools-local/onnode.sh -c 4 -t 1:30:00 -m 24G -- bash wt/ne4-exp/implementation/ne4/gt39.sh <label>       # ../fts3/gt39.jl
tools-local/onnode.sh -c 4 -t 0:40:00 -m 24G -- bash wt/ne4-exp/implementation/ne4/image.sh <label>
tools-local/onnode.sh -c 4 -t 0:50:00 -m 24G -- bash wt/ne4-exp/implementation/ne4/n36.sh <label>
LIB=wt/ne4-tw DEPOT=wt/ne4-depot-oracles wt/ne4-exp/tools/oracles/oracles.sh wt/ne3-julia ne4-checks gates lib base
bash wt/ne4-exp/implementation/ne4/audit_concrete.sh wt/ne3-julia wt/ne4-tw/src/bounds.jl [files]   # login node, seconds
```

- `corpus.sh`: the must-refuse corpus (`../must-refuse/rows`, 121 rows with the review's), **each row in a process of
  its own**, four at a time, through the bounds engine and through the present engine. `corpus.jl` is `../ne2/corpus.jl`
  for one row, without the runner's own `check_bounds` at an edit (an edit is refused by the engine's own path or not at
  all), each refusal tagged by the check that refused it and, for the bounds check, whether a fault of its own reason
  is among the faults or only "not yet".
- `dbg.sh` runs a diagnostic script of this directory (`dbg_u13.jl`, `dbg_fvec.jl`).
- `audit_concrete.sh`: the review's A1 tool. Every site of Julia's inference that reads a type's concreteness, layout or
  identity, by the function it is in, and whether the bounds check overrides that function (`logs/audit-r1.txt`:
  `abstractinterpretation.jl`, `typeinfer.jl`, `inferencestate.jl`; `logs/audit-r1-lattice.txt`: the lattice,
  `typeutils.jl`, `tfuncs.jl`).

## Results, 2026-12-20

One compute node (csp14c01), QoS standby, 4 cores a job, the node's load 9 to 19 of 128 (each log's header). The
measured heads: TraitWorld b5083c6 (corpus, probes, n36), e729906 (cores, precompile, image; the later commits change
only the obligations on another package's methods, which no core's check meets in one process), 4e64f3d (the oracles:
the later commits change only `src/bounds.jl`, which the library as users get it does not compile).

### The fixes, each at its rule (the review's blockers)

| blocker | the rule as built | where |
|---|---|---|
| 1. default deny | at a call whose argument types hold a stand-in, a builtin is typed by the table only: uniform (`tuple`, `typeof`, `svec`, `ifelse`, `throw`, `apply_type`, a field of a known struct), a type test at the generalization (`isa`, `===` `Bool`, `<:`, `typeassert` narrowing), a test by methods a fault, everything else refused; `Union{}` at the stand-in where the generalization returns a fault; Julia's special calls that read a type's identity or write a global refused; a test's `Conditional` the check's own; no `InterConditional` into a caller at a stand-in; `ifelse` joined without a meet; no stop at `Any` in the module's own frames | `src/bounds.jl`, transfer function 2 |
| 2. arms at stand-ins | by substitution: the bound met with the method's type at each place of a stand-in, a fresh stand-in per variable and type; a nested place from the intersection's environment; an abstract type's variables made fresh stand-ins; a type no stand-in stands under a fault | `narrowed_spec`, `narrow_to!` |
| 3. the own function left to dispatch | settled by one covering method per split, else a fault | `abstract_call_gf_by_type`, the own branch |
| 4. tables per world | `WorldTables` in the verdict cache: notes, verdicts, bounds, generalizations, arms, fresh stand-ins, places | `cache_of` |
| 5. a package's pass | keyed by the package's root module; an obligation discharged only on the methods its check read | `record_result!`, `read_by_check` |
| 6. the edit path | the module's end records the reach of its calls (`_record_entry_reach!`); a later method is checked by `check_edit` through `_package_check_edit` | `check_at_end`, `check_edit` |
| 7. the switch off | the engine and its workload compiled in only where the preference `bounds_engine` is set; Julia's native inference in the compiler's world | `src/TraitWorld.jl`, `_julia_rt` |

### The audit (A1): where Julia's inference reads a stand-in's concreteness

`logs/audit-r1.txt`, `logs/audit-r1-lattice.txt`. Each function with a site, by how a stand-in reaches it:

- **Overridden by the check:** `builtin_tfunction` (every builtin's transfer function in `tfuncs.jl`: `isa_tfunc`,
  `typeassert`'s, `apply_type_tfunc`, `fieldtype`'s, `sizeof`'s, the intrinsics', …), `abstract_call_builtin`,
  `abstract_call_known_impl`, `abstract_call_gf_by_type`, `findall`, `concrete_eval_eligible` (and semi-concrete
  evaluation behind it), `conditional_change`, `from_interprocedural!`, `global_assignment_rt_exct`,
  `abstract_eval_foreigncall`, `abstract_eval_cfunction`, `bail_out_call`, `bail_out_apply`, `abstract_applicable`,
  `_hasmethod_tfunc`, `abstract_invoke`.
- **Reached only through an override, which returns before it at an argument that holds a stand-in:** `isa_condition`,
  `egal_condition`, `form_partially_defined_struct`, `prove_type_test!` (a flag for code generation; the check's frames
  are never compiled), `form_mustalias_conditional` (no `MustAlias` in the check's lattice),
  `global_assignment_binding_rt_exct`, `abstract_eval_setglobal!` and the other global writes (refused in
  `abstract_call_known_impl`), `apply_refinement!` (a strict refinement only: a fresh stand-in is not below the slot's,
  so no slot is refined), `return_type_tfunc` (infers through the check's own interpreter).
- **The package mode's rules for a declared call** (`declared_*`, `operation_*`, `closed_*`, `note_used_type!`): the stop
  at a declaration (traits §14.3), which the check takes unchanged; a stand-in under a trait is a member by the assumed
  memberships.
- **Precision only, never a type at a stand-in narrower than the generalization's:** constant propagation's heuristics
  (`is_const_argtype`, `const_prop_function_heuristic`, `conditional_argtype`), effects (`adjust_effects`,
  `getfield_effects`, …), `widenreturn_partials`, `abstract_eval_partition_load`, `abstract_eval_special_value`; the
  optimizer and inlining (`inline_cost_model`, `collectinvokes!`), which the check does not run.
- **Reached at the module's own code, not overridden:** `abstract_apply` and `abstract_iteration` (a splat iterates by
  the generic function's call, the check's lookup); `abstract_eval_new` and `abstract_eval_splatnew` (`new` of the
  module's own type: lowering converts each field by `convert` first, the check's rule; a `splatnew` at a stand-in is not
  met in the corpus or the cores); `abstract_call` (`singleton_type` of the called function's type: a stand-in has no
  instance).
- **None is out of reach of an `AbstractInterpreter` override:** each takes the interpreter or is called only from a
  function that does. No change to Julia is needed (the stop rule of item 1 does not apply).

### E-660: the corpus, each row in a process of its own

`logs/corpus-bounds-r5.log`, `logs/corpus-present-r5.log` (the last three lines; a row's tag in brackets: the check that
refused it, and for the bounds check its reason with the kinds of its faults).

| | bounds engine | present engine |
|---|---|---|
| rows that pass | **110 of 121**, 3 expected failures (N13, N14: T-200; Y6: C-184) | 115 of 121, 6 expected failures (N13, N14, X14: T-193, Y6, Z9: T-195, RS5: T-203) |
| must refuse or report: by the check, its own fault | **63** | |
| … by rule 10 at a result typed `Any` after a "not yet" | **13**: A1, L1, N3, RE1, X2 to X6, X14, X17, Z10, Z2 (Julia's undeclared `convert`, `+`, `something`, … at an open value: open issues 319, 326) | |
| … only as "not yet" | **0** | |
| … by the library's other checks at a definition | 5 (F7B, N8, T5, U6: `ImplementError`; T1: `SurfaceError`) | |
| … by the program's check, a report or a verdict | 10 (N9, N10, N11, RW1, U2, U5, U7, V3, X16, Z4) | |
| must pass, refused | 8: F6A, F6B (not yet only), P2, U10, U11, U12, YK (as at ne3), **P1** (a test at a static parameter, open issue 324) | |
| the review's 12 rows (RS1 to RS7, RS9, RN1, RN2, RM1, RO1) | **12 refused** | 11 (RS5 accepted: T-203) |

- `grep -E 'must (refuse|report) +(PASS|FAIL)' logs/corpus-bounds-r5.log | grep -c 'bounds, own reason'`: 63; the same
  with `grep -c 'rule 10 at a not-yet'`: 13 (X17, a row that must be reported, among them).
- The rows are refused at their package or edit with the engine's own path: no check of the runner's own.

### The review's probes

`logs/probes-t4.log`: `check_bounds` refuses 16 of the 17 modules (`grep -c '(a) check_bounds: REFUSES'`), the module's end
with the switch on the same 16; A1 (`hasmethod(sin, (T,))`, the types as a tuple value, not an open value) accepted and
returns at run time. W1: refused, refused in the later world, refused after `reset!`. E1: the edit refused. O1: `O1B`
refused, "an obligation on another package's code whose check refused it".

### E-661: `TableCore` and `ODECore`

`logs/cores-r2.log` (`grep '^TableCore:\|^ODECore:\| cost:'`):

| core | pass | refused | not yet | ne3 (E-657) | warm per entry | against plain inference |
|---|---|---|---|---|---|---|
| `TableCore` | 10 | 4 | 7 | 11, 3, 7 | 1.61 ms | 10.2 |
| `ODECore` | 46 | 1 | 81 | 45, 4, 79 | 14.55 ms | 152 (ne3 38) |

- **The entries that change** (the verdicts sorted by entry against `../ne3/logs/cores-r1.log`):
  - `TableCore.nrow`: pass, now refused: `nrows(t.cols[1])` at `Any` is a call left to dispatch at the module's own
    function (blocker 3). The column read from a `Vector{Column}` is typed `Any` by Julia's result of `getindex`, where a
    column's type would be known by its set; E-645 named the same entry as refused by the probe's reading.
  - `ODECore.at`, `newton_stage!`, `nlstage!`: refused, now "not yet": each keeps its faults (`no method for some type
    under the bound: core_rhs!`, a branch on a non-`Bool`) and also meets Julia's undeclared `getproperty` at an open
    value typed at the bound.
  - `ODECore.FunctionVectorEventCallback` (the outer constructor): not yet, now passes: its calls are the library's
    conversions at the box (`logs/dbg-fvec.log`); ne3's fault `convert(Int, a box)` is not met (not traced further).
- No entry that passes the present check is refused for a fault true for no type under its bounds but `nrow` (porting
  cost: a column's type is known by its set at run time, the check reads `Any`).

### E-662: the precompile

`logs/gt39-*-r1.txt` (`grep '^precompile\|(bounds)'`), three runs per arm, each a process of its own:

| core | arm | runs (s) | image | against plain |
|---|---|---|---|---|
| TableCore | plain, the library as users get it | 3.0, 3.0, 3.0 | 1.36 MB | 1 |
| TableCore | present check | 10.5, 10.6, 10.6 | 1.63 MB | 3.5x |
| TableCore | plain, the engine compiled in | 2.6, 2.6, 2.6 | 1.30 MB | 1 |
| TableCore | **bounds engine** | **4.0, 4.0, 4.0** | 1.35 MB | **1.5x (+1.4 s)** |
| ODECore | plain, the library as users get it | 6.1, 6.1, 6.0 | 3.77 MB | 1 |
| ODECore | present check | 56.2, 55.9, 56.3 | 5.83 MB | 9.2x |
| ODECore | plain, the engine compiled in | 6.1, 6.1, 6.2 | 3.77 MB | 1 |
| ODECore | **bounds engine** | **15.8, 15.8, 15.8** | 4.75 MB | **2.6x (+9.7 s)** |

- The check's own line in the precompile process: `TableCore` 1.10 to 1.11 s, of which compiling 1.06 to 1.07 s;
  `ODECore` 7.45 to 7.50 s, of which compiling 3.57 to 3.62 s (recompiling 0.98 to 1.0 s); the drop 0.06 and 0.08 s.
- The verdict split beside the ratio: E-661 (`TableCore` 14 of 21 entries decided, `ODECore` 47 of 128).

### E-663: the library as users get it

`logs/image-r1.txt`, `logs/image-unified-r1.txt` (`grep 'precompile TraitWorld\|bytes\|worlds ('`):

| library | precompile TraitWorld | `.so` | `.ji` | load | first native inference, compiling |
|---|---|---|---|---|---|
| `unified` 47e4f2b, no engine (the control) | 10.8 s | 10.09 MB | 0.79 MB | 0.18 to 0.20 s | 0.019 s |
| `ne4`, the engine off (as users get it) | 11.0 s | 10.09 MB | 0.80 MB | 0.19 s | 0.019 to 0.020 s |
| `ne4`, the engine compiled in | 33.3 s | 22.73 MB | 0.88 MB | 0.22 to 0.25 s | **5.27 to 5.40 s** |

- With the engine off nothing of it is in the library (`engine compiled in (off): false false`): users who never
  switch it on pay nothing.
- With it compiled in, a first native inference from the latest world compiles 5.3 s (E-659 at ne3: 0.87 s): the
  check's interpreter type's methods end more of Julia's inference compiled at an abstract interpreter (open issue 322).
  The check's own calls of native inference run in the compiler's world and do not pay it.

### E-664: the checks

| check | result | where |
|---|---|---|
| gates in force and stage gates | **170 of 171**, n75 fails (open issue 289) | `../oracle-runs/ne4-checks/summary.md` |
| gate n36 | **passes with the engine off** (`OUTSIDE 0`); with it compiled in `OUTSIDE 118` of 1,049: the methods of `Base.Compiler`'s functions at the check's interpreter type and the library's functions compiled only from them (open issue 323) | `logs/n36-off-r3.txt`, `logs/n36-on-r3.txt` |
| the library's 26 test files | **25 of 26**, `declsigs.jl` fails (open issue 309) | `../oracle-runs/ne4-checks/summary.md` |
| Base's `Compiler/inline`, `Compiler/inference` | 358 4 362 and 1846 10 1856, **as vanilla**; `ambiguous` and `detect_ambiguities(Base)` as `next` (open issue 304) | `../oracle-runs/ne4-checks/summary.md` |

The logs of earlier runs in this directory are of the stage's intermediate heads (each header names its head): `r1` to
`r4` of the corpus, `t1` to `t3` of the probes, `r1` of the cores (no entries run), `r1` and `r2` of n36; the tables
above cite the runs on the measured heads.
