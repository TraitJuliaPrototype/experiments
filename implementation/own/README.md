# own (E-1009): a value is compiled for its own type, and a function's owner says whose its methods are

Two rules of the design, with what follows from them.
- **Part 1.** A value is compiled for its own type unless someone writes that it is dynamic. A library writes it at its entry, `default_dynamic(X, m)`. The caller's `compiled_for(m)` has the last word. No annotation changes what a method is compiled for.
- **Part 2.** A function's owner declares which of its arguments make a method somebody's own. Owner-only is the case with none. Base declares it for its container functions, and with it states what they return at its own containers. A package's check then needs Julia's code at far fewer calls.

**Base of the comparison:** julia `next` b0e918e1c4, TraitWorld `unified` 26920e2 (before stage `sole`) for the runs of cost, 6abfa9a (after it) for the diffs. **Built:** julia `own` 6ae09a5637, TraitWorld `own` 4a29fc0, TraitDifferentialEquations aecc5dc, TraitTables 0d513fd, TraitCSV 932bb3f, TraitMakie 4afcfe0.

The runs of cost were made on julia df4db61daa and earlier library heads (each log names its own). What came after:
- *Julia, two commits:* two rows of Base taken out, and a declared result read more precisely in fully typed code.
- *The library, four commits:* the check; in what runs, only that a value of two traits enters as itself.

Plain code, the entries and the oracles were run on the built heads.

All times are of one compute node, base and own by turns, unless a row says otherwise. "Product" is the setting users have; "`all`" is `--compile-by-facts=all`.

# Results

| Condition of the brief | Result | Logs |
|---|---|---|
| Nine tenths of the entries lost without reading Julia's code come back | **Met: 171 of 187, 91.4 %.** Of 657 entries, 635 pass without reading (464 before). With reading 651 pass, as before. No entry that passed is lost. The 16 are listed below | `logs/entries.log`, `logs/passes/`; `passes.sh`, `entries.py` |
| No method of an upstream package lies within a row and breaks it | **Met for the new rows.** 184 rows, 1,641 methods within. 18 return certainly another type: all are of `show` and `showerror`, older rows. None is at a row of `Vector`, `Array` or `Dict` | `logs/census-base.log` |
| Nobody upstream is refused by what counts as ownership | **Met.** Each function's mask leaves every package the owner of the methods it has. 69,901 methods read, 4,769 of these functions | `logs/census-args.log` |
| Upstream's packages load and run as before | **Met.** CSV, DataFrames, CairoMakie, OrdinaryDiffEqTsit5, with the library loaded first and without it: each small program prints the same. 1,012 methods by nobody's right in both | `logs/upstream.log` |
| Plain code within 1 % in the product setting | **Met.** 13 programs, instructions a call. The six steady ones -2.4 to +0.2 %. The other seven spread by up to a third between runs of one build at 20 calls, so they were counted again at 100: -3.9 to +0.5 % (`w_small_union`, 0.16 million instructions, -11 %) | `logs/plaincount-final.log`, `logs/plaincount-long.log`; earlier heads: `logs/plaincount.log`, `-again.log` |
| The advice given today keeps working (`tips.sh`) | **Met.** Every tip within 0.93 to 1.07 of plain Julia. (Dispatch over an abstract vector, advised against, is 34 times slower under `all`, as before) | `logs/advice-tips.log` |
| ... and with traits (`traits.sh`) | **Better.** `f::Callable{Tuple{Float64},Float64}` in a loop of 1,000: 20,154 to 818 ns, against 787 for `f::F` | `logs/advice-traits.log` |
| A box of a `Callable` costs what another trait's does | **Nearer.** 17.3 to 8.1 ns a call, 32 to 0 bytes. Another trait's: 5.8 | `logs/box.log` |
| No stale code (the random programs of earlier reviews) | **Met.** `edge-rand` 0 of 22,152 calls, with images 0 of 47,856; `drops-rand` 0 of 12,000, with images 0 of 43,200; `late` 0 of 394,621 in the product setting and 0 of 397,140 under `all`. Program 25's images crash in `late`, as in stage `late`'s own final log | `logs/random/`; `random.sh` |
| The nine oracles without a new failure | **Met.** Corpus 479 of 484 and 5 known; gates 338 of 340 (n75, n130 known); the library's tests 29 of 29; binaries, `sagc`: pass; suites, base, scan, record: known items only. ("+dirty" there: logs and this file) | `../oracle-runs/own/summary.md` |
| The packages' own tests | **Met.** TraitDifferentialEquations, TraitTables, TraitCSV, TraitMakie, NetworkDynamics' port: all pass on the built heads | `logs/ports/` |
| Binaries | Built with no error, equal output. +0.1 to +1.0 % in size, see "Costs" | `../oracle-runs/own/mbuilds.txt` |

# Part 1: what a library and its caller write

- `f(m::Model, x) = _f(default_dynamic(Model, m), x)`: the entry of a library that wants one compiled code for every model. A plain member becomes the box `Dynamic{Model}`. A box, and a value of `compiled_for`, come back as they are. All of it is dispatch: nothing is decided at run time.
- `solve(compiled_for(m), x)`: the caller wants code for the model's own type, and gets it down to the inner loop.
- Two traits: `default_dynamic(All{X, Y}, m)`. Several arguments, or keywords: one call for each. Varargs: `map(m -> default_dynamic(X, m), ms)`. A trait with a parameter: `f(c::Column{T}) where {T} = _f(default_dynamic(Column{T}, c))`.
- `f::Callable{A, S}` takes the function as it is. Its signature is checked once, where it enters.
- `Vector{Dynamic{X}}` boxes every item it is given, a value of `compiled_for` too: storage has one type. So `compiled_for` does not reach through a container.
- A value from an untyped place gets its trait first: `default_dynamic(X, m::X)`. At `m::Any` the call is refused by the check and by the build alike.

`compiled_for` is tested to reach the inner code from every entry of TraitDifferentialEquations, TraitTables and TraitMakie (their test suites; gate n367 for the library).

## Costs against the present default

Milliseconds, new instances in brackets (`logs/costs-merged.log`, product setting; NetworkDynamics from `logs/costs.log`, before `sole` was merged).

| | base | own |
|---|---|---|
| ODE, `Tsit5`, first solve | 21.6 (7) | 30.4 (7) |
| a second right-hand side | 17.1 (3) | 24.0 (3) |
| a third, of other types | 64.5 (3) | 72.3 (3) |
| `Rodas5`, first; a second right-hand side | 16.2 (1); 63.9 (3) | 15.0 (1); 68.1 (3) |
| a callback, first; a second one | 24.6 (5); 28.7 (11) | 53.1 (10); 38.8 (13) |
| Lorenz, ns a call of the right-hand side | 92.5 | 96.2 |
| NetworkDynamics, a network, first; a second model | 903 (90); 216 (17) | 900 (92); 215 (17) |
| the same by functions | 299 (25); 234 (23) | 302 (26); 235 (24) |
| the one-session program, all inputs, median of 3 | 4.12 s, 114 instances | 4.09 s, 115 |
| the same under `all` | 3.30 s, 186 | 3.25 s, 172 |
| binaries: table; report; plot; ode, bytes | 4,775,624; 7,261,472; 6,766,272; 6,781,360 | 4,825,200; 7,300,544; 6,818,840; 6,787,648 (+1.0, +0.5, +0.8, +0.1 %) |

**The rises and their causes** (traces of the compiles):
- *7 to 9 ms for each right-hand side:* `ODEProblem`'s constructor is compiled for each function, 7.2 to 14.5 ms. It holds the check of the function's signature, which stood in a forwarding method before. No entry lacks `default_dynamic`.
- *28 ms at the first callback, 10 at the next:* a call of a boxed function goes through a table of pointers, one entry for each function and signature. Making an entry compiles about 9 ms of code. 14 of the first 20 ms are a generator of Base's compiled again in each session. Base does that at the first pointer of any trait, before this stage too: finding 1107. The call itself is twice as fast for it.

## What each package changed

| | source | tests and all |
|---|---|---|
| TraitDifferentialEquations | +88 -83 in 8 files: ODECore's entries, `TraitNonlinearSolve`'s problems | +154 -85 in 11 files |
| TraitTables | +1 -1 | +2 -2 |
| TraitCSV | +1 -1 | +1 -1 |
| TraitMakie, TraitReport | 0 | 0 |
| NetworkDynamics | +6 -10 in 3 files | +49 -10 in 4 files |

(Against the packages as merged by `sole`. NetworkDynamics' port has no branch to push to: its change is `NetworkDynamics-0f40381.patch`.)

## What is gone

- **In all:** Julia +261 -258 lines in 19 files. The library's `src/` +1,059 -816: 28,470 to 28,713 lines. Part 1 takes lines away; part 2's `rows.jl` (446 lines) is more than that.
- **Library:** `src/erasing.jl`, 547 lines (`erases`, `@default_dynamic`, `_erasing_trait`, `_expand_definition`, `_wrapper_entry`, `_forwarder_code`, `_is_forwarder`, `_kept_forms`, `_member_fixes_open`, `_input_positions`, `_box_formable`, `_limits_below`, `_box_end`, `_above_plain`, `_replace_var!`). In its place `entering.jl`, 234 lines. In `bounds.jl`: `is_forwarder`, `at_kept`, `kept_of`.
- **Julia:** the hook that expanded a method's definition (`jl_method_expansion_hook`, its setter and caller, the expansion in `method_def`), the bit `erases`, and the compiler's rules for forwarders (`closed_is_forwarder`, `CLOSED_FORWARDERS`, `closed_forwarder`, `closed_forwarder_call`, `:no_forwarder`).

# Part 2: whose a method is

**The declaration.** `@owner_only f(place, _, _...)`: a name is an argument that counts, `_` one that does not. `@owner_only f` is the case with none. It is a mask on the function's binding, and the one mechanism for both.

**Base declares** (`base/declared.jl`):
- *the first argument counts:* `setproperty!`, `setindex!`, `getproperty`, `propertynames`, `push!`, `append!`, `pushfirst!`, `insert!`, `iterate`, `indexed_iterate`, `length`, `isempty`, `first`, `last`, `firstindex`, `lastindex`, `size`, `axes`, `haskey`, `popfirst!`, `deleteat!`, `empty!`, `resize!`, `fill!`;
- *the first two:* `get`, `get!`, `pop!` (a function may stand first);
- *all, but no tuple makes a method one's own:* `getindex`;
- `delete!`: nothing. Packages have methods of it by the key.

**What follows for a user.** A method `setindex!(A, v::Mine, i)` is a pirate's, and so is one for `Tuple{Mine}`. The value's owner writes `convert(::Type{T}, v::Mine)`; the message says so. Nothing is banned: a pirate's method is followed and the code compiled again. Strict mode and `no_pirates` refuse it, as any pirate's.

**Lemma O, restated.** *A method that applies at a call `s` and is no pirate is defined by the owner of the function, or by the owner of a type at an argument that counts. If each argument that counts has a known type at `s` (concrete, a tuple, or a union of these), that owner is named by `s`.*
- Proof: that a method is no pirate now means just this. The type at the counted argument that makes the method apply is a type of `s` there, a supertype of one, or a trait one is a member of. The three cases of the old proof hold unchanged, each at the counted argument only.
- A tuple's types are nobody's: a method at `Tuple{Mine}` is a pirate's, so a tuple of unknown types is known in this sense.
- Two old statements are its ends: with every argument counting it is the lemma at a concrete `s`; with none it is the owner-only function.
- So such a call is a fact, whatever stands at the other arguments, if Base's code is reached by facts (`all`, or fully typed code).

**What Base states of its own containers:** one row for a form of a call at `Array`, `Dict` and `Set`: the result, and what is asked of the arguments. Seven of the twelve functions are stated by rows: `push!`, `append!`, `getindex`, `setindex!`, `iterate`, `indexed_iterate`, `length`, with `_array_for`, and `sum` of floats. `any`, `all` and `in` have two rows as `==`: `Bool` where the items answer with one, else `BoolLike`.

**What no row can state is typed as the builtin it is** (`src/rows.jl`):
- a tuple's `length`, `getindex`, `iterate`, `indexed_iterate`, `first`, `last`, and `T[a, b]`;
- the default write of a field (`setproperty!`): the value converted to the field's type;
- `convert` and `oftype` to a number type of the module's own: its constructor's call;
- the structs Julia makes of values it is given (`Pair`, `Generator`, `Fix2`, `enumerate`, `zip`, `NamedTuple`);
- a function over items (`map`, `sum(f, v)`, a comprehension, `for (i, x) in enumerate(v)`): the code is read at one item.

**Left unstated, plainly:** a sum of small integers (`Int8` sums to an `Int`), constructors with open arguments, `convert` between open types.

**The 16 entries that still need Julia's code read** (`logs/passes/`):
- *Seven take what Base's fallback gives for a container of the package's own:* RingBuffers' `copy`, `pop!`, `pushfirst!`, `show` (`iterate`, `getindex`, `lastindex` of a `RingBuffer <: AbstractVector`), SortedMaps' `countmap`, `mergewith!`, `pop!` (`get`, `getindex` of a `SortedMap <: AbstractDict`). The result is the container's `eltype`. A row cannot name it: **this is the case the `eltype` form would serve** (finding 1109). Today such a package writes these methods itself, with their results.
- *Three make an `IOContext` or print through `join`:* ODECore's two `show`, SortedMaps' `show`.
- *Six are single calls:* TableCore's `takecomplete` (`convert` to `Vector`), `summarize` (`&` of two results), `typetext` (`nonmissingtype`); Uncertain's `hypot` (`typemax` of its number) and two `parse` (`tryparse`).

**Finding 1046** (a constructor's call at an open argument): the constructor's owner declares it owner-only. `init` of the ODE library under `all`, 1,000 times: 1.634 to 1.052 ms with one line (`logs/solver.log`).

**The slow line of the solver** (`integrator.derivative_discontinuity = continuous_modified | discrete_modified`), ms (`logs/solver.log`):

| | plain Julia | base, product | own, product | base, `all` | own, `all` |
|---|---|---|---|---|---|
| scalar, 30,243 steps | 5.42 | 5.78 | 5.87 | 8.26 | **7.86** |
| the same with one `::Bool` | 5.44 | 5.86 | 5.86 | 6.26 | **5.81** |

With the `::Bool`, own under `all` is as fast as the product setting. Without it, a third of the time is still lost: the rule settles the write (0.4 ms of 2.5), and the rest is `|` of two values of no known type.

# Gates

- **New:** n367 (a value is compiled for its own type; `default_dynamic`; a function where it enters), n368 (whose a method is, by argument), n369 (Base states its containers), n370 (a written operation is an entry), and a test of Base's rows at values in n86.
- **n86's list** has 64 new lines, one is out: methods of Julia's own that inference, at an abstract signature, gives a wider result than the row. Each is of a kind the list had; the values at Julia's containers are tested.
- **Changed since Base now declares the function they used as undeclared:** n83, n93, n95, n101, n251, n252, n253, n239, n376. Each takes another function.
- **Changed since a function at `Callable` is taken as it is:** n8, n13, n14, n97, n213, n221, n250, n263, n298 and the effect cases (`chk4/`). `w161/merge/delete_forwarder.jl` is gone with the forwarders. The rows U1 and `A:handed-on` were right programs that were refused, and pass.

# Findings

| ID | Finding |
|---|---|
| 1100 | **Repaired.** The function barrier at `f::Callable{A,S}`: 20,154 to 818 ns for a loop of 1,000 (`logs/advice-traits.log`; gate n367). |
| 995, 1038, 1049 | **Repaired.** Writes and tuples are settled where the container is known; Base states its containers (gates n368, n369). |
| 1046 | **Repaired by one line of the constructor's owner,** `@owner_only` (`logs/solver.log`). |
| 1105 | A comprehension whose items are of several types below an open variable: Julia joins their types, and the join may be above what the check states as the array's item type. No case in the packages. |
| 1106 | The check left out the operations that `@implement` writes, but only where the library's folder is called `TraitWorld/src`: the test was for that text. Repaired: they are entries of the check wherever the library is (gate n370). |
| 1107 | The first pointer of a trait's split in a session compiles a generator of Base's again, 17 to 23 ms, though an image holds it. Older: base too (`logs/pointer.log`). Not repaired. Proposal: find what ends that code. |
| 1108 | Two functions known by their signatures only, given to the package's own constructor at a variable, pass the check and do not build: the product of the functions the program knows is over the limit of 64 splits. With `default_dynamic(Callable{A, S}, f)` it builds (gate n298). |
| 1109 | A package's own `AbstractVector` or `AbstractDict` that rests on Base's fallbacks (`iterate`, `getindex`, `get`) has results no row can state: they are its `eltype`. Seven of the 16 entries left. Proposal: the form with `eltype`, or the package's own methods. |

# Deviations

- **T-281.** The calls of a function at `f::Callable{A, S}` are not asserted to give an `S`. The signature is checked once, at the entry. A method the function gets later with another result is found by the code that uses the result, not at the call.
- **T-282.** An argument `f::Callable{A, S}` under `@nospecialize`, in varargs, or bound to no variable is not checked at the entry.
- **C-323.** A passed entry may fail in a build where the splits of two functions multiply (finding 1108).
- **C-324.** Base's rows are read by inference only in fully typed code, and there only at an argument of no known type. Plain code under `all` gets the facts of part 2 and not the rows' results.

# Porting guidelines, a line for each rule

- Take a model, a table or a function as dynamic at the first line of the library's entry: `default_dynamic(X, m)`. Do nothing else with the plain value before it.
- To have your own code compiled for your type, write `compiled_for(m)` once, at the call.
- Do not put `compiled_for(m)` into a `Vector{Dynamic{X}}`: the vector boxes it. Use a `Vector` of the type itself.
- A function read back from an untyped place: `default_dynamic(Callable{A, S}, x.f::Callable{A, S})`. Give it so to a constructor too (finding 1108).
- To say how your value is stored in others' containers, write `convert`, not `setindex!` or `push!`.
- A constructor that only you extend, called with values of unknown type: `@owner_only MyType`.
- Annotate a condition computed from values of unknown type: `(a | b)::Bool`.
- A callback that returns something, given where `nothing` is asked: write `(f(x); nothing)` if you store it.

# Rule choices

By the user (the brief): a value is compiled for its own type unless someone writes that it is dynamic; a library says so at its entry, and `compiled_for` has the last word; the function's owner declares whose methods are whose, `Tuple{Mine}` is not mine, no ban on pirates.

Mine, part 1:
1. The check of a function's signature goes into the method's own body, by the definition hook. No second method is made.
2. A function at `Callable{A, S}` is checked once, where it enters. Its calls are not asserted (T-281).
3. At `Callable{A, Nothing}` a function with another result enters too; its result is dropped.
4. Arguments under `@nospecialize`, varargs and those bound to no variable are not checked at the entry (T-282).
5. A value of two traits, `All{Model, Callable{A, Nothing}}`, enters as itself also where its result is not `nothing`: the function that drops a result is no `Model`.
6. `default_dynamic` is owner-only: a library cannot change what it means for its trait.
7. `erases` is no longer exported: nothing erases by itself.
8. What a caller chose for an `ODEProblem` holds for the `SteadyStateProblem` made of it.
9. A value at an intersection that no box is a member of is read as its own type.

Mine, part 2:
1. One mask on the binding replaces the owner-only bit. The eighth bit stands for every later argument.
2. An argument that does not count, at the container's own variable, is converted: `push!(v, x)` asks for `convert(T, x)`.
3. A package's method at its own type is read as its own call, also of Base's function.
4. A row of Base's that does not say where an argument's code goes refuses nothing.
5. A later package's method within a row that breaks it ends no verdict of others: that package answers for it, as at any declared function (gate n252).
6. No row for a tuple nor for `T[a, b]`: a row's result is wider than what Julia knows there.
7. The operations `@implement` writes are entries of the package's check.
8. A declared result at arguments that do not fix its variables is bounded by what the call says of them: `identity(x::T)::T` at an abstract `Shape` gives `Shape`, not `Any`. Where the arguments are of a few types, each is read by itself. So `k(0.5 * x)` with `k(x::T)::T`, right and refused before, passes (gate n289; finding 894).
9. `default_dynamic(X, m)` at an `m::Any` is refused by the check. A `Callable` of no known signature may be taken at one: it is checked there, and raises where it has another.
10. The function that drops a result gives `nothing`, also to the check: a package that uses the result is refused (must-refuse CF4).
