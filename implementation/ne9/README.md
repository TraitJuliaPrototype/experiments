# ne9: another owner's call is typed at the constants its caller knows (findings 380, 355, 381; the review's 480 to 482; E-800 to E-805)

- **julia** `wt/w352c-julia` 89d9f2c4a3 (`next`), read only. No change to Julia. The first round ran on `wt/m384-julia` 91711cfeda.
- **TraitWorld** `ne9` (`wt/ne9-tw`, off `unified` f09d0c3): `src/bounds.jl`, `src/bounds_workload.jl`, `src/standin.jl`, `src/package.jl`; commits e2c8c38, 9a289eb,
  and 4cdd2d5, the second round.
- **experiments** `ne9` (`wt/ne9-exp`, off `main`): this directory, 67 rows in `../must-refuse/`, the table's cases in `../ne8b/`
  (`cases-ne9.jl`, `mkpkgs-ne9.py`; the review's `cases-ne9r.jl`), gate n185, `../oracle-runs/ne9-full` and `ne9-full2`.
- **The review:** `../ne9-review/README.md`. Its two findings that blocked, 480 and 481, and its 482 are closed here ("The second round").
- **The setting:** the engine on. The oracles run with it off, as users get the library.
- Logs named `*-i8*` are the second round's, at 4cdd2d5 on 89d9f2c4a3. `ne9-twb` in a log's name: a worktree at 9a289eb. Logs named `*-i7*` are at 9a289eb on 91711cfeda. `rows-new-ne8b-i7`, `attack-i7-ne8b-tw` are f09d0c3's, the comparison. The attack's log at this stage's
  library says `e2c8c38+dirty`: it ran before the commit, on the same source.

## How to run

From the workspace's root, through `tools-local/onnode.sh`; P is `wt/ne9-exp/implementation/ne9`.

```
-c 8 -m 40G -t 1:00:00            -- bash $P/stage.sh rows.sh <label> [k1_ j1_ …]     # E-800: the corpus; LIB=wt/ne8b-tw before: f09d0c3; SETTING=off: the present check
-c 8 -m 40G -t 1:00:00            -- bash $P/stage.sh cores.sh <label>                # E-801: the cores; faultdiff.py compares two logs; stage.sh audit.sh: the audit's runs
-c 24 -m 90G -t 1:30:00 -- env JOBS=22 bash $P/table.sh table <label>                 # E-802: the standing test; `mutants <label> known julia`: its test
-c 8 -m 30G -t 30:00              -- bash $P/attack.sh <label>                        # E-803: the attacks; findings.sh: the findings' cases
-c 4 -m 24G -t 1:00:00            -- bash $P/gtab.sh <label>                          # E-804: precompile times
-c 10 -m 40G -t 40:00             -- bash $P/probes.sh <label>                        # E-805: every program of the attacks and of the review, gates n170, n185; FUZZ=1: the fuzz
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
  through a helper. Not read so: a function marked `@constprop :none`, a recursive call at other constants, and a call of a frame
  Julia is still inferring (455). An entry at a sampled count knows no constants.
- **The raise rule** holds at every branch that reaches another owner's method: also at `invoke`, and at a function of Julia's that
  has a declaration.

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
| `@constprop :none` on another owner's callee | Ignored: it is a hint about cost. On the module's own function it holds (`own-constprop-none`). `@nospecializeinfer` is respected |

### Edges

- An inference at constants gives a code instance that names its edges, as Julia keeps a constant's result. The verdict keeps
  them as a question of a new kind, `:known`.
- An inference that fails makes the entry not sure.
- A method in it that asserts its effects makes the entry not sure (Y4): Julia may evaluate it and leaves no edge.
- The results are kept for one world only, for the same reason. `Y4two` was a wrong acceptance while they were kept longer.

### Soundness: what a constant may not do

- **An entry of any number of arguments is read at one number.** `length((1, xs...)) > 2` is false there and true at a longer call.
  Constants would have folded it, a new wrong acceptance. So an entry is read without constants, in frames of its own, where
  `check_signature` took one number for any: a vararg of the method, one inside a tuple type or a bound, a count variable
  (`CheckSignature.sampled`; K20, K22 to K32, J9).
- **A frame at one constant is not used at another**, nor what was noted in it (K14, K15; n185), nor after a global constant is replaced (Y9, Y10).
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
  type variables. I did not trace the six. They are not the same faults printed twice: no two of the 741 are the same (the review, 485).
  The review's proposal, not proven for them: `generalize` binds variables in the order of an `IdDict`, so how often a frame is read varies.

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
- **Mutants** (`mutants-i7`): with `:known` dropped the table fails on 13 cases, with `:julia` dropped on 55. The other kinds: the second round.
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

## The second round (after the review), 2026-12-23

TraitWorld 4cdd2d5 on julia 89d9f2c4a3. All numbers from logs named `*-i8*`; the runs were side by side on shared nodes.

### What changed

| Finding | The form taken | Why |
|---|---|---|
| 480: a count inside an argument's type | `check_signature` says whether it took one number for any (`CheckSignature.sampled`); `sampled_count` is gone | It is the authority on what is read at one number: a vararg of the method, one in a tuple type at any depth (a union, an alias, a bound), a count variable. It is no larger than a second reading of the signature, and cannot differ from it |
| 481: an entry's check ended the notes of a caller's constants | **The better form:** notes per method instance and constants (`frame_key`); a caller names the inference it used (`FrameNotes.consts`) | About 40 lines. An entry's own check ends only its own notes. It also closes 485's first point: `good` is not refused after `bad` |
| 451: `invoke` of another owner's method | The raise rule at `invoke`, at the types, at the constants, at each split of a union. An `invoke` whose method the check does not know is not yet | The review's trial reads the constants only. At the arguments' types within the types given, `invoke(<, Tuple{Tuple,Tuple}, …)` and a union's split are refused too |
| 482: Julia's declared functions | The raise rule in the declared branch, and Julia's result at the types for the raise rule everywhere | The review's trial. The call's own result stays the declaration's |
| 455: new, below | A call of a frame Julia is still inferring is not read at its constants | See "Findings" |

### Results

| | f09d0c3 | 9a289eb | This round |
|---|---|---|---|
| `sampled` (480) | 10 | 21 (the review) | **10**, f09d0c3's: 7 of 484, 3 of 483 |
| `raise` (482) | 30 | 7 (the review) | **2**, both 454 |
| `more` (451, 482) | 11 | 9 (the review) | **3**: `sum`, `map`, a broadcast over a vector: only some run raises (453's kind) |
| `consts` | 24 | 3 (the review) | **3**: `own-constprop-none`, `own-rec-swap`, `split-cond` |
| `kw` (483) | 6 | 6 | 6 |
| `attack` | 22 | 7 | **6**: 450 two, 453 one, 454 three |
| `second`, this round's own | 19, and 1 false refusal | 11, and 7 false refusals | **3**, and 1 false refusal |
| Fuzz, 76375 entries | 828 (the review) | 63 (the review) | **5**: `foldl(Int, "12")`, `repr("a", nothing)`, `repr("12", nothing)`, `split("12", +)`, `strip(nothing, "a")`. No right call refused |

The numbers are wrong acceptances.

- **`second`'s three:** `lit-bad`, `lit-bad-mutual` (455), and `dcl-some`, which raises at some values only. Its false refusal, a closure that
  calls itself (`lit-closure`), is f09d0c3's too.
- **`notes`:** right in every order (`notes-i8-ne9-tw`). At f09d0c3 and 9a289eb n185 fails (`gates-i8-*`).
- **`join`** (`join-i8-*`): eleven right calls pass, one given a generator is refused as at f09d0c3. `join(+)`, `join(nothing)`, `join(Int)` are refused
  now, as not yet only: Julia's inference does not say why every run raises.

**The corpus** (`rows-i8`): 255 of 273 rows pass, 13 expected failures (three before; K40 of 455, K41 and K42 of 450, K43 to K49 of 484), and the known five
F6A F6B P1 P2 YK. The 35 new rows: 25 pass; at f09d0c3 18 (`rows-new-ne8b-i8`); with the present check 16, and 19 marked (`rows-new-off-i8`).
Tripwire: 0 hits. The engine's own errors: none.

**The cores** (`cores-i8`): TableCore 12, 3, 6; ODECore 69, 2, 57 (pass, refused, not yet), as at 9a289eb. No printed fault is gone or new. ODECore's "not yet" are
780 (747), the dispatch and nomethod faults the same: a frame's faults count once for each constant it is read at.

**The table** (`table-i8`): VERDICT PASS. 432 cases: 0 wrong acceptances, 0 passes held wrongly, 417 the same, 9 of finding 424, 2 stricter, 4 without
an answer. The review's 41 cases (Z1 to Z9, ZE1 to ZE3) and nine new ones (Y13 to Y15: `invoke` at types and at a constant, a declared function) are all the same.

**The mutants**, all 15 kinds (`mutants-i8-1` to `-5`): as expected. `known` dropped: 42 wrong; `julia`: 55; `residuals` and `trusted`: 0, as the script expects.

**Gates:** n170 passes (58 places; its list loses the trial's line and `sampled_count`'s, and has one for `keep_entry!`). n185 is new: 15 orders of entries.

**Costs** (`gtab-i8`, four runs alternating on one node):

| | f09d0c3 | this round |
|---|---|---|
| TableCore's precompile with the check | 4.4 to 4.5 s | 3.9 to 4.2 s |
| ODECore's precompile with the check | 15.0 to 15.9 s | 13.9 to 15.2 s |
| ODECore's image | 4.98 MB | 4.72 MB |
| Warm check, TableCore; ODECore (`cores-i8`) | (E-804) | 62 ms; 1249 ms |

- **486, not closed:** the tree of own calls, each at other constants, takes 32.7 s at depth 12 (27.9 s in the review's run of 9a289eb), of tuples at
  depth 11 34.9 s (19.5 s) (`time-i8-ne9-tw`). One run each, on different nodes. The notes per constants may cost there.

**The oracles** (`../oracle-runs/ne9-full2/summary.md`): nothing unexpected, at experiments 84d51320.
mbuilds and sagc PASS; corpus, gates, lib, suites, base, scan and record KNOWN. The failing items of gates, lib, suites, base and scan are those of
`../oracle-runs/merge-w352-m1`. The known list has 19 new lines, K22 to K49 where the present check accepts them. sagc read nothing: no C file differs.

### What a recheck should look at

- `const_prop_call`: the condition `result.edge === nothing`, which stands for "still inferred" (455).
- `reach_notes` and `keep_entry!`: that they follow `consts` alike, and what a split's candidates take with them (`note_frame!`).
- The new "not yet" at an `invoke` whose method is not known: right code there is refused now.

## Findings

- **450. An entry of any number of arguments is checked at one number** (a wrong acceptance, at f09d0c3 too). `N > 1` with
  `NTuple{N}`, or `nfields(xs) > 1`, is folded at the sampled length, and the other branch is not read. `findings.jl`: `param-length`, `nfields`.
  The rule that produces it: `check_signature` stands one value for the count. A principled fix: the count as a stand-in. It is wider than this: 484.
- **451, closed in the second round. `invoke` of another owner's method had no raise rule** (a wrong acceptance, at f09d0c3 too). `invoke(push!, Tuple{Vector{Int},Any},
  v, "one")` passed.
- **452. Another checked package's keyword function is always refused:** "an obligation on another package's method that its check did not
  read" (`findings.jl`: `kw-package`; at f09d0c3 too). The call reaches `Core.kwcall`'s method, no entry of that package.
- **453. Below another owner's own call, constants go only as far as Julia's estimate takes them** (a wrong acceptance, at f09d0c3 too).
  `deep(r, :n, "one")` that calls a `@noinline` function which writes the field: Julia types the inner call at its types.
- **454. A value known to be one of a few constants is known by its type only** (a wrong acceptance, at f09d0c3 too). `s = c ? :s : :n`, a
  loop's variable: inference joins them to `Symbol`. A principled fix: the call read at each constant the join was made of.
- **455. A recursive call with a literal was refused** (a false refusal, new with this stage's first round; the review did not have it). `f(n - 1, true)` inside `f`:
  Julia is still inferring `f` at its types there, and an attempt at the constant gets `Any` for `f`'s result, "not known yet". The first
  round read that as a fault. Closed: such a call is not read at its constants (`lit-*` of `second.jl`, J17 to J19, n185).
  **What it leaves** (a wrong acceptance, at f09d0c3 too): a recursive call whose literal makes every run raise (`lit-bad`, K40). A principled fix:
  read the call at its constants once the frame it calls is inferred. Not tried.
- **456. `invoke` of another package's method asks no obligation** (at f09d0c3 too). A call of a function no check read is refused as not
  yet; `invoke` of its method passes (`obl-call`, `obl-invoke` of `second.jl`). A principled fix: the obligation at `invoke`, as at a call.
- **480, 481, 482** (the review's): closed in the second round. **485's first point** too: `good` is not refused after `bad`.
- 380, 355 and 381 are closed for the calls named above; 450 with 484, 453, 454, 455's rest and 483 are what is left of 380's pattern.

## Rule choices (mine)

- **The narrower of the two results stands.** Users see fewer refusals and the constant in the message ("at :n").
- **The module's own functions are read at each call's constants,** without Julia's estimate of the gain, so the verdict does not depend on a
  function's size. The exceptions: a function of the module's own with `@constprop :none`, recursion at other constants, and a call of a
  frame still inferred. The cost has no limit (486).
- **`@constprop :none` of another owner's callee is ignored,** `@nospecializeinfer` respected.
- **An entry at a sampled count knows no constants.** Its false refusals of 355's kind stay until 450 is settled.
- **Results at constants are kept for one world.** The cost is an inference again after each definition.

## Probed, reasoned, not run

- **Probed:** all of the tables above.
- **Reasoned:** that an inference Julia gave up at constants adds no wrong acceptance (its result is not used); that a constant's result covers every run that reaches the point (Julia's own soundness), and the audit's "every run".
- **Not run:** the ports' other packages with the engine on; the table on another julia than the round's own.
- **Not looked into:** `t-dates` of `attack.jl` passes and its run raises `NotFullyTypedError` in strict mode, with both libraries.
- **IDs used:** E-800 to E-805, findings 450 to 456, gate n185. Not used: E-806 to E-809, findings 457 to 459, gates n186 to n189, T-230 to T-234.
