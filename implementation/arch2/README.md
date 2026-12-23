# arch2: the check at the bound on ported code (E-944 to E-946)

The report it serves: `writeup/reviews/2026-12-23-check-on-ported-code.md` (design repository, branch `arch2`). The first test: `../arch/README.md`.

- **The choice under test.** The bounds check's engine reads each public entry once at a hidden stand-in and promises for every member. **The alternative:** each entry
  built (the closed check, "0 dynamic calls") at each declared member, with the engine's rules for calls that raise read there too.
- **What the first test left out:** rule 20's path. A trait package holds the code, a plain package keeps the old API. So: port real code, and record what the check says on the way.
- **Builds, read only:** julia 09a15b530a (`wt/s475r-julia2`), TraitWorld 0624bcd (`wt/b5s1-tw`).

# The criteria, committed before the first run

*Nothing between this line and "The results" is changed after the first run. Anything later is labelled "added later".*

## The pieces and their methods

The unit is a **method of the original, as written in its source**. The lists are fixed here, before a line of a port is written. Left out: aliases and folds of a listed method (`push!` for `inc!`, `union(a, b, c...)`,
`nsmallest` beside `nlargest`), and what rule 20 puts in the plain layer from the start (named per piece). A listed method is served by one or more methods of the trait layer; `map.tsv` of each piece says which.

- **E-944, containers** (`DataStructures`, `accumulator.jl`, `heaps.jl`, `heaps/binary_heap.jl`, `heaps/arrays_as_heaps.jl`), 25:
  `Accumulator{T,V}()`, `counter(seq)`, `copy`, `length`, `get`, `getindex`, `setindex!`, `haskey`, `iterate`, `inc!(ct,x,v)`, `dec!(ct,x,v)`, `merge!(ct,other)`, `reset!`, `nlargest(acc,n)`, `setdiff`, `issubset`,
  `union!`, `intersect!`, `show`; `BinaryHeap(ordering, xs)`, `push!`, `pop!`, `heapify!`, `isheap`, `nextreme`.
  *Plain from the start:* conversion of a key, count or element to the container's type; generators; `counter(::Type)`; the pairs constructor; the keyword forms `lt`, `by`.
- **E-945, the TOML printer** (`base/toml/printer.jl`), 17: `print_toml_escaped`, `printkey`, `printvalue` at a vector, `DateTime`, `Time`, `Date`, `Bool`, `Integer`, `AbstractFloat`, `AbstractString`, `AbstractDict`;
  `print_inline_table`, `is_array_of_tables`, `is_tabular`, `print_table`, `print(io, a)`, `print(f, io, a)`.
  *Plain from the start:* the test of an `Any` for a valid TOML value and the user's function `f` applied to it (`to_toml_value`); `stdout` as the default.
- **E-946, `Statistics`' core,** 24: `mean(itr)`, `mean(f, itr)`, `mean(f, A)`, `mean(A)`, `mean(range)`, `var(itr)`, `varm(A, m)`, `varm(itr, m)`, `var(A)`, `varm(range, m)`, `var(range)`, `std(A)`, `std(itr)`, `stdm(itr, m)`,
  `middle` at an integer, at a float, at two numbers, at an array, at a range, `median!(v)`, `median(itr)`, `median(A)`, `median(range)`, `median(f, v)`.
  *Plain from the start:* `dims`, `missing`, `Complex`, `Any` elements, numbers given as functions. *The scope:* `Int8` to `Int128`, `UInt8` to `UInt128`, `Float16`, `Float32`, `Float64`; vectors, ranges, tuples.

## Step 1: the file as it stands

- **The check at the bound:** the file included as a checked module (`@warn_not_fully_typed @trait_module`), changed only so that it loads. All its public methods (for the printer, whose one public function is `print`: every function
  made public, and `print` alone beside it). A method passes where every reading of it passes.
- **The alternative:** the same methods, each built with the closed check at the types the original's own tests call it with. Clean: no call to dispatch, no call without a method in the listed owners (`sites`, `nomethods`, `nomethods_reported`).

## Step 2: the port

- **A round:** one commit of the piece's sources, then one run of the check over its trait layer. **Ten rounds at most.** The engine is not run on a piece's code outside a round. Julia's own running of the code (tests, the setting off) is free.
  The surface package is checked by itself; those runs are no rounds, and are logged too.
- **The author** knows the references of the traits and `intro/`, not the engine's source.
- **The behaviour:** the original's tests of the piece run through the plain layer (the original's source with the listed methods forwarding). Tests that call only what is plain count as the plain layer's.
- **The alternative beside it:** in each round the same sources are run at members too, `members.jl` (the closed check, and the engine's rules read at each instance in place of the stand-ins). Its log is not read before the piece's last round.
  **The port's own members:** the types the original's tests use, within the scope; lists in `<piece>/instances.jl`, committed with round 1.

## Step 3: the log of what the engine says

- **An item** is a distinct triple (kind of fault, the function or test the message names, the method of the port that holds the line), counted at its first occurrence. An item seen again after a rewrite is not new.
- **Its class,** the first that fits:
  - **R:** a real error, of the port or of the original: there is a call the signature admits that raises a `MethodError` (or the like), returns outside the declared result, or gives a wrong answer. Two kinds, given apart:
    **R-b**, only that a bound is missing (the call raises at types no one meant); **R-t**, at types the piece means to take.
    For each: does the alternative, at the port's own members, report a fault at that method too, and at which line?
  - **S:** a declaration of Base's (or a standard library's) settles it, and nothing else in the port's code changes but the name called.
  - **F:** a false refusal: the code as written holds at every type the signature admits. Also where I then rewrote it, and also "not yet" on such code.
  - **W:** the code was rewritten, and a Julia author would call the new form as good or better.
  - **X:** the code was rewritten, or a use given up, only to satisfy the engine.
  - What stands unrepaired at the end is classed the same way.
- **Causes:** items with one repair make one cause. The decision counts items; the causes are given beside them, and where the two disagree the report says so.

## What decides

For each piece: P = the listed methods that pass at the end, in every reading of every trait-layer method that serves them, of the listed ones. A listed method left in the plain layer does not pass.

| | per piece | over the pieces |
|---|---|---|
| **For** the check at the bound | P ≥ 80 %, and X + F < W + R | two or three pieces so, and at least one R that is the check's alone |
| **Against** it | P < 50 %, or X + F ≥ 2 (R + W) with X + F > 0 | two or three pieces so, or no R that is the check's alone |
| Undecided | otherwise | say which way each piece leans |

- **"Alone":** the alternative, at the port's own members and with the engine's rules for raises, reports nothing at that method in the round where the item first appears. If the only such items are R-b, the report says that the verdict rests on them.
- If both rows hold, the result is "undecided".
- **S counts for neither.** Given: how many declarations each piece needed, and how many the pieces after it still needed that no earlier one had. The order: containers, `Statistics`, the printer.
- Also given, with no threshold: the lines of the original (code lines of the listed methods and what only they use) against the two layers and the surface; one small loop per piece against the original.

# The second set of criteria, added after the first runs, at the user's question

**The question** (the user, 2026-12-23): "Wasnt the idea to have a fully typed Trait surface around base?" So the check is judged with that surface in place. **When this was written:** step 1 (the files as
they stand) had run and its logs had not been read; no port had been run. The first set stays as it is, and both are reported.

- **The surface.** Rules 21, 22, 23 and 26: a trait module sees `TraitBase` in place of Base. Containers, sorting and strings are planned tiers and not built. So the first set, and the first test, measure in part how far that surface is.
- **What changes in the port:** the trait layer is a module with `surface = …`. Where that option and the engine do not work together is said.
- **The completed surface** (`tier.jl`), one module the pieces share. What a piece needs and `TraitBase` lacks is written as the planned tier would hold it:
  - **in place** where that is possible from outside: a declared signature on Base's own function (rules 22, 23), entered as Base's own are (`Base._declare_base`);
  - **a trait,** where the function's result follows from a contract;
  - **a wrapper** (rule 20's stop gap) only where neither is possible. Each says why.
  - One declaration is one signature with its result, or one operation of a trait, or one wrapper. A membership of a type of Base's in a trait is counted apart.
- **Soundness:** Base's own methods must lie within each declaration. Tested as Base's gate `n86_base_declared` tests its own. One that Base breaks is a result and is listed. A declaration that could not be stated soundly is listed with the reason.
- **Broadcast** counts as surface if a declaration can state it; if none can, the report says why.
- **The order** of the pieces: containers, TOML, `Statistics`.
- **A round** is as before: one commit of the port and the surface, one run. Ten at most.
- **What decides:** the same table as in the first set, with P, R, W, X and F taken **with the surface completed**. S still counts for neither.
  Beside it: P of the last round's sources with today's surface (`TraitBase` alone, nothing of `tier.jl` declared).
- **New questions, no threshold:** how many declarations each piece needed; how many of them an earlier piece had brought; which could not be stated soundly, and why. Is the surface finite work or an open end?

## Added after the second set, before any port was run: whose property "fully typed" is

The user (2026-12-23): "In general fully typed should be a property of the package. It shouldn't change because another fully typed package adds a member. But it could change if a not fully typed package adds a member."

- **Counts and thresholds stay.** The report's question changes: not which of the two is the gate, but whether the check at the bound is practical on ported code with the surface completed, what the surface costs, and what a check at members adds beside it.
- **One probe, no threshold,** at the end state of the containers: a second fully typed module adds a member; then a module that is not fully typed adds one that breaks the contract. Does a verdict of the port change in the first case? Does anything say so in the second?

# The results

*(2026-12-23, compute nodes, julia 09a15b530a, TraitWorld 0624bcd. A verdict or a count is one run of a deterministic check. The end states of containers and TOML are run again with the tier as `Statistics` left it; the
numbers here come from those logs. Marks: verified (a log), read (code or messages read), reasoned. "Added later" marks what the criteria did not name.)*

## Against the criteria

| | containers (E-944) | TOML (E-945) | `Statistics` (E-946) | log |
|---|---|---|---|---|
| Rounds | 6 | 5 | 7, stopped: the class counts no longer change the outcome | `check-<piece>-r*.log` |
| Readings that pass, by round | 7/33, 18, 26, 31, 34, 34 of 34 | 10/19, 12/19, 16/25, 27/29, 29/29 | 17/51, 28/51, 39/45, 40, 40, 40, 42/45 | the same |
| **P,** listed methods that pass at the end | **25 of 25** | **17 of 17** | **21 of 24** (87.5 %; not `mean(f, itr)`, `mean(f, A)`, `median(f, v)`) | `check-*-end.log`, `check-stats-r7.log` |
| Readings with today's surface (nothing of `tier.jl`) | 12 of 34 | 24 of 29 | 32 of 45 | `check-*-off.log` |
| The original's tests, through the plain layer | 120 of 120 and 472 of 472 (two sets) | 29 of 29 | 365 of 365, each round | `instances-*.log` |
| R-b, a bound missing: items (causes) | 3 (1) | 7 (1) | 34 (3) | `<piece>/items.tsv` |
| R-t, at a type the piece means: items (causes) | 2 (1) | 0 | 2 (1) | the same |
| W | 0 | 0 | 0 | |
| **X + F:** items (causes); an item both false and rewritten is an F | **66 (5)** | **16 (3)** | **51 (7)** | |
| S; S- (a declaration tried and taken back) | 85; 0 | 4; 7 | 32; 2 | |
| R that is the check's alone | R-b only | R-b only | R-b only | `members-*.log` |
| **The row that holds** | **against** (66 ≥ 2 × 5) | **against** (16 ≥ 2 × 7) | **undecided** (P for; 51 > 36, 51 < 72) | |
| *Step 1, the file as it stands:* readings at the bound that pass | 16 of 104 | 13 of 41 | 1 of 125 | `check-asis-*.log` |
| the same file at members: instances the closed check finds clean | **248 of 252** | 44 of 91 | **444 of 471** | `members-asis2-*.log` |

- **Over the pieces: against,** by two pieces. TOML is against by two items. By causes: 5 against 2, 3 against 1, 7 against 4: the same rows for the first two; `Statistics` the same.
- **The only R that are the check's alone are missing bounds** (`one(V)`, `Float64(x)` at an `AbstractFloat`, `total / count`, `step`, `middle`). The report must say that the verdict's other half rests on them.
  They are real: a member written for the purpose raises (`member-1.log`: `mean` at a `FloatLike` whose `/` takes its own type only), as does a range without `step` (`real-r1.log`).
- **The two R-t are the same mistake:** a function that a box, a declared member, cannot take (`collect`, `Base.require_one_based_indexing`). The closed check finds both where it builds the box, and not otherwise
  (`members-stats-r1boxed.log`, `members-containers-r1b.log`; at the other instances nothing). The original's tests reach neither.
- **The untouched files at members:** containers' four instances are one method (`setindex!` of a pair where a key is an `Int`); TOML's and `Statistics`' are values in `Any` or at an abstract element. (`members-asis-*.log`, the first run, could not read most of the containers' instances by name and
  counted some made at stand-ins; it is replaced by `asis2`. The same holds for `members-containers-r1.log`, replaced by `r1b`: 162 of 164.)
- **At members the ports are clean:** after the last round the closed check has nothing at 210 instances of containers, 112 of `Statistics`, and the 119 of TOML's trait layer (16 of TOML's 53 plain-layer instances, at `Dict{String,Any}`, leave a call to dispatch).
  Read at members in place of stand-ins, *all* the engine's rules still say "not yet" at 115 instances of containers, none of them a raise: of the engine, a check at members should take the rules about raises and dispatch only.
  Those two say something at 48 of the 1,214 instances that the closed check finds clean, over the untouched files and the end states (`agree-1.log`); which of the 48 are right is not checked.
- **The library's own check at a module's end** (the one an author meets) refuses 5 of `TraitHeaps`' 18 methods that `check_bounds` passes: the forwarders its boxes generate (`said-containers-end.log`, finding 603). Counted by it, containers' P is 22 of 25.

## What the port cost

- **Lines** (`wc -l`): containers 289 trait and 93 plain layer, against 695 of the four files; TOML 300 and 33 against 271; `Statistics` 178 and 43, against 184 code lines of the 24 methods and their helpers. The tier: 147, shared.
- **Speed,** ms, against the original (one loop each, `speed-*.log`): the counter 1.07, 1.07; the heap 2.15, plain layer 7.41, trait layer 52.8, with `compiled_for` 6.4; TOML 5.17, 3.66, 1.83. `Statistics` at 10^6 `Float64`: `mean` 0.094, plain layer 2.2, trait layer 1.7;
  `var` 0.186, 4.7, 3.7; `median` 2.99, 5.4, 5.4. Round 1's port, written as one would write it (`sum(asfloat, A)`), had `mean` at 0.094 and `var` at 0.188 (`speed1-r1.log`): the factor of about 18 is what the rewriting for the check cost
  (a function handed to `sum` is refused; a loop passes and fails the original's test of accuracy; a vector of floats passes).
- **Given up:** a range whose length is no `Int` stays in the plain layer; `corrected` by position; heaps, counters and tables made without destructuring; `sum(f, A)`, `any(f, v)`, `findfirst(f, v)` as loops.

## The surface (`tier.jl`)

- **60 rows** (57 in place, 3 constructors). Needed by an end state (each left out once, then only the needed ones kept: the same passes; `needed-*.log`): containers **23**, TOML **1**, `Statistics` **15**. Of the 15, containers needed 5 too, one more was declared
  earlier, **9 are new**. The other rows are names that the option `surface` asks for, at calls the engine takes at concrete types.
- **It does not converge on this evidence.** TOML is almost all concrete. The second generic piece needed 9 rows no earlier one had, of 15.
- **Base breaks,** run (`breaks-1.log`): `setindex!(d::D, …)::D` and `push!(c::C, x)::C` at `ENV` (`Nothing`), `push!` at a `CompositeException` (a `Vector`), `string(xs...)::String` at a string type of one's own, `>(a, b)::BoolLike` at a symbolic order,
  `in(x, s::AbstractSet)::Bool` for `missing`. Other rows reach further than inference can follow and hold when run (`sound-end.log`, `sound-stats.log`). Not tested: the constructor rows of `Dict` and `NamedTuple` (the tool gives no verdict).
- **Not stated soundly:** `step(r::AbstractRange{T})::T`, `map(f, v)::Vector{…}`, `collect(itr::Iterable{T})::Vector{T}` (each run, `breaks-1.log`); `getindex(t::Tuple, i)` and destructuring (the result depends on the position); `iterate(::AbstractDict)`
  (the declaration's own check did not return); `setdiff` other than `::Any`. A broadcast: not tried; the pieces have none.

## Added members (`added-on.log`, and with the present tier `added-on2.log`)

The port's verdict is 34 of 34 before and after each of ten steps, of a fully typed module and of others. A wrong member is refused or warned of where it is defined, but for two: an order that raises at some values (nothing said), and another result for the port's own
`inc!` at its member (a warning, then a `BoundsError` when run). *Reasoned:* a check at members has no such property: its verdict names the members it built.

## What each check costs

Seconds. Packages: a precompile, 3 runs (`cost-1.log`). Ports: the trait layer loaded in a session, 3 runs (`cost-1.log`, `cost2-1.log`; without a check: the engine's end-of-module check made empty). The rows marked *added* are timed in a session at the listed
instances (`cost-1.log`, `cost3-1.log`; the build of the two packages from source, no image, `cost4-1.log`), the checker's warm-up included. **The totals at members are sums of two measurements, no measured precompile.** Shared nodes, 4 cores.

| | `ODECore` | `TableCore` | containers | TOML | `Statistics` |
|---|---|---|---|---|---|
| Plain (no check) | 6.5 to 6.6 | 3.0 to 3.6 | 3.4 | 3.7 | 4.7 |
| The present check | 67.1 to 68.8 | 12.5 to 12.8 | 21.5 to 22.0 | 16.5 to 16.8 | 17.2 to 17.3 |
| **The engine, at the bound** | **17.4 to 17.8** | **4.6 to 4.8** | **5.2 to 5.7** | **6.2 to 6.8** | **6.1 to 6.6** |
| Instances (methods) | 385 (187) | 115 (29) | 210 (44) | 172 (49) | 112 (49) |
| *added:* their build | 4.6 to 5.2 | 1.3 to 1.5 | 2.7 | 1.6 | 2.4 |
| *added:* the engine's rules read there | 11.8 to 12.1 | 3.3 to 3.4 | 3.1 | 4.0 | 1.7 |
| *added:* today's closed check there | 73.4 | 14.5 | 12.6 | 43.8 | 5.3 |
| **At members, build and the engine's rules** *(estimate)* | **23 to 24** | **8 to 9** | **9** | **9** | **9** |
| **At members, with the closed check too** *(estimate)* | **96 to 97** | **22 to 23** | **22** | **53** | **14** |

- The instances are those a demonstrator's program, or the original's tests, use. All declared members at every argument are more; the cost at members grows with them, the cost at the bound does not (*reasoned*).
- The engine refuses 74 of `ODECore`'s 154 methods and 9 of `TableCore`'s 21; its time there is a refusing check's.

## The size of the engine: `src/bounds.jl`, 3,846 lines (`split-1.log`)

| | lines | rule |
|---|---|---|
| *Measured* (line coverage; 87 programs at the bound, the same 87 with the engine's rules at members) | | |
| definitions of which a line runs at members | 3,125 | |
| only at the bound | 42 | |
| in no run; no code of their own | 250; 429 | |
| *By reading* (`split-read.py` lists every definition) | | |
| **only the check at the bound** | **1,121** | its work is only on a type that holds a stand-in: make, find, generalize, narrow, answer a builtin at the bound, the tripwire |
| both, in one definition | 740 | it has branches for a stand-in |
| what a check at members needs too | 1,326 | the calls that raise, known arguments, lookups, notes, reports, the entries |
| verdicts and obligations kept across images | 659 | whether a check at members needs them is not known: it keeps compiled code, which has Julia's own edges |

- **The measured split overstates what members need:** the test "does this type hold a stand-in" runs at every call, and the engine makes stand-ins of its own at an abstract place inside a body (open issue 325). One program of the 87 alone runs `narrowed_spec` at members.
- **So a check at members saves an estimated 1,100 to 1,800 of the 3,846 lines** (29 to 46 %), and part of the 740. The rest of the library (`standin.jl`, 1,672 lines, and the present check's files) is not split.

## The causes of the false refusals: the rule, and the repair

Each has a control, the smallest program and its passing twin (`controls-1.log`, `controls2-1.log`, `controls3-1.log`, `t200-1.log`). The rule is *read* in `src/bounds.jl`; the size of the repair is *reasoned*, none is built.

| Cause (items: containers, TOML, `Statistics`) | What the control shows | The rule | The repair |
|---|---|---|---|
| 1. A declared result that is the module's own struct (23, 0, 0) | refused with a declared result; passes without, by `@declare`, or without a variable; `Pair` refused too | "a declared function given the module's code" takes `Type{W{T}}` of the lowered `convert(W{T}, x)` for code | at the rule, small: `convert` to a type the value has is the value |
| 2. An own method of Base's function at an own type (18, 0, 0) | `iterate`, `copy` refused; an own function, `length`, or a type without a variable pass | ownership is the function's module, not the method's | at the rule, small to moderate: read it where every method under the bound is the module's |
| 3. A pair or tuple by position (12, 0, 2) | destructuring and `p[1]` refused; fields pass | `indexed_iterate`, `getindex` undeclared; no declaration can state the result | small, but a listed exception, as `getproperty` has |
| 4a. A function given to a `Callable` parameter (4, 1, 0) | refused also for Julia's `isequal` | the library's own box check counts as another owner's function given code | small: the library's machinery |
| 4b. A function given to Base's `any`, `sum`, `sort!`, or a result of that (8, 3, 16) | refused at `Vector{T}`, passes at `Vector{Int}` | the module's code is not followed into another owner's | **a new rule:** the function read at the `Callable`'s signature the declaration names |
| 5. A variable bounded by `All{…}` at its box (1, 0, 0) | passes at a trait under both; the call at two boxes raises for both when run | subtyping does not read the intersection (T-200) | **a new idea,** in the compiler |
| 6. A family as a member (0, 8, 0) | **not reproduced**; refused only with five leaves, as 7 | the cause as named is not shown | with 7, if it is 7 |
| 7. The module's own trait at a box (0, 4, 3) | passes with 1 to 4 members, **refused at the fifth**; passes with the trait in another module | the own function's branch stands before the contract's, and splits at most 4 | small: the order of two tests |
| 8. A `Callable`'s result that is a variable (0, 0, 7) | refused; `Float64` passes | a box type that holds a stand-in counts as a callee of unknown owner | small |
| 9. Two arguments tied by an associated type (0, 0, 7) | refused in a box of `Iterable` iff the trait has a supertrait, with one member too | "no method for some type under the bound"; why the supertrait matters is **not known** | not known |
| 10. A declared result that is a trait (0, 0, 14) | refused; passes where an argument is known by the trait | the result is read as each member | moderate: a fresh stand-in, as own calls get |
| 11. `map` (0, 0, 2) | | none of the engine's | the surface needs a function with a sound result |

- **Added later, arithmetic on the items, no experiment:** with 1, 2, 3, 4a, 6, 7 and 8 repaired, X + F would be 9, 3 and 39 against 5, 7 and 36: containers undecided, TOML for, `Statistics` undecided. A repair can also uncover items behind it.

## How to run

Scripts through `tools-local/onnode.sh`: `end.sh` (an end state), `go.sh` (a round), `sound.sh`, `needed.sh`, `cost.sh` to `cost4.sh`, `cov.sh` then `split.py -v` and `split-read.py`, `one.sh <program> <label>` for the controls and probes. Each names its use in its head.
