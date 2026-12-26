# one (E-1015), part 1: which calls bind a type variable to no single type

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

## To run

From the workspace root, each through `tools-local/onnode.sh`; the first lines of each script say how. `setup.sh`, `pre.sh`, then `calls.sh`, `prog.sh`, `probe.sh box|leak|maps`, `fix.sh`, `fix_run.sh`; `summary.sh` reads the logs. Scratch: `/p/tmp/$USER/tw/one`.
