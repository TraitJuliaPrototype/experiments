# formal (E-1027): a model of a small core, in Lean

The plan: `writeup/plans/2027-01-01-formal-semantics.md` (W-200), step 1. The question: **does a generic method that passes its check ever lack a method?** That is the plan's S4, asked of each option of `writeup/plans/2026-12-26-unions.md` §4.

**In short**
- The model is 790 lines, longer than the plan's "some hundred"; the known cases and the proofs are 300 more. It agrees with the build on all 50 calls that were run on both, 21 wrong and 29 right.
- **S4 is false under each of A, B, C and D as the notes word them.** Each has a small program, checked by Lean's kernel (`Formal/Options.lean`) and run on today's build (`build/found.jl`).
- Each of B, C and D can be repaired. For the repaired options the search found no counterexample (§3).
- **The boxes are a question of their own.** They break all four options in the same way, and the same two rules close them whatever is chosen for unions (§4).
- **Only C gives a pass that no later definition breaks,** as far as the search goes. B and D have to judge the earlier callers again, and refuse the later package for a fault in an earlier one (§4).

- **C and the memberships of Base's containers (E-1033): §9.** The rule "a membership covers a union where its methods do" holds in the search. It is not enough for the ports: a checked `Column{T} Vector{T}` would lose the column with a missing cell. C **by need** (`Ci`) keeps it.

## 1. What is where

| File | What |
|---|---|
| `Formal/Syntax.lean` | types, expressions, methods, the world, and `Rule`: the choices that make the options |
| `Formal/Dispatch.lean` | subtyping and matching (`≤₀`, `≤w`), which method a call takes |
| `Formal/Run.lean` | running a program; how a call ends |
| `Formal/Check.lean` | the package check in small |
| `Formal/Program.lean` | definitions at the top level; the options; **S4** |
| `Formal/Known.lean` | the known cases, wrong and right |
| `Formal/Options.lean` | the proofs that S4 is false, and what each repair needs and costs |
| `Formal/Families.lean` | option C with families: the candidate rule and its repairs (§9) |
| `Formal/Show.lean` | a program of the model as Julia source |
| `Search.lean`, `search.sh`, `collect.py` | the search |
| `build/` | the same programs on the build: `known.jl`, `found.jl`, `families.jl` |

To run: `source env.sh; lake build Formal` (20 seconds; it fails if an example fails). The build: `tools-local/onnode.sh -c 4 -- build/run.sh known`. The search: the head of `search.sh`; all eight shapes take about 25 minutes on 30 cores.

## 2. The model is held to the build

`build/logs/known.log`, `build/logs/found.log`: julia f8d7124bbc, TraitWorld eee5c84, product setting. `Vec{T}`, a struct with two fields of type `T`, stands for a vector.

- **Wrong, 21 calls:** 1118 (with a bound and without), 1181, 1206, 1182 and 1184, each also through a checked caller, and nine that the work brought (§3, §4). All pass the package check and end in `MethodError`. The model says the same of each.
- **Right, 29 calls,** at one type, at a union, at boxes, at `OneOf{Union{M,S}}` (1211), and at a type that joins after the check. All pass and give their value, in both.
- **Three programs are refused** by the model's check, so that it does not pass everything. They were not run on the build.
- **What the build corrected in the model.** A box hands an operation on by unwrapping the receiver alone, so `plus(box, M())` works and `plus(box, box)` does not. A declared result converts: `again(box)::T` is a box again. And a trait's declaration settles a call at a box too; I had expected the check to refuse it (1263).

## 3. The options

**S4 in Lean** (`Formal/Program.lean`): for every program whose definitions are all accepted, every call, and every amount of fuel: once the method is entered, the run does not end in "no method". A call that finds no method itself is the caller's fault and is left out.

**Which calls the promise covers:**
- A and C: every call.
- B: a call whose own line passes the check.
- D: every call, where each variable is annotated or bounded by a trait with `Self` alone (types as sets, §5); any other call as in B.

**The table.** `M` and `S` are two members of the traits `Adds` (`plus(x, y::Self)::Self`), `Again` (`again(x)::Self`) and `Col` (`both(c)`, `Self` alone). `U` is `Union{M,S}`.

| | Smallest counterexample as worded, with a union | with a box | Repaired | Right today and refused, when repaired | What the promise leaves out |
|---|---|---|---|---|---|
| **A** | `f(v::Vec{T}, x::T) = Vec(v.a, x)` at `Vec{U}(M(), S())`, `S()` | `f(x::T) where {T<:Adds} = plus(x, x)` at a box | | | everything at a union or a box |
| **B** | none by the search. By hand: a narrower method that comes later; a field of `Any` | `f(x::T) where {T<:Again} = Vec(again(x), x)` | B', none | two places for one variable, where the values happen to agree (§3 below) | a call in a script, unless its own line is checked; the verdict rests on no later definition being in the way |
| **C** | `f(v::Vec{<:Adds}) = g(v)` with `g(v::Vec{T}) = v`. **It runs today:** C takes `g` away at the union, and `f` still passes | as A | C', none; `Cu`, none | every use of a named variable at a union | nothing: it holds for each call that finds the method |
| **C by need** (`Ci`, §9) | none by the search | none | | two places for one variable, where the values happen to agree, as B' | nothing, as C |
| **D** | `usetwo(c::Col) = both(c)` (1181); where annotated, `ann(c::T) where {T<:Col} = both(c)` at `Vec{U}` | as A, annotated too | D', none | where annotated, each type that holds a union; elsewhere as B' | as B, where nothing is annotated; with the annotation, later definitions |

Of the right calls that today's rule takes, these are kept (`logs/family.log`, `logs/helper.log`; the values are chosen to be hard):

| Shape | today | B | B' | C' | Cu | D, annotated | D', annotated |
|---|---|---|---|---|---|---|---|
| `family` 2 1 | 1,321,374 | 61 % | 91 % | 36 % | 36 % | 43 % | 21 % |
| `helper` 2 1 | 1,114,454 | 97 % | 97 % | 62 % | 61 % | 69 % | 43 % |

**What the repaired options are** (`B'`, `C'`, `D'` in `Formal/Program.lean`). No part can be left out: `Options.lean` has a counterexample for each part taken away.

- **B'** is B, and:
  - a later definition is judged against the earlier verdicts;
  - at a place typed by a trait, *and at `Any`*, the trait's operations are checked at the value's own type. This takes more than 1161 as worded, which refuses every mixed type there: in the shape `family` B keeps 61 % of the right calls and B' keeps 91 %.
- **C'** is C, and a value of an unnamed variable's type is known only by the bound: in `f(v::Vec{<:Adds})`, `v.a` is an `Adds` and no more.
- **D'** is B', and an annotated variable stands for no type that *holds* a union either. Only the annotation makes a pass final, not "`Self` alone".
- All three: the two rules for boxes (§4); B' and D' need only the second.

**What is refused that runs right,** smallest cases, no boxes:
- **B':** a method with two places for one variable, at a union: the two values happen to agree (`Vec(v.a, x)` at `Vec{U}(M(), S())` and `M()`), are the same value (`Vec(x, x)`), or the branch is not taken. Two kinds more come from the check as written here: a method that calls itself at a mixed type (the reading goes around until its fuel is out; a check that remembers what it is reading need not refuse it), and a later method with a wider result. I saw no other kind among the smallest cases listed in the logs.
- **C':** every method with a named variable at a union, `f(v::Vec{T}) = v` too; and `anon(v::Vec{<:Adds}) = plus(v.a, v.b)` at its definition, at one type too.
- **D':** where annotated, as C', and `f(x::T)` at a `Vec{Union{M,S}}` as well. Where not annotated, as B'.
- **With boxes, B' and C':** a box of a trait where `Self` is not alone, at a place typed by the trait: `f(x::Adds) = x` at `Dynamic{Adds}(M())`. C' refuses it at `T <: Adds` too; B' takes it there where the body is right.

The shares depend on the values tried, and most of those hold a union, `Any` or a box. They compare the options; they say nothing about real code.

## 4. What the plan and the notes had wrong

1. **"`Self` alone" is not enough** (types as sets, §5). The note allows a plain result `Self`, and says that the same holds for a box. At a box it does not: the operation gives the object, not a box, and `Vec(again(x), x)` raises (1264). And for a trait with `Self` alone, a member *family* breaks it: `both(v::Vec{T})` may need two values of one type (1181). The criterion covers the union of members. It does not cover a member that holds a union.
2. **Option C is two options, and as worded it makes right programs raise** (1268). It speaks of a type variable. A variable without a name (`Vec{<:Adds}`) is then open: 1206 stands, and `f(v::Vec{<:Adds}) = g(v)`, right today, passes and finds no `g`. Either it is one type too (`Cu`), or the check reads its values at the bound (`C'`). Both had no counterexample. `Cu` refuses each column with a missing cell at `c::Vec{<:X}`; `C'` takes it and refuses, at the definition, a method that uses two such values as one type.
3. **Option D's annotation does not do what the note says.** `T = Vec{Union{M,S}}` is one type, so `ann(c::T) where {@enforce_concrete_only T <: Col}` takes it, and the method inside raises (1265).
4. **B's promise is not "whatever is accepted later"** unless a later definition is judged against earlier verdicts (1266). On the build, a second package with a trait of its own adds a narrower method, both packages pass, and the first one's checked call then raises. C needs no such judging: no checked call reaches a method at a mixed type. For B and D the price is that a package can be refused for what another one does, as in finding 1163.
5. **Finding 1161, part 3, leaves out `Any`** (1267): a field `held::Any`, and a test `x isa Col` later.
6. **The boxes are not part of the union decision.** A, B, C and D all fail at a box. Two rules close it:
   - a box of a trait is in its trait only where `Self` is alone. (Traits §10.6 says less: that a *variable* is not bound to it. It leaves the test `a isa Adds` open, 1182, and the box that code names, 1263.) B' does without this rule, since it reads each such call;
   - an operation with the plain result `Self` gives a box again at a box.

## 5. What the search covers

- **Types:** structs `M`, `S` and `Vec{T}`, a trait `X` with one operation `op`, its box, unions, `Any`. `M` and `S` are in `X`.
- **Four traits,** by where `Self` stands: `op(x)::M`, `op(x)::Self`, `op(x, y::Self)::Self`, `op(x)::Vec{Self}`.
- **17 signatures** for each method: `Vec{T}`, `T`, `(T, T)` and `(Vec{T}, T)`, each with no bound and with `T <: X`; `Vec{<:X}`, `Vec{<:Any}`, `X`, `Any`, `Vec{Union{M,S}}`, `Vec{X}`, `Dynamic{X}`, `Union{M,S}`, `(M, S)`.
- **All bodies up to the size named** that today's check reads without a fault. The size counts calls, fields, structs made and tests (`x isa X`, `x isa M`).
- **The declared result** is the one the check finds.
- **Calls:** the last method at up to 13 values, or at all pairs of them. `M()`, `S()`, `Vec`s at one type, at the union, at `X` and at `Any`, of `Vec`s, and boxes.
- **Shapes:** `f` alone; `family`, a membership `X Vec{T} where T` before it; `helper`, a method `g` that it calls; `later`, after `f` such a membership or a narrower `g`.

| Shape, sizes of `f`, before it, after it | accepted today | by B' | by C' | by Cu | by D' |
|---|---|---|---|---|---|
| `f` alone, 3 | 165,319 | 163,348 | 164,118 | 164,162 | 163,348 |
| `family`, 2 1 | 69,304 | 67,002 | 66,016 | 66,575 | 67,002 |
| `family`, 1 3 | 236,998 | 226,576 | 225,884 | 229,622 | 226,576 |
| `helper`, 2 1 | 147,242 | 145,474 | 135,250 | 134,814 | 145,474 |
| `family helper later`, 1 1 1 (E-1033) | 778,957 | 734,473 | 660,787 | 679,201 | 734,473 |
| `family helper`, 1 2 | 4,478,067 | 4,133,289 | 3,923,972 | 4,055,502 | 4,133,289 |
| `helper`, 1 3 | 1,987,185 | 1,958,757 | 1,957,497 | 1,956,618 | 1,958,757 |
| `helper later`, 1 1 3 | 8,202,633 | 7,821,726 | 7,934,446 | 7,863,096 | 7,821,726 |

- **The model changed with E-1033 (§9).** `family`, `helper` and `family helper later` were run again with it. The other rows are of stage `formal`; the change touches only what a later definition may be (`later`) and plain methods.
- The other logs name four commits: the model is the same in all of them, and the later ones changed examples and this page. "dirty" is this page and the logs.
- Each log in `logs/` has its counts for every option and the smallest cases. Each shape also holds the programs without what stands before `f`, so the rows overlap and do not add up to a number of different programs.
- **No call of a repaired option ended in "no method" in any row.** One step beyond these sizes the model of stage `formal` did have one, by a fault of its own (§9, "Found on the way"). Under today's rule 0.5 to 2.3 % of the calls did. This is no proof, and only up to these sizes.

**Not covered:** two traits; a struct of its own with a typed field (1267 was found by hand); more than one method beside `f`; programs larger than the sizes named. In the search D is asked with every variable of `f` annotated and no other.

## 6. What the model leaves out

- Of the plan's §3: **tuples** (a method's argument list is the only one), and abstract types and declared supertypes are defined but in no example. Bounds on a struct's own parameters, so finding 1228 is not in it.
- A type as a value (`zero(Type{Self})`), mutation, Julia's numeric conversions, who owns a method, definitions inside a running call.
- Patterns such as `Vec{Union{Missing,T}}` in a signature: matching says "no" there.
- When a program runs, running out of fuel is an end of its own. In the check it counts as a fault, and a subtype question that runs out counts as "no".

## 7. Chosen here (mine)

- **A method narrower than another has a result within the other's,** or it is refused (`agree`). The build holds methods to declared signatures (traits §6.5). Without this rule a later method could hand a checked caller a value of another type, under every option.
- **A test `x isa X` of a type that is not in `X`** is read as if it were, since it may join later.
- **An argument typed by a union is read part by part.**
- **"Mixed" in B is read at any depth:** `Vec{Union{M,S}}` as an argument's type counts.
- **In C as worded a box is one type,** since Julia's concrete types hold it.
- **The model's annotation takes no union.** The build's `@enforce_concrete_only` takes small ones: `addc(v::Vec{T})` with the annotation passes at `Vec{Union{M,S}}` and raises (`found.log`), which is question 2 of the unions note.

## 8. Next

- The user's decision. Then step 2 of the plan, the comparison by random programs: `Formal/Show.lean` already writes a program as Julia source, so what is missing is a run of many in one process.
- S4 for C' looks provable first: its check looks at no caller.

## 9. Option C and the memberships (E-1033)

**The question.** C' binds a membership's variable to one type. Then `Vector{Union{Missing,Float64}}` leaves `Iterable`, since the library says `@implement Reiterable{T} AbstractArray{T} where {T}` (finding 1293). Does C hold with the unions note's rule (§9 there), *a membership covers a union where the member's methods do*?

**The answer**
- **Yes, as far as the search goes** (`Cf`): no call of a checked method ended in "no method".
- **From a script that hands `[1.0, missing]` to checked code it takes:** each method with the vector's element type as a named variable, `f(v::Vector{T}) where {T}`; and each trait whose methods a checked package wrote, TraitTables' `Column` first. It leaves `f(xs::Iterable)` and the other traits that Base's own methods serve.
- **The second loss is a raw union's alone.** (Corrected by the main session: `Option{T}` is a struct, one type. So `Vector{Option{Int}}`, a table's column with missing cells, stays a `Column`. A script's `Vector{Union{Missing,Float64}}` does not.)
- **The repair: one type only where the body needs it** (`Ci`, "C by need"). The check reads a method with its variable open. If that passes, the variable takes unions. The search found no counterexample to it either, and in the shapes below it keeps 75 to 91 % of the right calls, where C' keeps 29 to 65 %.

### The rule, exactly

`World.decide` in `Formal/Check.lean`. A named variable of a membership takes unions where, **for each operation of the trait,** the method that dispatch picks at the member, with the variable at a stand-in that is *not one type*, applies and has a result within the operation's.

- **Which methods.** Plain: applies at a union, as in Julia. Checked: does not where the variable has a name, does where it has none (`v::Vec{<:X}`). The body is not looked at.
- **When.** Where the membership is stated (`Cf`). Nothing later takes the union away (below).
- **Two variables.** Each for itself, in the order written, beside those already open: `Dict{K,V}` can have one type of key and open values. Where one method opens `K` and another `V` and none both, the first one written wins (mine).
- **A supertrait.** Joining `Sub` joins its supertrait, and that one's operations have to take the union too. Otherwise the member leaves both at the union.
- **Before its methods** a membership is refused, as today. (In the build a family is checked at its first use, at the member's own type: traits §5.10. That gives the same answer at `Vec{M}`, and at `Vec{U}` an `ImplementError` where the rule says "no member".)
- **A later, narrower method:** takes nothing away. A checked one is not picked at a union, so the plain one still is.
- **A later, wider method:** the family stays one type's. The author can state a second membership, `@implement Col Vec{Union{M,S}}`, beside the method that takes it.
- **Decided again at each later definition** (`Cg`): also no counterexample. It differs from `Cf` only in the last case. I would not take it: what a vector is a member of would depend on what was loaded later.

All of these are `#guard`s in `Formal/Families.lean`.

### Four things that the rule needs

1. **One type has to be part of a method's signature.** A checked `both(v::Vec{T})` must not replace the plain one that is written the same. If it does, both moments fail: decided once, `Vec{U}` is a member without a method; decided again, it leaves the trait, and a caller that was checked raises (`replacedByWriting`).
2. **But it must not count in the order of methods,** except between two that are written the same. By sets, `g(v::Vec{T})` and `g(v::Vec{<:X})` are not ordered under C, and both fit a `Vec{M}`: today's right call is ambiguous. My first version did that, and the search showed 5,118 such calls in `family later plain` 1 1 1 (that log is in commit 0f35d4dad).
3. **A plain method is trusted, as everywhere.** If its body calls checked code that takes one type, the union raises inside the plain method. The search counts these apart ("in plain"). With Base's methods it does not arise.
4. **The ambiguity check has to know one type.** Two methods overlap, `k(v::Vec{<:Any}, y)` and `k(v, y::Vec{<:Any})`, and a joint method settles it. If the joint one is one type's, it is not there at a union, and the two are ambiguous: a `MethodError` in a checked caller that is right today (`joint`). Found by hand; no shape of the search has two such methods. This holds for C' and each form of C in this section, not for A and B'; `Cu` refuses the caller. Such a pair has to be reported as an ambiguity is today, when the methods are defined or loaded together.

### The options beside each other

- `Ck` is the rule with one change: a method in the block of an `@implement`, where nobody writes a `where`, covers the union if its check passes with the variable open. Every other named variable stays one type.
- `Ci` does that for every checked method. `@enforce_concrete_only T` still holds a method to one type.

Right calls kept, of those that run today (`logs/<name>.log`; the values are chosen to be hard):

| Shape | today | B' | C' | Cf | Ck | Ci |
|---|---|---|---|---|---|---|
| `family` 2 1 (checked methods only) | 1,321,374 | 91 % | 36 % | 36 % | 54 % | 83 % |
| `helper` 2 1 (checked methods only) | 1,114,454 | 97 % | 62 % | 62 % | 62 % | 87 % |
| `family helper later` 1 1 1 (checked methods only) | 10,868,797 | 87 % | 31 % | 31 % | 48 % | 79 % |
| `family plain` 2 1 | 2,551,892 | not run | 36 % | 45 % | 53 % | 83 % |
| `helper plain` 2 1 | 2,138,052 | not run | 63 % | 63 % | 63 % | 87 % |
| `family later plain` 2 1 1 | 91,460,184 | not run | 33 % | 42 % | 51 % | 80 % |
| `family helper later plain` 1 1 1 | 140,715,419 | not run | 29 % | 37 % | 46 % | 75 % |

**What `Ci` costs**
- **What a method takes follows from its body.** A new line in a body can close the method to unions, and nothing in the signature shows it. A tool can: the check knows the line. For an exported function I would have the author write it, one way or the other.
- **A method that is redefined at the prompt** with a body that needs one type does not replace the old one at a union (`redefined`): the old body still runs there. The alternative is to replace it and judge the callers again, as the build does today for a changed result.
- **Still refused:** what B' refuses too, two places for one variable whose values happen to agree.
- **Against B':** B' keeps 7 to 10 points more in the shapes where both ran. But B' judges earlier callers again, and a package can be refused for what another one does. `Ci` reads each method once.

### What the rule does to the library and the ports (by reading)

"By the signature" is `Cf`; "by need" is `Ck` and `Ci`. Library: TraitWorld eee5c84. The ports: TraitTables 1167d9a, TraitCSV 6e96d88, TraitMakie 54c8492, TraitDifferentialEquations aecc5dc.

| Family | By the signature | By which method | By need |
|---|---|---|---|
| `Reiterable` of `AbstractArray`, `AbstractDict`, `AbstractSet`; `Iterable` of `Channel`, `EachLine`, `Stateful` | the union | Base's `iterate`, plain | the same |
| `Indexable AbstractVector{T}` | the union | Base's `getindex`, `firstindex`, `length`, `iterate` | the same |
| `MutableIndexable` of `Vector{T}`, `SubArray{T,1,P}`; `Resizable Vector{T}` | the union | Base's `setindex!`, `push!`, `resize!` | the same |
| `Keyed AbstractDict{K,V}` | the union | Base's `getindex`, `haskey`, `get` | the same |
| `LinearOp AbstractMatrix{T}` | the union | the block's `apply!`; its module has no fully typed mode, so no check reads it | the same |
| `Solvable` of 14 factorizations | the union | LinearAlgebra's `ldiv!`; by the signature only, a factorization with such an element type does not occur | the same |
| **TraitTables `Column{T} Vector{T}`** | **one type** | the block's `nrows`, `cell` | the union |
| TraitCSV `CSVColumn{T} Vector{T}`, `T <: CSVCell` | one type | the block's `parsecell!`, `tryparse(T, …)` | one type, and rightly: no `tryparse(Union{Int,Float64}, …)` |
| TraitCSV `CSVColumn{Option{T}} Vector{Option{T}}` | one type, and a member: `Option{T}` is a struct (corrected by the main session) | `Column`'s `nrows`, `cell` | the same |
| TraitMakie `Positions AbstractVector{P}`, `P <: AbstractVector{<:Floatable}` | one type | the block's `npoints`, `pointx`, `pointy` | the union: each coordinate is read alone |
| TraitMakie `Sample Vector{T}`, `T <: Floatable` | one type | the block's `nvalues`, `value` | the union |
| TraitArrayTools' `Trajectory DiffEqArray{E}` | one type | the block's `times`, `state`, `at` | one type: `at` adds two states |
| TraitDifferentialEquations, its other 52 families, of its own structs (`ODEProblem{T,P,F,J}`, `ParamIntegrator{U,T,P}`, ...) | one type for each variable that a method names; open where none does (`step_event_length(c::ParamEvent)`) | 31 by a block, the rest by methods beside it | open where the methods only read fields. These modules have no fully typed mode yet: until then no check reads them, and they cover the union |

- All 26 families of TraitWorld keep the union. So do those that C' took away (1293).
- The parameters of the ODE structs are the types of values (`typeof(f)`), one type each. I see no case there where a union matters.
- "By need" is my reading of the bodies, not a run of a check.

### Found on the way

- **The model of stage `formal` took a later definition that breaks every option, the repaired ones too.** `keep(x::T)::T where {T} = x` and `pairit(x::T) where {T} = Vec(keep(x), x)` pass. A later `keep(x::Adds)::M = M()` was accepted, and `pairit(S())` ended in "no method of `Vec`". It has nothing to do with unions. The model compared the two results at the trait, where `M` lies within `Adds`; the methods meet at a type below it. Repaired (`World.meetings`). The earlier search was one call too small to see it, and it showed: 26,034 calls under C' in `family helper later` ended with a result outside the declared one. They are 0 now.
- **The build's check reads only what an exported or public function reaches** (finding 1332, corrected by the main session: `build/surface.jl`, `build/logs/surface.log`). Modules Q2, Q2c and Q2e of `build/families.jl` export nothing, so nothing of them was read, and `pairit(S())` raises `MethodError`. With `pairit` exported the same module is refused. So this is no hole of the check. But a module that exports nothing passes in silence.

### What was searched, and what was not

| Shape (sizes of `f`, before, after) | accepted today | by Cf | by Ck | by Ci |
|---|---|---|---|---|
| `family`, 2 1 | 69,304 | 66,016 | 68,003 | 68,003 |
| `helper`, 2 1 | 147,242 | 135,250 | 135,250 | 144,550 |
| `family helper later`, 1 1 1 | 778,957 | 660,787 | 734,435 | 752,577 |
| `plain`, 3 (`f` alone) | 165,319 | 164,118 | 164,118 | 164,118 |
| `family plain`, 2 1 | 129,185 | 124,667 | 126,654 | 126,654 |
| `family plain`, 1 3 | 474,760 | 461,274 | 469,708 | 469,708 |
| `helper plain`, 2 1 | 285,061 | 270,906 | 271,442 | 280,742 |
| `helper plain`, 1 3 | 3,973,622 | 3,928,548 | 3,928,548 | 3,936,373 |
| `later plain`, 2 0 1 | 134,019 | 132,152 | 132,152 | 132,152 |
| `family later plain`, 2 1 1 | 4,528,701 | 4,366,909 | 4,427,294 | 4,427,294 |
| `helper later plain`, 2 1 1 | 7,059,873 | 6,691,058 | 6,702,002 | 6,902,746 |
| `family helper plain`, 1 1 | 214,564 | 197,182 | 206,058 | 210,550 |
| `family helper later plain`, 1 1 1 | 9,987,460 | 9,097,374 | 9,545,922 | 9,733,202 |

- **No call of C', Cf, Cg, Ck or Ci ended in "no method" in checked code, in any row,** nor in an ambiguity or a result outside the declared one. The same holds for `Cu`, B' and D' in the rows without `plain`. This is a search, not a proof.
- Not finished: `helper later` 1 1 3 and `family helper plain` 1 2 with the new options; I stopped them.
- `plain`: each method before `f` is tried checked and plain; a membership's method also with an unnamed variable; `later` after a membership is one more method of the operation.
- **Not in the model:** a trait's parameter (`Indexable{T}`). `f(xs::Indexable{T}) where {T}` has a named variable, so I expect C to refuse it at a union and `Ci` to take it where the body allows; the search says nothing on it. Nor are fields of traits, default methods, and patterns such as `Vec{Union{Missing,T}}`.
- In the model a plain method has a declared result, which is asserted. A plain method whose result is only inferred is trusted for more than the model shows.
- Two variables and supertraits are in hand-made examples only, not in the search.

**Chosen here (mine):** the order of two variables; the order of methods as written, with one type as the tie-break; a result compared at a type below a trait, which refuses `keep(x::Adds)::Adds = x` beside `keep(x::T)::T` though its body is right (the build reads the body).
