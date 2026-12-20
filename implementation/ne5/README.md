# ne5: default deny at the entry, one call rule, the tripwire (E-675 to E-679)

Move 2's fifth stage ([the engine's design](../../../writeup/plans/2026-12-19-fta2-bounds-check.md) §2, §3, §5; design
branch `ne5-writeup`): the must-fix findings of [the review of ne4](../../../writeup/reviews/2026-12-20-ne4.md) fixed at
the structure, not per row.

- **julia** `ne3` f5889f50ce (`wt/ne3-julia`, read only): no change.
- **TraitWorld** `ne5` (`wt/ne5-tw`, off `ne4` b5083c6): `src/bounds.jl`, `src/package.jl`. Commits: ba622b5 (the entry,
  the call rule, the tripwire, D1, D2), 260ac45 (the tripwire reads a statement's outermost call; its controls; Base's
  default `getproperty`), 333f358 (a split no method of the module's own takes is a fault). Measured head: 333f358, but
  where a log's header names another.
- **The setting:** `common.sh`; `SETTING=on` (the default) stacks `prefs-on/` on the load path: the preference
  `bounds_engine` compiles the engine in and makes it **the engine of every module's end and edit** (open issue 329's
  fix). `SETTING=off` is the library as users get it, with the present check. `JULIA_TW_ENGINE` chooses nothing.

## How to run

```
tools-local/onnode.sh -c 4 -t 2:00:00 -m 24G -- bash wt/ne5-exp/implementation/ne5/corpus.sh <label> [bounds] [present] [-- row prefixes…]
tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne5-exp/implementation/ne5/cores.sh <label>    # cores.jl
tools-local/onnode.sh -c 4 -t 1:55:00 -m 24G -- bash wt/ne5-exp/implementation/ne5/gt39.sh <label>     # ../fts3/gt39.jl
tools-local/onnode.sh -c 4 -t 0:55:00 -m 24G -- bash wt/ne5-exp/implementation/ne5/n36.sh <label>
tools-local/onnode.sh -c 4 -t 0:40:00 -m 16G -- bash wt/ne5-exp/implementation/ne5/switch.sh <label>   # D1
FTA2_CONTROL=return_type,library bash …/corpus.sh <label> bounds -- q22 q23 e5c q24 e5a4             # the tripwire's control
LIB=wt/ne5-tw DEPOT=wt/ne5-depot-oracles wt/ne5-exp/tools/oracles/oracles.sh wt/ne3-julia ne5-quick --quick
```

- `corpus.sh`: the must-refuse corpus (`../must-refuse/rows`: ne4's 121 rows, the review of ne4's Q1 to Q29 copied
  from `../ne4-review/rows/`, and this stage's 13 variants `e5*.jl`), each row in a process of its own, four at a time.
  `corpus.jl` is `../ne4/corpus.jl` with the tripwire's count after each row (`tripwire: frames, statements at a
  stand-in, hits`) and each hit. The bounds engine runs with `SETTING=on`, the present engine with `SETTING=off`.
- `cores.jl` is `../ne2/cores.jl` with the tripwire's count per core (over the core's four checks).
- `dbg/`: the debugging scripts of the stage (the marks, row X17's edit).

## What changed, by finding

| finding | the rule as built |
|---|---|
| the entry (A1 to A4, C1) | `abstract_call_known` and `abstract_call_unknown` route every call whose types hold a stand-in anywhere (`holds`: the callee, an argument, a constant, a `PartialStruct`'s fields, a tuple, a `Type{…}`, a `UnionAll`'s body or bounds, a branch's types) to the engine's rules; the special calls refused (`return_type`, `typename`, `TypeVar`, `UnionAll`, the global reads and writes, `modifyfield!`) or the engine's (`_apply_iterate`, `invoke`, `applicable`, `hasmethod`, `throw`, `finalizer`; `typeof`'s kin by the table's `typeof`); every other builtin by the table; `abstract_eval_statement_expr`: `:new` and `:splatnew` of a known struct (else a fault; `Union{}` a fault), a static parameter, the uniform heads, anything else "not yet" |
| one call rule (A1, A2, A4) | a callee that holds a stand-in and names no owner: another owner's rules under the bound; the library an owner like any other, only a box's forwarder or a method at a box its machinery (`machinery_call`); at a value of no known type the library's function settled or a fault; the module's code given to another owner's function at an open value not yet (`undeclared_open_call`), as at concrete types; `Union{}` at the stand-in where the lookup under the bound finds a method a fault (`bottom_checked`); `findall` looks up another owner's function at a stand-in only for a declared call or the machinery |
| A3 | `return_type` at a stand-in refused at the entry |
| A5 (open issue 325) | a settled own call's abstract place read at a fresh stand-in under its type (`abstract_args`, `abstract_place`); a struct family's `UnionAll` as Julia reads it |
| the tripwire (C1) | after each frame of the engine's, every statement whose types hold a stand-in must carry the mark of the rule that answered its outermost call (`tripwire!`, `TRIP`, `tripwire()`); a hit is a "not yet" of its frame |
| D1 (open issue 329) | compiled in, the engine is the engine of every module's end and edit; a process that writes an image always checks with it (`use_bounds`) |
| D2 | `_build_base()` before the world is taken (`check_bounds`) |
| found by the stage's rows | Base's default `getproperty`, the only method under the bound, typed as the field read it is (E5F1, and 20 of `ODECore`'s entries); a split of a call at an open value that no method of the module's own takes is a fault (row X17's later constructor, met once its entry passed) |

## Results, 2026-12-20

One compute node (csp14c01), QoS standby, 4 cores a job, the node's load 10 to 23 of 128 (each log's header).

### E-675: the corpus and the tripwire

`logs/corpus-bounds-r3.log` (TraitWorld 333f358), `logs/corpus-present-r2.log` (260ac45; the present engine compiles
no `bounds.jl`); the last lines of each.

| | bounds engine | present engine |
|---|---|---|
| rows that pass | **155 of 163**, 3 expected failures (N13, N14: T-200; Y6: C-184) | 156 of 163, 6 expected failures (N13, N14, X14, Y6, Z9, RS5) |
| must refuse or report (132): by the bounds check, its own fault | **95** | |
| … by rule 10 after a "not yet" | 12: A1, L1, N3, RE1, X2 to X6, X14, Z10, Z2 (the declared result's conversion) | |
| … only as "not yet" | 4: Q7, Q8, E5B2 (the module's code given to `foreach`, open issue 333), E5E3 (`getindex` of a tuple at the bound, open issue 319) | |
| … by the library's other checks or the program's | 21 (E5A1, Q6, Q11, Q12 by their declared signatures, `DeclarationError`; F7B, N8, T5, U6, T1 at their definitions; N9 to N11, RW1, U2, U5, U7, V3, X16, X17 (reported at its edit), Z4; Y6) | |
| the review of ne4's 29 rows | **every one refused or caught**: 24 by the bounds check for a fault of its own (Q13 to Q17 as at ne4), Q7 and Q8 only as "not yet", Q6, Q11, Q12 by their declared signatures | 28 (Q20 accepted: traits T-204) |
| must pass (31) | 24 pass, N13 and N14 expected; refused: F6A, F6B (not yet only), P1 (open issue 324), P2, YK, as at ne4; U10 to U13, E5F1, E5F2 pass | |
| **the tripwire** | **0 hits in 163 rows' processes** | |

- `grep -E 'must (refuse|report)' logs/corpus-bounds-r3.log | grep -c 'bounds, own reason'`: 95; `… | grep -c 'rule 10 at a
  not-yet'`: 12; `… | grep -c 'not yet only'`: 4. No row that must be refused or reported fails.
- **The tripwire's control** (`logs/corpus-bounds-ctl4.log`, run on an uncommitted tree, `ba622b5+dirty`; on 333f358 the same 3 hits, `../ne5-review/logs/rows-ctlstage-r1.log`; `FTA2_CONTROL=return_type,library`: Julia's `return_type`
  and the library's lookup at the stand-in as at ne4): 3 hits, Q22, E5C2, Q23, each then refused as "not yet". With
  every rule on (`logs/corpus-bounds-s5.log` and r3) 0. A first version marked a statement at any call it made: the
  call `return_type` infers at the stand-in marked Q22's statement, and the control found nothing
  (`logs/corpus-bounds-ctl2.log`); the tripwire now reads the rule that answered the statement's outermost call.

### E-676: `TableCore` and `ODECore`

`logs/cores-r3.log` (`grep '^TableCore\|^ODECore'`), 333f358, three jobs on the node:

| core | pass | refused | not yet | ne4 (E-661) | tripwire | warm per entry | against plain inference |
|---|---|---|---|---|---|---|---|
| `TableCore` | 10 | 4 | 7 | 10, 4, 7 | 0 hits, 102 statements at a stand-in | 2.05 ms | 12.9 (not stable: 3.1 on the merge candidate, `../ne5-review/`, whose plain baseline took 12.4 ms against 3.3 ms) |
| `ODECore` | **66** | 2 | **60** | 46, 1, 81 | 0 hits, 10,752 statements | 9.55 ms | 100.9 (ne4 152) |

- `ODECore`'s 20 entries more pass by Base's default `getproperty` typed as `getfield` (field reads of the callbacks'
  and problems' structs at their stand-ins). The new refusal, `getindex(ParamView{S}, Symbol)`: `TraitIndexing.getparam`,
  another package's undeclared function at an open value, met once the field read is typed (porting cost).

### E-677: the precompile

`logs/gt39-*-r1.txt` (`grep '^precompile'`), 333f358, three runs per arm, each a process of its own; the node's load 15
to 23 (three jobs on it):

| core | arm | runs (s) | image | against plain |
|---|---|---|---|---|
| TableCore | plain, the library as users get it | 3.1, 3.1, 3.1 | 1.36 MB | 1 |
| TableCore | present check | 10.7, 10.7, 11.1 | 1.63 MB | 3.5x |
| TableCore | plain, the engine compiled in | 2.7, 2.7, 2.7 | 1.30 MB | 1 |
| TableCore | **bounds engine** | **4.4, 4.4, 4.2** | 1.35 MB | **1.6x (+1.6 s)** against plain with the engine compiled in; 1.4x against plain as users get it; ne4 4.0 s |
| ODECore | plain, the library as users get it | 6.3, 6.3, 6.3 | 3.78 MB | 1 |
| ODECore | present check | 58.9, 60.1, 59.0 | 5.83 MB | 9.4x |
| ODECore | plain, the engine compiled in | 6.4, 6.4, 6.4 | 3.77 MB | 1 |
| ODECore | **bounds engine** | **14.3, 14.1, 14.5** | 4.77 MB | **2.2x (+7.9 s)**; ne4 15.8 s |
- **Correction (the review of ne5, F10):** the off arms' log headers (`gt39-*-off-r1.txt`) read "setting on": `gt39.sh` set `SETTING` only for its `source` of `common.sh`, and `header` read the unset variable. The arms ran off (the present check's 58.9 to 60.1 s). `gt39.sh` now exports it. The factors 1.6x and 2.2x are against plain with the engine compiled in; against plain as users get it, 1.4x and 2.3x.

- The check's own line in `ODECore`'s precompile process (`grep '(bounds)'`): 5.41 to 5.48 s, of which compiling 3.11
  to 3.15 s (ne4 7.45 to 7.50 s, 3.57 to 3.62 s).

### E-678: the switch keys the images (D1), and D2

`logs/switch-r2.log`: RS5's package precompiled with the setting off (the present check accepts it; `rs5p(1, 2)`
raises), then loaded in the same depot with the setting on: compiled again, `BoundsCheckError … rs5p: nomethod: no
method: convert(Int64, String)`, not loaded; the same with `bounds_engine!(false)` in the session. D2: `check_bounds`
defines the build's replacements of Base before it takes its world (code; the review's `costs.jl` not rerun).

### E-679: the checks

| check | result | where |
|---|---|---|
| gate n36 | **passes with the engine off** (`OUTSIDE 0` of 529; the off log's header reads "setting on", the same fault of `n36.sh` as `gt39.sh`'s, now fixed); compiled in `OUTSIDE 112` of 1,079 (ne4 118 of 1,049; open issue 323) | `logs/n36-off-r1.txt`, `logs/n36-on-r1.txt` |
| the oracles, `--quick` | corpus (present engine) 156 of 163, RS5 (T-203) and Q20 (T-204) the present check's deviations; gates 170 of 174: n75 (open issue 289), n130 to n132 (open issue 316's fix, stage w316, not on this line); record KNOWN (299, 308). The three gates and the two rows are now in `../../tools/oracles/known.txt` | `../oracle-runs/ne5-quick/summary.md` |

## What is left

- Open issue 333: the module's code given to another owner's function is "not yet" (Q7, Q8, E5B2).
- Open issue 332: the tripwire is no gate in force (the gates run without the engine); a special builtin's own
  transfer function (`_apply_iterate`, `finalizer`) is Julia's.
- Open issues 319, 320, 321, 322, 323, 324, 326, 327, 328, 330 stand; E1 (fresh stand-ins per world) and D3 (the pass
  in no image) as the review recorded them.
