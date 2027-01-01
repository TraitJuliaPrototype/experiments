# one (E-1015): a type variable that stands for no single type

Part 1: which calls bind one so. [Part 1b](#part-1b-the-rule-on-the-variable-form-d): the rule on the variable, counted and tried.

The rule that is counted: finding 1161. This is the count, not the rule: no line of it goes into the library.

- **Heads, for every number here:** Julia b0e918e1c4 (`wt/memr-juliab`); TraitWorld cec1e8c, that is 6abfa9a and a 3-line instrument; TraitTables 181e6f4, TraitCSV 17e2bbf, TraitMakie 4afcfe0, TraitDifferentialEquations c6bc275. All before the merge of `own`. Each log names its heads in its first line.
- **Instrument:** `Bounds.SEEN` (branch `one` of TraitWorld, `src/bounds.jl`) keeps each call the check types. `bindings.jl` (135 lines) says what each binds. For a build, the calls come from the build's own records (`prog.jl`).
- **It sees what it should** (`logs/control.log`): one planted call each at a box, a trait, unions with `Missing`, with `Nothing` and another, `Any`, an abstract type, in `Type{T}`, in `Iterable{T}`, and one made inside the caller. All ten are reported.

## 1. The checks of the twelve modules

`logs/calls/<module>.log`, the table `logs/summary.log`. A call is counted once per caller, line, callee and variable.

| Bound to | An entry of a checked package | An internal method, read at the call's own types | A constructor Julia writes |
|---|---|---|---|
| a union (`Missing`, `Nothing`, other), `Any`, an abstract type | 0 | 0 | 0 |
| a trait | 0 | 3 | 0 |
| a box | 0 | 2 | 5 |
| not said by the call's types (below) | 65 | 0 | 1 |

- **A trait, 3:** ODECore `frontend.jl:105`, `:109`, `:115` call `_partial(::Type{S}, f, p)` (`:119`) with `S` a `Callable{…}` or an `All{Callable…}`. In `Type{S}`; made by the caller.
- **A box, 2:** one line, two variables. ODECore `core.jl:1262` (`newton_stage!`) calls `core_jacobian!` (`:631`), variables `F` and `J`, in the container `ODEProblem{T,P,F,J}`; handed on.
- **A box, 5:** the constructors of `PartialFn` (`frontend.jl:100`, `:119`), `ProblemRHS` and `ProblemJac` (`core.jl:655`), `Newton` (`core.jl:1233`). Some of these boxes are only how the check reads an argument at a trait.
- **An internal method is not read at a stand-in.** So the first five are outside the rule's own words ("a method that a check read at a stand-in"). By those words the count of this table is 0.
- **Not said, 65:** ODECore 10, PlotCore 38, Lab 6, SortedMaps 5, Numerics 3, CSVCore 2, TableCore 1. The caller holds a value known by its trait (`nrows(cols[1])` at a `Vector{Column}`), or a type computed from values (`eltype(vs)`), or the result of a function it was given. The lookup leaves the variable open. The rule cannot judge these at the caller.
- **Reached only through the reading of Julia's code, all of them not said:** at entries 383 (Lab 353, SortedMaps 16, Uncertain 9, Numerics 5); at packages with no check 165 (ODECore 158, CSVCore 3, TableCore 3, TraitArrayTools 1). They go with that reading (stage `noread`).

## 2. The builds

`logs/prog/<program>.log`. The builds have 0 refusals, but for `lab`, which has 1.

| Program | A union with `Missing` | A box | A trait |
|---|---|---|---|
| `table`, `report` | 3 each: `nrows`, `cell` (entries), `othersummary` (internal) | 0 | 0 |
| the demonstration session's `main` (`target`) | 2: `nrows`, `cell` | 3: `problem_callbacks`, `system`, `core_problem` | 1: `_partial` |
| the session's steps at a table with an empty cell, 14 functions | the same callees in 12 of them; none in `step_hist` and `step_mean` | 0 | 0 |
| `ode` | 0 | 4: the same three, and `core_jacobian!` (internal) | 1: `_partial` |
| `plot`, `lab` | 0 | 0 | 0 |

- **No other union, no union with `Nothing`, no `Any` and no abstract type** in any build.
- **The callers are packages' code, never the program's:** the forwarder of `Column` (`TableCore.jl:25`), `nrow` (`:56`), `_show` (`TraitTables.jl:132`), `summarize` (`:244`), and ODECore's `_problem_callbacks` (`core.jl:442`), `_system` (`:413`), `solve_ode` (`:1498`), TraitRodas's `rodas5_step!` (`rodas5.jl:195`).
- So a report at the calling line would name a line of a package whose own check passed.

## 3. The fixes, tried

In a copy of the ports (`fix.sh`, `fix_ports.py`; the difference is `logs/fix/ports.diff`).

| Group | Fix | Result |
|---|---|---|
| a trait in `Type{S}`: `_partial`, 3 calls | the callee states the type: three methods in place of one | the 3 calls are gone from the check and the one from the build of `ode`; the check passes as before (172 of 173), the build has 0 refusals, the output is the same |
| a column with missing values: `nrows`, `cell`, `othersummary` | `Option` takes it (1148). Not built here, so not run | |
| the same, without `Option` | the callee states the type: a membership `Column{Union{Missing,T}} Vector{Union{Missing,T}}` (4 lines), and `othersummary` in three methods | the 3 calls are gone from the build of `table`; the check passes 28 of 28, the output is the same. The membership repeats its two methods word for word |
| a type computed from values: `mapvalues`, `groupby` (two entries that fail the check today) | the function's result as a variable, `f::Callable{Tuple{V},W}` | `mapvalues` passes the check, but **a session's call raises** `UndefVarError`: nothing binds `W`. `groupby` still fails, at another call |
| the same | the caller gives the type: `mapvalues(f, W, m)` | `mapvalues` passes and runs; `groupby` runs and still fails the check. Each caller writes one more argument |
| a box: `core_problem`, `system`, `problem_callbacks`, `core_jacobian!` | none tried | needed only if boxes are refused always (§4) |

Logs: `logs/fix/`, `logs/maps.log`. **A group of unions or traits with no fix was not found.** The caller converting was tried in no case: no counted caller holds a container of its own that it could convert.

## 4. The box

`probes/box.jl`, `logs/box.log`: a generic method, a checked caller at a `Vector` of boxes, and the run at boxes of one object's type and of two.

**What the references say.** Not "refused always": §10.6 refuses a kept form where the bound has a *same-type operation*. §14.1 refers to it, and its "such a variable" can be read either way. That is nearly the reading to be tested. No caller is refused today.

**The reading is not sound as it stands.** The bound says too little: a test inside the method can show the box's own trait.

| Case, at boxes | The method's check | The checked caller | The run |
|---|---|---|---|
| `keep`, `viapick`, `typeof(v[1]) === T`, the operation twice; `Self` in the receiver alone | passes | passes | right |
| `keep` with no bound; a `Dict` with no bound | passes | passes | right |
| an associated type stated, `T <: Tagged{K}` | passes | passes | right |
| an associated type left open | passes | refused | a box needs its trait's parameters: there is no such box |
| a default the member overrides | passes | passes | right, the member's method |
| **no bound, a test: `a isa Additive ? a + a`** at `Dynamic{Additive}` | passes | passes | **`MethodError`** |
| **the same with both values tested, and with `dbl(a)` behind the test** | passes | passes | **`MethodError`** |
| **bound `Speaks` (`Self` in the receiver alone), `a isa Loud ? plus(a, a)`** at `Dynamic{Loud}`, `Loud <: Speaks` | passes | passes | **`MethodError`** |
| a second argument `Self`; an operation at the type; a result `Self`, or `Vector{Self}`, beside a value of the variable | passes | passes | `MethodError`: the condition refuses these, rightly |
| `Comparable` (`isless`) | passes | passes | `MethodError` at an `Int` and a `String`; right at two `Int`s |
| `Equatable` | passes | passes | right: a box compares as its object |

- **What would close it.** (a) The condition is asked of the box's own trait, not of the bound. It is one test at the call. It also refuses `keep` at `Vector{Dynamic{Additive}}`, which is right by run. (b) A branch narrowed to a trait with such an operation is read a second time at that trait's box. It refuses the method, not the caller. Neither is built.
- **Where it could occur in the twelve modules:** I found no such test, by a search of the sources. They test against `Floatable`, `IndexProvider` and the three callback traits, whose operations name `Self` in the receiver alone. Beside them, `TraitCSV.jl:67` tests `c isa CSVColumn`, whose `emptylike` gives a `Self`; it only returns `c`.
- **The library's own predicate is narrower than the reading:** `_same_type_trait` is false for an operation with the result `Vector{Self}`, and that case raises.
- **`Equatable`** speaks of `Self` twice by meaning and works. The library's predicate already says false for it.
- **Calls it saves.** Against "refused always": 7 in the checks, 2 internal and 5 constructors; 4 in `ode` and 3 in the session's build. All are boxes of `Callable`, which has no same-type operation, so (a) saves them too. Against §10.6 as written: none.

## 5. What the rule does not reach

`probes/leak.jl`, `logs/leak.log`.

- **A union enters by a value, with no variable at the caller.** `two(v::Vector{T})` is the member's method of a trait `Col`. A checked `entered(v::Vector{Union{Int,Float64}}) = usetwo(v)`, with `usetwo(c::Col) = two(c)`, passes, and the run raises `MethodError`. The same through a box and through a field typed `Col`. No call at a checked line binds `T`. This is how every union of §2 gets in: a column goes into a `Vector{Column}`.
- **A constructor in braces is a call too.** `Own{Union{Int,Float64}}()` binds `T` of a checked constructor. By 1161 the braces are no fault and the call is one. Then a package's container cannot be made at mixed elements in checked code. No call in the count is of this kind.

## 6. What it would cost to build (judgement, nothing built)

- **In the check:** at the head of `call_rule` in `bounds.jl`, for calls of the module's own code; the methods of the call's lookup and what they bind. About 35 lines with the message; about 10 more for the box.
- **In `fully_typed` and a build:** from the call records, as `prog.jl` does; about 25 lines. To decide first: whose line is named (§2).
- **For the way in by a value (§5):** the same question where a membership is used at an argument, a field, a box or a store. Some stores are in Julia's own code (`push!`). I have no estimate I trust.
- **What becomes unnecessary: nothing that is built.** `_splits_of`, `split_raise_rule!`, `stated_splits` and `concrete_calls` split an *argument* whose type is a union (`x::Union{A,B}`), and never look inside a container. They stay. Not needed any more would be what E-1012 proposed and nobody built: the second reading (192 lines), and the repairs of 1141, 1142 and 1147 as far as they concern a variable at a union.

## What the instrument does not see

- A function given to Julia's code at known types (`map(f, v)`) in the checks; the builds see it.
- The callee of an operation at a stand-in: the contract types the call, and the member's method is not known (rows `NONE`).
- In a build, a call that Julia folds away: 1 to 18 instances per program are no call's target (`PROGRAM` rows). None of them has such a binding (`ALONE` rows: none).
- A constructor that Julia writes, called with braces: it has no variable left (`logs/leak.log`, `braces`).
- A store of a value into a container or a field typed by a trait.
- Packages with no check (TraitRodas, TraitNonlinearSolve, TraitIndexing) as callees, and programs other than these seven.

# Part 1b: the rule on the variable (form D)

The question: in a fully typed module a method, a constructor or a membership does not apply where one of its `where` variables would be no single type. Counted on today's code, and tried in a copy of Julia that is thrown away.

- **Heads:** Julia 6ae09a5637 (`wt/own-julia`); TraitWorld 4a29fc0, TraitTables 0d513fd, TraitCSV 932bb3f, TraitMakie 4afcfe0, TraitDifferentialEquations aecc5dc, experiments 9ff51136c. Part 1 stands at older heads (above).
- **A single type:** a concrete type (`Type{X}` counts, as in Julia's diagonal rule), and no box of a trait with a same-type operation. A value (`3`, `:a`) is no question. `Union{}` is kept apart: no case.

## 1b.1 The count

`walks.sh` runs each suite with `walk.jl`, which at the end of each process walks every method and its instances; `logs/walk/<suite>/`, the table `logs/walk_table.log`. Every suite ends with exit 0.

- **An instance counts** where its signature is a dispatch tuple (types of values that a call can have). Instances that inference made at abstract types are left out and counted: ports 39, comp 65, session 53, library 0.
- **"Compiled" and "inferred" are kept apart.** An inlined callee is inferred only. So an inferred instance at a dispatch tuple mostly ran inside its caller, but the walk cannot say that it did.
- **The caller** is read from the compiled code's edges. Where there is none, it is a test, a script or a call decided at run time, and the walk cannot tell which.

| Suite | Instances at a dispatch tuple, in fully typed modules | Refused by D |
|---|---|---|
| the ports' tests | 739 | 47 (16 compiled) |
| comp's tests, `pairs.jl`, `prog.jl` | 1290 | 10 (5 compiled) |
| the session (`target.jl`, `steps.jl`; `visit1.csv` has empty cells) | 938 | 44 (10 compiled) |
| the library's tests | 17 | 0 |

**Every refused group.** No refused binding is a box of a trait with a same-type operation.

| Where | Variable, bound to | Called by | By run | What to write instead |
|---|---|---|---|---|
| TableCore, the membership `Column{T} Vector{T}` (`:30`; its `nrows`, `cell`) | `T`: `Union{Missing, X}` for six `X`; `Any` | package, script | right | a second membership, `Column{Union{Missing,T}} Vector{Union{Missing,T}}`; for `Any` nothing works (1b.3) |
| TableCore `othersummary(c::Column{E})` (`:213`) | `E`: `Union{Missing, X}`, `Any` | package | right | no variable: `c::Column`, `Set{eltype(c)}()` |
| TableCore `rows`, `head`, `sortby` at `Table{S}` (`:114`, `:115`, `:149`) | `S = Any`, a tag that says "no schema"; no value has this type | test, script, package | right | a tag that is a concrete type |
| SortedMaps: two constructors, `valof`, `iterate` | `V = Union{Nothing, Float64}` | a script (`pairs.jl:66`), package | right | a second constructor at `Union{Nothing,V}`, or a way to say "any `V`" |
| TextTables `table(d::All{Keyed{K,V}, Reiterable{Pair{K,V}}})` (`:84`) | `V`, the same | a script | right | the same: the variable ties two traits and cannot go |
| TextTables `table(v::Indexable{T})` (`:91`) | `T = Union{Missing, Bool}` | a test or script | right | no variable: `T` is not used |

- **Right by run: all. Wrong by run: none.** For the ports and comp the suites' own assertions say so; `pairs.jl:66` prints the right table (`logs/walk/comp/pairs.log`, `ST table`); the session's steps give their results.
- **Three rows of `cell` and `nrows` at `T = Column`** are only inferred, from `Vector{Column}`. No run of them is known.
- **CSVCore already writes the two memberships** (`:38`, `:43`). Its variable stands under `CSVCell`, which no union with `Missing` joins.

**A parameter without a name is much more common.** `c::Column`, not `Column{T}`: 22 methods of TableCore, CSVCore and SortedMaps are used at a union there (one of them `typetext(T::Type)`, a type given as a value) (`ANONopen` rows), 101 rows in the ports' tests and 100 in the session. All are right by run. If D also held for these, no column with a missing cell could be used by any method, and a package would have no words for it. `<:` occurs at such a binding only in code that the library writes (`Dynamic{<:Positions}`).

**Ports with no mode** (ODECore, TraitIndexing, TraitNonlinearSolve, part of TraitTables) are outside the rule today. If they joined: `_partial(::Type{S})` and `in_form(::Type{X})` at a trait, `_nl_function(::Type{C})` and `_nl_jacobian` at a `UnionAll`, six functions of TraitIndexing at an abstract index type or a union, eight of TraitTables at `S = Any`.

**Memberships** (`MEMB` rows):

- *Of the package:* one, the row above.
- *Written by the library for a trait:* the box's and the wrapper's (`Dynamic{Z}` with `Z <: X`: `Z` is the trait itself), and a supertrait's (`CSVColumn{S} <: Column{S}` at a union). They stand in the package's module. D must leave them out, or no box is a member of its trait.
- *Base's containers in Base's traits, a union or an abstract element:* `Vector{Union{Missing,Bool}}` as `Indexable`; `SortedMap{String,Union{Nothing,Float64}}` as `Reiterable` and `Keyed`; `Vector{Shape}` as `Iterable` in one library test. None in the ports or the session. All right by run.

## 1b.2 Can a union still reach a checked method, where Base's memberships hold at every element type?

`dtrial/members.jl`, `logs/dtrial_members.log`, on the trial's Julia (1b.3). `Meters` and `Seconds` have a `+` each, and none between them. All of them pass their check.

| The method | at `Vector{Union{Meters,Seconds}}` | at a box of `Indexable{Union{…}}` |
|---|---|---|
| `named(c::Indexable{T}) where {T <: Additive}` | refused at the call | refused at the call |
| `inner(c::Indexable{T}) where {T}` | refused at the call | refused at the call |
| `anonymous(c::Indexable{<:Additive})`, `c[1] + c[2]` | **enters; `MethodError` at `+`** | **the same** |
| `anonvec(c::Vector{<:Additive})`, `c[1] + c[2]` | **enters; `MethodError` at `+`** | no member |
| `open_(c::Indexable) = inner(c)` | **enters; `MethodError` at `inner`** | **the same** |

- **Through a variable with a name: no.** The trait's parameter is bound through Base's membership, and the method then does not apply. So Base's memberships can stay as they are.
- **Through a parameter without a name: yes.** The check reads it at a stand-in, one type; the run brings two. This is so in form C as well.
- The trial's check marks every stand-in. If it marked only those of a named variable, `open_` would be refused by the lookup that is there. `anonymous` would not: there two values of one unnamed variable must be read as two types.

## 1b.3 The trial

`dtrial/trial.patch`: 39 added lines in `subtype.c` and `builtins.c`, of which 12 only find the mark, here a name that ends in `¹`. Only `libjulia-internal` is built again; the system image is the old one. `dtrial/library.patch`: 2 lines in the check, so that a stand-in's variable has the mark. `dtrial/probe.jl`, `logs/dtrial_probe.log`.

- **It does what was hoped.** With the mark on finding 1181's case, `usetwo(v)` at a `Vector{Union{Int,Float64}}` is "no method", in a script and in a checked caller. The check refuses all three ways of §5 (by a value, by a variable, by a constructor in braces) with its ordinary `nomethod` and no rule of its own.
- **The hint under the error misleads:** it proposes `@implement Col Vector{Union{…}}`.
- **Plain code:** Julia's tests `subtype`, `core`, `specificity`, `ambiguous` and `worlds` give the same counts with the trial, and the same 7 failures that the unchanged Julia has here (`logs/dtrial_jltests.log`). Without a mark each changed line takes the old branch.
- **Specificity:** the marked signature is under the unmarked one and not the reverse, so it is the more specific. `k(::Vector{T¹})` beside `k(::Vector)`: one type goes to the first, the rest to the second. No ambiguity.
- **`<:` between signatures:** marked under marked holds. This needs one more test: a `Vector{S}` with `S` free is one type at each `S`, which `is_leaf_bound` denies. And `jl_types_egal` must compare the mark: without it `plain <: marked` was true.
- **Inference:** at an argument known as `Vector` the method no longer covers the call, so a plain caller there may raise. That is right.
- **The caches:** `@nospecialize`, varargs and a call site at 80 types give the right method. The memo between type names (`reach_memo`) holds names only and is not touched. Whether a type is single never changes, so no edge is needed for it.
- **Images:** the ports' images, with marked methods, are written and loaded.

**The ports with the mark** on the named variables of TableCore, CSVCore and PlotCore (`dtrial/ports.sh`; tests of TraitTables, TraitCSV, TraitMakie, and `steps.jl`):

- **A, the marks alone** (`logs/dports_A.log`): TraitTables does not load. Its precompile code calls `sortby` at `Table{Any}`. TraitMakie's tests pass.
- **B, what the package writes instead** (`dtrial/ports_B.patch`, `logs/dports_B.log`): all three test suites pass, and `steps.jl` gives the same results as without the trial, missing cells included. The changes: one membership (4 lines), `othersummary` (2 lines), and the tag `NoSchema` for `Any` in 5 files.
- **Lost in B:** a column of `Any[1.0, "two", 3.0]`. One test of TraitTables describes such a column, and I took its 3 lines out. A membership of its own, `Column{Any} Vector{Any}`, is refused by the second net (rule 19, `logs/dports_B_any.log`): such cells have no `isless`.
- **One library check had to be stepped over** in B (`dtrial/library_B.patch`): the ownership check loses the bound of a variable inside `Union{Missing, T}`, because the meet of the two types does. The meet does so in plain Julia too.

## 1b.4 Where the rule could sit

Lines are my estimates, but for the trial's.

| Place | Lines | Plain code | What it does, and does not |
|---|---|---|---|
| **a mark on the `TypeVar`, read by `subtype.c`'s rule for concrete variables** | trial 39; for good about 100 in C, 15 in Julia's Julia code, 20 in the library's `where` | the same branches; the `TypeVar` gets a field, so images change | all of 1b.3. Each place that copies a variable must copy the mark: 33 calls of `jl_new_typevar` in C, about 30 of `TypeVar(` in Base and the compiler |
| **the diagonal rule as it is** | 0 | the same | it holds only where a variable stands twice and in no container. `Vector{T}` is never under it |
| **a bound** | – | – | impossible: a union is under a trait or an abstract type where each part is |
| **the library's lowering**: a test at the head of the body | about 15 | not touched | works for methods and constructors, folds away. The method still applies, so no other is chosen, and the checked caller sees a raise, not "no method". No help for memberships, which have no body |

**Nothing found makes D impossible.** Three things are not solved by the trial:

- **The box part of the predicate.** `subtype.c` would have to ask a trait's contract. One bit on the trait's type name, written at its declaration, would do. Not tried.
- **The meet of `Vector{T¹}` and `Vector{Union{Missing,X¹}}`.** It is `Vector{Missing}` alone. The trial says "none", which is too narrow there. Taking the second whole is sound, and then the package's two memberships are refused as two instances (`logs/dtrial_meet.log`). It needs the exact answer.
- **A type's own parameter that may be anything** (`V` of a dictionary, a tag, a type given as a value `::Type{S}`). A variable is the only way to name it. D needs a word for "any type here".

## 1b.5 Judgement

- **What the count says for and against.** D would have refused 101 instances in these suites, all right. It would have caught no wrong one, because there is none. Its gain is what the check may promise, not a fault found.
- **D for methods, constructors and memberships: my choice, with a word to opt out.** It is one rule at the place where the check already assumes it, and it holds in scripts. The price in the ports was small, and case B shows that missing cells keep working. *Open:* parameters without a name (1b.2); the three points of 1b.4; `Any` columns; a script's `Vector{Any}` is refused by a package's `f(v::Vector{T})`.
- **C, the check alone:** nothing changes at run time, and a script's `Vector{Any}` still works. *Open:* a script brings a union in as today and gets the error inside the package. It needs a rule for calls and one for each place where a value enters a trait-typed place (an argument, a field, a box, a store), some of them in Julia's code. It refuses the same right code: the table's missing columns enter by such a place.
- **D for memberships, C for calls:** *I would not take it.* It pays D's whole price in Julia, since the mark must work in both walks, and the table's price too. A script can still call `f(v::Vector{T})` or a constructor at a union, and Base's memberships still carry unions to a named variable.
- **In every form the unnamed parameter stays.** The next question is how the check reads `c::Column`: as one type, as today, or as a type that may be a union.

## What this instrument does not see

- Processes that a test starts itself (part of the library's tests, builds).
- A membership whose first use was in an image, and that no argument of an instance shows.
- Whether an inferred instance ran.
- The trial ran no build of a binary and no fully typed package of comp.

## To run

From the workspace root, each through `tools-local/onnode.sh`; the first lines of each script say how. `setup.sh`, `pre.sh`, then `calls.sh`, `prog.sh`, `probe.sh box|leak|maps`, `fix.sh`, `fix_run.sh`; `summary.sh` reads the logs. Scratch: `/p/tmp/$USER/tw/one`.

Part 1b: `setup2.sh`, `walks.sh [ports|comp|lib|session]`, `python3 -I walk_table.py logs/walk`. The trial: a copy of `wt/own-julia` in the scratch directory with `dtrial/trial.patch`; `dtrial/build.sh probe members`, `dtrial/ports.sh`, `dtrial/jltests.sh`. For `ports.sh` two copies of the ports: `droot` (`library.patch`, `ports_A.patch`) and `droot2` (`library.patch`, `library_B.patch`, `ports_B.patch`).

## Addendum (the main session, 2026-12-26): `@enforce_concrete_only` at a trait of containers

The user's question: a trait that says a container gives back exactly its element type, and whether the annotation for concrete types does it. `probes/uniform.jl`, `logs/uniform.log`: `@trait Uniform{T}` with `T = eltype(Self)`, `at(c, i::Int)::T` and `@enforce_concrete_only T`; beside it a method with the annotation on its `where` variable. Each reads two elements and gives them to `pick(a::T, b::T)`.

| At | The trait | The method |
|---|---|---|
| `Vector{Float64}` | runs | runs |
| `Vector{Any}`, `Vector{Real}` | refused: "the parameter T is Any, which is not concrete" | refused, the same reason |
| `Vector{Union{Int,Float64}}`, `Vector{Union{Missing,Float64}}` | **let through, `MethodError` in `pick`** | the same |

The annotation takes a union of at most four concrete types for concrete (traits §14). That is all that is missing. The refusal is an error at the member's first use: `<:` still says that the vector is a member.

## Addendum 2 (the main session, 2026-12-27): the count of part 1b with `Option` in the packages

The same walk on julia a7867d742d, TraitWorld e5f10ba, TraitTables 1167d9a, TraitCSV 6e96d88, TraitMakie 54c8492, TraitDifferentialEquations aecc5dc, experiments eedc4625a (`HEADS=… setup2.sh`, `WALK=walk-opt JTREE=opt-julia walks.sh`; `logs/walk-opt/`, `logs/walk_table-opt.log`). Every suite exits 0. `steps.jl` writes `Option{Float64}` in its schema.

| Instances with a named variable that is no single type | Before | With `Option` |
|---|---|---|
| all | 101 | 50 |
| a tag, no element type: `Table{Any}`, a table with no schema | 12 | 12 |
| `cell`, `nrows` at `T = Any` or `Column`, inferred only | 23 | 23 |
| **mixed elements** | **66** | **15** |

The 15: a `SortedMap` at `Union{Nothing,Float64}`, and its printing (8); `Union{Missing,String15}` (3), which TraitCSV's extension for InlineStrings still writes; a printed `Vector{Union{Missing,Bool}}` (2); a column of `Any` in a test (2). In the demonstration session none is left. Through a parameter without a name (`c::Column`) 13 instances are left in the ports' tests for 101, none in the session for 100.
