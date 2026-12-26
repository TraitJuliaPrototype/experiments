# switch (E-997): what stands before the bounds engine becomes the default

Two engines answer "does this package pass the fully typed check": the present check (at stand-ins; the default) and the bounds engine (`TraitWorld/src/bounds.jl`, behind the preference `bounds_engine`). This stage empties the list before the switch (`writeup/record/findings.md` §4) and says what the engine costs. It does not switch and deletes nothing of the present check.

**Base:** julia 0b4faef7e2 (`wt/price-julia`, read only), TraitWorld 4e093c2, TraitTables 658c5e6, TraitCSV 05013ee, TraitMakie 6f0beae, TraitDifferentialEquations 51f65f7, TraitReport ec34d12, experiments b09f04fe.

# What decides, written before the first run

*Nothing in this section is changed after the first run.* "Engine on": the preference `bounds_engine`. "By turns": stage and base in alternation, medians.

1. **The list.** Every case that `findings.md` names for 929 a, 450, 484, 544, 418, 420, 427, 415, 370, 372 is refused, or reported, as it should be: in a fresh process, and in a session after an edit where the finding speaks of one.
2. **The number of arguments.** A family of cases made by a script: ways to tell a length apart, times ways to write an open length. Each wrong program is refused, each right one passes or is named "not yet". The truth of a case is what running it at several lengths does. The control: with the rule cut out, the wrong ones pass again.
3. **No verdict of the ports is lost,** engine on: TableCore 26/26, CSVCore 18/18, PlotCore 108/108, Backend 24/24, ODECore 172/173, TraitArrayTools 13/13; comp: Uncertain 81/81, RingBuffers 23/23, SortedMaps 31/33, Numerics 61/61, TextTables 47/49, Lab 35/36. Each lost one is explained as a true refusal.
4. **The corpus, engine on:** more than 470 of 484 rows, and no row that passes at the base fails.
5. **Kept verdicts equal those from nothing** (`../join/kept.sh`, engine on and off: 0 differ), and the standing test of kept verdicts (`../ne10/table.sh`) passes.
6. **Times.** The first check of a session, engine off: at most +2 % by turns. The precompilation of the ports, engine on: at most +5 % by turns.
7. **The oracles,** engine off: known failures only, compared with `../oracle-runs/price`. Corpus, gates and lib with the engine on, each difference from engine off with its cause. comp's test once.
8. **Four lists for the next stage:** what differs with the engine on; what serves the present check alone, with an order of its deletion; what the engine costs, by a profile; the wrong refusals of real packages.

# What was built

TraitWorld, branch `switch`, 4e093c2 to f90d5c6: 430 lines added, 267 taken out, in 6 files (the library 30,199 to 30,362). `bounds.jl` 6,827 to 6,929, `standin.jl` 1,714 to 1,746, `surface.jl` 520 to 533. This is more lines than before, against the aim of the phase: the engine now asks at a module's end what only the present check asked, and reads open lengths that it took at one element before.

| Finding | The rule |
|---|---|
| 929 a, 450, 484 | An entry or a call at an open number of elements is read at each number its methods tell apart (`at_counts`, `counts_apart`), up to `COUNTS` = 8. Two elements are of two types. A struct's parameter that counts in a field (`S{N}` with a field `NTuple{N,T}`) counts too. The check's signature keeps the length open (`check_signature(…; counts)`); the present check reads it at one, as before. |
| 418, 420 | A variable under a trait that stands inside a type (`Wr{T}`) is at a stand-in, not at its box: `Wr{Dynamic{X}}` is none of the members' types. |
| 544 | A named tuple made from a tuple keeps what is known of its elements. |
| 370, 415, 427 | A package's pass is a claim about one world. It is asked again where it is used, for a package checked in this session too. |
| 372 | The second net has the engine's residuals. Where an item's signature still holds a stand-in it asks the engine (`faults_at`), since only the engine assumes a stand-in's memberships. |

What the gates and the measurements then showed, repaired in the same stage:

- **The surface's rules** (finding 1017). With the engine on, nothing asked rules 6 (for a declaration), 8 and 12 at a module's end. They are asked now (`_surface_faults`). Gate n326, right with both engines.
- **A method at a member that joins later.** A lookup whose signature names an open set has its edge at that set widened to any type (`sets_widened`), so such a method ends it.
- **`return_type` in Julia's own code.** `[Float64(x) for x in v]` makes its array by what `return_type` answers. At a stand-in the engine answered `Type`, and refused the program. It answers now what Julia types the call with under the bound, where that is one concrete type, or none at a member where the call always raises (`reflected`). `T <: IntegerLike` was refused at the base for the same reason and passes too. Pairs `F:column-int`, `F:map` and the twin `F:column-eltype/wrong` in `../decl/declared.jl`.
- **A trimmed build kept less of the library's compiled code** (gate n255). A place inside a place was keyed by nested tuples, a type per depth; past depth 8 `_at_standin` takes a signature for one at a stand-in, and `drop_code!` ends its callers. The key is one struct now (`Inside`).
- **A module's end that took minutes.** The list of residuals was made by a closure that holds a type, compiled again for each one: `sort(v)` at an open element cost 121 s at the module's end against 22 s at the base. It is a loop now. What is left of the cost is in list 3.
- **A load that compiled.** The same kind of closure compared a package's residuals at its load: comp's Lab loaded in 4.04 s, against 0.39 to 0.5 s at the base. Without it: 0.37 to 0.41 s (`logs/comptest/ttfx.log`).

# Results

All at TraitWorld f90d5c6, engine on where not said, one job a run on a shared node. Label of the logs: `b15`.

| Condition | Result | Logs |
|---|---|---|
| 1, the list | **Met.** 0 wrong acceptances, 0 false refusals. Gates n36, n93 and n95 pass with the engine on. n96 does not: it tests the present net's type tests, and the engine refuses such a call itself. | `list-b15`, `gate-n*` |
| 2, the family of lengths | **Met but for 8 of 342 cases.** 334 right, 0 "not yet", 0 wrong acceptances (base: 123). The 8 are wrong refusals: `map(identity, t)`, whose `Any32` methods are past `COUNTS`. The family of passes: 32 of 32 (base: 16). | `lengths-b15`, `lengths-base`, `passes-b15`, `passes-base` |
| 3, no verdict lost | **Met.** TableCore 26/26, CSVCore 18/18, PlotCore 108/108, Backend 24/24, TraitArrayTools 13/13, ODECore 172/173. comp: Uncertain 81/81, RingBuffers 23/23, SortedMaps 31/33, Numerics 61/61, TextTables 47/49, Lab 35/36. TraitIndexing, which nothing asks: 10/16. | `path-b15`, `comp/check-b15` |
| 4, the corpus | **Met.** 479 of 484 (base: 470), 4 expected failures (K40, N13, N14, Y6). P1 fails, at the base too. The only rows that differ from the base are K41 to K49, which pass now. Tripwire 0. | `rows-b15`, `rows-base` |
| 5, kept verdicts | **Met.** 0 verdicts differ, engine on and off, with no edit and after each of three (package, base, membership). The standing test passes: 419 of 432 cases the same, 0 wrong acceptances. | `kept-switch-on`, `kept-switch-off`, `../ne10/logs/table-switch-5` |
| 6, engine off | **Not met by TableCore:** 12.03 to 12.35 s, +2.7 % against the limit of 2 %. ODECore 129.54 to 131.26 s, +1.3 %. 7 turns, medians. TableCore's 0.3 s are compiling: 557 statements against 542. | `times-b15` |
| 6, engine on | **Met by the four ports together:** 65.12 to 66.00 s, +1.4 % (limit 5 %). One is over it alone: TraitTables +5.4 % (11.59 to 12.22 s). TraitCSV +3.4 %, TraitMakie -0.1 %, TraitDifferentialEquations -0.9 %. | `times-b15` |
| 7, engine off | **Met, after one repair.** Suites, mbuilds, record, base, sagc, scan, corpus (366 of 484) and lib (28 of 29) fail as `../oracle-runs/price` does. Gates 304 passed, 3 failed: n75, n130 (known) and n170, whose allow list lacked `reflected`. With the line added n170 and n231 pass. | `../oracle-runs/switch-off` |
| 7, engine on | Gates 297 passed, 10 failed; lib 27 of 29. The corpus as an oracle did not end in its hour (list 1); the rows' run of condition 4 stands for it. | `../oracle-runs/switch-on`, `gates-base-on` |
| 7, comp's test | Checks as above, all tests pass, 61 of 61 rechecks, Lab's output equal. The trimmed `prog` has 26 errors, as at the base; `closed` builds with 0. | `comptest/` |
| 8 | The four lists below. | |

# List 1: what differs with the engine on

**The corpus: 366 rows pass engine off, 479 engine on.** Of the 118 expected failures engine off (mostly T-247), 114 pass with the engine. One row is lost, P1: `onlyint` returns an `Int64` where the declared result is the variable; the engine says "outside the declared". A false refusal, at the base too.

**Gates and lib tests that fail with the engine on.** Each fails at the base with the engine on too (`logs/gates-base-on/`), but n170, which was this stage's and is repaired.

| Which | Cause |
|---|---|
| n101, n103 | They read `_surface_calls_report`, which serves the present check. |
| n213 | The engine refuses `plus` of two members (`openvalue`). The gate reads `PackageCheckError`'s text. |
| n81, `declsigs.jl`:61 | A `BoundsCheckError` where the test expects a `DeclarationError` (finding 1028). |
| n83 | Expects `PackageCheckError`, and rule 5. |
| n97 | The message says `Opaque{2}`, not the variable's name `S` (finding 1028). |
| n79 | Run the oracles' way, the engine refuses `push!(::Set{Cents}, ::Cents)`, at the base too. By `gate.sh` it passes at both. Why the runs differ was not found (finding 1027). |
| `fullytyped.jl`:132 | A method that is not exported and that no entry reaches, in a module that passes, is neither checked at the module's end nor asked at its call: `Strict.mtotal` returns 3 where a `NotFullyTypedError` is due (finding 1025). **To be decided before the switch.** |
| n130, n75 | Known failures (670, 289), engine off too. |

**Rule 5** is not asked with the engine on (below, "Mine").

**The corpus as an oracle needs `ne6/corpus.jl` in the place of `must-refuse/run.jl`.** `run.jl` does not know `BoundsCheckError`, so it counts a true refusal as a failure. It also defines all 484 packages in one session, and with the engine on that does not end in an hour, and was not seen to end at the base either (ended by hand after 36 minutes: 350 rows there, 178 at the stage). `logs/one-session-*.log`; the cost is in list 3. The backtrace in `switch-on/corpus.log` is a signal I sent, not a crash.

# List 2: what serves the present check alone

`serves.jl`, `logs/serves.log`; of 30,322 lines at 9ac3194. Each step leaves a library that works.

1. **The module's end and the edit are the engine's:** 102 lines. `check_fully_typed` 52, `PackageCheckError` 13, `_checked_declared` 12, `_surface_calls_report` 12, `check_method` 5 and the rest. Rule 5 must be decided first (finding 584, below).
2. **Rule 10's judge after a definition** (`_judge_results`, `_infer_new_method`, `_may_return_at_bound` in `declared.jl`) asks the engine: 1,613 lines more. `standin.jl` 980, `package.jl` 527 (`_check_methods` 295, `_walk_and_narrow!` 146), `recordshadow.jl` 96, `traitbase.jl` 10. `check_bounds(…; at = cs)`, new in this stage, is the question it needs. This one caller holds the present check in the library.
3. **The net's type tests** (`_TESTED`, `_tested_items!`, `_declared_types`): 33 lines, with gate n96.

What the engine borrows and must stay:
- `standin.jl`: the check's signature (`CheckSignature`, `check_signature`, `StandInVar`, `_generalize`, `_countvars!`, `_declared_bound`, `_open_places`, `_place_seeds`), the stand-ins (`Opaque`, `opaque_under`, `tuple_standin`, `is_standin`, `_fresh_number`), `_same_type_trait`, `_istrait_type`, `_package_root`.
- `package.jl`: `package_entries`, `_record_entry_reach!`, `_served_check_signature`, `_serves_operation`, `_at_standin`, `_outside_the_image`, `_mark_check!`, `_property_key`, `_PACKAGE_CHECKED`, `BoundsCheckError`.
- `declared.jl`: `_take_pending!`, `_reach_lookup_key`, `_entries_at`. `surface.jl`: `_surface_faults`, `_package_methods`. `composing.jl`: `_names_set`, `_record_residuals!`. `fullytyped.jl`: `fully_typed_by_type`, `isfullytyped`, `_reached_codes`.

# List 3: what the engine costs

**The profile** (`logs/prof-b15.log`, one run):

| | TableCore | ODECore |
|---|---|---|
| first check | 6.35 s, compiling 5.78 | 34.44 s, compiling 15.79 (again 2.83) |
| warm | 0.23 s | 19.23 s |

- ODECore warm, by what runs: the engine's and inference's Julia code 78.6 %, method lookup 7.8, collector 6.5, subtype 3.6, compiling 2.3, intersection 1.4.
- By the engine's innermost function: `opaque_under` 10.7 % (it builds a stand-in's name by `string` at every call, `standin.jl`:57), `validity` 8.1 (Julia's `_typename_add_backedge` scans a list from its start), `_gen` 6.5, `isstandin` 4.7, `standin_id` 3.5, `arms_of` 3.1.
- **Questions asked more than once,** ODECore:

| Question | Asked | Distinct | Times each |
|---|---|---|---|
| lookup | 220,575 | 16,613 | 13 (2.62 s) |
| below | 76,699 | 5,681 | 14 |
| julia | 66,249 | 2,435 | 27 |
| trusted | 47,762 | 335 | 143 |
| subtype | 42,899 | 5,007 | 9 |
| meets | 16,302 | 3,392 | 5 |
| known | 12,870 | 987 | 13 |

**A check that sorts at an open element costs more than at the base** (finding 1026). This is a cost that the stage brings, engine on alone; the conditions above do not see it, since no port sorts at an open element.

| `sort(v)`, `v::Vector{K}` | base | stage |
|---|---|---|
| the module's end, first in the session | 27.1 s | 36.7 s |
| each later `isless` at a new type, which has the module checked again | 10.2 s | 16.8 s |
| a second such module in the session (row CB86) | 9.4 s | 18.6 s |

(`logs/sortedit-*.log`, `logs/session-entries-*.log`; one run each, both arms side by side.) Where the stage's part is, by a profile of CB86 (`logs/session-prof-*.log`, samples: 1,789 to 3,488):
- inference: 1,759 to 2,529. The engine reads more: 37 % more lookups (243,158 to 332,428) and as much more of Julia's own code. It is the price of the rule for 929 a and 418 in Julia's code.
- keeping the verdict: 620, new. The base kept verdicts only while it wrote an image; findings 370, 415 and 427 need them in a session too. Most of it asks again whether a signature holds a stand-in (`keep_lookup!`), and `code_rests!` walks shared code once per caller.
- the list of residuals: 265, new.

**An edit has every earlier module checked again that its method may reach,** at the base too. In a session that has checked a sort and one package with an `iterate` of its own, a second such package has the engine read 48 entries: 127 s at the base, 233 s at the stage (CE10, `logs/session-entries-*.log`). **One number is not explained:** the corpus's first 178 rows in one session took 445 s at the base and 2,173 s at the stage, 4.9 times (`logs/one-session-*.log`), where the short sessions above give 1.6 to 2.0 times for the same number of entries read. For the goal of one working session this is the largest cost found. **Proposals, not built:**
1. After an edit, ask first the lookups that the edit ended. Where each finds the methods it found before, the verdict holds and no frame is inferred again. (Rust's compiler does so with its queries.) The kept verdicts already hold the questions; `take_kept!` asks them so at a load.
2. In `keep_lookup!` and `code_rests!`, one answer per signature and per code instance.
3. `opaque_under`: the name once per stand-in. `trusted`: one table per world.

**Open issue 322, counted again** (`load322.log`, `split322.log`, at 755971d):

| | engine off | engine on |
|---|---|---|
| instances the library's load ends | 27 | 3,629 |
| of them the compiler's | 0 | 3,602 |
| a session's first inference from the latest world | 0.02 s | 7.3 to 7.5 s |
| the same from the compiler's world | 0.02 s | 0.02 s |
| first check of TableCore | 12.5 s | 3.0 s |

- All 3,602 are ended by 28 methods that the library defines at its interpreter (`BoundsInterp`). They are 1,253 distinct: 360 at `NativeInterpreter`, 391 at `AbstractInterpreter`, 502 that name no interpreter.
- In the first check with the engine, 6 of the compiler's functions were compiled again, 0.22 to 0.25 s.
- **Proposal, for the next stage: the interpreter's type and its about 48 methods in the compiler,** 21 forwards of one line and about 27 transfer functions as hooks into the engine. The precedent is `DefinitionCheckInterpreter`. An estimate: 80 to 150 lines. It removes all 3,602 by construction, since no method is added at load.
- The other proposal, the compiler's 48 reads of `.interp` at the frame's own type, frees at most the 360 at `NativeInterpreter` and a part of the 502, not the 391. Not recommended.

# List 4: wrong refusals in real packages

| Where | The rule behind it |
|---|---|
| `lengths.jl`, 8 cases: `map(identity, t)` at a tuple of open length | `COUNTS` is 8, and Julia's `Any32` methods name 32 elements (finding 1019). |
| SortedMaps.jl:114-117, `mapvalues` | `map`'s result is undeclared at an open value, and a callee whose type holds a stand-in has no known owner. |
| TextTables.jl:98, twice | No check signature for `AbstractVector{<:NamedTuple{K}}`. |
| Lab.jl:100 | Obligations on packages whose check refused them. Its l. 73, `IOBuffer(::Opaque)`, is a true refusal. |
| ODECore core.jl:1114, `getindex(ParamView, Symbol)` | "Not yet": which field a symbol names. |
| TraitIndexing, 6 of 16 | Untyped arguments: true refusals mostly; one tripwire (l. 102), one growing recursion (l. 147). |

`Base.iterate(d::D, i...) = iterate(d.a, i...)`, which Julia's manual writes, is refused: at two values it raises. A true refusal by rule 929 a; two methods say it (gate n293's `X:dict-whole` follows).

# Mine

- **Rule 5 is not asked with the engine on** (finding 584 stays open; n83 expects it). Enforced, it refused 17 public methods without a written result in Uncertain and RingBuffers, 10 of them constructors, and `Fields(::String)` in CSVCore (`logs/rule5-comp.log`). It is a question of the design, to be decided before step 1 of list 2.
- A variable under `Callable`, or under an intersection of traits, keeps its box inside a type: a function is kept in its box, and no stand-in stands under an intersection.
- The net asks the engine at a signature that holds a stand-in, not the programs' check.
- **Fixtures that followed rules 6 and 8,** which refuse them rightly: `chk1/pkgs/AShim` and `ACaller`, gates n290, n293, n298, n299, n301, comp's RBox (warn mode). A struct with a field of type `Any` or `AbstractVector{T}` is no longer exported there; nothing else in them changed. Without this the wrong programs beside them would have been refused for a second reason and tested nothing.
- `n86_base_declared.list` has one row less: `copy(::AbstractArray)` is judged "within" by the present check too, since an array's `N` is a number.
- Gate n257 asks that the report names `isless`, not that it comes first. Gate n170's allow list and n231's count follow the moved places. The probes of the standing test keep what the fresh check found.
- Gate n96 tests the net's type tests alone; the engine refuses such a call itself. It goes with step 3.

# How to run

`common.sh` sets the trees (`STAGE=base|switch`, `ENGINE=on|off`). `lengths.jl` and `passes.jl` (families, each with its control `STAGE=base`), `list.sh`, `path.sh`, `comp.sh`, `rows.sh`, `kept.sh`, `times.sh`, `prof.sh`, `load322.sh`, `split322.jl`, `serves.jl`, `late_method.jl`. `sortedit.sh` and `session_entries.jl` measure a session's edits. The label of the last build's logs is `b15`; the logs of earlier builds of the stage are in the branch's history.
