# ne9: another owner's call is typed at the constants its caller knows (findings 380, 355, 381; E-800 to E-804)

- **julia** `wt/m384-julia` 91711cfeda (`next`), read only. No change to Julia.
- **TraitWorld** `ne9` (`wt/ne9-tw`, off `unified` f09d0c3): `src/bounds.jl`, `src/bounds_workload.jl`; commits e2c8c38, 9a289eb.
- **experiments** `ne9` (`wt/ne9-exp`, off `main`): this directory, 32 rows in `../must-refuse/`, the table's cases in `../ne8b/`
  (`cases-ne9.jl`, `mkpkgs-ne9.py`), `../oracle-runs/ne9-full`.
- **The setting:** the engine on. The oracles run with it off, as users get the library.
- Logs named `*-i7*` are at 9a289eb. `rows-new-ne8b-i7`, `attack-i7-ne8b-tw` are f09d0c3's, the comparison. The attack's log at this stage's
  library says `e2c8c38+dirty`: it ran before the commit, on the same source.

## How to run

From the workspace's root, through `tools-local/onnode.sh`; P is `wt/ne9-exp/implementation/ne9`.

```
-c 8 -m 40G -t 1:00:00            -- bash $P/stage.sh rows.sh <label> [k1_ j1_ …]     # E-800: the corpus; LIB=wt/ne8b-tw before: f09d0c3; SETTING=off: the present check
-c 8 -m 40G -t 1:00:00            -- bash $P/stage.sh cores.sh <label>                # E-801: the cores; faultdiff.py compares two logs; stage.sh audit.sh: the audit's runs
-c 24 -m 90G -t 1:30:00 -- env JOBS=22 bash $P/table.sh table <label>                 # E-802: the standing test; `mutants <label> known julia`: its test
-c 8 -m 30G -t 30:00              -- bash $P/attack.sh <label>                        # E-803: the attacks; findings.sh: the findings' cases
-c 4 -m 24G -t 1:00:00            -- bash $P/gtab.sh <label>                          # E-804: precompile times
```

## The rule

**Another owner's call is typed at what its caller's frame knows of the arguments, its constants included.** At the types alone
`r.n = "one"` returns, by the fields that are Strings (380), and `t[1]` of a `(Int, String)` is their union (355, 381).

- **What is known:** a constant, or a tuple or struct with known parts (`PartialStruct`). An argument that holds a stand-in is its
  generalized type.
- **How it is typed:** Julia's own inference of each matching method at those arguments (`known_row`), asked for, not left to Julia's
  estimate of the gain. The results of several methods are joined.
- **Where:** every place that types such a call: the obligation, each split of its unions, the residual at an open value, the
  library's own functions, a call whose every argument is a constant.
- **The module's own functions** are read at each call's constants (`force_const_prop`), so a constant reaches another owner's call
  through a helper.

### What was settled

| Point | The rule as built |
|---|---|
| Two results, at the constants and at the types | Both hold at every run. The narrower stands, for the result and for the exception type. Where neither is narrower: the types' |
| `Union{}` at the constants | The raise rule reads the exception type and the callee **at the constants**. A `throw` in a branch the constants do not select says nothing (K9) |
| A call that Julia evaluates at its constants and that raises | Read from its inference at the same constants |
| Effects | None claimed for such a call |
| Several methods | Each is typed at the constants (K10, J8), so 380's pattern is not left open there. A split that no run takes is left out |
| `Conditional`, `MustAlias` | About the caller's slots: the value they have in the callee, or its type (K21) |
| Keyword calls | The named tuple keeps its known fields (K11). One with a field of a union type is no struct of known fields: the types' result |
| Recursion, long inference | Julia's own limits hold; only the call itself is forced, not what it calls. `t-*` of `attack.jl`: at most 1.6 s |
| `@constprop :none` on the callee | Ignored: it is a hint about cost. `@nospecializeinfer` is respected |

### Edges

- An inference at constants gives a code instance that names its edges, as Julia keeps a constant's result. The verdict keeps
  them as a question of a new kind, `:known`.
- An inference that fails makes the entry not sure.
- A method in it that asserts its effects makes the entry not sure (Y4): Julia may evaluate it and leaves no edge.
- The results are kept for one world only, for the same reason. `Y4two` was a wrong acceptance while they were kept longer.

### Soundness: what a constant may not do

- **An entry of any number of arguments is read at one number.** `length((1, xs...)) > 2` is false there and true at a longer call.
  Constants would have folded it, a new wrong acceptance. So such an entry, and one with a count variable (`NTuple{N}`), is read
  without constants, as before, in frames of its own (K20, J9; `n-*` of `attack.jl`).
- **A frame at one constant is not used at another** (K14, K15), nor after a global constant is replaced (Y9, Y10).
- **A loop that widens** is read again at what it knows then (K13; `loop-ok`, `while-ok`, `corr-ok`).

## Results, 2026-12-23

### E-800: the corpus

| | Pass | Fail | Log |
|---|---|---|---|
| All 238 rows, this stage | 230, and 3 expected failures | F6A F6B P1 P2 YK, as before | `rows-i7` |
| The 32 new rows, this stage | **32** | none | `rows-i7` |
| The 32 new rows, f09d0c3 | 16 | 16: J1 J3 to J8 J10 refused; K5 K6 K7 K9 K10 K16 K17 K19 | `rows-new-ne8b-i7` |
| The 32 new rows, the present check | 19 | 13 accepted, marked T-215 | `rows-new-off-i7` |

- No must-refuse row is accepted by the engine. Tripwire: 0 hits. The engine's own errors: none.
- The 206 rows before: the same verdicts. One reason changed: E6B2 is refused for the missing method, no longer as not yet.
- K5 (a field that is not there, a `FieldError`) is refused only as not yet: the raise is a builtin's.
- K9 and K11 carry T-215 too: the present check refuses only their first package, by rule 5, not for the call.
- K1, K3, K6 and K7 are the rows for the two partial fixes of the trial's stage (`../ne8-locate/README.md`), which would accept them. K9 is one
  for a hole of the trial itself: the raise read at the types, where a `throw` in another branch hides the `MethodError`.
- Not every row fails at f09d0c3: K1 to K4, for example, were refused there already, by another fault.

### E-801: the cores (`cores-i7`, `cores-ne8b-i7`)

| | pass | refused | not yet | faults: branch, dispatch, nomethod, notyet, narrow, openvalue |
|---|---|---|---|---|
| TableCore, f09d0c3 | 10 | 4 | 7 | 0, 51, 6, 10, 0, 0 |
| TableCore, this stage | **12** | 3 | 6 | 0, 48, 4, 9, 0, 0 |
| ODECore, f09d0c3 | 66 | 2 | 60 | 118, 1249, 378, 920, 46, 25 |
| ODECore, this stage | **69** | 2 | 57 | 33, 635, 211, 747, 52, 26 |

- Tripwire: 0 hits. The engine's own errors: 0. No entry that passed is refused.
- **Fewer faults:** `x.f` has its field's type, so the calls on it are no longer read at the union of all fields.
- **More of a kind** (narrow 6, openvalue 1): code past a call that is now typed is read further. In the printed faults (the first three of an
  entry) the new ones are `times` in `getindex(::ODESolution, …)` and `core_jacobian!`, `_ad_jacobian!` in `nlstage!`.
- 9a289eb has 6 more "not yet" than e2c8c38 had (747, 741; that run's log is not kept). The verdicts and the printed faults are the same but for the order of printed
  type variables. I did not trace the six; that they are the same faults printed twice is a guess.

**The audit: the five entries that newly pass.** Each was read by hand; `audit.jl` runs each at several instances (16 of 16 ok, `audit-i7`).

| Entry | Why every run is right |
|---|---|
| `nrow(t)` | `t.cols` is `Vector{Column}`. Empty: `0`. Else `t.cols[1]` is a `Column`, and `nrows` is the trait's function with result `Int`. Before, `t.cols` was also the field `names`, so `nrows` of a String |
| `addcolumn!(t, name, c)` | `name in t.names` compares Strings. `nrows(c)` and `nrow(t)` are `Int`. `push!` of a String to `t.names`, of a member of `Column` to `t.cols`. The two `throw`s are on purpose (rule 7); both were run |
| `terminate!(i)` | Writes `true` to `terminated::Bool`. `ParamIntegrator` has a `getproperty` of its own and no `setproperty!`; no field's type depends on it. Returns `nothing` |
| `step_terminate!(i)` | The same at `Tsit5Integrator`, no property function of its own |
| `step_dt_reset!(i)` | The same, `dt_reset::Bool` |

### E-802: the standing test (`table-i7`): VERDICT PASS

- 382 cases: 0 wrong acceptances, 0 passes held wrongly, 9 of finding 424 (Julia's), 2 stricter, 4 without an answer, 367 the same.
  This stage's 41 are all the same.
- **Mutants** (`mutants-i7`): with `:known` dropped the table fails on 13 cases, with `:julia` dropped on 55. The other kinds were not run again.
- **Gate n170** passes, 58 places. The allow list has six new lines, each with its reason (`../ne8b/asks-allowed.txt`).

### E-803: attacks on the rule (`attack-i7-*`)

Small packages, what the check says against what a run does. Wrong acceptances: f09d0c3 **22**, this stage **7**. Each of the seven is
accepted at f09d0c3 too:

| Case | Why | |
|---|---|---|
| `n-param`, `n-nfields` | the sampled length as a type parameter | finding 450 |
| `invoke` | no raise rule there | finding 451 |
| `deep-decoys` | below another owner's own call | finding 453 |
| `loop`, `branch-join`, `goto` | the caller knows only "a Symbol" at the point | finding 454 |

Two right programs stay refused, as before: `box-ok` (a boxed capture) and `bounds-error` (a builtin's raise, not yet).

### E-804: costs (`gtab-i7`, four runs alternating on one node; `cores-*`)

| | f09d0c3 | this stage |
|---|---|---|
| TableCore's precompile with the check | 4.2 to 4.4 s | 3.8 to 3.9 s |
| ODECore's precompile with the check | 14.7 to 15.0 s | 13.0 to 13.1 s |
| ODECore's image | 4.98 MB | 4.74 MB |
| First check, TableCore; ODECore (one run each) | 2.2 s; 6.6 s | 1.8 s; 6.3 s |
| Warm check, TableCore; ODECore | 58 ms; 1215 ms | 77 ms; 1255 ms |

TableCore's warm check is slower: more is read at constants. The first check varies between runs by a second.

### The oracles, engine off (`../oracle-runs/ne9-full/summary.md`, at 9a289eb)

- No unexpected item: mbuilds and sagc PASS; corpus, gates, lib, suites, base, scan and record KNOWN. The failing items of gates, lib,
  suites, base, scan and record are those of `../oracle-runs/ne8b-m384-full`.
- sagc read nothing: no C file differs from the julia it compares with.
- The known list has 15 new lines, the rows marked T-215 (`tools/oracles/known.txt`).
- `--quick` ran on e2c8c38 before that: gates, record and sagc as here; its corpus named the new rows, not yet in the list.

## Findings

- **450. An entry of any number of arguments is checked at one number** (a wrong acceptance, at f09d0c3 too). `N > 1` with
  `NTuple{N}`, or `nfields(xs) > 1`, is folded at the sampled length, and the other branch is not read. `findings.jl`: `param-length`, `nfields`.
  The rule that produces it: `check_signature` stands one value for the count. A principled fix: the count as a stand-in.
- **451. `invoke` of another owner's method has no raise rule** (a wrong acceptance, at f09d0c3 too). `invoke(push!, Tuple{Vector{Int},Any},
  v, "one")` passes. The rule of this stage would apply at that branch.
- **452. Another checked package's keyword function is always refused:** "an obligation on another package's method that its check did not
  read" (`findings.jl`: `kw-package`; at f09d0c3 too). The call reaches `Core.kwcall`'s method, no entry of that package.
- **453. Below another owner's own call, constants go only as far as Julia's estimate takes them** (a wrong acceptance, at f09d0c3 too).
  `deep(r, :n, "one")` that calls a `@noinline` function which writes the field: Julia types the inner call at its types.
- **454. A value known to be one of a few constants is known by its type only** (a wrong acceptance, at f09d0c3 too). `s = c ? :s : :n`, a
  loop's variable: inference joins them to `Symbol`. A principled fix: the call read at each constant the join was made of.
- 380, 355 and 381 are closed for the calls named above; 450, 451, 453 and 454 are what is left of 380's pattern.

## Rule choices (mine)

- **The narrower of the two results stands.** Users see fewer refusals and the constant in the message ("at :n").
- **The module's own functions are read at each call's constants,** whatever Julia's estimate says. The verdict does not depend on a
  function's size.
- **`@constprop :none` of the callee is ignored,** `@nospecializeinfer` respected.
- **An entry at a sampled count knows no constants.** Its false refusals of 355's kind stay until 450 is settled.
- **Results at constants are kept for one world.** The cost is an inference again after each definition.

## Probed, reasoned, not run

- **Probed:** all of the tables above.
- **Reasoned:** that a constant's result covers every run that reaches the point (Julia's own soundness), and the audit's "every run".
- **Not run:** the ports' other packages with the engine on; the mutants of the other kinds; the table on another julia.
- **Not looked into:** `t-dates` of `attack.jl` passes and its run raises `NotFullyTypedError` in strict mode, with both libraries.
- **IDs used:** E-800 to E-804, findings 450 to 454. Not used: gates n185 to n189, T-230 to T-234.
