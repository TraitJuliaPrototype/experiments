# arch: two tests of the check at the bound against its alternative (E-935 to E-938)

The report they serve: `writeup/reviews/2026-12-23-check-against-its-alternative.md` (design repository, branch `arch`).

- **The choice under test.** The bounds check's engine reads each public entry once at a stand-in and promises for every member. **The alternative:** declared
  signatures, and each entry built (the closed check, "0 dynamic calls") at each member where the membership is declared.
- **Builds, read only:** julia 21a661647d (`wt/t527-julia`), TraitWorld 014af5b (`wt/t527-tw`).

# The criteria, committed before the first run

*Nothing between this line and "The results" is changed after the first run. A rule added later is a new hypothesis, and is labelled so.*

## Test A: `Statistics`, written without knowledge of the engine (E-935, E-937, E-938)

- **The unit:** a public method: a method of an exported function as written in the source (47: `mean` 6, `mean!` 1, `var` 3, `varm` 5, `std` 2, `stdm` 2,
  `cov` 4, `cor` 4, `middle` 6, `median!` 2, `median` 4, `quantile!` 5, `quantile` 3). Its keyword method and its default arguments belong to it. It passes where every
  reading of it passes.
- **Setting:** the source included in a session as a module in `@warn_not_fully_typed @trait_module`. Changed: only what that needs, listed.
- **Classes,** each non-passing method by reading, by the largest thing it still needs, in the order (a) < (b) < (c) < (d); all it needs is listed:
  - **(a)** a declaration of Base's (or LinearAlgebra's) is missing. A trait of Base's that the author would name and that does not exist is (a) too.
  - **(b)** a signature: an argument's bound or a result. A bound is (b) if every type that `Statistics`' own documentation and tests call the method with is a member, or can be
    made one by `@implement` with no change of its behaviour. A bound that shuts one of them out is **(d)**.
  - **(c)** a fallback line: a method that throws, for the types a helper does not take.
  - **(d)** a change of the API or of the code's shape: which, and whether a Julia author would accept it.
  - **(e)** a false refusal: the code as written holds for every type at the bound, by a rule the engine has, and it says no. **(f)** a real error of `Statistics`.
  - A construct the engine calls "not yet" is classed by what an author would have to do today: write it otherwise is (d); a declaration missing is (a).
- **Then** a copy with only the signatures of (b) written (E-937): how many pass. Each message is judged in a word: *leads* (it names the line and the bound or result to
  write), *names* (the right line, not what to write), *misleads* (another line or another cause).
- **Against the design (either):**
  - A1: with (a) set aside, more than a quarter of the 47 (12 or more) are (d);
  - A2: fewer than half (23 or fewer) pass with signatures alone. Two counts: *strict*, those that pass; *surface set aside*, those that pass or are held by (a) alone.
    The strict count below half with the other above it says that the surface is what is missing, not that the rule is wrong.
- **Saturation (E-938):** the distinct functions of Base that the faults of the 47 name as undeclared at an open value, and how many of them are among those that the
  faults of `TableCore` and `ODECore` name (the engine's own runs, `../ne10/logs/cores-c5.log` or a run on this build). No threshold; "about as many new ones as the first
  package" is test 3 of the review of 2026-12-23.

## Test B: who catches an error (E-936)

- **The rows.**
  - The must-refuse corpus: the 246 rows whose expectation is not `:pass`, each classed by reading before any run in `classes.txt`: 72 *real*, 83 *dup* (a real mistake, the same as another
    row's, changed only in how it reaches the engine), 91 *contrived*. The 72 are sampled to 60 with a fixed seed (`sample.py`, `sample.txt`).
  - Open issue 273's five patterns and four further ways of the review of 2026-12-09 (C1 to C9, `rows.jl`), written here.
  - Twelve composing failures of a kind Julia's ecosystem has had (O1 to O12, `rows.jl`), written here before any run.
- **Every row has a repaired twin** (`rows.jl`): the lines at which a repair can be made, and one repair. A catcher that refuses the repaired row as well has told nobody anything.
- **The catchers:**
  1. **engine:** `check_bounds` at the end of each checked module.
  2. **alternative:** each entry of each checked module through `fully_typed` (the closed check) and its declared result, at
     - *strict:* its own signature where that is concrete; each member, declared where the check runs, of a trait; each declared concrete subtype of a package's own abstract type; the box;
     - *battery,* only at a variable or argument with no trait: `Int`, `Float64`, `String`, `Symbol`, `Nothing`, `Vector{Float64}`, `Tuple{Int,Int}`, `typeof(abs)`, `typeof(string)`,
       in a container also `Union{Missing,Float64}`, the module's own exported concrete structs; a count at 0 to 3; two variables at the same type and at `(Int, Float64)`, `(String, Int)`.
       No declaration asks for these. It is what a careful author might try, an upper bound.
     - A member declared in another package is built where one of the two packages depends on the other; else nobody builds it before the program.
     - Methods Julia calls on its own (`__init__`, `@ccallable`) are entries of both.
  3. **program:** `fully_typed(main, (Vector{String},))`, in a session. Each program reaches the error by construction.
  - What a declaration refuses by itself (`@implement`, `check_declared`) counts for 1 and 2 alike.
- **Caught:** refused as written, and the repaired twin is not refused by the same catcher (for 2: not at the same instance). For the engine: at least one fault that is not "not yet", or a "not yet" that the
  twin does not have. *Either way:* both refused; a *sensitivity* count adds those either-way rows where the row has a fault at a repair line that the twin has not.
- **Who receives it:** the author of the module whose check speaks; the program's author for 3. **At a line its author can act on:** the receiver owns a repair line, and the report names a repair line.
- **Thresholds,** over the rows (corpus, C and O together; also each apart), rows where no catcher and no run fails excluded and listed:
  - **For the engine (either):** F1, it alone catches a third or more. F2, it "names a clearly better line" in a third or more: it reaches the owner at a repair line, and neither 2 (strict) nor 3 does.
  - **Against:** 2 (strict) and 3 together catch nine in ten or more, and at a line their author can act on in nine in ten of those.
  - Neither: not decided. F1 and F2 are read with "alone" against 2 (strict) and 3; the battery's effect is given beside it.
- **The choice of rows favours the engine:** the corpus was written to test it, mostly at unbounded variables, where the alternative has no member to build. It favours the program's build too: each program reaches
  its error. The O rows use traits with declared members where the case allows.

# The results

*(All on julia 21a661647d, TraitWorld 014af5b, compute nodes, 2026-12-23; every count is one run of a deterministic check, no timing is claimed. "Added later" marks what was not in the criteria: a new
hypothesis, to be read as one.)*

## Test A (E-935, E-937, E-938)

| | result | log |
|---|---|---|
| Changed so that it loads as a checked package | one line: `using TraitWorld; @warn_not_fully_typed @trait_module` (`stat/original.jl` against `stat/asis.jl`) | |
| As it is (E-935): pass in every reading | **1 of 47** (`middle(x::AbstractFloat)`); of 125 readings 1 passes, 1 is refused, 123 are "not yet" | `logs/stat-asis.log`, `logs/faults-asis.log` |
| Classes, by reading (`statclasses.txt`) | **(d) 27**, (b) with (a) 15, (f) 3, (e) 1, pass 1; (c) none | |
| of the 27 (d) | 19 for the elements, 8 for the code's shape (a broadcast 7, a method that calls a `Number` 1) | |
| With the signatures of (b) (E-937, 15 changed) | **1 of 47** | `logs/stat-sigs.log` |
| *Surface set aside:* pass, or held by (a) alone | 13 of 47 (the 15 less `var`, `varm`, `std` of an iterable, which (e) holds too) | reading |
| Messages: the first of each of the 46 | *leads* 0, *names* 35, *misleads* 11 | reading of `logs/stat-asis.log` |
| Functions of Base undeclared (E-938) | 41, of which 35 are new; `TableCore` had 5, `ODECore` 13 new ones after it | `logs/saturation.log` |

- **A1: against** (27, the threshold is 12). **A2: against** (1 strictly, 13 with the surface set aside; the threshold is 23).
- **The elements.** The tests call these methods at `[1, missing]`, `Any[1, 2]`, `Number[1, 1.5, 2+3im]` and a generator. With a trait of the author's own (`+`, `/` by a count, its result type `R`), `Float64`, `Int`,
  `Complex{Int}` and `Missing` each join; `Vector{Union{Missing, Float64}}`, `Vector{Number}` and `Vector{Any}` find no method (`stat/probes3.jl`, `logs/stat-probes3.log`).
  Without that rule 8 of 47 are (d), below the threshold: A1 rests on what `Statistics` promises for such elements. No Julia author would accept losing `mean([1, missing])` (reasoned).
- **It can be written.** A mean by position or by iteration, in another shape, passes at `FloatLike` (`q5`, `q6`, `logs/stat-probes2.log`), and at the author's own trait (`avg`, `logs/stat-probes3.log`).
- **Added later, the narrow signatures** (`stat/narrow.jl`, 73 signatures: `FloatLike`, `Vector{T}`, `Callable{Tuple{T}, T}`): 2 of 47 pass (`logs/stat-narrow.log`). So the elements are not all: under the narrowest bound the
  surface (`v[1]` at a `Vector{T}`, `x / 1`) and the code's shape still hold the rest.
- **Added later, the other side** (`statalt.jl`, `logs/statalt-instances.log`): the same file with nothing changed, each method built at concrete types with the closed check: clean at `Float64` 43 of 47,
  at `Int` 36 of 38, at `Union{Missing, Float64}` 31 of 38 (2 of the 7 have no method there), at `Any` 1 of 36.
  - Three of the four not clean at `Float64` are a real error of `Statistics`: `varm(v, m::AbstractArray)` raises for a range, and for an array at its default `dims` (`stdm` through it); the fourth is `mean(f::Number, x)`.
- **Real errors,** in plain Julia 1.13.2 (`logs/errors-vanilla.log`): `varm(1:3, [2.0])` and `varm([1, 2, 3], [2.0])` raise a `MethodError`; `quantile!(A::Matrix, p; alpha = 1, beta = 0)` ignores `beta` (1.9 where the vector gives 2.2).
  The engine names the first in its list (`-` at `Any` and an array, line 405), as one "no method" fault among others; the second no check of types sees.
- **What `Statistics` does not represent:** it is numeric and small. No state, no strings, no I/O, no package of its own underneath, few structs. It is written over `AbstractArray` and `Number`, the abstract types the engine reads
  worst, and by authors of Julia, who promise more element types than most.

## Test B (E-936)

The first run is `logs/rows-trial.log` (`logs/table-first.log`). Three repaired twins could not run (C7, O12, `t3`: a program at a type that is no member); `logs/rows-twins.log` (`logs/table-twins.log`) has them corrected.
81 rows; `b2_abstract_bound` is excluded (nobody catches it, nothing fails).

| of 80 rows | first run | twins corrected |
|---|---|---|
| engine catches (refuses either way) | 49 (25) | 49 (25) |
| alternative, strict; with the battery | 28; 50 | 28; 50 |
| program | 50 | 53 |
| **F1**, the engine alone | **18 = 22 %** | **15 = 19 %** |
| **F2**, only the engine reaches an owner at a repair line | **25 = 31 %** | **22 = 28 %** |
| **Against:** strict or program catches; of those at an actionable line | **55 = 69 %; 27 = 49 %** | **58 = 72 %; 30 = 52 %** |
| before any program: the engine and not strict; not the battery | 30; 17 | 30; 17 |

- **By the committed thresholds: not decided.** F1 and F2 are below a third; the other two are far below nine in ten.
  - The sensitivity count (either-way rows with a fault at a repair line that the twin has not): F1 21 = 26 %, F2 31 = 39 % (first run); F2 passes a third there. On the corpus alone F2 is 21 of 59 = 36 %; on C 2 of 9, on O 2 of 12.
- **The rows the engine does not catch and a build does** include the three where two packages make the error together: an ambiguity (C5, O8) and a member's owner who gives a function outside the contract another result (C6). Every entry of every
  module passes, also when all are read again after the last (`logs/rows-recheck.log`), and the program raises. For C5 the library's ambiguity warning speaks at the membership, with either setting
  (`logs/warned-on.log`, `logs/warned-off.log`). With the engine off, rule 5 of the present check refuses C6's undeclared result; with it on, nothing does.
- **Added later: the engine's own reading at members.** The same engine, given each instance of the alternative in place of the stand-ins (`rowrun.jl`, `members`).
  - It catches 29 rows strictly, 54 with the battery (the engine at stand-ins: 49).
  - Of the 15 rows only the engine catches, 10 are caught by its own rules at concrete types: an arm of a union split without a method, a field that does not exist, a keyword that does not exist. The closed check does not report these, by its design.
  - What only the stand-in catches: 5 of 80 against strict members and the program (C1, `d1`, `n3`, `q27`, `y1`), 3 with the battery (`d1`, `n3`, `q27`).
- **Added later: the library's present check** (the engine off; it already reads each entry at an opaque type; `logs/surface-off.log`). It catches 30 of 80, with 4 of those 5 rows (all but C1).
  - Against the present check, strict members read by the engine's rules, and the program, the engine at stand-ins alone catches 1 of 80 (C1), with the battery 0.
  - The corpus holds rows the present check is known to accept; they are in the sample as drawn.
- **How the choice of rows leans.** For the engine: 60 of 81 rows are its own test corpus. For the program: each program reaches its error by construction, so its column is an upper bound. Against the engine: `k43` and `k47` are known
  misses of its own (deviation 484 in the corpus); a repaired twin here mends one program, and the engine may rightly refuse the generic code still.

## Not checked

- No row was tried in a precompiled package; all in a session. The committed rows in enforce mode were run in warn mode, so that each module exists.
- The classes of Test A are by reading: only 20-odd of the signatures an author might try were run. No user package was tried.
- Why the engine at `Float64` does not report `q27`'s field, and why `y === nothing` does not narrow at a stand-in, was not followed.
- Whether the twins' repairs are the best ones. A second reader's classes for `classes.txt` and `statclasses.txt`.

## How to run

From the design repository's root, on a compute node (`tools-local/onnode.sh`), with `wt/arch-depot` as the depot:

- `rows.sh <label> [rows…]` (E-936; about 2 minutes on 32 cores), then `python3 -I table.py logs/rows-<label>.log [logs/surface-off.log] [-v]`; one row: `bash show.sh <label> <row>`.
- `one.sh stat.jl <label> stat/<file>.jl`, then `python3 -I faults.py logs/stat-<label>.log`; the copies: `cd stat; python3 -I sigs.py`; `python3 -I sat.py`.
- Added later: `recheck.sh C5 C6 O8`; `one.sh warned.jl on C5 C6 O8`; `SETTING=off one.sh surface.jl off`; `SETTING=off one.sh statalt.jl instances`; `julia-vanilla` on `stat/errors.jl`.
- `rows.jl` differs from the first run's in three twins (`git log -p rows.jl`). `tmp-*` is not committed: the logs hold every line.
