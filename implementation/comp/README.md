# comp: do fully typed packages compose? (E-964 to E-966)

**The question.** Do several fully typed packages, written as an ordinary Julia author would write them, pass their own checks, work with each other's types though none
knew of the other, compile ahead to a binary with nothing left to dispatch, and keep their cached code when more packages are loaded?

The user's aim it decides: "The fundamental idea: Full typed packages that compose to ensure that we can compile ahead, that is what we need. And we need stable caches for code."
and "We get a small auditable set of assumptions that need to be separately checked for the composability to hold."

**Builds, read only:** julia 989ee30f56 (`wt/ftb-julia2`), TraitWorld a431829 (`wt/chk1-snap`, stage chk1, under review), v1.13.2 (`julia-vanilla`).

# The packages

Five packages and a program, written first in plain Julia with tests (`plain/`, the commit before this file's first version holds nothing else). Only Numerics uses another one (RingBuffers); the rest meet only in the program.

| Package | What | Lines |
|---|---|---|
| Uncertain | `Measurement{T}`, a number with an uncertainty: arithmetic, order, text | 157 |
| RingBuffers | `RingBuffer{T}`, a mutable vector of fixed capacity; `rolling(f, items, n)` | 130 |
| SortedMaps | `SortedMap{K,V}`, a dictionary with its keys in order; `groupby`, `mapvalues`, `countmap` | 174 |
| Numerics | statistics, a line fit, interpolation, quadrature, bisection, Runge-Kutta; generic in number, state and container | 203 |
| TextTables | tables with cells of any type, reports with parts of any type | 166 |
| Lab, the program's package | brings `Station` (a key of `SortedMap`, a cell of a table) and `Dual` (a number of Numerics) | 139 |

`plain/pairs.jl`: each of the ten pairs of packages at the other's types, 48 cases. `plain/prog.jl`: `main`.

# The criteria, written before the first run of a converted package

*Nothing between this line and "What was found" is changed after the first run of the check on converted code.*

**How a change is counted.** The conversion's log is `changes.tsv`, a row per place changed, with its kind:
- **D, a declaration:** it states what the code needs or gives (a bound, a result type, a field's type, a membership). Wanted.
- **R, a real fault** of the plain code: some call its signature admits raises a `MethodError`, gives a wrong value, or another type than meant.
- **A, an `@assume`,** with why.
- **F, a rewrite only to please the check** (a false refusal): the original line stands beside it as a comment.
- **S, a restriction:** something the plain package could do and the typed one cannot, given up at a rule.
- **L:** an entry left failing.
An entry is what `check_bounds` lists: a method of the package at its check signature.

**(a) The packages' own checks.**
- *Supports:* every one of the five packages and the program loads in `@enforce_fully_typed`, so every entry passes; F at most a quarter of D + R; at most 1 assumption in 10 entries, and `check_assumptions` settles at least three quarters of what it asks.
- *Against:* more than one entry in ten fails at the end in any package; or F ≥ D + R; or an idiom of ordinary code (a `for` over an iterator, a broadcast, a closure given to `map`, `sum` or `sort`, a keyword, `show`, a mutable container, an error path) has no form that passes.

**(b) Composition.**
- *Supports:* every case of `pairs.jl` that works in the plain twins works in the typed ones with an equal result, by memberships that the type's owner or the program can declare; no package's verdict changes and no entry is checked again when another package is loaded.
- *Against:* a case that works plain and cannot work typed because of what a package had to state to pass its check; or a verdict that changes by a load.

**(c) Compile ahead.**
- *Supports:* the program builds with `--trim=safe` with 0 errors and 0 calls left to dispatch, and prints what the session prints.
- *Against:* an error or a call left to dispatch in the code of an entry that passes: then the verdict promises nothing.
- Beside it, no threshold: the plain twin's build on both Julias, times and sizes.

**(d) Stable caches.**
- *Supports:* no cached instance of the packages' own code ends in any load order or by any later package, or only by a package that defines a method the package itself assumes at its own types; and the plain twins lose some. If the plain twins lose none either, the
  test says nothing for the design (undecided).
- *Against:* the typed packages lose as many instances as the plain ones, or one ends by an unrelated package's method for its own type.

**(e) Speed.**
- *Supports:* the time to the program's first result in a fresh session at most 1.5 times the plain twin's, and two hot loops at most 1.1 times.
- *Against:* either above 2 times.

**The whole:** the answer is yes if (a) to (d) support; no if any of (a) to (c) is against; else it says which part is missing.

# What was found

**The answer at this library: no, by the criteria above; (a), (b), (c) and (d) each meet one of the results named "against".**
The packages can be written fully typed, and a program of entries that pass does compile ahead with nothing left to dispatch. But a pass does not yet carry over to the program: some right calls across
two packages that pass are refused in a session, and some entries that pass do not build. The kept *code* is as stable under a later member as the plain twins'; the kept *verdict* is not.

Setting of every number: the bounds check's engine on (the preference `bounds_engine`), julia 989ee30f56, TraitWorld a431829, v1.13.2; standby nodes shared with other jobs (the load is in each log's
header); one run where no other number is given (the whole was run twice, the same verdicts, counts and refusals both times; the numbers are the second run's). "Plain": the plain twins on our julia; "vanilla": the same on v1.13.2. Logs: `logs/`.

| | Typed | Plain | Vanilla | Criterion |
|---|---|---|---|---|
| **(a)** entries that pass / not yet / refused | 247 / 9 / 0 of 256 (as written, with the mode line only: 71 of 200) | - | - | |
| packages that load in `@enforce_fully_typed` | 3 of 5 (Uncertain, RingBuffers, Numerics), not Lab | - | - | |
| most failing entries in a package | TextTables 6 of 52 | - | - | **against** (over 1 in 10) |
| F / (D + R) | 91 / 149 = 0.61 | - | - | neither |
| assumptions | 31 sites, 1 in 8 entries | - | - | misses "supports" (1 in 10) |
| `check_assumptions`, questions settled | 167 of 186 | - | - | supports |
| **(b)** pairs, called from global scope (53 cases, 51 work plain) | 51 work, equal | 51 | 51, equal | |
| pairs from an inferred caller, each alone / all in one session | **48 / 45** work | 51 | - | **against** |
| Numerics' whole check after Lab is loaded | 60 of 61 (alone 61) | - | - | **against** |
| **(c)** the program, errors of `--trim=safe` | 8 (4 places) | 14 | 356 | **against** |
| `closed.jl`, entries that pass only: errors | 0; output equal to the plain session's | 0; equal | 328 | supports |
| its build / size | 16.3 s / 6.07 MB | 10.2 s / 4.92 MB | - | |
| **(d)** own instances ended by LateMember | 0 of 410 | 0 of 292 | 0 of 293 | |
| by LateBase | **9** (3 methods compiled again) | 3 (0) | 7 (1) | **against** |
| by InlineStrings | 0 (2, Base's) | 2 (3) | 2 (3) | |
| by OffsetArrays, DataStructures, IntervalSets, FillArrays | 0 | 0 | 0 | |
| **(e)** load and first result, 5 runs, median | **15.0 s**; without the warnings' reports 0.51 s | 0.16 s | 0.17 s | **against** |
| hot loops: window / decay (best of 7) | 28.1 / **63.8** ms; decay by `compiled_for` 12.1 | 25.5 / 6.5 | 25.5 / 5.2 | **against** |
| beside them: stats / counts | 3.3 / 6.5 ms | 2.3 / 7.5 | 2.2 / 7.0 | |

## (a) The checks (E-964; `final` in `check-final.log`, `check-asis.log`, `changes.tsv`, `assumed.log`)

| Package | Pass | D | R | A | F | S | L |
|---|---|---|---|---|---|---|---|
| Uncertain | 59 of 59 | 52 | 0 | 20 | 20 | 3 | 0 |
| RingBuffers | 23 of 23 | 11 | 0 | 2 | 1 | 0 | 0 |
| SortedMaps | 31 of 33 | 9 | 3 | 4 | 10 | 0 | 2 |
| Numerics | 61 of 61 | 37 | 0 | 3 | 38 | 4 | 0 |
| TextTables | 46 of 52 | 27 | 0 | 2 | 20 | 2 | 6 |
| Lab | 27 of 28 | 10 | 0 | 0 | 2 | 0 | 1 |

The changes were counted by hand from the diff, by the person who made them; another would draw some lines between D, F and S elsewhere.

**The rewrites only for the check, by cause:** an operation the trait does not list 31; a union, a splat or a narrowing the engine does not follow 12; a second method because `/` turns an `Int` into a
float 12; a generator given to `join` 8; a container known by its trait given to Base's functions 7; an implicit `convert` 4; promotion 3; tuple destructuring 3; one method for number and vector 3; nested
broadcasts 3; an ambiguity with Base 2; varargs, a field of type `Any`, the order of inference 1 each.

**"The list is short" apart from "the check is wrong".** Most of the plain lines behind the 31 were asked at a trait of the probe's own that lists the operations (`probes/floats.jl`): `x / n`, `n * x`,
`x::Float64 * a`, `1 - t`, `err < 0`, `-a`, `iszero`, `inv`, `hypot`, `exp`, `sign`: 18 of 19 functions pass as written. The one that does not, `one(T)`, needs an operation at the type, which
`@trait` cannot state and Base's own sets can (`zero(T)` is one). `eps(T)` and `typemax(T)` are the same form, by reading. So with a longer list **F / (D + R) is 60 / 149 = 0.40**, still
over the 0.25 for "supports", and 16 of the 31 assumptions go too (`hypot`, `-`, `exp`, `log`, `sin`, `cos`, `tanh`, `log10`, `isfinite`, `sign`).

**A real fault found:** `SortedMap`'s `iterate`, `first` and `last` gave `Pair{K,typeof(v)}`, not the `eltype` `Pair{K,V}`, where `V` is a `Union`. The membership's check named it.
**A fault the check does not see:** my own first `predict(fit::LineFit{T}, x::Float64) = predict(fit, oftype(fit.slope, x))` called itself for ever at `T = Float64`; its entry passed, the package's test found it.

**The assumptions** (31 sites; `convert` in RingBuffers and SortedMaps is the only function two packages assume, `round` with keywords or a type in Uncertain and TextTables beside it).
`check_assumptions`, once the program and the pairs had run: 186 questions, 155 hold, 8 have no method, 4 break, 19 not told. By site: 5 hold at every type asked, 17 have a question it cannot tell (a
variable that any type may take, an `IO`), 9 fail at some member. Those 9 are right and useful: `Measurement{Dual}` has no `exp`, `hypot` or `isfinite`, and no check of a package says so.

## (b) Composition (E-965; `pairs-*.txt`, `callers.log`, `order-run.log`, `order.log`, `recheck.log`, `member-ends.log`)

- **From global scope** each of the 51 cases that work in plain Julia works typed, with an equal result. The other two (`UT bar`, `RN state`) raise in both, with other messages.
- **From an inferred caller** 3 raise each alone in its session (`rolling(weightedmean, …)`, `linefit` twice), 6 in one session of all (`linefit` twice, `Interpolant`, `bisect`, `integrate` twice): `NotFullyTypedError` or
  `ImplementError` (finding 661). Smallest: `f(xs, ms) = linefit(xs, ms)`. The plain packages' tests and `pairs.jl` did not show it, since their calls are dynamic.
- **Kept verdicts:** a new member of `FloatLike` (Uncertain, Lab, LateMember) ends 16 of Numerics' 61. All 16 by one question, the lookup of `Core.implements` over all members of `FloatLike`. **Only the verdict ends:** 0 of the package's
  50 compiled instances do. (Two entries more, `rollingmean`'s, are never kept: they are read again in every session that checks a module.) Reading them again takes 15 s. LateBase's method of `floor` ends one verdict of Uncertain; it passes again.
- **A verdict that changes by a load:** `quantile` is "not yet" once Lab or LateMember is loaded, by a whole check in a fresh session too, not only by the entries read again (finding 664).

## (c) Compile ahead (E-965; `trim-prog.log`, `trim-closed.log`, `ahead.log`, `pass-not-build.log`, `pass-not-build-trim.log`)

- **The program** stops with 8 errors at 4 places, each listed twice: `get!(f, m, k)` calls the function in its box; `section!(f, …)` does so too, shows a value of type `Any`, and prints a caught exception. `get!` and
  `section!` are entries that pass. (With `section!` at `Callable{Tuple{},Any}` alone the call resolves, to every function of no argument the program boxes, and `show` at their results gives 26 errors: `trim-prog-callable-only-errors.txt`.)
- **`closed.jl`** uses each package at another's types through entries that pass: 0 errors, nothing left to dispatch, and the binary prints what the plain session prints. In a session of the typed packages the same file raises (finding 661).
- **The plain twin of `closed.jl` builds on our julia too**, smaller and faster: at concrete types the declarations add nothing to a build that works. On v1.13.2 neither program builds.
- **What a pass promises about a build:** `builds_ahead` says "builds" of 94 of the 246 entries that pass once Lab is loaded (`quantile` does not then), "does not" of 4, and "rests on what only a program's build answers" of 148.
- **The smallest programs (finding 662):** `f(f::All{Function,Callable{Tuple{},V}}, v::Vector{V}) where {V} = push!(v, f())`, not inlined: passes, does not build, and raises in a session in `@enforce_fully_typed`. The check lists
  nothing about the call `f()` (its residuals are `push!`'s), and `builds_ahead` says "rests on". With `Callable{Tuple{},V}` alone it builds. `sprint(showerror, e)` of a caught `e` passes and does neither; there `builds_ahead` says "does not build".

## (d) Stable caches (E-965; `late.log`, `dead.log`)

- 11 orders and late packages in each arm. The order of loading the five packages changes nothing: 0 instances that hold are lost. (20 of the typed packages' 427 instances never held: stale copies in the image, each without code and beside one that holds.)
- **LateBase's one method `convert(::Type{String}, ::Money)`** ends all 9 of ours, and plain's 3 and vanilla's 7. Ours are `iterate` and `show` of `SortedMap{…,String}` and what calls them: `Pair{K,V}(k, v)`, written for the real fault above, reaches `convert(String, ::Any)`
  inside Base's constructor. The check passes it as Base's own affair.
- **InlineStrings** ends 2 of the plain twins' (a report's parts of type `Any` are printed) and none of ours (they are `String`s).
- A later member with its methods (LateMember) ends nothing in any arm.
- So over all orders the typed packages lose no fewer instances than the plain ones. These packages are small and the plain ones lose little: the test is weak evidence on this axis either way.

## (e) Speed (E-966; `ttfx.log`, `loops.log`)

- **15 s to the first result** are the reports behind 10 warnings of code left to run time (`_ft_error`, a closed check for each: `first-profile.jl`). Without them (`QUIET=1`) the first run takes 0.13 s against 0.12, and the rest of the 0.51 s is loading TraitWorld (0.38 s against 0.04).
- **`decay`** hands a function to `integrate`: boxed, 9.8 times plain. With `compiled_for`, the opt-in, 1.9 times. `window` takes 1.10 times, `counts` 0.88; `stats` 1.48, with copies my `vector(items)` makes.

## Findings

| ID | What |
|---|---|
| 660 | A right member is refused (`ImplementError`) where its check at its first use runs while Julia infers a call that hands a function over, inside a `@trait_module`: `iterate` reads as `Any`. One line in Lab that calls `iterate` first avoids it. The same pattern as 661. |
| 661 | `f(xs, ms) = linefit(xs, ms)` raises in a session though both packages pass; right from global scope or after `return_types`. What was inferred first decides, and the answer stays for the session. Mechanism not found here. |
| 662 | A pass that does not build, with nothing listed: a call of a function known by `All{Function,Callable{A,S}}`. `Base.get!(f::Function, …)` needs that form, for with `Callable` alone it is ambiguous. |
| 663 | A new member of a trait ends every kept verdict that asked for the members of the trait; the code stays. |
| 664 | `quantile`'s verdict changes when a later package adds a concrete member (Dual, Fixed); not when it adds the pattern `Measurement{T}`. Cause not found. |
| 665 | The warnings of `@warn_not_fully_typed` cost 15 s in a program's first run. |
| 666 | `FloatLike` leaves out what ordinary numeric code uses: 31 rewrites and 16 assumptions here. `@trait` cannot state an operation at the type (`one(T)`). |
| 667 | Three idioms have no form that passes: a struct at the result type of a function handed in (`mapvalues`, `groupby`; 9 forms tried), varargs of any types stored by position (`addrow!`), a method for vectors of `NamedTuple`s of open names. |
| 668 | A function handed over is boxed by default: 9.8 times slower in the Runge-Kutta loop, 1.9 with the opt-in. |
| 669 | A method at `Float64` or `Int` beside one at `T <: FloatLike` is a trap: the package's own calls at `T` become a union, and a forwarding method that calls itself at `T = Float64` passes the check. |

Smaller, in the probes: `String`, `Char`, `Bool` and `Symbol` are not `Comparable`, and the hint to declare it is refused by the ownership rule (`key`); a `for` over a trait-typed container passes where `collect`, a
comprehension or `sum(f, xs)` does not (`sums`); `sort(v)` at an open `T` passes without `isless` (`hole`; finding 656 has it).

# The same test on julia 1304891346 (stage `ord` merged), 2026-12-24

The library, the packages and the criteria are those above (a431829); only Julia changed. Logs: `logs-ord/`. One run, but for the first result (5).

| | above | julia 1304891346 | Plain | Vanilla | Criterion |
|---|---|---|---|---|---|
| pairs from an inferred caller that work, each alone / all in one session, of 51 | 48 / 45 | **51 / 51** | 51 | - | supports |
| one call in ten orders: right | 5 | **10** | - | - | supports |
| own instances ended by LateBase | 9 of 410 | **0 of 413** | 3 of 292 | 7 of 293 | supports |
| by InlineStrings; by the five others | 0; 0 | 0; 0 | 2; 0 | 2; 0 | supports |
| load and first result; without the warnings' reports | 15.0; 0.51 s | 14.3; **0.45 s** | 0.16 | 0.17 | **against** |
| Numerics' whole check after Lab is loaded | 60 of 61 | 60 of 61 (664) | - | - | **against** |
| the program, errors of `--trim=safe` | 8 | 8 (662) | 14 | 356 | **against** |
| TextTables' entries that fail | 6 of 52 | 6 of 52 | - | - | **against** (over 1 in 10) |
| `closed.jl` | 0 errors, equal | 0 errors, equal | 0 | 328 | supports |
| loops: window / decay / by `compiled_for` | 28.1 / 63.8 / 12.1 ms | 28.1 / 60.7 / 12.1 | 25.7 / 6.5 | 25.5 / 5.2 | **against** |

**The answer is still no by the criteria, for (a), (b) and (c); (d) now supports.** Why LateBase's method of `convert` ends none of the package's code now was not looked at: the calls that depended on it were inferred in the order that 661 describes.

**On the library of 71dd6f4** Numerics does not load (finding 700, `logs-71dd6f4/`), so the rest was not run there.

## What was not checked

- One set of five packages, written and converted by the same hand; no package of the ecosystem converted.
- The mechanism of 661 and the cause of 664.
- Whether the 9 restrictions (S) would hurt users; the plain tests lose 7 lines to them (`typed/*/test`).
- Edits, a second program, threads; the trimmed build of vanilla by its own driver beyond the two programs.
- Without the engine (the preference off) the older check refuses the three enforced packages; not measured further.

# Running it again

`tools-local/onnode.sh -c 24 -m 120G -t 1:30:00 -- env LIB=<library tree> LOGS=<directory> bash implementation/comp/run.sh` (about 15 minutes; `JT=` another julia). Packages and images: `wt/comp-work`, `wt/comp-depot`, named by the library's directory,
so an edited tree is found by Julia's own staleness check. The hand counts in `changes.tsv` belong to these sources.
