# result (E-1020): a declared result is kept at the call

**The question:** can trait code rely on an operation's declared result everywhere, at known types too, without refusing a package whose method inference merely stopped proving?

## Part 1. Is the rule right? (written before the build)

**The rule as given:** code of a trait module that calls an operation gets a value inside the declared result, or an error that names the operation, the member and the method. Where inference proves it there is no test. Where it does not, the test is one type assertion. A method is refused at its definition or its load only where its result *cannot* be inside the declared one.

**The counts speak for it.** One call in the packages' own code would keep a test, and it runs once per `init` of an ODE.

### The count (`count/walk.jl`, `count/walks.sh`; `logs/count.log`)

Base: julia a7867d742d, TraitWorld e5f10ba. Every inferred instance of trait code is read again at the end of each process, and each call of an operation is classed. A count is of calls in instances, so one line of source counts once per instance.

| Suite | code | proved | known by its trait (tested today) | value not read | **not proved** | outside |
|---|---|---|---|---|---|---|
| the ports' tests | the ports' own | 10,453 | 777 | 60 | **1** | 0 |
| comp's packages and programs | the packages' own | 2,674 | 0 | 0 | **0** | 0 |
| the demonstration, two sessions | the ports' own | 4,145 | 349 | 13 | **0** | 0 |
| the library's tests | the tests' own | 313 | 142 | 0 | **0** | 0 |
| all of them | the library's | 126,931 | 380 | 0 | 2,320, in 33 methods | 0 |

- **The one:** `init_core` in `ODECore.init_ode` (`core.jl:1527`), inferred `Any`, declared `CoreIntegrator`.
- **"Value not read":** `ldiv!`, `draw!`, `step_interp!`, `save_discretes!` called for their effect. Julia's inference drops the type of a result that nothing reads. No value is taken, so no test is due.
- **The library's own 33 methods** ask `haskey(d, x)` or `get(d, x, nothing)` with an `x` typed `Any`. The call is a run-time site, its result `Any`. The declared result gives it a type (`Bool`), for one test of a value that is boxed already.
- **The cost on a loop:** none of the calls in `solve`'s loops or in `describe` keeps a test, so there is nothing to pay there. Part 2 measures it.
- **Outside: 0.** No package relies on a method that breaks its declaration.
- **No declared signature holds the call** (an argument typed `Any`): 65 calls in the ports' own code (their tests). The rule says nothing there, and the call is Julia's.

### The one place: at the call, by the compiler

| Place | Why, why not |
|---|---|
| **at the call, by the compiler: chosen** | It knows the call's types, so it knows the member, the declared result there, and whether inference proves it. A receiver known by its trait is tested there already (compiler §7.1). Plain code is untouched: the test is in the caller |
| in the forwarder | not on the path at a known type, where 1010 is |
| in the serving method | plain code's direct calls would change; a Base function serves members of several traits by one method |

**How:** inference types the call by the meet of the inferred and the declared result, and marks it. Before inlining, a marked call becomes two statements: the call as Julia infers it, and the test of its value. The test is a builtin with the call's arguments, so that its error can name them; its failing branch alone pays for them.

### Against Rust and Swift

- Rust and Swift check a method's body against the declared result where the method is written. A wrong method never compiles.
- Julia's inference is no type checker: it may stop at `Any` for a right method, and later methods change what it finds. So "wider" is no proof of a fault.
- **What we lose:** a method that returns `Union{Int,Float64}` for a declared `Int` is not reported at `@implement`. It is reported at the call that meets a `Float64`.
- **What stays at the definition:** a method that never returns within the declared result is refused there. In a fully typed package every unproved result is still a fault at the module's end, as in Rust.

### What the member check at first use finds beyond this

Only a member of a pattern (`@implement X Box{T} where T`) is checked at its first use. A member declared by itself is checked at its `@implement`, and that stays.

| What it finds at `Box{Int}` | Who says it without that check | When |
|---|---|---|
| a result outside or wider than the declared one | the test at the call | at the call that gets the value; never if it is right |
| no method for an operation | Julia's `MethodError`, with the library's hint | at the call |
| a declared field missing, or of another type | `getproperty` at the value: no such field; a wrong type: the declared field's own test where the value is known by its trait, **nobody at a known type** | at the read |
| a parameter that is not determined, or out of its bound | **nobody**: the instance is computed from the pattern | - |
| two sources that disagree on a parameter (field, equation, stated) | **nobody**; a result that depends on it fails its test | late |
| `@enforce_concrete_only` | **nobody** | - |
| `iterstate` or `IteratorSize` that does not fit | **nobody**; a wrong state fails in `iterate`'s own call | late |
| a supertrait's contract not met | as the rows above, for the supertrait's operations | at the call |
| a struct used before its `@implement` | **nobody** by name: the operation's `MethodError` | at the call |

So the rule replaces the check for results and for missing methods. For fields, parameters and concreteness it does not. Many of these can be judged from the pattern at its `@implement`, once. Part 3 says what each costs.

### Whose calls (mine)

- A method of a trait module or under `@facts`: always.
- A method with a trait in its signature, in any module: also. At the prompt `total(s::Shape) = area(s)` is trait code to its author.
- Not: plain code, also where trait code calls it (`map(area, v)`); a call whose arguments no declared signature holds.

## Part 2. The build

**State:** built, all nine oracles run once on the final heads. Not merged. The heads are in the logs' first lines.

- julia `result`: on `next` f8d7124bbc (with `tjoin`). TraitWorld `result`: on `unified` eee5c84. Experiments `result`: on `main` 0ce45e172.
- The base of every comparison is those three heads (`wt/tjoin-julia`, `wt/tjoin-root`).

### What the code does

- **Inference** (`keep_declared_result`): a call of an operation in trait code is typed by the meet of the inferred and the declared result. Where inference does not prove the result, the call is marked.
- **Before inlining** (`keep_results!`) a marked call becomes the call as Julia infers it, and the test `Core._declared_result(value, T, f, args...)`. Only the failing branch uses the arguments.
- **The error** names the call, the method that ran, the member, the trait and its declaration. A call at a receiver known by its trait raises the same error; it was a bare `typeassert` before.
- **In a closed build** the test is asserted and listed (`Core._declared_wider`). It is refused only where the result can never be within the declared one (`Core._declared_disjoint`).
- **A method is refused** at its `@implement`, its definition or its load only where its result can never be within the declared one (`_may_be_within`, TraitWorld).
- **What the code rests on is recorded:** the member's entries where it has the test, and the absence of an entry where a later one would give it the test.

### What the review of the found code changed

The code of part 1's builder had never been compiled. It built as it stood. These were wrong or missing:

| What | Why |
|---|---|
| **a caller is held only to the traits its module knows** (`jl_module_knows`, about 35 lines in C) | a package's wrong claim on a foreign type broke every trait module that reads such a value, and only in code compiled after both were loaded (gate n412) |
| trait code is asked of the method's own declaration, not of its compile policy | a trimmed build compiles nothing by facts, so a binary had no test at a known type and its value was typed `Any` (gate n413) |
| a splat's call is tested | the found code looked for an info that inference never gives (gate n410) |
| a call at a parametric trait records its absences position by position | a `UnionAll` signature recorded nothing: a membership declared later left the old code in force |
| an operation at a type known by a bound only, or at a box's type, is no member's | the trait itself and its box have no such operation (finding 754; gate n269) |
| the marks of a limited inference are kept; the error's context is a GC root; a splat's context reads only plain collections again | faults of the found code; the root was found by the static check |

### Choices made here (mine)

- **Whom a declared result binds.** Code of a module that declares the trait, or whose image was built with the trait's module. An image's list of modules is kept at its load. `Main` and a package being precompiled know all that is loaded. No image knows `Main`'s traits.
  - Rejected: an absence edge on every membership of a type (each new trait on `Vector` would end right code); the method's world age (depends on the order of loading).
- **Absences are recorded strictly**, for parametric traits too. The cost is below.
- **The fallback to the plain frame is gone** (open issue 157, GT-35): a result that is only not proved needs no second opinion.

### The conditions of the brief

| Condition | Result | Log |
|---|---|---|
| 1010: a wrong value raises with the operation, the member and the method, at a known type too | holds: a call, a splat, a boxed member, an operation at the type, a parameter's result | gate n410, `logs/gates-result-b4.log` |
| 1163: a later method of another owner breaks no package | holds: over images, in three orders of loading, in both settings. On the base 7 of its checks fail | gate n411; `logs/gates-base-b2.log` |
| the answer does not depend on what was loaded, or when | holds between packages and between `Main` and a package; limits below | gate n412 |
| plain code compiled and run as before | 131,839 joins and equalities answer as v1.13.2; `first.jl` runs SPEED_FIRST; the 17 run times are within PLAIN_RANGE of the base | `logs/speed.log` |
| fully typed packages | its own method that is not proved is **a fault** at the module's end, as before. Its call at the trait, where a member's method is not proved, is **settled by the test** | gate n413 |
| builds keep 0 refusals | a result not proved is asserted in the binary, and only one that can never be right is refused | gate n413; oracle `mbuilds` |
| `describe`, `solve`, a loop over a boxed member no slower | DESC | `logs/speed.log` |
| proved: no test, no cost | no test in the code of `direct(::Right)`; the loop runs as on the base | gate n410; `logs/speed.log` |
| not proved: one type assertion | ONE | `logs/speed.log` |

**What the records cost** (`probe/edges.sh`, `logs/edges.log`): after the demonstration's steps and an ODE, 1,129 of 112,205 pieces of code rest on an absence, against 52 of 112,014. The most are at `Keyed` (839), `FloatLike` (535) and `Indexable` (229). A later membership ends such code only at the recorded type.

### Changed expectations

| Where | Before | Now | Why |
|---|---|---|---|
| `test/core.jl` | `@implement KVec WideKget` refused ("wider") | accepted | the result is `Union{Int,Float64}`: not proved, no fault |
| `test/messages.jl` | `@implement MShape MAny` refused ("infers its result as Any, wider than …") | accepted; `mlabel(MAny(1))` raises with the names | the same |
| `test/messages.jl` | a later method with the result `Union{String,Float64}` refused | accepted, its call raises; one that always gives a `String` is refused with the same message | the same |
| `test/check_instances.jl` | `h3(::AF) = "s"` refused | accepted; refused once `h3(::F1)` gives a `String` too | the same: an `Int` was still possible |
| gate n35 | `op_direct`, `op_passed` raise in `typeassert` | they raise in the declared result | the call's error names the operation |
| gate n241's list | - | one question more, `keep_declared_result` | it is recorded |
| the hint under the error | "fully typed code took its result from the declared signature" | "the code that called it takes a result only within it" | trait code of every mode does |

### Limits

- **Where inference does not know the call's types, there is no test:** an argument typed `Any`, `invokelatest`, a splat of unknown length or of several tuple types, the interpreter. So whether a wrong value raises there depends on what inference knows.
- `map(area, v)` and a broadcast call the operation from Base's code: that is plain code's call, by part 1's choice.
- Code of `Main` knows the traits that are loaded when it is compiled. One that is loaded later binds it only where the code is compiled again.
- At an abstract argument type a later membership can not always be recorded.

### The oracles, on the final heads

ORACLES

### How to run

- Gates: `[A=base] [ALL=1] tools-local/onnode.sh -c 12 -m 80G -t 1:00:00 -- bash probe/gates.sh n410 n411 n412 n413`
- Speed and plain code: `N=3 tools-local/onnode.sh -c 4 -m 40G -t 1:30:00 -- bash probe/speed.sh`
- The records: `tools-local/onnode.sh -c 4 -m 30G -t 0:40:00 -- bash probe/edges.sh`
