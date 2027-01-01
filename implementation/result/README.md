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

**State:** ready to merge (2027-01-02): julia c0a5a52726 on `next` ad32c3a416, TraitWorld 5c1b041 on `unified` eee5c84, without `noread`. The second part, after the independent review ([REVIEW.md](REVIEW.md)), is part 2b, with the rule on signatures (finding 1280). The nine oracles, the stage's gates and the random programs pass on these heads. The numbers of part 2 are of the first part's heads (julia f493fafdd4, TraitWorld 2d0ddaa), but for the oracles.

- julia `result`: on `next` ad32c3a416 (with `tjoin` and `wrap`), +544 −58 lines. TraitWorld `result`: on `unified` eee5c84, +31 −32. Experiments `result`: on `main` bb8a49fba.
- The base of every comparison is `next` f8d7124bbc, before `wrap`, with the same library (`wt/tjoin-julia`, `wt/tjoin-root`).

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
| **a caller is held only to some traits**, not to all that are loaded (in its present form `jl_declared_result_binds`, the second part) | a package's wrong claim on a foreign type broke every trait module that reads such a value, and only in code compiled after both were loaded (gate n412) |
| trait code is asked of the method's own declaration, not of its compile policy | a trimmed build compiles nothing by facts, so a binary had no test at a known type and its value was typed `Any` (gate n413) |
| a splat's call is tested | the found code looked for an info that inference never gives (gate n410) |
| a call at a parametric trait records its absences position by position | a `UnionAll` signature recorded nothing: a membership declared later left the old code in force |
| an operation at a type known by a bound only, or at a box's type, is no member's | the trait itself and its box have no such operation (finding 754; gate n269) |
| what the declared types prove is asked first (`subtype_declared`), and only then whether a membership carries the answer | a loop over a `Vector` of a trait kept a test that the types settle: 98 needless ones in the demonstrators' code. The first run of the oracles showed it (`record`) |
| a tuple position that may hold a type is asked otherwise (in its present form the second part's) | a tuple that holds a type is a `Tuple{DataType,…}`, never a `Tuple{Type{Int},…}`. A right `iterate` over a vector of types was refused, and the fork of CSV did not load. The first run of the oracles showed it (`suites`) |
| the marks of a limited inference are kept; the error's context is a GC root; a splat's context reads only plain collections again | faults of the found code; the root was found by the static check |

### Choices made here (mine)

- **Whom a declared result binds:** the second part's rule, below. The first part bound a package by every module that was loaded when its image was built.
- **Absences are recorded strictly**, for parametric traits too. The cost is below.
- **The fallback to the plain frame is gone** (open issue 157, GT-35): a result that is only not proved needs no second opinion.

### The conditions of the brief

| Condition | Result | Log |
|---|---|---|
| 1010: a wrong value raises with the operation, the member and the method, at a known type too | holds: a call, a splat, a boxed member, an operation at the type, a parameter's result | gate n410, `logs/gates-result-b5.log` |
| 1163: a later method of another owner breaks no package | holds: over images, in three orders of loading, in both settings. On the base 7 of its checks fail | gate n411; `logs/gates-base-b2.log` |
| the answer does not depend on what was loaded, or when | holds since the second part, for every way of loading; in `Main` the user's own `using` counts from then on | gates n412, n431 to n433 |
| plain code compiled and run as before | 131,839 joins and equalities answer as v1.13.2; `first.jl` prints what v1.13.2 prints but for the candidates a `MethodError` lists, as on the base, and runs 19,920 M instructions, 19,930 on the base; of 19 run times 17 are within 0.89 to 1.09 of the base; the other two below | `logs/speed.log` |
| fully typed packages | its own method that is not proved is **a fault** at the module's end, as before. Its call at the trait, where a member's method is not proved, is **settled by the test** | gate n413 |
| builds keep 0 refusals | a result not proved is asserted in the binary, and only one that can never be right is refused | gate n413; oracle `mbuilds` |
| `describe`, `solve`, a loop over a boxed member no slower | `describe` of 100,000 rows 2,688 µs (base 2,686); `solve` 13.94 µs (13.90); the loop 1.198 ns each (1.186) | `logs/speed.log` |
| proved: no test, no cost | no test in the code of `direct(::Right)`; the loop runs as on the base | gate n410; `logs/speed.log` |
| not proved: one type assertion | 0.888 ns each; the same read and assertion written by hand 0.908; on the base, where the value stays `Any`, 13.1 | `logs/speed.log` |

**What the records cost** (`probe/edges.sh`, `logs/edges.log`): after the demonstration's steps and an ODE, 1,138 of 112,149 pieces of code rest on an absence, against 52 of 112,014. The most are at `Keyed` (839), `FloatLike` (535) and `Indexable` (229). A later membership ends such code only at the recorded type.

**Two run times outside that range are noise.** `coalesce.(union, 0)` is at 0.63 of the base; it was at 1.05 on build 59d42459f3. `==`, a known type beside `Any`, is at 1.43, and was at 0.68 there. Six processes of each gave 12.4 to 28.5 ns on the base and 12.8 to 27.4 on the stage (`logs/plain-repeat.log`). v1.13.2 has 4.3 there: that is `tjoin`'s, not this stage's.

### Changed expectations

| Where | Before | Now | Why |
|---|---|---|---|
| `test/core.jl` | `@implement KVec WideKget` refused ("wider") | accepted | the result is `Union{Int,Float64}`: not proved, no fault |
| `test/messages.jl` | `@implement MShape MAny` refused ("infers its result as Any, wider than …") | accepted; `mlabel(MAny(1))` raises with the names | the same |
| `test/messages.jl` | a later method with the result `Union{String,Float64}` refused | accepted, its call raises; one that always gives a `String` is refused with the same message | the same |
| `test/check_instances.jl` | `h3(::AF) = "s"` refused | accepted; refused once `h3(::F1)` gives a `String` too | the same: an `Int` was still possible |
| gate n35 | `op_direct`, `op_passed` raise in `typeassert` | they raise in the declared result | the call's error names the operation |
| the hint under the error | "fully typed code took its result from the declared signature" | "the code that called it takes a result only within it" | trait code of every mode does |
| the note on a build's asserted results | where it returns outside it, the binary raises `TypeError` "and a session returns the value" | "as trait code does in a session" | the session has the test too |
| `tools/oracles/known.txt`, the 16 items of `_declared_context` | the line number 1183 | any line of `errorshow.jl` | the line moved |
| the hint under an operation's error (part 2b) | `check_declared(M)` | `check_fully_typed(M)` | that is the tool that lists the operation (finding 1260) |
| gate n410, a loop over a `Vector{Ty}`, `Ty` with a type for a member (part 2b) | no test | a test at each `iterate` | the first part's `Ty` place took every type. No tuple's type states such an element, so inference does not prove it. Other traits' loops have no test, as before |

### Limits

- **A declared result is tested at the calls a trait method writes itself, as `f(x)`, at values the compiler knows to be members; a function handed to another function is called by that one** (the review's sentence, §3; finding 1259). So trait code can go on with a wrong value:
  - at an argument typed `Any`, `Real` or an abstract type, at a union with a part that is no member, at a keyword the method adds;
  - in `invokelatest`, a splat of a vector, the interpreter.
- `map(area, v)` and a broadcast call the operation from Base's code: that is plain code's call, by part 1's choice.
- Code of `Main` compiled before a `using` keeps its answer; compiled after it, it is bound.
- At an abstract argument type a later membership can not always be recorded.
- `positive_fold_blocked` calls some answers a membership's that the declared types prove: `Union{Nothing,Tuple{X,Int}} <: Union{Nothing,Tuple{X,Any}}`. The stage asks the declared types first; its other callers do not.

### The oracles

`implementation/oracle-runs/result/summary.md`: the heads to merge, julia c0a5a52726 and TraitWorld 5c1b041. The reference is `oracle-runs/wrap2`.

| Oracle | Result |
|---|---|
| corpus | 479 of 484; the 5 known |
| gates | 361 passed, 2 known (n75, n130). n410 to n413 and n430 to n433 are new |
| lib | 29 of 29 |
| suites | TraitDifferentialEquations and the forks pass; ndport has its 2 known |
| mbuilds | 4 builds, 0 errors, outputs equal, PNG equal |
| base | 2 known |
| scan | known |
| record | nothing unexpected: 505 known items, `wrap2`'s 509 without its 4 calls of `Core._declared_result`, which the stage's record reads as a call of the compiler's own |
| sagc | 14 files, 0 findings |

- The first part ran them on its own heads, with the same verdicts. Its first run, on julia d2df52a4d2, showed the two faults of the stage that the table above names.
- **The binaries are 47 to 66 kB larger than `wrap2`'s**, 0.7 to 1.0 %: the ODE's 6,677,288 → 6,742,816 bytes (`mbuilds.txt` of both runs). The cause was not examined.

## Part 2b. After the independent review

[REVIEW.md](REVIEW.md) found the rule right and two faults of the stage (findings 1257; 1258 with 1219). The main session made both choices below; **they are marked "mine" as its and mine**. The numbers above are of the first part's heads.

### Whom a declared result binds

Trait code is bound by a trait's declared result
- **where the trait's own package owns the operation it calls** (`area` of `Shape`): always, in any package, with no list;
- **where the operation is another package's function** (Base's `length`): where the caller's own package uses the trait's package, and in a method whose own signature names the trait (finding 1280, mine, as the main session's choice). Base's own traits bind everyone, since every module uses Base.

All three are what the caller's source says. A trait is not passed on through the packages' dependencies: then a dependency that gains a `using` would change another package's answer.

What counts as use (`jl_declared_result_binds`, `jl_package_uses`, `datatype.c`):
- **A `using` or `import` of the package in any form, written in any module of the caller's package.** `using P: x` counts. A submodule's counts for the whole package, as the cache header's `requires` does.
- **A package extension is a package of its own.** It is bound by what it says itself, and its parent by nothing it says. A trait declared in an extension is used by nobody, since nobody can say `using` of it: it binds the extension, and who calls the extension's own operations.
- **`Main` is one package:** the session's own `using`s, in any module made in it. A package that another one loads does not count.
- **How it is known:** noted where a module asks for a package (Base's `require`), so the same from an image and from source. An image keeps its own packages' uses, and a system image all packages'. `Main`'s are in no image: the script that builds a system image may say `using P` there, and a session from that image says its own (gate n432). The list of everything loaded at the build is gone.

What counts as named (`names_set`, `datatype.c`; gate n433):
- **The trait, or a trait declared below it, in any position of the signature:** `v::Tbl`, `where {T<:Tbl}`, `Vector{<:Tbl}`, `Union{Nothing,Tbl}`, `Type{<:Tbl}`, `All{Tbl,Other}`, `v::Tbl...`, a method with keywords or defaults. `v::Sub` names `Tbl` where `Sub <: Tbl` is declared. A trait above it does not count, nor a membership that joins later.
  - `@trait Sub <: Tbl` is stored as a membership of `Sub` that `Sub`'s own package declares; its supertype is `Any`. So "declared below" is read from those entries (`declared_below`), and another package's `@implement Tbl Oth` is none. The first build read the supertype, and gate n433 showed it.
- **Why it is needed:** `UmP` declares `Tbl`, `UmU` uses it and hands it on, `UmQ` says `using UmU` only. Without this rule `pick(v::Tbl) = v[1]` in `UmQ` let a wrong value pass at a known type and raised from a box (`probe/umbrella.jl`).
- **A type whose own bound names the trait counts too:** `f(w::W)` for `struct W{X<:Tbl}`. Julia can not tell `W` from `W{X} where X<:Tbl`.
- **Limit: a closure is a method of its own.** One written inside `pick(v::Tbl)` has a signature that names nothing, so at a known type it goes by the `using`s. Where the code for the trait itself runs, its receiver's trait holds it. No cheap and exact way is seen: the closure's method does not know the method it is written in, and lowering would have to record it.

### A tuple that holds a type

`(Int, 1)` is a `Tuple{DataType,Int}`, and so no `Tuple{Ty,Int}` at a trait `Ty` with `Type{Int}` for a member.
- **The test asks place by place** (`jl_result_within`, `builtins.c`): where the value's own type is outside, its elements are asked as dispatch asks a call's arguments, `Tuple{Type{Int},Int} <: Tuple{Ty,Int}`. So `(Float64, 1)` is refused.
- **The value after it is a tuple whose places keep their declared types** (`held_result`): its own type is `Tuple{Union{Ty,Type},Int}`, its places `Ty` and `Int`. In a union (`iterate`'s result) Julia's lattice keeps no places, so there a place is `Union{Ty,Type}`.
- **The bounds check reads the result as it is declared** (`held_result(interp, …)`: an inference that compiles nothing takes the declared type). Else `for t in c::Iterable{Ty}; nm(t)` is refused ("no method for … `Type`"): the first build of this part did that.
- **One function** for a call at known types, at a receiver known by its trait, and of a declared function. `declared_operation_result` and the bounds check are unchanged.
- **The fast path is as before.** Only a value whose own type is outside is asked by places.

### Two things the new gates found in the first build of this part

- The loop above, refused by the bounds check (gate n430, the review's `q5_typed.jl`).
- **`Base`'s parent module is `Main`.** So the outermost module of `getindex`'s type was `Main`, and a trait declared in `Main` bound every package at Base's operations (gate n412). `package_root` keeps Base and Core for themselves.

### The hint

Under the error of an operation the hint names `check_fully_typed(M)`, which lists it; `check_declared(M)` did not (finding 1260).

### The checks

On julia c0a5a52726 and TraitWorld 5c1b041, the heads to merge; the logs are in `logs/part2/`. `typeloop-result.log` and `whohastypes.log` are of abcf9e7539, before the rule on signatures.

| Check | Result | Log |
|---|---|---|
| every row of the review's §1 gives one answer: from an image, from source, in a system image, with an extension, with a dependency that gains a `using`, compiled ahead | holds, in both settings | gates n431, n432; `q1_who-result.log` |
| a method whose signature names the trait, at 13 positions, has one answer at a known type and from a box: from an image, from source, in three orders of loading, in `Main`, after a membership that joins later; `bare` as before | holds, in both settings | gate n433; `umbrella.log` |
| `Main` of a session from a system image whose script said `using KnP` in `Main` | not bound until it says so itself | gate n432 |
| KnP's `gsz` handed to KnQ's `each(f, x)` | tested | gate n431; `q1_who-result.log` |
| no kept test is lost on the demonstration | 154 at a receiver known by its trait and 49 in the trait's own package, as in the review's count; 4 more, where the trait's package owns the operation. The rule on signatures adds none: it binds nothing there that the two others do not | `q1_rule-result.log` |
| `(Float64, 1)` is refused and `(Int, 1)` passes, known, at the trait, from a box, at a declared function | holds | gate n430 |
| `for t in c::Iterable{Ty}` and `(t, n) = nx(p); nm(t)` pass the bounds check, and run | holds | gate n430; `q5_typed-result.log` |
| random results and values against a model, the same code asked again after each of three memberships (new, `probe/places_random.jl`) | 20 seeds of 40 programs, 307,200 answers, 0 wrong; with a wrong model it finds 116 in 3,840 | `places.log` |
| the reviewers' random programs | 2,100 programs, 46,142 calls, 0 not as the rule says | `fuzz.log` |
| speed, by turns with the base before `wrap` | `describe` 2,694 µs (2,702), `solve` 13.69 µs (13.79), a loop over boxed members 1.213 ns each (1.193), a result not proved 0.91 (13.2); plain code answers the 131,839 questions as v1.13.2, `first.jl` 19,910 M instructions on both; its run times are 0.61 to 1.06 of the base's. Comparisons of `Any` are 3 to 6 % slower; `wrap` measured 4 % on `==` for itself, and the two are not separated here | `speed.log` |
| gates n241, n269, n35, n351 to n356, n410 to n413, n41, n420 to n424, n43, n430 to n433 | pass, product and `all`; n35 under `all` has the 10 failures it has on the base too | `gates.log`, `../gates-base-n35.log` |

### What the place-by-place test costs (finding 1282)

A loop of trait code over a container of a trait **that has a type for a member** tests each element. Inference does not prove it: in `iterate`'s union the tuple's places are lost, and its type says `Union{Ty,Type}`, which is also the type of a wrong element.

| ns per element (`probe/typeloop.jl`, `typeloop-{base,result}.log`) | Base | Stage |
|---|---|---|
| `Vector{Ty}`, elements are types: counted; one call each | 0.4; 38 | 933; 1,016 |
| `Vector{Ty}`, elements are structs | 0.4; 35 | 376; 479 |
| `Vector{No}`, a trait with no type for a member | 0.4; 1.2 | 0.4; 0.8 |

- **No trait of the library or of the demonstrators has a type for a member** (59 traits asked, `whohastypes.log`). So their loops pay nothing.
- Most of the cost is that the tuple is made, which the loop else leaves out.
- **Proposal, not built:** the callee's inferred result keeps its places through a union, as the test reads them (`places_type` joined over its `return`s). Then the loop is proved and the test is gone. The other way, to let such a place pass, lets a wrong value through at a known receiver only, which the review refused.

### Not now

Finding 1259's union split and its test at a call left to dispatch; 1261; 1262.
## Part 3. A trial: without the check of a member at its first use

**What it is:** a table for a decision, no part of the stage. The library without that check is TraitWorld's branch `result-nocheck` (90ad241, not for merging); the runtime's hook is then not set. Whether to delete it waits for the user's word. Log: `logs/nocheck.log`; cases `probe/firstuse.jl`.

**Which members:** those of a pattern (`@implement P B{T} where T`) and the concrete types under an abstract member. A member declared by itself is checked at its `@implement` in both.

### What goes

| | |
|---|---|
| TraitWorld | 176 lines |
| Julia's runtime, `gf.c` | about 1,650 of 13,749 lines, in 73 functions: the queue, the states, the waiting of tasks, the ending of code that used a failed member. **Counted, not deleted** (`logs/reach.log`) |
| Julia's compiler | a further 60 lines or so at some 30 places (`member_check_answer`, `MemberLeftInfo`); not counted exactly |
| a first call at a new member | 0.260 → 0.016 ms, one operation of a trait of six; 3.30 → 3.11 ms, all six and a field |
| the first `describe`, the first `solve` | 0.003 s and 0.054 s in both: the images keep their checks |
| wrong refusals | `f(x::HasTLength{Int}) = …` at `Base.OneTo{Int128}` is refused today also where `f` never asks the length |

### What a user loses

| A wrong member `B{String}` | With the check, at its first use | Without |
|---|---|---|
| a result outside the declared one | refused, with the method's inferred result | **as good:** the call raises and names the operation, the member, the method, the declaration |
| no method for an operation that is called | refused: "no method serves op(x::P)::Int" | **as good:** `MethodError`, with the hint "`op` is declared `op(x::P)::Int` by P" |
| the same, under an abstract member | refused | as good: the same |
| a struct used before its `@implement` | refused, names the missing `@implement` | worse: a `MethodError` without a hint |
| no method for an operation that this use does not call | refused | **nothing is said** until a call needs it |
| a supertrait's operation missing | refused | nothing, until it is called |
| a declared field stored with another type | refused | **nothing: `x.v` gives a `String` where `v::Int` is declared** |
| two sources that disagree on a parameter | refused | nothing: the parameter is the stated one, the field has another type |
| an equation that gives another parameter | refused | nothing: the stated one is believed |
| `iterate`'s state outside `iterstate` | refused | nothing |
| `HasTLength` where `IteratorSize` is `SizeUnknown` | refused | nothing |
| `@enforce_concrete_only` | refused | nothing |
| a later method that breaks a member already used | the definition is refused | **said at the call only,** by the declared result |
| a parameter out of its bound | no member, in both | the same |
| a parameter that nothing determines | refused at the `@implement`, in both | the same |

The last two correct part 1's table: nobody needs the first use for them.

### What it says (mine)

- **The declared result replaces the check for results and for missing methods.** These are the two that show at a call.
- **It does not for what is no call:** fields, equations, `iterstate`, concreteness. Deleting the check alone would let a wrong value through, silently.
- **A deletion therefore needs two rules first** (proposals, not built):
  - a declared field is kept at its read, as a result is at its call: the same test, the same place;
  - the pattern itself is judged at its `@implement`, at a stand-in for each variable, as a type under Julia's abstract containers is already (`_check_container`, `check.jl`). A fault that only some values of a variable have (`eltype` overloaded for one `T`) would still pass there.
- **The tests and gates that ask for the check:** 5 of the library's 29 test files fail without it (acceptance, basetraits, core, declared, recheck), and 27 of 309 gates besides the 2 known ones (`logs/gates-nocheck.log`): n72, n122 to n126, n131, n136 to n145, n155, n157, n158, n178, n179, n220, n262, n269, n382, n410. Those read expect an `ImplementError` and get the errors above, or nothing; not every one was read.

### How to run

- Gates: `[A=base] [ALL=1] tools-local/onnode.sh -c 12 -m 80G -t 1:00:00 -- bash probe/gates.sh n410 n411 n412 n413`
- Speed and plain code: `N=3 tools-local/onnode.sh -c 4 -m 40G -t 1:30:00 -- bash probe/speed.sh`
- The records: `tools-local/onnode.sh -c 4 -m 30G -t 0:40:00 -- bash probe/edges.sh`
- The trial (first `git worktree add wt/result-nocheck-tw result-nocheck` in TraitWorld): `GATES=1 N=5 tools-local/onnode.sh -c 20 -m 120G -t 1:30:00 -- bash probe/nocheck.sh`
