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
