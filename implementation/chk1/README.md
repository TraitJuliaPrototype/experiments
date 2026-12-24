# chk1: the bounds check's false refusals, repaired at its rules (E-958 to E-961)

- **Why:** `../arch2/README.md`, "The causes of the false refusals"; the user's decision of 2026-12-23 that the check at the bound stays.
- **Builds:** julia 09a15b530a (`wt/s475r-julia2`), read only; TraitWorld `chk1` off fb7d288 (`wt/chk1-tw`), "before" is fb7d288 (`wt/chk1-base`). The engine on, unless said.

# The rule for a function handed on, written before anything was built

*Nothing between this line and "What was built" is changed after the first run.*

**A function handed on is read at the types it is called at, by the one who knows them.** Three cases, one idea:
1. **The callee's declaration knows them** (an argument typed `Callable{A, S}`, the module's own callee or another package's): the function is read where it enters the box, as a call at `A`, and its result must lie in `S`. The callee's
   own check has read that it calls the box within `A` only; so it may keep it, and call it whenever. The call itself is typed by its declaration, as before.
2. **Julia's compiled code knows them** (`any(f, v)` at concrete types): the edges of that code name each instance of the function it calls. Each is read, whether it is an entry or not. Code left to dispatch names none: not yet, as before.
3. **Neither** (`sum(f, v)` at `Vector{T}`): Julia's method is read itself, at the stand-in, under every rule of the engine, as the module's own code is; it reaches the function's calls. Where that reading finds a fault, it does not count, and the call is as before.
   A place that keeps code without naming it in its type (a `Ref{Any}`, a global, a task) is a fault of such a reading.

**Case 3 is no rule about functions:** it types any call of Julia's at an open value in the variable's terms (`iterate(::Dict{K, V})`, a pair taken apart, `convert(W{K}, x)`, `v[i]`). So it should repair causes 1, 2 and 3 of arch2 too, and need fewer rows of the surface.

**The alternatives, and why not:**
- *The declaration alone* (`sum(f::Callable{Tuple{T}, F}, v)::F` on Base's `sum`): nobody has checked that Base calls `f` at `T` only, or does not ask `promote_op` of it. A pass would rest on the row's author.
- *Every handed function an entry:* a closure cannot be one, and `asfloat` at an open value is not read by being one.
- *Type Julia's code by native inference at the stand-in:* it folds tests at the stand-in's identity (the review of ne4).

**The references allow it:** rule 7 speaks of "code followed into Base", rule 14 keeps the call a residual. No change to Julia.

**What would show it wrong:** a must-refuse twin accepted (the function raises at a member, returns another type, is called at a type nobody named, mutates or is kept, is generated, gets a method later); a precompile of `ODECore` that grows
by more than the reading is worth; or readings of Base so often unclean that `sum(asfloat, A)`, `any`, `findfirst`, `sort!` stay refused, so that the rule is right and useless.

# What was built

**Heads of the final numbers:** TraitWorld `chk1` a431829 ("after"; `unified` 8f5f4bb is merged in it), 5987069 ("before"), julia `next` 989ee30f56 (`wt/ftb-julia2`), read only: no change to Julia. The heads under "Builds" above are those the rule
was written on. The engine stays off by default. Logs are in `logs/`; `…-g2-…` is the run at the final head. A row named CB*n* is in `../must-refuse/rows/`.

## The repairs, and whether each added a rule or widened one

| Repair (arch2's causes) | What the check does now | Rule |
|---|---|---|
| A function handed to Julia's code (4b, 8, and with it 1, 2, 3; finding 545) | Where Julia's own inference at the bound gives no concrete result, or the call is given code, each method under the bound is read as the module's own code is (`read_call`). A clean reading types the call; one with a fault says nothing, and the call is as before. At most 8 methods a call, 32 frames deep. | **added: the one new mechanism** |
| A function handed to a `Callable` (4a, 545) | Read once, at the signature's arguments, where it enters the box; its result must lie in the signature's (`box_call`) | **added** |
| A `Callable` called outside its signature | a fault: the box raises there | added, stricter |
| The module's own trait at a box (7) | typed by its contract, as another module's is | widened: the order of two tests |
| A declared result that is a trait, two arguments tied by an associated type (10, 9) | a variable whose bound names another variable is read with that one, in a test, an assertion, an arm and a result | widened |
| Default bodies | each is an entry of its trait's module: a call typed by the contract rests on it | widened: what is an entry |
| A method that takes a union, or one type of a variable (3, 4a) | an arm for each; its result in the call's variables; at types that another method of the split takes, that method's | widened |
| `y === nothing`, also negated (585) | each member of a union apart | widened |
| A value known by its trait only | some method must take it at every member (`by-set` in `mutants.py`) | widened, stricter |
| `@assume f(args…)::T` | the call is settled with `T` and asserted when it runs | **added**, below |

- **Does the engine grow by a special case per cause?** No for causes 1, 2, 3, 4b and 8: one mechanism took them, and no exception for `convert`, `indexed_iterate` or `iterate` is left in it. The other causes widened an existing rule. But `read_call` has rules of its own for what counts as
  a fault inside Julia's code (a raise, a dispatch and a test of a type's identity do not, unless the code given may be among what runs). They are the part to review first.
- **Lines** (`git diff --stat 8f5f4bb a431829 -- src`): 1191 added, 150 removed. `bounds.jl` 3846 to 4598 (without comments and blank lines 3168 to 3812, a fifth more), `assume.jl` 270 new, `traitbase.jl` 16.

## The ports of arch2 at their first round's sources, unchanged (E-958)

Entries that pass, with arch2's rows of the surface (`check-*-b1-*`, `check-*-g2-*`):

| | before | after | refused | not yet |
|---|---|---|---|---|
| Containers: counters | 12 of 24 | **20** | 0 | 4 |
| Containers: heaps | 4 of 9 | **7** | 2, real: `require_one_based_indexing` raises at a box | 0 |
| TOML printer | 11 of 19 | **23 of 24** | 1, real: a type under `AbstractFloat` need not have `Float64(x)` | 0 |
| `Statistics` as written | 17 of 51 | **17** | 2 | 32 |
| `Statistics`, its real faults repaired (`first-r`) | 27 of 51 | **45** | 2 | 4 |
| `first-r` with `@assume`, no row of the surface (`first-a`; `check-k-stats-as3`) | | **47** | 1 | 3 |

- **`Statistics` as written stays at 17, and rightly:** `total / count` needs `FloatLike / Int`, which the trait does not state, and nearly every entry reaches it. `first-r` states the operations it uses; nothing else is changed in it.
- **Without any row of the surface** (`check-k-*-none3-*`): counters 19, heaps 7, TOML 23, `first-r` 43. Most rows arch2 had to declare are no longer needed.
- **Speed as the originals'** (`speed-g3`, load 39; best of 15, `first-r` against `Statistics`): `mean` Float64 0.0947 against 0.0945 ms, `var` Float64 0.1868 against 0.1864, both at `Int` 1.0, `median` 0.99, `var` of 1000 numbers 1.0.
- **The originals' tests** through the plain layer (`tests-g3-*`): accumulators 120, heaps 472, `Statistics` 365, the TOML printer 29, all pass.
- **Builds ahead** (`ahead_ports-*-g2-*`, `cores_ahead-g2-*`): no entry of the ports or the cores says `builds` and does not. One newly passing entry does not build ahead, and its verdict says so: counters' `nlargest`, where Julia's `sort!` by a key leaves a comparison to dispatch.

### The false refusals that stand (`items.py`, `items-g1.log`)

arch2's 133 items span five rounds of sources that were rewritten between them; only round 1 can be measured again. Of its 82 items (45, 12, 25) 11 stand, `Statistics` taken from `first-r`; 15 with it as written, the 4 more being what follows from the missing `/`.

| Item | Real or false | Cause |
|---|---|---|
| `setdiff`: `iterate`, `indexed_iterate`, `ispositive`, `convert` to its own struct (4) | false | 5: `V <: All{Arithmetic, Comparable}` at its box |
| `union!`: `iterate`, `indexed_iterate` (2) | false | 5 |
| `issubset`: the function given to `all` (1) | false | 5 |
| `issubset`: `convert` of `all`'s result to `Bool` (1) | false | other: behind cause 5 stands `convert(Bool, missing)`; the check does not see that the predicate never gives `missing` |
| `varm` of a range: `/` (1) | **real** | `f^2 * l / (l - 1)` needs an operation the bound does not state. It shares arch2's key and is another call |
| `median(f, v)`: `median!`, and `asfloat` under it (2) | false | 11: `map` has no result type that holds at every type |

**The control for cause 5** (`t200port-b`): the port with a trait under `Arithmetic` and `Comparable` in the place of the intersection, nothing else changed. `setdiff` and `union!` pass, `issubset` keeps the one fault named.

## The cores (E-959)

Three runs each, one node, the two libraries in turn (`cores-t1` to `t3`, `cores-u1` to `u3`):

| | before | after |
|---|---|---|
| ODECore, methods: pass / refused / not yet | 80 / 11 / 63 of 154 | **100 / 13 / 50** of 163 |
| ODECore, first check | 8.53, 8.34, 8.37 s | 13.54, 13.36, 13.37 s |
| ODECore, warm | 1.99, 1.91, 1.94 s | 4.63, 4.72, 4.60 s |
| TableCore, pass / refused / not yet | 12 / 4 / 5 of 21 | **13 / 4 / 4** |
| TableCore, first; warm | 1.60, 1.58, 1.58 s; 79, 70, 75 ms | 1.53, 1.53, 1.55 s; 94, 86, 85 ms |

ODECore has 9 methods more to check: the default bodies.

**Where the time goes** (`split.jl`, `split.py a`; each entry checked alone, warm, summed; so the sum is more than the module's check):

| Entries | | before | after |
|---|---|---|---|
| pass before and after | 80 | 159 ms | 165 ms |
| pass newly | 13 | 15 ms | 114 ms |
| **pass in neither** | 61 | 5541 ms | **13964 ms** |
| only in one | 9 | 0 | 16 ms |

- **Most of it buys no verdict.** 99 % of the added time is in entries that still do not pass, chiefly the frontend's `ODEProblem` and `remake`. They are read further than before (frames 2704 to 8054, lookups 752 to 4145, calls 8190 to 15577) and end in "not yet" all the same. The entries that pass cost what they did.
- By the profile (`split-a-chk1-snap`): the module's own code 48 %, lookups under the bound 16.5 %, inference at constants 13 %, Julia's own answer at the bound 9 %, Julia's code read 15 % with what it calls. 2700 reads settled their call, 309 were given up.
- Two hot spots were removed: a signature kept for every call by `@invoke` (27 % of the profile at 03b09db) and closures compiled for each type. Warm was 6.4 to 6.9 s before that.
- Not tried: to stop reading an entry once it cannot pass. It would lose the later faults of the report.

## Nothing wrong accepted (E-960)

- **The corpus with the engine on** (`rows-g2`): 368 of 383 pass, 13 expected failures, P1 and YK fail (false refusals; both fail before too: 299 of 317). No must-refuse row is accepted. The tripwire: 0.
- **66 new rows,** CB1 to CB66: 56 must refuse, the twins of each loosened rule; 10 must pass. Z6 now expects a pass: its package is right at every type; its twin that raises is CB36.
- **The standing test** (`table-g2`): VERDICT PASS, the same as a fresh check in 419 of 432 cases.
- **21 mutants** (`mutants.py`, `mutants-g2`, `mutants-g2b`): each undoes one condition of a loosened rule. 19 are caught by a row. **Two are not:** `own-linked` and `reading-one-arm`: a second check refuses the row meant for each, so no wrong row is accepted, and no row shows the condition needed.
- **The attacks of ne9, ne10 and their reviews** (`probes.sh g2`): the same known wrong acceptances as before, none new. **Random programs** (`fuzz-g2f`): 5 wrong acceptances, the same five calls as at 03b09db (`foldl(Int64, "12")`, `repr` twice, `split("12", +)`, `strip(nothing, "a")`).

**Three wrong acceptances this stage brought, and closed.** All by one line of `read_call`'s commit (b299a03): "a constant every run returns, known past the declared type". A declared function's result was narrowed to the constant found at the caller's constants.
In the module's own code, at a recursion, `n == 0` then folded, the branch not taken was not read, and Julia follows no constant into the recursion, where that branch is taken. Now the constant is used only where Julia's code is read (`julia_frame`, `call_rule`).
The rows: CB64 (own recursion), CB65 (undeclared), CB66 (two functions). The mutant `declared-constant` puts the line back, and the three catch it. **A reviewer should start there:** what else a constant decides in the module's own code.

**One case passes though wrong, by rule 14** (`n250`): a callee hands its `Callable` to Base, which calls it at another type; the box's assertion raises there. It is listed as resting on Base.

## `@assume` (E-961)

`total(v::Vector{F})::F where {F <: FloatLike} = @assume sum(v)::F`: the call runs, its result is asserted, always; an `AssumptionError` names the assumption and its line. The check settles the call with `F`.
- It does not hide: the arguments, a function given to the call, a call that raises whatever its types, the module's own function (CB40 to CB46, CB59, CB60).
- `assumptions(M)` lists a module's and those of the packages it uses; a report says "fully typed, given N assumptions"; `check_assumptions(M)` asks each at the members the session has; one that is not needed is reported.
- **642 is resolved** (`assume-g3`): 11 of 12 shims pass as fully typed packages. **641** is resolved at a shim's concrete types only, where the shim is written with `@assume`; a plain module's `@declare` is as before. **640 stays.**
- The assumed function may lie outside the module's surface. A later method for it ends no code and no verdict (`n253`).
- **With the engine off `@assume` means nothing to the check:** the present check refuses a strict module that uses it.

**The assumptions of the three ports:** 13 sites, 7 functions, all in `Statistics`; none is shared, as the others need none. The reason is what the check itself gives without the row; "a declaration settles it" was run (`check-k-stats-afull`, arch2's rows and the assumptions together).

| Assumption (`first-a/stats/trait.jl`) | Sites | Why |
|---|---|---|
| `isempty(r)::Bool` | 2 | **Base undeclared:** arch2's row settles it. Without, the check stops at `StepRange`, a type no stand-in stands under |
| `first(r)::T` | 3 | the same (it stops at `Base.Slice`) |
| `last(r)::T` | 2 | the same |
| `length(v)::Int` | 2 | **Base undeclared**, and more: a range's length need not be an `Int`; the row states `IntegerLike` |
| `step(v)::T` | 2 | **not true at every type:** a subtype of `AbstractRange` need not have it, and `step(StepRange(0x01, 1, 0x05))` is an `Int`. No declaration can state it |
| `extrema(a)::Tuple{T, T}` | 1 | **a weakness of the check:** settled at `FloatLike` (`n251`), not at `T <: Datum{F}` |
| `map(f, v)::Vector{T}` | 1 | **cause 11.** Not true at every call either: `map` narrows the element type |

- So 9 of 13 are Base's missing declarations, 2 a claim the author must answer for, 1 the check's, 1 cause 11.
- A fourteenth, `collect(itr)::Vector{T}` at a box, is refused rightly: every run raises. The containers' `sort!` assumption, written before `read_call`, is not needed.
- **`step` and `map` show what the assertion is for:** each is an assumption that some member breaks, and an error at its line there.

## The choices made here

- A reading of Julia's code that finds a fault does not refuse; it leaves the call "not yet" or a residual, as before.
- What Julia's code itself raises, dispatches or tests by identity is Julia's (rule 14), unless the code it was given may be among it.
- A `Callable` called at arguments that may lie outside its signature is a fault, not a residual.
- A default body is an entry even where nobody calls it.
- An assumption is asserted always, not under a switch. An assumption about the module's own function is refused.
- `drop_code!` ends only code at a numbered stand-in (the review of pkb, 653): gate `n255`, extended to the engine, fails on a431829 with that edit undone (`gates-hctl`, `gates-i-chk1-ctl`).

## Findings

Wrong acceptances of the engine before this stage, found by its twins and closed:
- **630** another package's function that takes a `Callable`, given a function with no method at its argument (CB15).
- **631** a callee that calls its `Callable` at another or a wider type (CB18, CB19).
- **632** a test's branch or an assertion where the variable's bound names another variable (CB23 to CB26).
- **633** a default body that raises, checked by nobody (CB20, CB57, CB63).
- **634** a call at a value known by its trait only that some members have no method for, as `bswap` (CB37, CB38).

Open, each so before this stage too, but for 638:
- **635** the engine compiles its own closures and signatures for each type it reads; repaired where the profile showed it, not swept.
- **636** a declared function of a package whose own check failed is accepted at open values by its declaration (`np-t2`). Family of 640. Closed after the review (below).
- **637** a recursion of the module's own whose constants change is read at the caller's constants only: `lit-bad` and `lit-bad-mutual` of `../ne9/second.jl` pass and must not. CB64 to CB66 are the part this stage had widened.
- **638** `nlargest` passes and does not build ahead: `sort!` by a key at a vector of pairs with a box.
- **639** the time of a check goes to the entries that do not pass (above).

## The oracles (`../oracle-runs/chk1`, engine off)

| Oracle | Verdict |
|---|---|
| `gates` | 248 of 249 pass; `n75`, known (289) |
| `base` | the 2 known failures (304) |
| `lib` | 27 of 28 files; 1 known (309) |
| `suites` | 2 known (E-373); TraitDifferentialEquations' tests pass |
| `mbuilds` | PASS: the four programs build with 0 errors, output equal |
| `sagc` | PASS |
| `scan` | 2 known (E-615) |
| `corpus` | 306 of 383 pass, 77 expected failures. 19 new ones by T-247: the 18 new rows the present check misses or refuses falsely, and Z6. Entered in `../../tools/oracles/known.txt` after the run, which said FAIL for them |
| `record` | 2 new lines, CB9 and CB10: the verifier names a frame the present check's record does not (T-248); the present check refuses both rows. **The library before the stage gives the same two** (`../oracle-runs/chk1-base`). Entered after the run, which said FAIL |

## Not checked

- `@assume` with the engine off, and in a trimmed program beyond `n253`'s one.
- The 2 rows whose verdict leaves frames unread past the edges (both refused for another fault), and ODECore's 204 such frames: which entries they belong to was not looked at.
- `n253` failed once, with six gates side by side on one depot, and not again; why was not shown. The gate no longer compares a session's stderr.
- No package outside the three ports and the two cores.

# After the review: the second round

The review is `../chk1-review/REVIEW.md`: `read_call` is right and stays; what follows is what it asked for. **Heads:** TraitWorld 71dd6f4 ("now"), a431829 ("reviewed"), 5987069 ("before the stage"). Julia is **1304891346** (`next` after stage `ord`) for the corpus, the standing test,
the twins, the ports, the probes and the oracles, and 989ee30f56 for the mutants and the controls; no change to Julia. Everything above this line is the first round's, and its numbers are a431829's.

## What each repair is

| Finding | The rule now |
|---|---|
| **655** | What code given to Julia's function answers counts as the module's: an answer of several types, or one that Julia's code asserts otherwise, is no clean reading; at open and at concrete types, for an entry too |
| **657** | `===` on a constant whose type holds a stand-in has no answer. `typeof(a) === typeof(b)`, `isequal`, `objectid`, `hash`, `Val` and an `IdDict` key were tried in twins (`E:*`); no other wrong one was found |
| **658** | Code handed on at an open type stays checked under `@assume`. A `Callable` as the assumed type is boxed, so that each call is held. `@assume` in a generated function is refused with a message. A call that always raises is refused at open types too |
| **656** | The residual names the call and the operation: "`sort` calls `isless(::_S1, ::_S1)`, which the bound does not state". The report's line counts them, also at a passing module's end; they travel to a calling package; `@assume` of such a call draws no "not needed" |
| 656, at the module's own types | A missing method is a **fault where every run of the frame that makes the call ends there**; elsewhere the residual names it |
| **636** | A declaration settles a call only if its owner's check passed. Failed: a fault. Never checked: a residual that says so. The mark is in the package's image |
| **659** | A result declared by a trait or by `Self` is held to it. No module is blamed for what an earlier module's check refused itself |

- **"Every run ends there", and why it is needed.** The first form of the rule (911b222) refused every missing method at the module's own types. It refused right programs: `Dict`, `Set`, `unique`, `copy(::Dict)`, `merge` and `get` at the module's own type,
  and `sortperm` at its own parametric type. Julia's code there holds calls on branches that no run takes (`sortperm`'s for integers), or that belong to other constants (a field's name). Gate `n232` found it; rows CB95 and CB96 and 58 twins (`O:own-*`, `O:par-*`) guard it.
- **Lines:** 477 added, 74 removed in `src` since a431829.

## 659: why a verdict depended on the session

- **The cause** (control `c659.jl`, and c4 below): the library opened a trait's set by a call that itself built `Type{Va}` *before* the set was open. Julia had then cached that type as one that names no open set. This happened at a session's first trait only.
- **Did it change counts already reported? No.** Control c4 is a431829 with that one change (4195a41). ODECore 100/13/50, TableCore 13/4/4, the ports, the probes of ne9 and ne10 and rows CB1 to CB66 are all as reported (`logs/*-c4-*`).
- **A second dependence:** a module checked after a refused one was blamed for the refused one's faults. Three wrong acceptances of `hand` had been hidden by it as errors. Repaired in 9aa0dc3.
- **Now:** the twins give the same verdict for every program in a session of its own (`tw-*-f-*`, at 911b222), in shared sessions (`tw-*-l-*`), and there on julia 1304891346 (`tw-*-y-*`).
- **What it costs (670):** gate `n130` fails, and is entered as known. The box of a session's first trait used to compile to 1 statement and every later trait's to 7 (`c130.jl`). Julia does not fold `X isa UnionAll` where `Type{X}` names an open set. The first now has 7 too. The repair would be in Julia.

## The twins

Wrong ones accepted that raise + wrong ones that pass without a raise at the members run / right ones refused.

| File | before the stage | reviewed | **now** |
|---|---|---|---|
| `gen_handed` (296 wrong, 74 right) | 0+0 / 74 | 11+9 / 16 | **0+2 / 17** |
| `gen_needs` (78, 78) | 4+3 / 65 | 22+5 / 34 | **22+5 / 34**, 21 of the 22 named |
| `hand` | 40+7 / 8 | 51+5 / 0 | **32+4 / 0** |
| `hand2` | 17+2 / 11 | 38+7 / 0 | **7+0 / 1** |
| `hand3` | 23 / 0 | 39 / 0 | **27 / 0** |
| `hand4` (right only) | 0 / 12 | 0 / 0 | **0 / 1** |
| `assume` | absent | 15+3 / 0 | **11+1 / 0** |
| `repairs.jl`, this round's 214 | 6+1 / 72 | 22+2 / 11 | **4 / 14** |

`before` and `reviewed` are the reviewer's logs, but for `repairs.jl` (`tw-repairs-m-*`: 15 and 14 programs there gave no verdict, by the blame above among others).

**Each wrong acceptance left that raises:**

| Programs | Why |
|---|---|
| `gen_needs`: 21; `hand`: `R:av-badget`, `R:el-noless`, `R:twovars-*` (3); `repairs`: `L:sort`, `L:sort-own-param` | **rule 14**; the residual names the operation that the bound does not state |
| `gen_needs`: `partialsort!`; `hand`: `R:conv-none-append` | rule 14, but the residual says only "rests on Base's undeclared …": **673** |
| `hand`: `R:av-noget`, `R:av-noset`, `-noset2`, `-noset3` | rule 14, "rests on": Base has a method there, and it raises `CanonicalIndexError` on purpose |
| `hand`: `K:637`, `K:cycle3`, `K:field-entry`, `K:kw`, `K:default`, `K:loop`, `K:loop-syms`, `K:ifsym`, `K:noflow`, `K:open-field` | **637**, left out (below). `K:open-field` is the reviewer's widening of it to a struct with a variable |
| `hand`: `K:getprop-nofield` | older: `getproperty` at a missing field |
| `hand`: `R:later-eq`, `R:later-own`, `R:later-copy`, `C:late`; `assume`: `A:later-res`, `A:later-method` | a method added later. The verdict stands for the methods there at the check |
| `hand`: `R:fix2-missing-filter`; `hand2`: `AC:missing-filter-fix` | **673**: `filter(==(k), v)` where `==` answers `missing`. The function given is Julia's own `Fix2`. At concrete types the verdict lists nothing |
| `repairs`: `R:map` | **673**: `map(x -> "a", v)::Vector{Int}` raises in Julia's `convert`; so before the stage too |
| `hand`: `R:keep-iter`; all 27 of `hand3` | code kept in a lazy value and run by the caller, who is checked: there it raises `NotFullyTypedError` |
| `hand`: `V:assert`; `hand2`: `DP:residual-open` | rests on what another package's check rests on; the residual says so |
| `hand`: `T:argunion` | **674**, older: a trait's operation called with a union, of which it takes one member |
| `hand`: `C:to-base-other` | a callee hands its `Callable` to Base, which calls it at another type; the box raises (the first round's `n250` case) |
| `hand`: `U:arm-abs` | refused before the stage. It raises at `Vector{Any}` only, a `NotFullyTypedError` |
| `hand`: `T:bywiden` | no fault of the check: the program is right, `nn` returns an `Int` at every run. The witness calls another function |
| `hand2`: `DR:vec` | **672**: a contract's result `Vector{Self}` |
| `hand2`: `CR:assume*` (3), `AS:given-box`; `repairs`: `A:callable`; `assume`: `A:callable-T*` (3) | an assumption listed in the report; each call of the box is held, and raises at the assumption |
| `assume`: `A:nomethod`, `A:own-noless`, `A:blow`, `A:overwide`, `A:var-T`, `A:fn-anyfield` | an assumption that is false, listed in the report |

Against the time before the stage: `hand` closes 25 older wrong ones and has 17 new ones, `hand2` 15 and 5, `hand3` 6 and 10, `gen_needs` 0 and 18. The new ones are all in the rows above.

**Right ones refused:**

| Programs | Since |
|---|---|
| `accumulate!`; `map` with a closure that answers `Union{Nothing, Int}` (`R:union-map`, `hand4`) | **this round** (655); refused before the stage too. Keeping them would take a special case for what the callee does with each part: **673** |
| a closure handed on under `@assume` (`A:given-right`, `AS:given-closure-right`) | **this round** (658) |
| dispatch on two variables, `same(x::Tag{T}, y::Tag{T})` (3) | the stage: two of them passed before it, by the wrong rule |
| `findall`, broadcast, `ntuple` with a closure, `nameof(T)`, `string(x)` at an open type, `unique` of a `Vector{El{T}}`, `any(isequal(…), v) ? 1 : 2` | older |
| 34 of `gen_needs`, 17 of `gen_handed` | older, but for one of `gen_handed` |
| ODECore's 12 constructors (below) | **this round**, and the port is what should change |

## The corpus, the mutants, the gates

- **30 new rows,** CB67 to CB96, 21 must refuse, 9 must pass (`mkrows.py`). **Engine on, on 1304891346** (`rows-z1`): **398 of 413 pass**, 13 expected failures, P1 and YK fail (false refusals, as before). No must-refuse row is accepted. The tripwire: 0.
- **Against stage `ord`'s run** (299 of 317): on its rows only F6A, F6B and P2 differ, which now pass. They passed at a431829 on the old Julia too. **No verdict moves by the new Julia:** the 411 rows run at 9aa0dc3 on the old Julia and again now are equal, row by row.
- **The standing test** (`table-z1`): PASS, 419 of 432, as `ord`'s.
- **Mutants** (`mutants-r5`): all caught but `own-linked` and `reading-one-arm`, as in the first round.
- **Gate `n257`** (16 checks), and `n130`'s known line (670).
- **Probes of ne9 and ne10** (`*-z1-*`): the counts of a431829. **Random programs:** (`fuzz-z1-*`) 5 wrong acceptances, the same five calls.
- **Ports** (`check-*-z1-*`): 20 of 24, 7 of 9, 23 of 24, 17 of 51, 45 of 51, as before. **Builds ahead** (`cores_ahead-z1-*`): no entry says `builds` and does not.

## The cores

| | reviewed | now |
|---|---|---|
| ODECore: pass / refused / not yet | 100 / 13 / 50 | **88 / 25 / 50** |
| ODECore: residuals | 3250 | 1353 |
| TableCore | 13 / 4 / 4 | 13 / 4 / 4 |
| ODECore warm, julia 1304891346, three pairs in turn (`cores-y*`) | 4.29, 4.45, 4.43 s | **4.45, 4.58, 4.44 s** |
| ODECore first, the same | 14.29, 14.52, 14.26 s | 14.50, 15.01, 14.84 s |
| ODECore warm, julia 989ee30f56 (`cores-z0/z1-*`, a noisier node) | 4.70, 5.03, 4.67 s | 5.18, 5.24, 4.84 s |
| TableCore, first; warm (`cores-y*`) | 1.51, 1.51, 1.59 s; 82, 90, 78 ms | 2.38, 2.46, 2.40 s; 200, 208, 199 ms |

- **The 12 entries ODECore loses were wrongly accepted (671).** Its callback constructors take an untyped argument and store it as a `Callable`. `convert(Callable, x)` of a value that is no function raises. The old rule took `Type{Callable}` itself for a member of the set.
  Control `cores-ctl-ts`: with that one condition undone, 100/13/50 again. The port's repair is `c::Callable` in the signature.
- **ODECore stays under 4.7 s warm on the current Julia,** 2 to 3 % slower than at the review. On the old Julia, in the noisier run, it is 4 to 10 % slower and over 4.7 s; an earlier quiet run there, at 9aa0dc3, gave 4.68 to 4.78 against 4.53 to 4.61 (`cores-w*`).
- **639 is not improved.** Two tries (a memo asked before the test for a stand-in; the stand-in's name kept) measured slower, 8 to 9 s, and were dropped; why was not shown.
- **TableCore's warm check takes 0.21 s where it took 0.085.** By the profile it is the reading of Julia's settled code for the operations it lacks (656).

## 637 is left out

The patch is `names.patch`: `setproperty!` at a name that no constant decides is refused. It does not combine without loss:
- **Gate `n185` fails:** a verdict then depends on the order in which the entries are checked, against 659's rule.
- ne9's `attack`: 36 programs not as wanted, 8 without it (`attack-v2-chk1-run4` against `-run3`). An exported helper `put(r, s::Symbol, v)` is refused as an entry.
- Frames read past the edges with faults: 22, 2 without.
- **Right programs it refuses:** `rec-down`, `rec-open`, `mutual`, `note-good`, `inv-own-const-ok`.
- **What it closes:** `lit-bad`, `lit-bad-mutual`, and 10 of `hand`'s `K` programs (all but `getprop-nofield`). ODECore 91/25/47, the ports unchanged.
- It wants a stage of its own: the names a recursion can reach, not the names one reading saw.

## Findings of this round

- **670** `jl_set_open_set` leaves the bit of a `Type{X}` made before; and with the right bit `X isa UnionAll` is not folded (gate `n130`).
- **671** ODECore's callback constructors take an untyped argument for a `Callable`.
- **672** a contract's result that names `Self` inside a type, `Vector{Self}`, is neither held at the member nor believed at the call.
- **673** the limits of reading Julia's code. A raise there at types that are all Julia's, or by a function Julia made (`Fix2`), is not reported. `partialsort!` and `append!` with a conversion do not name what they lack. `accumulate!` and `map` with an answer of several types are refused though right.
- **674 (older; a plain wrong acceptance)** a trait's operation called with a union that it takes in part passes, with nothing in the report: `op(x::Tr, n::Int)`, `g(x::T, r::Union{Int, String})::Int where {T <: Tr} = op(x, r)`. With `r::String` alone it is refused. The cause was not looked for.

## The oracles

`../oracle-runs/chk1`, engine off, julia 1304891346, TraitWorld 71dd6f4.

| Oracle | Verdict |
|---|---|
| `corpus` | 319 of 413 pass, 94 expected failures |
| `gates` | 249 of 251 pass; `n75` (289) and `n130` (670), known; `n257` and stage `ord`'s `n258` pass |
| `lib` | 27 of 28 files; 1 known (309) |
| `suites` | 2 known (E-373); TraitDifferentialEquations' tests pass |
| `mbuilds` | PASS: the four programs build with 0 errors, output equal |
| `sagc` | PASS |
| `base` | the 2 known failures (304) |
| `scan` | 2 known (E-615) |
| `record` | 824 known lines (299, 308, T-207, T-208, T-248) |

- The known lines for `n130` and the new rows were entered before the run. **The `record` oracle first said FAIL** for 12 lines (2 calls of `Base.argtail` in the sorting code, in 6 rows' processes). Two controls gave the same 12: the library before the stage on the new Julia
  (`../oracle-runs/chk1-recbase`) and this library on the old one (`chk1-recjulia`). They were entered under T-248, and the oracle was run again.
- So `record` ran at experiments fe5b72dc, the others at a30517b6; between them lie only the known line, this README and logs.

## Not checked in this round

- The mutants on julia 1304891346.
- Why `op(x, r)` at a union passes (674).
- The marks of 636 and the residuals of 656 across more than two packages.
- Whether a rule that keeps `accumulate!` exists without a special case.
- Why the two tries for 639 were slower.
