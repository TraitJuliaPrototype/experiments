# turn (E-1005): what must hold before the bounds engine becomes the default

Two engines answer "does this package pass the fully typed check": the present check (at stand-ins; the default) and the bounds engine (`TraitWorld/src/bounds.jl`, behind the preference `bounds_engine`). Stage `switch` (`../switch/README.md`) found what stands in the way. This stage takes it away. It does not switch and deletes nothing of the present check.

**Base:** julia `sites` 52cd2771f3, TraitWorld `switch` 60ffa2a, experiments a8c4cda50's parent on `main`; merged meanwhile: julia `next` 66b587267b, experiments `main` 938e67028. **Built:** julia `turn` a15ed941b3, TraitWorld `turn` bf7c70a, TraitMakie `turn` bed11ac, TraitDifferentialEquations `turn` edea15c. `prof`, `rows178`, `infer` and `comptest` ran at TraitWorld 3e0a69d, the times of the edits and `raise` at bfcd0d7; the commits between change messages, one reading that crashed, and the order and reach of the present check.

"Engine on": the preference `bounds_engine`, by the load path `../ne8b/prefs-on`. "base": the base of stage `switch` (julia 0b4faef7e2, TraitWorld 4e093c2), whose times the conditions name.

# Results

| Condition | Result | Logs |
|---|---|---|
| 322: the library's load ends none of the compiler's instances, engine on; the first inference after it as without the library; plain inference within 1 % | **Met.** 0 of 6,760 instances (gate n351; `split322.jl` 0). First inference after the load 0.000 to 0.001 s (stage `sites`: 5.45 s). Inferring 3,387 methods: 39,217 to 39,556 M instructions against 40,509 to 40,862, 3 % fewer. | `load-sites.log`, `infer.log` |
| 1026: `sortedit.sh`'s rows no slower than the base | **Met**, three runs by turns on one node. The module's end 21.7 to 22.1 s (base 23.8 to 24.5, `switch` 35.7 to 38.3); an edit 1.14 to 1.18 s the first, 0.21 to 0.23 s each later (base 8.8 to 10.1, `switch` 16.1 to 19.0); row CB86 7.6 to 7.7 s (base 9.6 to 9.8, `switch` 18.2 to 19.9) | `edits.log` |
| 1026: the corpus's first 178 rows in one session at most 1.2 times the base | **Met.** 340.7 s against 491.9 s, 0.69 times | `rows178-turn.log`, `rows178-base.log` |
| 1026: the first check, before and after | TableCore 6.38 s at the base, 6.07 `switch`, **3.13** now; ODECore 42.3, 33.2, **26.0**. Checked again, warm: ODECore 30.7 at the base, **9.6** | `prof-{base,switch,turn}.log` |
| 584: rule 5 with the engine on | **Met.** A constructor states its result by its name; seven public methods of comp are written, and those the rule found in PlotCore and TraitArrayTools; CSVCore's `Fields(::String)`, a constructor, passes by its name, unchanged | gate n353, `path-turn.log`, `comp/check-turn.log` |
| 1025: `Strict.mtotal` raises `NotFullyTypedError` | **Met** | gate n354 |
| 1021: with the engine on nothing runs the present check | **Met.** With its four doors made to raise, `lib` fails `surface.jl` and `gates` fail n82, n83, n84, n85, n95 and n101, each at its own call of `check_fully_typed` or `check_method`; the rest are as with the doors open (n130, n343, n75 known) | `../oracle-runs/raise`, gate n355 |
| No verdict of the ports lost | **Met.** TableCore 26/26, CSVCore 18/18, PlotCore 108/108, Backend 24/24, ODECore 172/173, TraitArrayTools 13/13 (TraitIndexing, plain, 10/16) | `path-turn.log` |
| Nor of comp | **Met.** Uncertain 93/93, RingBuffers 23/23, SortedMaps 31/33, Numerics 61/61, TextTables 47/49, Lab 35/36. (Uncertain has 12 entries more: `value` and `uncertainty` of a plain number are written for each of seven types, because at `T<:Arithmetic` the result written would promise a `Measurement` for a `Measurement`.) | `comp/check-turn.log` |
| Corpus at least 479 of 484 | **Met.** 479; K40, N13, N14 and Y6 are expected failures, P1 fails as before | `../oracle-runs/turn-on` |
| The list and the family of lengths as they are | **Met.** The list: 0 wrong acceptances, 0 false refusals. Lengths: 334 of 342 right, 8 wrong refusals, 0 wrong acceptances. Passes: 32 of 32 | `list-turn.log`, `lengths-turn.log`, `passes-turn.log` |
| Kept verdicts | 0 verdicts differ from a check from nothing, engine on and off, with no edit and after each of three (package, base, membership). The standing test passes: 420 of 432 cases the same, 0 wrong acceptances, 0 passes held wrongly (`switch` 419) | `kept-turn-{on,off}.log`, `table-turn.log` |
| Oracles, engine off | Gates 328 of 331: n130, n343 and n75 fail, as at the reference `memrA`. `lib` 29 of 29. Corpus: `memrA`'s failures but two expected ones that pass now (CD11, CD12). `suites`, `base`, `mbuilds` as `memrA`. `scan`, `sagc` and `record` (294,964 calls read) as `memrA` too, run three small commits of the library earlier (bfcd0d7) | `../oracle-runs/turn-off` |
| Oracles, engine on | Gates 328 of 331: the same three. `lib` 29 of 29. Corpus 479 of 484. Beyond the condition, at bfcd0d7: `suites`, `mbuilds`, `base`, `sagc` as with it off; `scan` names one place more, in the engine's `tripwire!`, which this stage did not touch | `../oracle-runs/turn-on` |
| comp's whole test, engine on | Order, pairs, tests and program output as `switch`. A process that loads a package after comp's checks reads 7 of Numerics' 61 verdicts again (`switch` 3), 16.8 s (21.3). Trimmed: `closed` 0 errors, `prog` 26 (`switch` 26), 8 of 9 programs that pass the check but did not build (pnb) build, pnb6 has 16 errors, as `switch` | `comptest/` |
| Lines | Library (`src/`) 30,412 to 30,722; Julia 7 files, +84 −59. **More than it began with, against the brief's aim;** the deletion below takes about 1,770 | |

# What was built, by part

**1. The library's load ends none of the compiler's code** (open issue 322, finding 1020). The library adds methods of the compiler's functions at its interpreter, and each ended the compiler's code that had been inferred on there being none. Stage `sites` stopped inference from following such a call at an unknown interpreter (`at_interp`). What it left were 3 reads: `closed_program` of a frame, and what `compile!` and its queue ask of the queue's interpreter. They are called through `at_interp` too. One question needs no interpreter any more: whether an image keeps plain machine code of an instance is asked of the code just made (`holds_plain_code`). No method moved into the compiler: list 3 of `switch` proposed 80 to 150 lines for it. Gate n351.

**2. An edit in a session costs what it changed** (finding 1026).
- *A verdict is asked where it is used,* once in a world: where a check asks for the package's pass, never at a load or at the check of another module (`decide!`).
- *First the questions, then the code.* A kept verdict holds the lookups, tests and intersections it rests on. After an edit those are asked first.
- *An answer that changes nothing ends no verdict* (`read_again!`). A package that sorts at an open element rests on what methods `isless` has, and each new type brings one. The frames that asked the changed question are read again, each alone. Where each says what it said, its callers read what they read before, and the verdict holds. Else the entry is checked again, and it alone.
- *What does not depend on the world is kept across worlds:* a fresh stand-in's number is its place's; what Julia infers at known arguments holds while its edges stand (`KNOWN`).
- *Once per question.* A verdict keeps each question once, in one walk of the code it rests on. Whether a type holds a stand-in is one walk in C (`jl_holds_standin`). A residual's text is made where a finding prints it.
- Gate n352. `again.jl`: random edits, each kept verdict against a check from nothing.

**3. Rule 5, with the engine on** (finding 584). A public function states its result; the refusal proposes the line. A constructor `T(…)` states it by its name where every reading of it returns a `T`; one that returns anything else needs it written. Gate n353. With it:
- *A result written on a definition with keywords or default values is every method's of it* (deviation T-167). Julia makes several methods of such a definition, and the result stood on one. `_stated` follows their code to the method with the body. The implicit declaration has the keywords. Gate n356.
- *The proposal can be written as it stands:* in brackets, `(f(x::T)::R) where {T}` (the short form without them is another program in Julia), with the variable no call binds left out, and only where the signature is one a declaration may have (rule 6).
- comp's packages have their results written. CSVCore's `Fields(::String)` needs nothing: it is a constructor.

**4. A method that is not public is no entry** (finding 1025). A call to it from outside its module is asked at the call, as the present check does. The check says of every method of a checked module whether it was read (`jl_set_method_checked(m, read)`); one that no entry reaches asks. `Strict.mtotal` raises `NotFullyTypedError`. Gate n354.

**5. Rule 10's judge after a definition is the engine's** (finding 1021): `read_meetings!` reads the method at the meeting as an entry at its own signature. Gate n355 makes the present check's four doors raise. `raise.sh` does the same to a copy of the library and runs the oracles `gates` and `lib` on it.
- *Julia's own code is read at an abstract type where its module is asked too.* The judge at a method of `LinearAlgebra` took that module for the package under check, whose methods are read at each struct they name: `convert(::Type{T}, m::AbstractMatrix) where {T<:SymTridiagonal}` read 61,652 frames in 45 s and did not end. It reads 830 now (gate n86).

**6. The oracles with the engine on.** The corpus oracle takes `../ne6/corpus.jl`, one process per row.
- *1027 explained: two runners, two checkouts of TraitTables.* The oracles set `TW_ROOT` to the stage's root, whose TraitTables says `@enforce_fully_typed @trait_module check = bounds` (658c5e6); the other run took the workspace's own checkout, which was then at 7b849fd, before that line. `check = bounds` puts a module in the mode only where the library has the engine. So with the engine a call that can only raise in TableCore's code is refused at TableCore's line, and without it it is counted as Base's. Both are right by rule 15; the gate expects each where it is due.
- *1028 repaired.* A refusal is a `PackageCheckError` with both engines, and names the method's variables in place of the stand-ins. The declared signature is asked before the entries of a checked module, so a result outside it is a `DeclarationError` with both.
- *A stand-in in a variable's bound* (julia 3b3b895df3). The compiler had a second walk of its own that did not look there, so a build ahead was asked at `ReinterpretArray{UInt64,1,S,A} where {A<:WithoutMissingVector{S,Vector{Opaque}}}` and did not end (comp's Numerics, `quantile`). There is one walk now.
- *A union met with `Type{<:S} where S` has no environment in Julia* (v1.13.2 too: `jl_type_intersection_with_env` returns null entries for `Union{Type{P},P} where P<:Period`). Reading one ended the process: gate n86, once rule 10's judge went to the engine. `narrowed_spec` reads the variables at the intersection found.
- The generated programs of the gates state their results by the check's own proposals (`stated.jl`), so that a program written to be wrong in one way is refused for that alone.

# Mine

- **A constructor's arguments follow rule 6 though its result needs no words.** The alternative exempts it. Then a declaration made from it could name a type no declaration may.
- **A method whose result is what a function given to it returns is exempt from rule 5** (`roll(f::Callable{A,R}, v)::R`): no call's types bind `R`, so Julia refuses the written result at the definition. It is listed in the report under `exempt`. The alternative: a declared result may name such a variable, a promise the check proves. (Corpus rows CD11, CD12.)
- **An edit's answers are compared frame by frame, not entry by entry.** The alternative, one step coarser, checks an entry again whenever an answer differs: it is what `switch` had, and costs a sort's check for each new type with an `isless`.
- **Julia's own module, asked itself, is read as Julia's code is elsewhere.** The alternative, a limit on the frames, would make the verdict depend on the limit.
- **`go`, the program of the ode gates, is no public function,** so its call is asked as a build is. The one program whose set of boxes grows without end makes it public: the module's end takes it, a build refuses it.
- Gate n301's `half(x::T)::T where {T}` had been an `UndefVarError`, and tested nothing. Written as meant it is right: the contract's `convert` makes the wider result the member's. Its wrong twin asks for a `Float64`.
- **The present check does not follow a definition with keywords to its body's result.** With the engine off deviation T-167 stands: the present check reads no keyword's type, so accepting such a method's written result accepted seven corpus rows it must refuse (M24 to M26, M28 to M31), which it had refused for the missing declaration alone.
- **A result that is `Any` can be written nowhere** (rule 6), so a public function of a typed package has to say more than that. In the standing test `RAsm` got assertions, and the functions of `VCpa`, `VCpb`, `VCpc` and `VDd` became internal; the case `meet` no longer reaches its type test, because its entry's bound is no trait (`../ne8b/mkpkgs*.py`).
- **The present check asks an edit in the order it had,** the engine after rule 10. One order for both would change the kind of error the present check gives, for nothing: it goes.

# What the deletion of the present check takes

`logs/serves.log` (`../switch/serves.jl`: the definitions reached from nothing but the present check; 30,722 lines in all):

| What | Lines |
|---|---|
| The two hooks' present halves (a module's end, an edit): `check_fully_typed` 52, `check_method` 5, `_WALK_INTERP` 7, `_surface_calls_report` 12, `_checked_declared` 12, `_BOUNDS_NOT_COMPILED` 2 | 90 |
| Rule 10's present judge, the walk under it: `standin.jl` 979 (`_walk_instance` 156, `_walk_one_call!` 82, `_dispatch_tests` 65, …), `package.jl` 527 (`_check_methods` 295, `_walk_and_narrow!` 146, …), `recordshadow.jl` 96 (the file but 6), `traitbase.jl` 10 | 1,612 |
| The net's type tests: `composing.jl`, `_tested_items!`, `_declared_types`, `_TESTED` | 33 |
| Branches inside functions that stay: the present half of `_judge_results` (~40), `_package_check_at_end`, `_package_check_edit`, the order in `_definition_checks` | ~50 |

- What stays of them: `PackageCheckError` (both engines raise it).
- The tests that go or change with it, because they call the present check by name or test its words: gates n82, n83, n84, n85, n95, n101, `test/surface.jl`; the `:vacuous` rows of n86 and n97; the names of branches in `test/declsigs.jl`; the present column in the word table of n83.
- `check_fully_typed(M)`, called by a user, still runs the present check with the engine on. It needs the engine's report before the switch.
- The branches `@static if _BOUNDS_COMPILED` and the preference go with the switch.

# How to run

`common.sh` sets the trees (`STAGE=base|switch|sites|rule|turn`, `ENGINE=on|off`, `TW2=<library>`, `DSET=<depot>`). `load.sh`, `load-sites.sh`, `infer.sh` (part 1); `edits.sh`, `sortedit.sh`, `kinds.sh`, `times2.sh`, `rows178.sh`, `prof.sh`, `again.jl` (part 2); `path.sh`, `comp.sh` (part 3); `raise.sh` (part 5); `sw.sh <kept|list|rows>` runs a script of `../switch` on these trees. The oracles: `cd wt/turn-root; ENGINE=on bash experiments/tools/oracles/oracles.sh wt/turn-julia turn-on gates lib corpus`.
