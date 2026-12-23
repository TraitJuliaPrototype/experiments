# s475-critic: the probes of the review of stage s475's order rule

The review: `writeup/reviews/2026-12-23-s475-order-rule.md` (design repository, branch `s475-critic`). It judges the rule, not the code. This directory holds its programs and logs. Experiments E-903 to E-905; findings 549 to 551.

- **The builds** (read only): `fix` is the stage, julia `s475` 8c3d0db29b (`wt/s475-julia`); `base` is `next` without the rule, 377500eb5a (`wt/m391r-julia`); `vanilla` is plain Julia v1.13.2, 45b6d15e34 (`julia-vanilla`). The library: e5e2a9a (`wt/m391r-tw`).
- **The setting:** one thread, strict mode off, each program in a fresh process, depots of the review's own (`wt/s475c-depot-<build>`). No timing is measured. Every log's first line names the build, the library, the time and the node.
- **Run on 2026-12-23**, on compute nodes through `tools-local/onnode.sh`.

## How to run

From the workspace root:

```
tools-local/onnode.sh -c 4 -m 20G -t 0:20:00 -- bash experiments/implementation/s475-critic/one.sh shapes shapes.jl base fix
tools-local/onnode.sh -c 4 -m 20G -t 0:20:00 -- bash experiments/implementation/s475-critic/one.sh shapes_plain shapes_plain.jl vanilla base fix
tools-local/onnode.sh -c 4 -m 20G -t 0:20:00 -- bash experiments/implementation/s475-critic/one.sh chain chain.jl base fix
tools-local/onnode.sh -c 4 -m 20G -t 0:20:00 -- bash experiments/implementation/s475-critic/one.sh chain_plain chain_plain.jl vanilla fix
tools-local/onnode.sh -c 4 -m 20G -t 0:20:00 -- bash experiments/implementation/s475-critic/one.sh props props.jl vanilla
EXTRA_DEPOT=$PWD/wt/s475-depot-fix tools-local/onnode.sh -c 4 -m 30G -t 0:40:00 -- bash experiments/implementation/s475-critic/report_ports.sh
STD="Dates LinearAlgebra Random Printf Test SparseArrays Statistics Serialization Sockets Markdown UUIDs Unicode REPL Pkg TOML Logging Distributed Mmap InteractiveUtils LibGit2 Base64 FileWatching Profile SHA Tar Downloads"
tools-local/onnode.sh -c 4 -m 30G -t 0:30:00 -- bash experiments/implementation/s475-critic/flips.sh std-fix-trait fix trait - $STD
tools-local/onnode.sh -c 4 -m 30G -t 0:30:00 -- bash experiments/implementation/s475-critic/flips.sh std-vanilla-model vanilla model - $STD
tools-local/onnode.sh -c 4 -m 30G -t 0:30:00 -- bash experiments/implementation/s475-critic/flips.sh upstream-df-vanilla-model vanilla model $PWD/forks/env_upstream DataFrames CSV
EXTRA_DEPOT=$PWD/wt/s475-depot-fix tools-local/onnode.sh -c 4 -m 30G -t 0:30:00 -- bash experiments/implementation/s475-critic/flips.sh port-TraitMakie-fix-trait fix trait $PWD/TraitMakie TraitMakie
```

- `env.sh` names the trees and the depots. It ends a job with exit 75 on the node csp14c08.
- `one.sh <name> "<program>" <build>...` runs one program of `prog/` on the builds side by side. The logs: `logs/<name>-<build>.log`.
- `report_ports.sh` runs `prog/report.jl`, then `prog/report_all.jl` over the library and each port (`report_all.sh <label> <project> [package...]`).
- `flips.sh <label> <build> <trait|model> <project or -> [package...]` runs `prog/flips.jl`. The logs: `logs/flips-<label>.log` (the summary) and `logs/flips-<label>.txt` (one line per pair). `EXTRA_DEPOT` names a depot that is read for compiled caches and never written to.
- **The pair files as committed** are cut: only the lines of the two columns counted below, each line to 700 characters, and only for three runs (`flips-std-fix-trait.txt`, `flips-upstream-df-vanilla-model.txt`, `flips-port-forksDataFrames-fix-trait.txt`). The program writes every pair whose order changes; the summaries (`.log`) are whole.
- In this worktree the directory is `wt/s475c-exp/implementation/s475-critic/`.

## E-903. What a call gets at the shapes in question

**The question:** which method runs where a union holds a trait, on `next`, on the stage, and in plain Julia with an abstract type in the trait's place. **The baseline:** plain Julia v1.13.2.

### (a) With a trait: `prog/shapes.jl`, `logs/shapes-base.log`, `logs/shapes-fix.log`

Each row is one call, direct and from a caller compiled at a wide type. The two always agree on the stage. Where a cell names a membership, the call is made after it.

| Methods | Call | `next` | The stage |
|---|---|---|---|
| `f(::Number)`, `f(::Union{Int,Shape})` | `f(1)` | union | **number** |
| the same | `f(1.5)`, `Float64` in `Shape` | **union** | number |
| `f(::Real)` or `f(::Signed)` beside the union | `f(1)` | union | **real**, **signed** |
| `f(::Any)` beside the union | `f(1)` | union | union |
| `f(::Number)`, the union, and `f(::Int)` | `f(1)` | int | int |
| `g(::AV)`, `g(::Union{V2,PP})`, `V2 <: AV` | `g(V2())` | union | **av** |
| the same, `V1 <: AV` | `g(V1())`, `V1` in `PP` | **union** | av |
| `h(::Shape)`, `h(::Union{Circle,Shape})` | `h(Circle())`, `Circle` no member | union | union |
| the same | `h(Circle())`, `Circle` in `Shape` | shape direct, union compiled | **shape** |
| `k(::Shape)`, `k(::Union{Disk,Table})` | `k(Disk())`, `Disk` in `Shape` | union | **ambiguous**; a warning at the membership |
| `n(::Any)`, `n(::Union{Nothing,Shape})` | `n(nothing)` | union | union |
| `n(::Union{Nothing,Missing})`, `n(::Union{Nothing,Shape})` | `n(nothing)` | closed union | closed union |
| `n(::Shape)`, `n(::Union{Missing,Shape})` | `n(missing)`; `n(Circle())` | union; shape | union; shape |
| `n(::Sup)`, `n(::Union{Missing,Sub})`, `Sub <: Sup` | `n(Circle())`, `Circle` in `Sub`; `n(missing)` | union; union | union; union |
| `a(::AbstractArray)`, `a(::Union{AbstractVector,Table})` | `a([1])` | union | **array** |
| `a(::AbstractVector)`, `a(::Union{AbstractArray,Table})` | `a([1])`; `a([1 2])` | vector; union | vector; union |
| `a(::Ix)`, `a(::Union{AbstractVector,Table})`, `AbstractVector` in `Ix` | `a([1])` | union | **ambiguous**, no message at the definition |
| `v(::Vector{<:Number})`, `v(::Vector{<:Union{Int,Table}})` | `v([1])` | union | **number** |
| `w(::Number)`, `w(x::T) where {T<:Union{Int,Table}}` | `w(1)` | union | **number** |
| `p(::Number, y)`, `p(::Union{Int,Table}, ::Int)` | `p(1, 1)` | union | **ambiguous** |
| `t(::Tuple{Number})`, `t(::Tuple{Union{Int,Table}})` | `t((1,))` | union | **number** |
| `q(::Union{A1,V1})`, `q(::AW)`, `q(::All{AV,PP})`, `V1` in `PP` | `q(V1())` | union | **"no method matching"** |

- **`next` breaks traits §6.2:** a membership (`Float64` in `Shape`, `V1` in `PP`) takes a call from a method at the type's own supertype (`Number`, `AV`). The stage does not.
- **The stage hides a named closed part:** `f(1)`, `g(V2())`, `a([1])`, `v([1])`, `w(1)`, `t((1,))` leave the union's method for the broader closed type's, with no message. Three shapes become ambiguous.
- **On the stage a membership still moves a call silently:** `h(Circle())` goes from the union's method to `h(::Shape)` when `Circle` joins `Shape`.

### (b) With an abstract type: `prog/shapes_plain.jl`, `logs/shapes_plain-{vanilla,base,fix}.log`

The same shapes with an abstract type where (a) has a trait. The three builds print the same answers: the stage leaves plain signatures alone.

- `f(1)` beside `Number`, `Real`, `Signed`, `Any`: the union's method. `a([1])` beside `AbstractArray`: the union's. The parameter, the bound, the two arguments and the tuple: the union's.
- `n(nothing)` beside `n(::Union{Nothing,Missing})`: ambiguous.

### (c) The chain that is left: `prog/chain.jl`, `logs/chain-base.log`, `logs/chain-fix.log`

- On the stage the three methods of `q` are ordered union before `AW`, `AW` before `All{AV,PP}`, and the union and `All{AV,PP}` not at all. `q(V1())` raises "MethodError: no method matching q(::V1)", direct and compiled. The match list is empty. `Base.isambiguous` is false for all three pairs.
- With the union's method and `All{AV,PP}`'s alone, the call raises the ambiguity.
- On `next` the call answers `union`.

### (d) Plain Julia's own chain: `prog/chain_plain.jl`, `logs/chain_plain-vanilla.log`, `logs/chain_plain-fix.log`

- `r(::Union{A1,A2})`, `r(::Union{A1,A2,V1})`, `r(::Union{A1,AW})`: the first before the second, the second before the third, the first and the third not ordered.
- `r(A1())` on v1.13.2: "MethodError: no method matching r(::A1)", direct and compiled, an empty match list. The stage's build prints the same.
- So the failure of (c) is plain Julia's. The rule adds triples that reach it (finding 549).

## E-904. Which properties hold together: `prog/props.jl`, `logs/props-vanilla.log`

**The question:** is the stage's argument sound, and is there an order that keeps more. **The baseline:** plain Julia's order of the closed types. It runs on v1.13.2: the pairs of closed types are asked of Julia, the rest is a model.

- **The universe:** 29 types at one argument. Closed: `I <: N`, `F <: N`, `S <: AS`, `Z`, `Any`. Traits: `X`, `Y`. Every union of two of them, and `All{N,X}`, `All{X,Y}`.
- **The properties:**
  - `T`: transitive where a value could be under all three. `A`: never both ways.
  - `PL`: two closed types as plain Julia orders them.
  - `CT`: a closed type other than `Any` before a trait. `NW`: the narrower as written first.
  - `SUBs`: a union that names a narrower closed type beside a trait comes before the broader closed type, as with an abstract type in the trait's place. `SUBw`: the broader closed type does not come before it.
  - `G62`: a method that takes a value only through a trait never changes a call that a method at a closed type takes (traits §6.2). `G62u`: the same where the value is under a closed part of a union that has a trait part too.

### Part 1: the demands on pairs

Five minimal sets cannot hold together. Every other set of the seven demands, with or without `T`, can, unless it holds one of the five.

| The set | Its witness |
|---|---|
| `{SUBs, G62}` | `Union{I,X}` before `N` [SUBs]; refused by G62 |
| `{SUBs, G62u}` | the same pair |
| `{NW, G62u}` | `X` before `Union{I,X}` [NW]; refused by G62u |
| `{CT, NW, SUBs, T}` | `N` before `X` [CT]; `X` before `Union{I,X}` [NW], `Union{I,X}` before `N` [SUBs], so `X` before `N` [T] |
| `{CT, NW, SUBw, T}` | `N` before `X` [CT], `X` before `Union{I,X}` [NW], so `N` before `Union{I,X}` [T]; refused by SUBw |

- `{CT, NW, PL, G62, T}` can hold together. It is the stage's rule.
- `{CT, NW, PL, G62, SUBw}` can hold only without `T`.

### Part 2: what a call gets

Every set of two and three of the 29 types as methods, 4 values, every world of memberships: 57,680 calls for each rule.

| Rule | Chains with a trait that are not transitive | Calls that fail a property |
|---|---|---|
| (a) the stage's | 0 | G62u 3586; SUBs 16; SUBw 16 |
| (b) (a) with the hidden pair left unordered | 108 | G62 2246; G62u 5832; SUBs 16; a chain and a direct question differ 358 |
| (c) a union with a trait part counts as one method per part | 0 | NW 48 |
| (d) the review of m368's | 202 | G62 2344; G62u 6556; a chain and a direct question differ 564 |
| (n) `next`, modelled without the reading of memberships | 266 | G62 2336; G62u 6244; a chain and a direct question differ 830 |

- The smallest case of each failure is in the log. For (a): methods at `N` and `Union{I,X}`, a call at `I`: `N`'s (SUBs, SUBw). Methods at `X` and `Union{I,X}`, a call at `I` in `X`: `X`'s; without the method at `X`, the union's (G62u).
- For (b): methods at `N` and `Union{I,X}`, a call at `F` in `X`: ambiguous; without the union's method, `N`'s (G62).
- For (c): methods at `X` and `Union{I,X}`, a call at `I` in `X`: the union's (NW).
- **The model's limit:** one argument, unions of two, no parameters. Rule (a) is the review's reading of the stage's rule, not its code. It agrees with the stage's build on every shape of E-903 that it can express.

## E-905. How often it matters

**The question:** how many methods have the shape, and how many pairs of methods the rule would decide differently from plain Julia. **The baseline:** plain Julia's order of the signatures as written. **What would change the design:** nothing by its count; a count sizes the porting work and is no gate on the rule.

### (a) Plain code, were its abstract type a trait: `prog/flips.jl`

For every loaded method with, at an argument, a union of an abstract type `A` and a closed type that is not under `A`: `A` is replaced by a trait in that method and in each method of the function that meets it. Plain Julia's order of the pair as written is compared with the rule's order of the pair with the trait. Mode `trait` makes a fresh trait on the stage's build and asks the build. Mode `model` puts `Any` for `A` and runs on plain Julia.

| What is loaded | Build, mode | Methods | With the shape | Pairs that meet | Order changes | The broader method now first, where plain Julia calls the union's at the closed part | Not ordered there | Log |
|---|---|---|---|---|---|---|---|---|
| Base and 26 standard libraries | `fix`, trait | 36,966 | 1290 | 3388 | 950 | 158 | 181 | `flips-std-fix-trait.log` |
| the same | `fix`, model | 36,966 | 1290 | 3388 | 1018 | 168 | 175 | `flips-std-fix-model.log` |
| the same | `vanilla`, model | 35,865 | 1290 | 3386 | 1016 | 168 | 175 | `flips-std-vanilla-model.log` |
| upstream DataFrames 1.8.2 and CSV 1.1.0, with what they load (`forks/env_upstream`) | `vanilla`, model | 36,539 | 1303 | 2706 | 507 | 102 | 99 | `flips-upstream-df-vanilla-model.log` |

- **What a pair is:** one method with the shape, one of its arguments, one abstract type of that argument's union, and one other method. Two methods can give several pairs. The 158 are 100 different pairs of methods, 79 methods with the shape, 54 functions. The 181 are 129 pairs of methods, 87 methods, 44 functions. Upstream DataFrames' 102 are 64 pairs of methods.
- **The 158 by the abstract type:** `DenseArray` 69, `AbstractSparseMatrixCSC` 40, `AbstractCompressedVector` 25, `Number` 10, `Integer` 9, and one each of `Real`, `IO`, `Function`, `AbstractString`, `AbstractPattern` (`flips-std-fix-trait.txt`). Among them `cld` and `fld` at `T<:Union{AbstractFloat,Integer}` beside the method at two `Real`s, and `Broadcast.broadcastable`.
- **The model against the build** (`compare_model.sh`, `logs/flips-model-vs-build.log`; pairs without file and line): the build has 108 different pairs in the first column and the model 113. The model has every one of the build's. Of its 5 more, 2 are against a method at `Any` and 3 the build leaves unordered. In the second column the build has 157 and the model 154, all among the build's. In lines: 343 for the model against 339 for the build.
- **Upstream DataFrames:** the methods with the shape belong to Base and the standard libraries (1246), Tables (32), DataFrames (19) and the compiler (6). Two of the 102 are for an abstract type of the packages, at one place: `DataFrames.wrap_row(::Union{AbstractVecOrMat, AbstractDataFrame, NamedTuple{<:Any,<:Tuple{Vararg{AbstractVector}}}}, …)` beside `wrap_row(::NamedTuple, …)` (`src/groupeddataframe/callprocessing.jl`, lines 64 to 73). The source says that it relies on the union's method being the more specific one.
- **Not counted:** upstream Makie and SciML. Upstream CairoMakie is not installed for plain Julia in the workspace (`flips-upstream-makie-vanilla-model.log` is that failed run); SciML's upstream sources are not in the depot.
- **What it does not model:** one abstract type becomes a trait at a time; a port chooses which, and may write no union at all.

### (b) Trait code as written: the last lines of `flips-port-*-fix-trait.log`

On the stage's build, over the library and the ports as they are: the arguments typed by a union of a trait and a closed type, and the condition of the report the review proposes.

| What is loaded | Such arguments | Pairs with a method that meets the closed part | Hidden parts |
|---|---|---|---|
| TraitWorld | 0 | 0 | 0 |
| TraitTables | 0 | 0 | 0 |
| TraitCSV | 0 | 0 | 0 |
| TraitMakie | 0 | 0 | 0 |
| TraitDifferentialEquations | 3 | 0 | 0 |
| the forks of Tables, DataFrames and CSV (`forks/env_forks`) | 2 | 2 | 0 |

- So the stage's count E-889 ("0 pairs change order") says little about the rule: the demonstrators hardly write the shape.

### (c) The report's condition as a program: `prog/named_parts.jl`, `prog/report.jl`, `logs/report-fix.log`

The condition of the named-part report (finding 550), written against the build's own order (`Base.morespecific`) and the table, and run over the 20 functions of E-903 (a).

- **The closed twin** of a method: its signature with every arm that is a trait dropped from every union at an argument, a tuple's element, a variable's upper bound or a `Vararg`'s type.
- **A method `m` hides a named part of a method `u`** where: `m` meets `u`'s closed twin; `u` does not come before `m`; the twin comes before `m`; and no third method that takes all of what the twin and `m` share comes before `m`.
- 13 functions are reported and 7 are not, each as expected: 0 rows not as expected.
- Reported: every hidden part of (a), the three ambiguous shapes, and `n(::Union{Nothing,Missing})` beside `n(::Union{Nothing,Shape})`, which plain Julia calls ambiguous.
- Not reported: the union beside `Any`; beside a written `f(::Int)`; `a(::AbstractVector)` beside `Union{AbstractArray,Table}`; a closed part that the other method does not meet.
- **At a membership:** `h9(::Shape)`, `h9(::Union{Sq,Shape})`. No report while `Sq` is no member, and `h9(Sq())` is the union's. After `@implement Shape Sq` the condition holds, and `h9(Sq())` is `h9(::Shape)`'s.
- **Why the closed arms are taken together:** `z2(::Union{Int,Float64})` beside `z2(::Union{Int,Float64,Shape})`. `z2(1)` is the closed union's, as in plain Julia, and nothing is reported.
- **What the condition leaves out:** an arm that is an intersection. `z1(::AV)` beside `z1(::Union{A1,All{AV,PP}})`: `z1(V1())` is `z1(::AV)`'s, though the intersection alone comes before `AV` (`z1b`). The union has no arm that is a trait, so it has no twin.

### (d) The report over trait code as it is: `prog/report_all.jl`, `report_ports.sh`, `logs/report_all-*.log`

The same condition over every method loaded, on the stage's build.

| What is loaded | Methods with a trait in the signature | Of them with a closed twin | Reports |
|---|---|---|---|
| TraitWorld | 514 | 0 | 0 |
| TraitTables | 533 | 0 | 0 |
| TraitCSV | 549 | 0 | 0 |
| TraitMakie | 655 | 0 | 0 |
| TraitDifferentialEquations | 1036 | 3 | 0 |
| the forks of Tables, DataFrames and CSV | 754 | 1 | 0 |

- The report would print nothing for the library and the ports as they are.

## Findings

- **549:** on the stage, a call with three applicable methods raises "no method matching" (E-903 c). Plain Julia v1.13.2 has the failure for chains of its own (E-903 d); the rule adds triples.
- **550:** the rule hides a closed part that a union names beside a trait: silently behind a broader closed type, by an ambiguity, or when a membership makes a trait's method apply (E-903 a, E-904). The proposed report: E-905 c and d.
- **551:** `next` breaks traits §6.2 at a union with a trait part (E-903 a); the stage's rule removes it. The stage's count E-889 has no power (E-905 b).
