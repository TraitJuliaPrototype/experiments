# chk2: does a pass mean that the code runs and builds, and does it stay a pass? (E-968)

**Builds.** julia 62d9fc68ef (`next` after stage `ops`, `wt/ops-julia2`), read only; no change to Julia. TraitWorld: branch `chk2` (`wt/chk2-tw`) 68f0c7b, off `unified` 71dd6f4, with stage `ops` (5e32228) merged.
"Before" is 5e32228 (`wt/ops-tw`): the engine of 71dd6f4 with ops' number traits. The bounds check's engine is on, unless said.

**The rules this stage adds.** All are in the check (`src/bounds.jl`) but the sixth.
1. **Every part of a call's type is settled** (674): each split of its unions is stated by a contract, or a method takes it at every type it stands for. A part that neither settles is a fault.
2. **Code given to a checked package's parameter that is stated as `Callable{A, S}` is read there:** at `A`, against `S`, in the caller's terms (700). Where a parameter states nothing, given code stays "not yet".
3. **An operation at another package's member type has the contract's result, met with Julia's own** (662, 710): `iterate(r)` at `r::RingBuffer{T}`. The contract says nothing of the state; the method's `Int` is Julia's. Only the memberships of the type's own package and of Julia count.
4. **No verdict asks which members a trait has** (663, 664). A method of another package, at a type of that package which the call does not name, is that package's matter.
5. **No verdict rests on the order of Julia's inference** (703): a raise on purpose in Julia's code is known by the exceptions of the code read, not by what Julia had inferred before.
6. **A session warns once and runs** at an entry whose package's check passed, called at declared types, where the compiler still leaves a call. A method's own mode and an undeclared type raise; a build refuses in any case.

Rules 4 and 6 are the user's, applied. Rules 1, 2, 3 and 5 say what a pass already claimed. **For a review, the open point is finding 704 below:** rule 4 leaves one kind of later method to nobody.

# What decides, written before the first change

*Nothing between this line and "What was built" is changed after the first run on a changed library.*

- **No wrong acceptance added** against 71dd6f4: on the corpus with the engine on, on every twin of `../chk1-review` and `../chk1`, on the twins of this stage (`parts.jl`, …), on the attacks of ne9 and ne10 and the random programs.
- **Every right program that passes at 71dd6f4 still passes,** or the reason stands here in one line each.
- **Kept verdicts ended by a later member of a fully typed package: 0** (`../comp/check-order.sh`, `member-ends.jl`).
- **`quantile` keeps its pass** in every load order (`../comp/recheck.jl`).
- **ODECore's check, warm, no more than 10 % slower** than 71dd6f4 beside it on the same node.
- What would show a repair wrong as a rule: it refuses the narrowed form (`r === nothing ? … : …`, `isa`) of a program it is meant to refuse; or it needs a list of functions.

# What was built

| Finding | What was wrong | Cause (shown by a control or by the repair) | Repair |
|---|---|---|---|
| **674** | `op(x, r)` with `op(x::Tr, n::Int)` and `r::Union{Int, String}` passed | A call was accepted when the contract stated some split of it, or some method took it | `settles!`: each split by itself. The narrowed forms pass |
| **700** | `@assume rolling(mean, items, n)::Vector{T}` refused; Numerics did not load | A function given to another package's function was "not yet" unless every use of it was read | `stated_code`, `given_calls`: rule 2, with and without an assumption |
| **701** | `(v.a; 1)` at `v::Vector{T}` passed | A field no type under the bound has was typed as a raise, and a raise on purpose is no fault | It is a fault |
| **662** | `f()` at `f::All{Function, Callable{…}}` passed and did not build | The library's call through the box splats its arguments, and Julia's inference reads no `Callable` in an intersection (`callable_set_type`, `Compiler/src/abstractinterpretation.jl`) | `callable.jl` writes the arguments one by one, up to 8. **The cleaner repair is in Julia:** `callable_set_type` finds the `Callable` in an `All{…}` |
| **663** | A later number ended 16 kept verdicts of Numerics | A lookup of `implements` at an open type was kept with its whole answer: the list of members | Only none, some or all of the types is kept. A test of a stand-in against itself is no question |
| **664** | `quantile` lost its pass after Lab | Julia's code of `sort!` at the bound lists `isnan(::Lab.Dual)`, found by enumerating the members; the check asked for Lab's verdict there | Rule 4 (`a_members`) |
| **680** | A module that owns a number was refused at its own `zero(Dual)` | The type was asked as code given to the function | `declared_at`: a method declared at this very type was read at it. ops' ten programs: 2 pass, 8 refused, as they must |
| **702** (new) | `convert(Float64, x) * "a"` passed, at `x::X`, `X <: ConvertsTo{Float64}` | The box of such a trait forwards nothing: the call was typed as a raise, and nothing after it was read | The contract's result at the members, else a refusal (`at_members`) |
| **703** (new) | Numerics 58 of 61 when its kept answers were asked first | Julia types `mapreduce_empty_iter` `Any` or a raise by what it inferred before | Rule 5 (`why_raised`) |

Also: a lookup at `Iterable{Int}` for a `Vector{T}` of another element no longer counts as a method that may take it (`may_belong`).

# Results

## The criteria

| Criterion | Result |
|---|---|
| No wrong acceptance added | **Met on every twin, the corpus and the probes; not met at one place, finding 704.** Where another package later adds a wrong `iterate(::Vector{My})`, `any(f, v)` in a checked package keeps its pass and raises. That follows from rule 4; gate n252's expectation was changed for it |
| Every right program still passes | **Met, after a repair the review asked for (710).** The stage's first form took the contract's result alone, lost the state's type and refused `any(x -> x === x, b)` at another package's `Ring{T}`. `calls.jl` (`m:`) and gate n260 hold the case now. One fixture of the standing test, `VOpT`, was wrong and passed by 674: an operation at a type that is no member. It now asks first (`h isa Base.Equatable`). Against 5e32228 one right row is refused again, N13, which passed there only by 674 (Known limits) |
| Kept verdicts ended by a fully typed later package | **0** (before: 16 of Numerics, by each of Uncertain, Lab and LateMember) |
| `quantile` | **passes** alone and after Uncertain, Lab and LateMember |
| ODECore, warm (three pairs in turn, one node) | 4.79, 4.90, 4.89 s against 4.79, 4.71, 4.72 s: **2.5 % slower** |

ODECore's first check: 16.6, 16.4, 16.6 s against 15.8, 15.6, 15.5 s.

## The twins

| Twins | Before: accepted and raises / right, refused / passes, yet raises in a session | Now |
|---|---|---|
| `parts.jl` (674, 701, 702), 634 | **89** / 4 / 5 | **0 / 0 / 0** |
| `given.jl` (700), 68 | **3** / 20 / 0 | **0 / 0 / 0** |
| `calls.jl` (662), 22 | 0 / 0 / 10 | **0 / 0 / 0** |
| `calls.jl`, `m:` (710), 40 | 0 / 7 / 0 | 0 / **1** / 0 (`any/mixed`, a call at concrete types) |
| chk1's and its review's eight files, 1,186 | as chk1's last round | the same row by row, but `T:argunion`: accepted and raised, now refused |

- The last line's files still hold wrong acceptances that chk1 lists by cause (`../chk1/README.md`). None is this stage's.
- **The attacks of ne9 and ne10** (`probes.sh`): the same verdicts as chk1's last round, everywhere. Two programs that were accepted wrongly before (`sort`, `s-own-arity`) are now counted "accepted and raises": before, the session's own error stopped them; now, by rule 6, the session warns, runs, and Julia's `MethodError` comes.
- **The random programs:** the same 5 wrong acceptances as at chk1 (`foldl(Int64, "12")`, `repr` twice, `split("12", +)`, `strip(nothing, "a")`).
- One twin's expectation was mine and wrong (`conv/result`: a declared result is converted, as anywhere in Julia). Corrected after the run; its row in the log says "passes, no raise".

## The corpus, the gates, the oracles

**The corpus** (437 rows, 24 of them this stage's, CD1 to CD24):

| | Before | Now |
|---|---|---|
| engine on | 413 pass, 19 expected failures; CD18, CD19, CD24, P1 and YK fail | **422 pass, 13 expected failures;** P1 and YK fail |
| engine off (the present check) | - | 332 pass, 105 expected failures, 11 of them CD rows (T-247) |

Row by row, engine on: ten CD rows go from wrong to right, and N13 from right to its expected failure (Known limits).

**The oracles** (julia 62d9fc68ef, TraitWorld c3fc087, experiments 8bdaa3f5; `../oracle-runs/chk2/`): **no unexpected line.** Gates 252 of 254: n75 and n130 fail, as at `ops2`. The demonstrators' builds: 0 errors, equal output.
- **A line was added to `known.txt` after a first run of `record` showed it** (class 308, Julia's `print(::IOContext{IOBuffer}, ::Type)`). It is not the library's: with these rows it comes in 2 of 2 runs with this library, and in 2 of 3 with 5e32228 (`logs/record-ctl/`). The run above is a new one, with the line known.
- **Gates n260** (187 programs) **and n261** pass here and fail on 5e32228 (n260: 40 of 187).
- **The standing test** (`table.sh`): PASS, 419 of 432.
- **The ports,** as on 5e32228: containers 21 of 24, heaps 7 of 9, TOML 23 of 24, stats 45 of 51.
- **`builds_ahead` against real builds** (`cores_ahead`): no entry says "builds" and does not.
- **The mutants:** 7 of 8 are caught by a corpus row (`logs/mutants-final.log`); the eighth is under Known limits.


## comp's whole test (`../comp/run.sh`)

One run on the merged heads. "comp" is `../comp`'s packages as they stand, "e2e" stage `ops`' copy with the original lines (`../ops/e2e`). Before: `../comp/README.md` on julia 1304891346 with a431829, without `ops`; for e2e, `../ops`' own table with 5e32228. Logs: `logs/comp/`, `logs/e2e/`.

**Entries that pass, and assumptions:**

| | comp before | comp now | e2e before | e2e now | Assumptions comp / e2e |
|---|---|---|---|---|---|
| Uncertain | 59 of 59 | 63 of 63 | 63 of 63 | 63 of 63 | 20 / 6 |
| RingBuffers | 23 of 23 | 23 of 23 | 23 of 23 | 23 of 23 | 2 / 2 |
| SortedMaps | 31 of 33 | 31 of 33 | 31 of 33 | 31 of 33 | 4 / 4 |
| Numerics | 61 of 61 | 61 of 61 | 60 of 61 | **61 of 61** | 3 / 1 |
| TextTables | 46 of 52 | 46 of 52 | 46 of 52 | 46 of 52 | 2 / 2 |
| Lab | 27 of 28 | 35 of 36 | 34 of 36 | 35 of 36 | 0 / 0 |

(a431829 is the library before chk1. On 71dd6f4 and 5e32228 Numerics does not load as a strict module, finding 700, so there comp could not run; the e2e "before" is of copies that only warn. It loads now.)

**The rest:**

| | Before | comp now | e2e now | Plain | Vanilla |
|---|---|---|---|---|---|
| tests, of 94 | 94 | 94 | 94 | 94 | 94 |
| pairs of packages that work, each alone / in one session, of 51 | 51 / 51 | 51 / 51 | 51 / 51 | 51 | - |
| one call in ten orders: right | 10 | 10 | 10 | - | - |
| Numerics' whole check after Uncertain / Lab / LateMember | 61 / 60 / 60 of 61 | **61 / 61 / 61** | 61 / 61 / 61 | - | - |
| its kept verdicts ended by each | 16 | **0** | 0 | - | - |
| the smallest programs of 662 that build, of `pnb1` to `5`, `7` to `9` | all but `pnb7` (2 errors) | **all, 0 errors** | all, 0 errors | - | - |
| `pnb6` (`sprint(showerror, e)`) | does not | does not | does not | - | - |
| `closed.jl`, trimmed: errors | 0 | 0 | 0 | 0 | 328 |
| the program, errors of `--trim=safe` | 8 | **26** | 26 | 14 | 356 |
| load and first result; without the warnings' reports | 14.3; 0.45 s | **17.0**; 0.46 s | 17.6 (17.4 to 22.5; the oracles ran beside it); 0.46 s | 0.16 | 0.17 |
| loops: window / decay / by `compiled_for` (ms) | 28.1 / 60.7 / 12.1 | 28.0 / 60.2 / 12.1 | 28.1 / 61.1 / 12.2 | 25.4 / 6.5 | 25.5 / 5.4 |

**Whose the differences are:**
- **chk2's:** Numerics loads as a strict module and its 61st entry passes (700); the verdicts that stay (663, 664); the programs of 662; the 26 errors and the 17.0 s. For the last two a control shows it: this stage's library before `ops` was merged (cf39682), on julia 1304891346, also gives 26 and 17.0 s.
- **ops':** the four entries more of Uncertain and the eight more of Lab (this stage's library without `ops` gave 59 and 28); the 16 assumptions fewer in the e2e column.
- **Not told apart:** Lab's 35th entry in the e2e column.
- **The errors rose from 8 to 26, and that is the cost of a repair.** The build prints each error twice: 13 now, 4 before.
  - The two calls of 662 are gone.
  - The build now knows that `f()` returns a `Vector{Reading}`, and goes on into Julia's printing of a vector of structs. A control that only prints such a vector gives 22 errors in the typed and in the plain arm (`showrows.jl`; vanilla 48).
  - The rest is `sprint(showerror, e)`.
- **The 2.7 s** are in the warnings' reports: without them the time is the same, and the compile times recorded are equal (6.9 and 7.2 s). That the reports walk the same deeper code is likely, and no control shows it.

**The answer of comp stays no** for (a) TextTables' entries, (b) the load with the warnings' reports, (c) the program, and the `decay` loop.


# What a user sees

- **A refusal names the part:** ``g: no method for a part of the call's type, Tuple{typeof(op), Dynamic{Tr}, String}: Tuple{typeof(op), Dynamic{Tr}, Union{Int64, String}}``. Narrowing the value (`r isa Int`, `=== nothing`) settles it.
- **A module that owns a number** can write `zero(D)` and call it.
- **Handing a function to a checked package's `Callable{A, S}`** passes, or names the call at `A` that fails.
- **A pass stays** when other fully typed packages are loaded.
- **A session does not stop** where the check passed and the compiler leaves a call. It says once: ``` `f(…)` is an entry that the check of P passed, at types it is declared for, and the compiler leaves a call in it to run time. The call runs; a build refuses it. This is a fault of the check, not of the call (please report it) ```, or names the packages, whose types it runs at, that have no check that passed. `warns.jl`: 5 cases of 5.

# Finding 704 (new, open): a later method of Julia's function at Julia's container

`Base.iterate(v::Vector{My})`, by the package that owns `My`, and a checked package's `walk(v::Vector{K})` that calls `iterate(v)` (`methods-at-own.jl`, `logs/methods-at-own.log`).

- **It is no member, but a method.** Nothing states what such a method must give: Julia's `iterate` at `Vector{K}` has no declaration that a later method is held to.
- **Where the check still asks which methods there are now:** the module's own call of an undeclared function of Julia's at an open type. It is needed there: the call's result is Julia's over all methods under the bound.
  - Loaded later, a fully typed package that adds one is refused itself, **right or wrong** ("L1 answers for it, not W1").
  - Loaded before, the calling package is refused, right or wrong. So this one verdict still depends on the load order.
- **In Julia's code the check asks less, not nothing** (rule 4; the review's 712). A later method is no longer an obligation of the caller, nor read: `any(f, v)` stays a pass. Before, the pass ended when the method came later and stood when it came first.
  - The lookup under the bound and Julia's result at it still see the method. So a **right** `Base.sort!(::Vector{My})` refuses whichever package loads second, under a checked `sort(v)::Vector{T}`; the same for `copy`, `sum`, `maximum`, `similar`. That is as before the stage, and against the user's rule.
  - The part of a member's result that is Julia's (rule 3) rests on the methods there are in the same way.
  - So the refusal of a wrong `iterate(::Vector{My})::String` is lost where the other package reaches it only through Julia's code, and `any` raises there. Before, a right one was refused as well.
  - Gate n252 showed this with a plain package. Its expectation is changed: of the two entries that iterate, only the one that calls `iterate` itself is refused.
- **It is wider than this case (the review's 711):** a later method at a member of a family (`Vector{My}`, `Ring{My}`) is held to no contract, also where the caller's own `for x in v::Iterable{T}` rests on it.
- **Proposal:** a package's method for a function of Julia's, at a type that is already a member of an operation's trait (`Vector{My}` is an `Iterable{My}`), is held to the contract where it is defined, as a member's methods are at `@implement`. For undeclared functions, to what Julia's own methods give there: the review counted that and advises against it. The next stage builds the first half.

# Known limits

- **What still passes and does not build,** and is listed by `builds_ahead`: `sprint(showerror, e)` at an error of any type (`pnb6`); Julia's `show` at `Any`.
- **More than 8 arguments** of a function known by `All{Function, Callable}` still splat.
- **Raises on purpose in Julia's code are no fault:** `v[nothing]`, `Int(1.5)`. The twins call these "passes, no raise".
- **Three entries of Numerics are held in no session** (`quantile`, `rollingmean`, and one that varies): they rest on what no kept question names, so each session that needs them checks them again, 16 s for the three (`comp/run.out`, `ROW`). They pass each time.
- **A plain package may still end a verdict:** LateBase ends 7 kept verdicts of Numerics (3 before) and 1 of RingBuffers; checked again, all pass. Why 4 more was not looked at.
- **The session's warning needs the engine.** With the present check the raise stays: only the engine's verdict is a claim about each instance.
- **`builds_ahead(Numerics)` takes 260 s,** the same at a431829. `quantile` alone asks 1,192 builds, one for each call that Julia's `sort` makes.
- **Mutant `declared-at-any` is caught by no row.** It accepts one right program more (`given.jl`, `C:two-one`), and I found no wrong one: a checked function cannot call what it states nothing of, and a plain one is an obligation of its own.
- **N13** passes on ops' heads only by the hole of 674: its twin `g(x::Bounded, a::Dynamic{All{IntegerLike, Bounded}}) = typemax(x) - a` passes there and raises. It is the expected failure (T-200) again.

**Not done:** the false refusals that ordinary code meets most (`accumulate!`, `map` with an answer of several types, `any(isequal(k), v) ? a : b`, dispatch on two variables) and 639. Items 1 to 5 were not small.

**Not checked:** packages of the ecosystem; threads; two packages precompiled apart whose methods meet as in 704 (tried in one session, in both orders); the warning in a trimmed build (a build refuses such an entry).

# After the review (`writeup/reviews/2026-12-24-chk2.md`)

- **710 is repaired** (68f0c7b, `both_results`): a member's result is the contract's met with Julia's. Where the meet loses what the two share at the bound, or is empty, the contract's stands.
- **Run again on it** (label `s3`): the corpus with the engine on, 422 of 437, row by row as before; the ports and every twin file, row by row as before; comp's packages, the same counts; the library's own tests, 27 of 28 (309, known; `../oracle-runs/chk2-710/`); gates n260 (196 programs), n261, n252, n170 pass. The full oracles were not run again: they are of c3fc087.
- **711, 712, 716** and `sum-addsum` are stage `chk3`. 713, 714, 715, 717 and 718 are not taken up here.

# The files

| File | What it is |
|---|---|
| `parts.jl`, `given.jl`, `calls.jl` | the twins; `twins.sh <label> <file…>`, `LIBS=` the libraries |
| `later.jl`, `later.sh` | a later module of six numbers and two collections: kept verdicts ended, verdicts before and after, for comp's packages |
| `methods-at-own.jl` | finding 704, both orders |
| `warns.jl` | the session's warning |
| `showrows.jl` | the control program that only prints a vector of structs |
| `bad680.jl`, `ops680.sh` | ops' ten programs and its four modules that own a number |
| `mkrows.py`, `rowdevs.json` | the corpus rows CD1 to CD24 |
| `mutants.py`, `mutants.sh` | the repairs broken on purpose |
| `pkgs/VStable` | the package of gate n261 |
| `stage.sh`, `table.sh`, `probes.sh`, `ports.sh`, `portsr.sh`, `ahead.sh`, `one.sh`, `gates.sh` | the earlier stages' scripts on this stage's trees |
| `../gates/n260_every_part_settled.jl`, `../gates/n261_stable_verdict.jl` | the gates. Both fail on 5e32228 (`logs/gates-n26*-ops-tw.log`) |

Labels in `logs/`: `s2` this library before 710, `s3` after it, `m2` 5e32228 on `m:`, `mb` 5e32228, `base` and `b` 71dd6f4 on julia 1304891346. The twins, the cores, the probes, comp's first column and the later module ran on 759708c.
After it only the session's hook was rewritten (c3fc087, `src/fullytyped.jl`), with the same behaviour; the oracles, the gates, the corpus and the e2e column ran on c3fc087.
