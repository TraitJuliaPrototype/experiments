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
- **636** a declared function of a package whose own check failed is accepted at open values by its declaration (`np-t2`). Family of 640.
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
