# Review of stage `result` (E-1025): the rule first, then the code

Reviewed: julia f493fafdd4, TraitWorld 2d0ddaa, against julia f8d7124bbc, TraitWorld eee5c84. The reviewer did not build the stage. Every claim below rests on a probe of this review (`review/probe/`, its log in `review/logs/`), or says that it does not.

## The verdict

**The rule is right, with a change in whom it binds.**

- **Right:** a result that is not proved is no fault of a method. It is tested at the call, and refused only where it can never be within the declared one. At calls whose types are known the code does what the rule says: 2,100 random programs, 46,142 calls, none against the rule, and no value outside the type inference gives its call (`fuzz-result.log`).
- **The change:** a caller is bound today by *every module that was loaded when its image was built*. That makes an answer depend on the dependencies of dependencies, on extensions, and on how the package was loaded. Bind by what the caller itself says: **trait code is held to a trait where it calls the trait's own operation, or where its package uses the trait's package.** Nothing measured is lost by it.
- **What would show the rule itself wrong:** a program where a test that only the wide binding gives finds a fault that the narrow one lets through silently, in code someone wrote. None was found in the demonstration, where no kept test rests on the list.

Blocks the merge: 1219, with what §5 adds to it (1258); and 1257, as a fault the stage brings. Everything else is a line.

## 1. Whom a declared result binds (finding 1257)

The case: KnP says, wrongly, that `Vector{Any}` is a `Tbl`, whose `getindex` gives an `Int`. KnQ is a trait module whose `pick(v) = v[1]` names neither. Asked at `Any["a"]` (`q1_who.jl`, `q1_images.sh`).

| The same source of KnQ | Its answer |
|---|---|
| its dependency KnX does not use KnP | `"a"` |
| KnX gains the line `using KnP`, nothing else changes | `TypeError` |
| KnQ uses KnW; the session loads KnV, which brings KnW's extension with a wrong trait | `1.5` |
| KnQ gains `using KnV`, and never names the extension | `TypeError` |
| loaded from its image, KnP before or after it | `"a"` |
| loaded from its source (`__precompile__(false)`), KnP before it in `using` | `TypeError` |
| from its source, run once before `using KnP` | `"a"`, and `"a"` after |
| both packages in a system image | `"a"` from `pick(v)`, compiled in KnQ's package image; `TypeError` from `pick(v, 1)`, compiled in the session |
| a program compiled ahead | `"a"`, as from images |
| a trait module in `Main`, run before `using KnP` | `"a"`, and after it `"a"` from that method and `TypeError` from its neighbour |

- So the README's condition "the answer does not depend on what was loaded, or when" holds between package images only.
- It is finding 1163 by another way: a package that did nothing wrong breaks by what a third package says.
- The stage makes such claims possible: the base refuses `@implement Tbl Vector{Any}` (`q1_claim-base.log`).
- **And it is too narrow in one place.** KnP's own operation `gsz`, handed to KnQ's `each(f, x) = f(x)`, is not tested (`1.5`); handed to KnP's own function of the same text it raises.

**Is there a rule that needs no list?** Nearly.

1. **The trait's package owns the operation** (`area` of `Shape`): the call names the trait's package by the function it calls. Every trait method that calls it is bound. No list, no order of loading.
2. **The operation is another package's function** (Base's `length`): bound where the caller's package itself uses the trait's package. The image already records that: `requires` in the cache header, beside `required_modules`, which the stage reads.

| | asked for by its source | loaded when it was built |
|---|---|---|
| TraitTables | 1 | 15 |
| TraitCSV | 2 | 16 |
| TraitMakie | 2 | 53 |
| ODECore | 5 | 35 |
| TraitDifferentialEquations | 7 | 38 |

(`q1_lists-result.log`)

**What the change loses on the demonstration and an ODE** (`q1_rule-result.log`): nothing.
- 49 tests are kept at receivers not known by their trait. All 49 are in the trait's own package.
- Of the pieces of code that rest on an absence, 602 rest on one of the trait's own package, 591 on one of a trait that owns its operations, and at most 241 on one that only the list asks for. (A piece can be in two rows. The 241 is an upper bound: a trait with operations of both kinds counts there, and Base and Core count as two.)
- Not built here. In `Main`, code compiled before a `using` still keeps its answer; that `using` is then the user's own line.

**Against Chung** (arXiv 2310.16866, §4.3.2, §4.4; read in the thesis's text):
- A typed call is written `m(v) ::M t`: it is bound by the protocols of the table `M` its own body was checked against. That is the narrow binding: fixed with the code, whatever joins later. Untyped code is never bound.
- The test there stands only once a method was added after the check. Here it also stands where inference stops short, since Julia's inference is no checker. That is needed: 1010 has no later method.
- Protocols there are checked once, before the program runs, so nothing like the recorded absences exists. They are the price of memberships that join later, and they serve only the order of an error. They are not needed for a right type: the test and the type it gives are in one piece of code.

## 2. What is accepted now and was refused (finding 1260)

`q2_accepted-result.log`: seven methods in a package in no mode.

- **Lost: the message at the declaration, for the commonest mistake.** `pos(t, i) = findfirst(==(i), t.v)`, declared `Int`, infers `Union{Nothing, Int}`. So do a branch that returns `0` for a `Float64`, and a `missing`. `@implement` says nothing. The first search that finds nothing raises, maybe in another person's program.
- **The error at the call is enough to repair it.** It names the call, the method with its line, the member, the declaration and the value's type.
- **A tool already lists them:** `check_fully_typed(M)` reports "returns Union{Nothing, Int64}, outside the contract's Int64" in a module of no mode.
- **But the hint under the error names the wrong tool.** It says "`check_declared(M)` lists the methods of a module that break a declaration". For an operation that prints "0 methods within their declared signatures, 0 not".
- **So:** the hint names `check_fully_typed(M)`. Worth weighing: a note at `@implement`, no refusal, where inference finds a part of the result outside the declared one (`Nothing` beside `Int`). `Any` stays silent, since it says nothing of the method.
- **No error but the first:** `showerror` of a call in a plain module's closure is the bare "in typeassert, expected Int64" (§3, `compr2`, `sorted`). The README says such a call names the operation.

## 3. Where no test stands (finding 1259)

`q3_places-result.log`, `q3_later-result.log`: one wrong value, asked at 28 places.

| Trait code goes on with the wrong value | It raises |
|---|---|
| the operation handed on: `map(gsz, v)`, `gsz.(v)`, `mapreduce`, `identity ∘ gsz`, `invoke`, `invokelatest` | the call written out: loops, comprehensions, `map(x -> gsz(x), v)`, a task |
| a keyword that the method adds: `gsz(x; by = 1)`, **at the trait too** | |
| `Vector{Union{Held, NoMember}}`: one part of the union is no member | `Vector{Union{Held, Other}}`: both are |
| an element typed `Any`, `Real`, an abstract type or a family with members under it | `gsz.(v)` over a `Vector{Grow}` |
| a splat of a vector | a splat of a tuple |
| the top level of a trait module | |
| `foreach(s -> …, ss)` in a method of `Main` with a trait in its signature | a loop in the same method |

- **Yes, trait code can be led to a wrong answer, silently:** `sum(gsz.(v))` gives `1.5`. It is v1.13.2's answer, and memory is safe. So the rule as written ("gets a value within the declared result, or an error") is too strong.
- **More knowledge gives fewer tests:** `sum(gsz.(v))` raises over a `Vector{Grow}` and not over a `Vector{Held}`. That is 1010's shape at another place.
- **A later membership at an abstract argument is not "not always recorded": there is no test there, before or after.** In six of the seven cases tried, the same source compiled after the membership goes on too. So there the order does not matter.
- **The limit in one sentence:** *a declared result is tested at the calls a trait method writes itself, as `f(x)`, at values the compiler knows to be members; a function handed to another function is called by that one.* A user can learn the first half. "Knows to be members" is learnt only by being surprised, at a union above all.
- **What would close it,** each by itself, none needed for the merge:
  - a union split into its parts, as `declared_result_at` does already;
  - at a call left to dispatch, the same test with the run-time types. The call is slow already, and the advice of today calls it so. The README counts 65 such calls in the ports' own code.

## 4. The absences recorded (finding 1261)

`q4_later-result.log`, `q4_later-base.log`: after the demonstration's steps and an ODE. Times are compile times of one further run of all steps; one process each.

| What comes later | Stage | Base |
|---|---|---|
| four packages with members of their own types (ring buffers, sorted maps, uncertain numbers, numerics) | 4 pieces end, 0.0 s | 4 pieces, 0.0 s |
| `@implement Iterable Int` | 0 pieces, 0.0 s | 0, 0.0 s |
| `@implement Indexable String` | **45 pieces of 119,612, 0.36 s** | 0, 0.0 s |
| the first run of the steps, to compare | 0.47 s | 0.49 s |

- **The ordinary case costs nothing:** a package's memberships of its own types end nothing the base does not end.
- **At a type the code has met** the cost is real: three quarters of a first run, in the case tried. Only a pirate declares a common trait there, or a package extension that joins two packages already loaded.
- The pairs are 307 against 18. The most code rests on `FloatLike` at `Int64` (448) and `Keyed` at `Vector{Any}` (311). Nobody will declare the first.
- Not a reason to change the recording.

## 5. `held_result`, and where the widening belongs (1219, finding 1258)

`q5_held-result.log`, `q5_typed-result.log`, `q5_typed-result-wide.log`. `Ty` has `Type{Int}` for a member; `nx(x::Nx)::Tuple{Ty,Int}`.

- **The idea is right:** `Int isa Ty` holds and `(Int, 1) isa Tuple{Ty,Int}` does not, so the tuple must be asked otherwise.
- **A trait that gets such a member later: right.** The code that ran refuses `(Int, 1)` before and takes it after. At a boxed receiver it still raises (1219).
- **"Takes every type" is too much.** `(Float64, 1)`, no member, passes at a known receiver and at the trait. It raises from a `Vector{Nx}`. So a wrong value's fate depends on how the receiver is known.
- **The README's repair of 1219 would break right programs.** It widens in `declared_operation_result`, which the bounds check reads. Tried: with the widened result the check refuses `(t, n) = nx(p); nm(t)` and **every loop `for t in c::Iterable{Ty}`** ("no method for … `Type`"). Both pass today.
- **`@declare` has the same fault.** `df(x::Nx)::Tuple{Ty,Int}` passes the check of a fully typed module, and a right value raises at run.

**Where it belongs: in the test and in the type of the tuple, never in the declared result.**
- The declared result stays `Tuple{Ty,Int}` for everyone who reads it, the bounds check included.
- The test asks place by place: each element is of its place's type. `Int isa Ty` passes, `Float64 isa Ty` fails. Where the value is no `Tuple{Ty,Int}`, the builtin's slow path decides; the fast path is as now.
- The value after the test is a tuple whose *places* are `Ty` and `Int`, its own type `Tuple{Union{Ty,Type},Int}`. Inference has that form: `tuple_tfunc` gives it to `(Int, 1)` (a `PartialStruct`).
- One function for it, used by the three who make a test: `keep_declared_result`, the call at a receiver known by its trait, and the declared function's call. Not built here.
- The least that unblocks: widen `drt` where a session's call at a receiver known by its trait is typed, and not for the bounds check. It leaves "takes every type" standing, which then is a line.

Beside it: a fully typed package cannot write such a member at all (`nx(p::P) = (Int, 1)`: "returns Tuple{DataType, Int64}, outside the contract's Tuple{Ty2, Int64}"), and a package in no mode can. The place-by-place reading settles that too.

## 6. Before the member check at first use can go (finding 1262)

`q6_patterns-result.log`: the library's own check of a member, asked at a stand-in for each variable.

**First rule, a declared field is tested at its read: right, and needed.** The stage's trial shows a `String` read from `v::Int`. A field's type is known from the type, so a proved read costs nothing.

**Second rule, the pattern judged at its `@implement`: right in kind, and not yet exact.**
- Over the library, the ports and four packages of `comp`: 66 of 67 patterns pass at a stand-in. One is refused, `Iterators.Stateful` in `Iterable`: at a stand-in `eltype` gives `Any`, which is not proved and no fault. (Besides: 2 have no stand-in, 16 are of abstract types, 15 in sets without a contract of the library's.)
- Of the 17 wrong members of `firstuse.jl` it finds all that the check at first use finds, but for two: `@enforce_concrete_only`, since a stand-in is concrete, and a struct used before its `@implement`, which has no pattern.
- **It would contradict the stage's own rule.** It refuses `op(b::B) = b.v` of `B{T}`, declared `Int`. At `T = Int` that is right, so by the stage's rule it is not proved and no fault. So:
  - a claim about the type itself is judged for all its variables and refused: a missing method, an equation that gives another parameter, `iterstate`, `IteratorSize`, a supertrait's operations;
  - a result or a field that is within for some value of the variables is left to its test. It is refused only where no value of them can make it right. That is asked at the pattern, not at the stand-in;
  - an answer `Any` at a stand-in is not proved.

**Enough? Two holes stay.** Concreteness needs a place of its own. And an equation overloaded for one value of a variable goes unseen: the parameter is then wrong, silently. The README says the second.

**The least?** Yes: neither rule covers the other's cases.

## The code

Read for whether it does what the rule says. Besides the findings above:
- The mark, the split into call and test, the builtin's failing branch and the closed build's two cases do what the README says.
- `jl_module_knows` treats an image without a list as the system image: it knows all packages of that image (§1's row). With the narrow binding this case goes.
- The random programs cover calls at known types, at the trait, in loops, closures, splats, `try`, a union of two calls and calls passed through a function that is not inlined, for 19 declared results, with parameters.

## Findings, ready to paste

| ID | Finding | Blocks | Case |
|---|---|---|---|
| 1257 | **A declared result binds a package by every module loaded when its image was built.** So the same source answers otherwise when a dependency gains `using KnP`, when an extension of a dependency is triggered, when it is loaded from its source, and in a system image (there two answers in one process). And a trait's own operation handed to a package that does not know the trait is not tested. Proposal: bound where the trait's package owns the operation, or where the caller's package itself uses the trait's package (`requires` in the cache header). On the demonstration no kept test is lost. | yes: brought by the stage | `result/REVIEW.md` §1 |
| 1258 | **With 1219: the widening belongs in the test and the tuple's own type, not in the declared result.** In `declared_operation_result` it would make the bounds check refuse every loop over an `Iterable{Ty}` where `Ty` has a type for a member. `held_result` lets `(Float64, 1)` pass for `Tuple{Ty,Int}` at a known receiver; from a box it raises. `@declare` has 1219's fault too. Proposal: the test asks place by place. | with 1219 | §5 |
| 1259 | **The rule is stated too strongly.** Trait code goes on with a value outside the declared result at an operation handed to `map`, a broadcast or a reduction, at a keyword, at `Any` or an abstract type, and at a union with one part that is no member. Proposals: the sentence of §3 in the documents; a union split into its parts; a test by the run-time types at a call left to dispatch. | no | §3 |
| 1260 | `@implement` is silent at a method that infers `Union{Nothing,Int}` for a declared `Int`, which the base refused. The error at the call names all that is needed, but its hint sends the user to `check_declared(M)`, which prints "0 … 0 not" for an operation; `check_fully_typed(M)` lists it. In a closure of a plain module the error is still the bare `typeassert`. Proposal: the right tool in the hint; a note at `@implement` where a part of the result lies outside. | no | §2 |
| 1261 | A later membership of a common trait at a type that compiled code has met ends that code: `@implement Indexable String` after the demonstration, 45 pieces and 0.36 s of compilation, 0 on the base. Packages with members of their own types end nothing more than on the base. | no | §4 |
| 1262 | **Before the check at first use goes:** the pattern's judgement must refuse what is claimed for every value of its variables and leave to the test what holds at some. As the library's check stands, at a stand-in it refuses 1 of 67 patterns of the packages, a right one, and `op(b::B) = b.v` declared `Int`. `@enforce_concrete_only` is found by neither rule. | no | §6 |

## Not checked

- The stage's oracles, speed numbers and its count before the build were read, not run again. The cost of a kept test was not measured.
- Why the binaries grow by 38 to 49 kB.
- The narrow binding and the place-by-place test are proposals: neither is built.
- Threads: a package loaded while another thread infers.
- Patterns of abstract types at a stand-in (16), and the ports' test suites.

## How to run

- One probe: `A=result tools-local/onnode.sh -c 4 -m 24G -t 20:00 -- bash review/probe/run.sh q3_places.jl`; `WIDE=1 LOG=wide` for `q5_typed.jl`'s second log.
- Over the demonstration: `A=result|base tools-local/onnode.sh -c 14 -m 60G -t 1:30:00 -- bash review/probe/work.sh q4_later.jl` (also `q1_rule.jl`, `q6_patterns.jl`).
- `review/probe/q1_images.sh`, `review/probe/fuzz.sh 150` with `N=14`.
