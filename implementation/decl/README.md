# decl: what Base states where a value is open (E-985)

The path from a CSV file to a binary asks for operations of Base at an open number or an open container, and Base states none of them. The plan: `writeup/plans/2026-12-24-typed-surface.md` §3, §3a. The count behind it: [`../chk4`](../chk4/README.md).

**Base:** julia 308e704cce (`wt/chk4-julia`), TraitWorld 8a2a157 (`wt/sc2-tw`), TraitTables 54ed2bf, TraitCSV 266e15d, TraitMakie 7c6fdce, TraitDifferentialEquations 7096a3a (stage `sc2`).

# What decides, written before the first run of a change

*Nothing in this section is changed after the first run on a changed library or Julia.*

**The count at the base** (`logs/path-b-sc2-tw.log`): TableCore 17 of 26 entries pass, CSVCore 16 of 18, PlotCore 87 of 108, ODECore 97 of 169. 104 do not pass, as at chk4. By the first cause that `owners.py` finds, 31 wait for Base.

**The first cause is not the only one.** I read every fault of the 31:

| | Entries | What they need |
|---|---|---|
| a declaration alone | 4 | TableCore `cellstring` (`string`), PlotCore `npoints` (`length`), `addlegend!` (`any`); ODECore `save_discretes!` (`copy`, `deepcopy`) |
| a declaration, and a bound the package does not write | 11 | TableCore `floats` (2), `summarize`, `describe`; PlotCore `pointx`, `pointy`, `value`; ODECore `current_time`, `getseries`, `interpolate`, `step_interp!`. `Float64(x)` at an `x` of any type is refused rightly: `floats` of a column of strings raises |
| no declaration: a constructor whose arguments the package leaves untyped | 6 | PlotCore `Lines`, `Scatter`, `Axis`; ODECore `CoreSolution`, `SolverOptions` (2). The package writes the types |
| other causes behind the first | 10 | ODECore `advance!`, `solve_core`, `init_core`, `ODEFunction` (2), `ODEProblem` (4), `remake`: dispatch over the arms of a struct, reflection on properties |

1. **Entries.** 19 of the 31 pass, the ports following with a bound or a type and nothing else: all of the first three rows but `interpolate` and `step_interp!`. Those two need a number trait on the solver's state, which must take ForwardDiff's `Dual`: a port's design. Their loop, as a program of its own with `T <: FloatLike`, must pass. No entry of the four modules that passes now is lost.
2. **776.** The wrong acceptances that rest on an undeclared `convert` are refused: `I:own-convert`, `I:parametric-stated`, `O:accumulate!`, `O:map!`, `W:result`, `W:result-box`, `W:result-variable` (chk4's seven), `R:twovars-dict`, `R:twovars-splice`, `R:twovars-union!`. No wrong acceptance is added in any row of the twins.
3. **Right programs.** No right twin that passes now is refused, but at most `R:map-right`, which the check cannot tell from the wrong `R:map` (both convert a `Vector` of unknown elements to `Vector{Int}`).
4. **Each declaration holds at every member** of Base, the standard libraries and the packages of the ports that a script finds. One member that breaks it: the declaration is changed, or the member is out by the rule.
5. **784, 819.** `@info` in a checked module has one verdict in a session, in precompilation and in a build. The same for `readlines`.
6. **811.** Code that reads `get(io, :compact, false)` and `haskey(io, :k)` at an `io::IO` passes by Base's declarations, and the build states none of its own for them.
7. **Plain code.** With no library loaded: no method added to a function of Base's, none removed; Base's six test files and `detect_ambiguities` as at the base; every result of Julia's inference in `../ops/plain`'s survey the same; no plain instance ended at the library's load that is not ended now.
8. **Cost.** System image at most +0.5 %, start-up within 2 %, the library's load at most +3 %, its precompilation at most +5 %, the path's first check at most +5 %.
9. **Refusals say what to write.** Each refusal of a conversion or of a number names the bound or the call that repairs it.
10. **Ordinary code.** The twins use nothing but names that exist now, and the sets the stage adds as bounds.

# What was found

**The final state:** julia 42bb66d562 (`wt/decl-julia`), TraitWorld b3ca75e (`wt/decl-tw`), TraitTables 7b849fd, TraitMakie a133867, TraitDifferentialEquations 3618806, each on branch `decl`; TraitCSV 266e15d, not changed. `Compiler/` and `src/` are not changed. The review read julia 50efc20728 and TraitWorld 5757180; every number of the criteria and the oracles below is of the final state, after its repairs.

## The criteria

| | | Outcome |
|---|---|---|
| 1 | entries | **Met.** 236 of 321 pass, before 217: the 19 counted, and none is lost. TableCore 22 of 26, CSVCore 16 of 18, PlotCore 95 of 108, ODECore 103 of 169 (`logs/path-f-decl-tw.log`; `entries.py`) |
| 2 | 776 | **Met.** The ten named cases are refused, and two more (`dict1:needs`, `setof:needs`). No wrong acceptance is added in the reviewers' files (`logs/tw-*-f-decl-tw.tsv` against `-b-sc2-tw`; `cmp.py`). Three cases of `hand.jl` that must be refused at the base pass now and return the right value (`D:param`, `V:arm-res`, `V:f64`): a `FloatLike` takes a `Float64` |
| 3 | right programs | **Met** in these files. The one right twin that is refused now is `R:map-right`, the exception named. Seven that were refused pass |
| 4 | members | **Met**, by two declarations changed and one set made for it; below |
| 5 | one verdict | **Met for `readlines`, missed for `@info`** in a package that is precompiled: finding 884, a stage of its own |
| 6 | 811 | **Met** (gate n291); the build's own declarations of `get` and `haskey` are gone from `build_io.jl` |
| 7 | plain code | **Met.** No function of Base's has a method more or less. 21 methods more in the image: 19 memberships of `Floatable`, 2 of a helper that builds the sets. 0 of 8252 results of inference differ. 409 instances end at the library's load, as before (`logs/plain.log`, `logs/ended-decl-*.log`). Base's tests: as at the base |
| 8 | cost | **Met** (`logs/cost.log`). The system image +0.12 % (230,660,608 to 230,941,144 bytes); start-up 182.8 to 181.7 ms (−0.6 %); the library's load 311.5 to 315.0 ms (+1.1 %), 25 runs each in turn; its precompilation 52.4 to 51.9 s (−1.1 %), 4 runs; the path's first check 19.1 and 18.7 s to 18.8 and 18.7 s, two runs each in turn on one node |
| 9 | refusals | **Met** for the conversions and the operations of the declarations; the texts below |
| 10 | ordinary code | **Met.** The bound `Floatable` is the one new name |

## The rule of each declaration

The count is `members.jl` over Base, the standard libraries and the packages of the ports' environment (268 in its manifest) (`logs/members-f.log`). A type counts once for each kind of parameter tried.

| What is stated | Where | Members that keep it | Others |
|---|---|---|---|
| `convert(T, n::Int)::T` | `T <: Arithmetic` | 51 kinds of number | 17 have no method (Unitful's quantities, `ExactReal`): no members |
| `convert(T, x::Float64)::T` | `T <: FloatLike` | 26 | The integers raise at `0.5`; 24 have no method. No members |
| `Float64(x)::Float64`, `convert(Float64, x)::Float64` | `T <: Floatable`, a new set | 41 kinds of `Real` | 8 have none: ForwardDiff's `Dual`, StatsBase's test statistics. So `Real` cannot state it |
| `+ - * / max min` of a `T` and a `Float64`: a `T` or a `Float64` | `T <: FloatLike` | 10 of 12, all of Base's | 2 kinds of `Interval{Float32}` give `Interval{Float64}`: no members |
| `< <= ==` of a `T` and a `Float64`: a `Bool` | `T <: FloatLike` | 18 of 18 | |
| `string(x)::AbstractString` | any `x` | 24 methods | 1 method is inferred `Any`, TraitWorld's own; it returns a `String` |
| `String(s)::String`, `length(s)::Int`, `ncodeunits(s)::Int` | `s::AbstractString` | 8 of 8 types | |
| `isempty(c)::Bool` | an abstract array, dictionary, set or string | 282, 69, 23, 8 kinds | Of 8 `Test` containers inference tells nothing; the rest cannot be made or measured |
| `copy(a)::Array{T,N}` | `a::Array{T,N}` | all (gate n86) | At another array a package can break it by its `similar` (finding 888): not stated |
| `haskey(io, k)::Bool`; `get(io, k, d)` of `d`'s type | `io::IO`; `d` a number, text, character, symbol or module, or a type | Each method of Base; an `IOContext` holds what a caller put there | A property of another type raises a `TypeError`: it is never read as one (gate n291) |
| an item of `v[i]`, `for x in v` at an abstract container is the container's item type | `AbstractVector{X}`, `AbstractDict{K,V}`, a variable bounded by one | The contracts are the library's; this stage uses them at Julia's abstract types and at a variable bounded by one | An array whose `length` is no `Int` (`OneTo{BigInt}`, 21 kinds) or whose items are of another type (17 kinds) breaks its contract, as before. The read of an item raises. A length that is a `UInt` or an `Int128` goes through, and a later call that takes an `Int` raises there (finding 895) |

**Where §3a was wrong, and what I chose** (each choice is mine):

- **Arithmetic beside a `Float64` does not give the member's own type.** `0.5f0 * 0.5` is a `Float64`. The statement "a `T`" is false at `Float32` and `Float16`. Stated is the wider of the two, `Union{T, Float64}`. The result goes back into a `T` by the conversion above, so `(half(x::T)::T) where {T <: FloatLike} = 0.5 * x` passes.
- **`Float64(x)` is not stated at `Real`.** A `Dual` is a `Real` and has none, for its derivative would be lost. A set of its own states it, `Floatable`. Its members are `Bool`, the integers, the floats and `Rational`.
- **`convert(Float64, x)` is stated with `Float64(x)`, at `Floatable`, and `convert(Int, x)` at `IntegerLike`** (finding 893): so `o[i] = v[i]` into a `Vector{Float64}` or a `Vector{Int}` passes. At a `FloatLike` neither is stated.
- **`any(f, v)` needs no declaration.** Its body is read with the function given.

**What the check does with them:**

- A conversion between two known types that nothing states is a fault, also in Julia's code that the package calls (`v[i] = x`, `push!`, `Dict`). Before, it was a remark (776).
- The conversion of a container is one of each item. `Vector{T}` into `Vector{Int}` is refused where `T` into `Int` is.
- A declaration of Julia's states a part of its function. A package's own method beside that part, `Base.copy(x::Own)`, is accepted, and a call outside it is judged as a call of an undeclared function. Before, `Base.write(::IO, ::Own)` was refused (883). A package's declarations are still the whole of its function. This changes traits §6.8.

## How others state it

| | |
|---|---|
| Rust | A conversion is a trait with both types in it, [`From<T>`](https://doc.rust-lang.org/std/convert/trait.From.html); generic code sees none that its bound does not name. An operation at two types names its result, [`Mul<Rhs>` with `Output`](https://doc.rust-lang.org/std/ops/trait.Mul.html). To a float: [`ToPrimitive::to_f64`](https://docs.rs/num-traits/latest/num_traits/cast/trait.ToPrimitive.html), a trait apart from the arithmetic. Text: [`ToString`](https://doc.rust-lang.org/std/string/trait.ToString.html). A logger: [`log::Log`](https://docs.rs/log/latest/log/trait.Log.html), a trait whose methods every logger has |
| Swift | [`FloatingPoint`](https://raw.githubusercontent.com/swiftlang/swift/main/stdlib/public/core/FloatingPoint.swift) takes an `Int` by an initializer. Its operators take two values of one type: there is no `Float * Double` to state |
| Mojo | [`Floatable`](https://mojolang.org/docs/std/builtin/floatable/Floatable), a trait with one method that gives a `Float64`. The set's name is from there |

Julia promotes where these languages refuse. So the result of two types must be stated as Julia gives it.

## What a refusal says

- `convert` to a `T` from an `Int`: "`T <: Arithmetic` states that a `T` takes an `Int`"; from a `Float64`: "`T <: FloatLike` states …".
- `convert(Float64, x)`: "write `Float64(x)`, which `x::T where {T <: Floatable}` states".
- Any other conversion: "no declaration states this conversion: convert the value where both types are known, or take a value of the type".
- `0.5 * x` at an unbounded `T`: "`T <: FloatLike` states it beside a `Float64`".

## What is refused still, and whose cause it is

- **`@info` in a precompiled package** (784, 884). The log macro asks the current logger, an `AbstractLogger`. Its interface is `shouldlog`, `min_enabled_level`, `handle_message`, and all four loggers have them. A declaration needs a method that covers it (traits §6.5), and Base has none at `AbstractLogger`. I tried the declaration: the one fault left is "no method for some type of the call". Either Base gets fallback methods, which criterion 7 forbids here, or an abstract type gets a contract whose entries need no method, as Rust's `Log`. The second is a new mechanism. In a session `@info` is accepted (`logs/logp-decl-tw.log`; `logp.sh`).
- **`eachindex(v)` at an open vector** (`V:eachindex`): no contract states it. `1:length(v)` passes.
- **`map(f, v)` stored into a `Vector{Int}`** (`R:map-right`): the item type is not known, so the conversion of each item is not. A comprehension with a type, `Int[f(x) for x in v]`, says it.
- **85 entries of the path** (`owners.py`): 55 are the ports' own (a field typed `Callable` given an untyped function 27, a plain package's call 13, untyped arguments, unchecked packages); 16 the check's; 12 wait for Base first (7 container reads, 3 arithmetic, 2 numbers), and no declaration alone lets one of them pass: they are the 12 of the table above that need a design of the port's or have other causes behind the first; 2 the design's (756).

## Findings

| | |
|---|---|
| 881 | `any(f, v)` at a vector of boxes with an `f` that answers no `Bool` passes and raises. Also at the base. Open (`Y:any/wrong`) |
| 882 | A variable read back at its box took `return 1` as a `T`. Repaired (n288) |
| 883 | A declaration of a part of a function of Base's refused a package's own method beside it: `Base.write(::IO, ::Own)`, `Base.convert(::Type{Int}, ::Own)`. Also at the base. Repaired (n292) |
| 884 | No declaration can state the interface of an abstract type that has no fallback method: `shouldlog(::AbstractLogger, …)`. Open: the cause of 784 for `@info` |
| 885 | `push!(v, x)` of any value into a `Vector{Real}` is named and not refused, though some types do not convert to `Real`. Open |

## The oracles

On julia 42bb66d562, TraitWorld b3ca75e (`../oracle-runs/decl/`; `../oracle-runs/decl2/` is the main session's run before the review):

| | |
|---|---|
| gates | n75 and n130, both known: 275 of 277 pass |
| lib | `declsigs.jl`, known |
| suites | the two files of E-373, known |
| base | `ambiguous` 6 and `detect_ambiguities` 4, as at the base |
| corpus | 366 of 484 rows pass with the engine off, 365 at the base: `CF8` passes now, and its mark of an expected failure is taken off |
| mbuilds | no failure |
| scan, record | only what is known: 2 in the scan (E-615), 780 in the record (299, 308, T-207, T-208, T-248) |
| five packages (`../comp`) | the verdicts are those of stage `prt`, and 18 entries more in Uncertain, the operations that are written from `oftype` now (889): Uncertain 81 of 81, RingBuffers 23 of 23, SortedMaps 31 and 2 not yet, Numerics 61 of 61, TextTables 46 and 6 not yet, Lab 35 and 1 refused. Tests, pairs, orders and builds as there (`logs/comp/run.out`). Four entries change what is said of a build: three no longer name `LazyString`, for `String(s)` is stated now, and one of Numerics builds |
| the reviewers' mutants | 14 of 15 are caught, on this library and on the base; `ctor-unasked` on neither (`logs/mutants-f.log`, `-b.log`) |
| the ports' own tests | TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations pass (`logs/ports-f.log`) |

**One fault of the stage, found at the merge's reading and repaired (TraitTables 7b849fd):** `numsummary` skipped a cell that is present and no number, and counted it. A column `Any[1.0, "two", 3.0]` would have had a mean of 1.33 without a word; the base raises. Such a column is summarized as one of no numbers now, whatever its first cell is, and the tests hold it. The path's entries are the same (`logs/path-c2-decl-tw.log`, `logs/ports-c2.log`), and the four trimmed programs build with equal outputs.

Gates that held the old rule, and follow the new one:

- **n86** holds each method of Julia's to its declaration. Its list has 14 more: methods that Julia infers wider at an abstract signature, or that meet the declaration at a signature no value has.
- **n79**: a column of a program's own `Real` is no number to TraitTables unless it is in `Floatable`. What has no method there is `hash`'s `decompose`, no longer `Float64`.
- **n83, n101, n104, n259**: `string`, interpolation and a `Float64` beside a `FloatLike` are stated.
- **n239**: `sum(Real[x, 1.5])` passes the check now, and is reported as not building ahead.
- **n251, CB39**: `g(r::HasLength)::Int = length(r)` is right now, for `IntegerLike` states `convert(Int, x)` (893). The wrong row asks for an `Int8`.
- **n260**: two arrays whose `iterate` gives other items than they say are refused where they are written (887).
- **n170**: the engine's new questions are named, with why each needs no note.

# The review and what was done

The review: [`../decl-review/REVIEW.md`](../decl-review/REVIEW.md). It keeps the five choices, three with a change, and stops the merge at two findings. Each finding was reproduced with the reviewer's program first, then repaired at its rule.

| | What was wrong | What was done |
|---|---|---|
| 886 | A method that lies over a part of a declared signature was judged by nothing with the engine on | The engine judges a method wherever it meets a declared signature, as traits §6.8 says and as the check without the engine does. A meeting at which no value can be (`X` beside `AbstractArray`, where no member of `X` is an array) is left out, and is asked again when a type becomes a member. A part that another method serves is that method's. B is refused in every program of the review; `trait-copy-ok` and `trait-not-ok` pass |
| 889 | A family of numbers was asked for its promotion at one type, `Float64`, the one where the rule held | The promotion is asked at the family's open type and at each type that the rules name. Where a rule covers the whole family, it stands. Where none does, or one that covers a part (`Measurement{T}` with a `T`), the operations are written from `oftype`: Uncertain passes, and is right at `Float32` too. Where a rule leads from one type of the family to another (`Du{Float32}` to `Du{Float64}`), `@implement` is refused, and names both. |
| | Why the false promotion with an `Int` passed | The base never judged it either. It refused B only because the derived `sign` compares `a < zero(a)`, which gave `Any` at the family. The stage reads that call by the set's contract, which is right, and so nothing was left to refuse B |
| 888 | `copy` was stated at every abstract array, and a package breaks it by its `similar` | `copy` is stated at `Array{T,N}` alone. To state `similar` too would not close it: `copy` of any other array also runs that array's `copyto!`, `axes` and `setindex!`, and `similar` can be asked at 246 of 411 kinds of array only (`logs/members-f.log`). **No entry of the path is lost** |
| 887 | A type `Vec{T} <: AbstractVector{T}` without `size` or `getindex` passed | At the end of a fully typed module, each of its types under an abstract container of Julia's is held to the contract that the library states of all of them, by the check that a membership uses (`_check_container`). The message lists what such a type's own methods are |
| 890 | A package's `convert(::Type{T}, x)` could return anything | It is held to a `T`, whoever writes it. In a plain module it is judged once, where its author sees it, and one that only raises at a stand-in, `S{V}(V(n))`, is not reported |
| 891 | A chain `x * y * z` is read as two calls of two, and a package's `*` of three could differ | A package's `+` or `*` of three or more is held to the result of the calls of two, where it is defined |
| 892 | A's method of `write`, `!` or `&` at its own trait did not bind the trait's members | Such a method is a declaration for the trait's members: another package's method at a member is held to its result, written or inferred. This also refuses the older cases at `copy`, `length`, `get` and `isempty` |
| 893 | `o[i] = v[i]` of a `T <: IntegerLike` into a `Vector{Float64}` or `Vector{Int}` was refused | `Floatable` states `convert(Float64, x)`, and `IntegerLike` states `convert(Int, x)`. T-198 does not stand against it: its reason is the kept forms of `ConvertsTo`, and these two sets have their own. A member that is no `Number` gets the method written, from its `Float64(x)` |
| 894 | The message at a `Union{T, Float64}` named no repair | It says: write `oftype(x, 0.5) * x`. The same at `(0.5 * x)^2` |
| 895 | "The read raises" | Corrected in the table above |

**The gate for the compositions is n293**: the review's programs and ten more, 101 runs in both orders. On TraitWorld 5757180, the head that was reviewed, it fails (63 of 101).

**The review's 124 programs and its compositions, against the base** (`../decl-review/logs/*-fin.*`): no program that the base refuses is accepted and wrong, but two that the author's own text makes raise.

| | Programs | Against the base |
|---|---|---|
| A, B and U, in both orders | `pairs1.jl` to `pairs5.jl` | A run is a program in one order. 61 right runs pass that the base refuses, and none that passes there is lost. 3 that passed and raised, and 11 where U alone was refused, are refused at B now. At U alone are refused, as on the base: `string-two`, `interpolate`, `assert-union`. What still passes and raises: `isempty-tuple` (896, the same on the base) and `floatable-raises`, where B writes `Base.Float64(x::My)::Float64 = error("no")` |
| lengths that are no `Int` | `pairs6.jl` | U alone is refused (895), as before the repairs |
| the engine's 124 | `eng.jl` | 13 wrong acceptances of the base are refused and 27 right programs pass more. Two wrong ones are accepted, on the base too (897, 898) |
| ordinary numerics | `ord.jl`, `nums.jl` | 7 stores into a `Vector{Float64}` or `Vector{Int}` pass again. `O:f64-from-float` is refused, rightly: a `FloatLike` need not have a `Float64`. `U:float64-of-half/wrong` passes and raises: `y::Float64` is an assertion that the author wrote |
| packages, precompiled apart | `pkgs.sh` | `partly`, `iopart` and `getindex` are refused at B, `similar` at A, and `io`, the right one, passes, in both load orders |
| `half` at Uncertain's `Measurement` | `meas.jl` | 0.5 ± 0.05 at `Float64` and at `Float32` |

**What the repairs do not reach:**

- **A type of a *plain* module under an abstract container is not held to the contract.** `struct Vec{T} <: AbstractVector{T}` without `size` in a plain module, read by a checked A through `v::AbstractVector{T}` and built by a checked U: A and U pass, and `length` raises (`plain_container.jl`, `logs/plain_container-limit-decl-tw.log`). The base refuses A. No check ends a plain module, so nobody is asked; A's verdict names that it rests on every such type. To ask at U, where the plain type enters the field, is a mechanism of its own. A build refuses the call.
- `@implement` writes nothing at a type that its package does not own. So a family of another package's whose rule covers a part cannot join there: its owner declares it.
- `string(x, y)` is not stated. A's call of it with B's faulty `print` is refused at U alone, as at the base.
- `get(io, k, d)` is stated at a default that is a number, a text, a character, a symbol or a module. A tuple as default states nothing: a right method `get(io::MyIO, k, d) = d` could not be judged at a tuple of any items.
- Arithmetic and `Float64(x)` together: `T <: All{FloatLike, Floatable}` is refused for `x + x` (T-200). A named set works: `@trait MachineFloat <: (FloatLike, Floatable)`, with its members listed.

**Older faults that the review names, the same on the base, not repaired here:**

| | |
|---|---|
| 896 | `isempty((x, 1))` with B's method at `Tuple{Own, Int}` that returns no `Bool`: all pass, and the call raises |
| 897 | `get!(() -> "a", Dict(1 => 2), 3)` is accepted, and raises |
| 898 | `mapreduce(b -> "a", +, v; init = 0)` is accepted, and raises |
| 899 | In one session, a right `get` or `haskey` at B's own `IO` is refused if A was defined first, and accepted if B was. Precompiled packages are right in both orders |
| no ID yet | A checked method at a `HasLength` raises an `ImplementError` at `big(1):big(2)` and at `Int128(1):Int128(2)`: the membership is asked at `HasTLength{Int}`. Found here, the same on the base (`haslength_big.jl`) |

## How to run

All on a node, from the workspace: `tools-local/onnode.sh -c <cores> -m <memory> -t <time> -- bash wt/decl-exp/implementation/decl/<script>`; `LIB=wt/sc2-tw JT=wt/chk4-julia` for the base.

| | |
|---|---|
| `path.sh <label>`, then `entries.py <before> <after>`, `owners.py <log> [-v]` | the path's entries, what differs, whose the causes are |
| `twins.sh <label> <file…>`, then `cmp.py <base.tsv> <new.tsv>` | the twins of this stage (`declared.jl`, 123) and of the reviews |
| `gates.sh` | the gates n288 to n293, here and on the base |
| `members.sh <label> <env> <package…>` | the members of each declaration |
| `plain.sh` | what plain code sees |
| `cost.sh [runs] [precompilations]` | sizes and times |
| `logp.sh` | `@info` and `readlines`, precompiled and in a session |
| `ports.sh <label> <package…>` | the ports' tests |
| `mutants.sh <label>` | the check's repairs broken on purpose |
| `one.sh <program> <label>`, `dbg.jl` | one program; one twin with the engine's trace |
