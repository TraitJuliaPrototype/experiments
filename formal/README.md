# formal (E-1027, E-1031, E-1033, E-1035): a model of a small core, in Lean, held to the build

The plan: `writeup/plans/2027-01-01-formal-semantics.md` (W-200), step 1. The question: **does a generic method that passes its check ever lack a method?** That is the plan's S4, asked of each option of `writeup/plans/2026-12-26-unions.md` §4.

**In short**
- The model is about 1,000 lines, longer than the plan's "some hundred"; the known cases, the families and the proofs are 550 more. It agrees with the build on all 50 calls written by hand, 21 wrong and 29 right, and on every call and subtype test of the random programs (§8). Where the two differ is the package check: the build's passes some wrong programs, and refuses some right ones (§8).
- **S4 is false under each of A, B, C and D as the notes word them.** Each has a small program, checked by Lean's kernel (`Formal/Options.lean`) and run on today's build (`build/found.jl`).
- Each of B, C and D can be repaired. For the repaired options the search of §5 found no counterexample (§3). §10 has one, with a trait that this search did not have.
- **The boxes are a question of their own.** They break all four options in the same way, and the same two rules close them whatever is chosen for unions (§4).
- **Only C gives a pass that no later definition breaks,** as far as the search goes. B and D have to judge the earlier callers again, and refuse the later package for a fault in an earlier one (§4).
- **C and the memberships of Base's containers (E-1033): §9.** The rule "a membership covers a union where its methods do" holds in the search. It is not enough for the ports: a checked `Column{T} Vector{T}` would lose the column with a missing cell. C **by need** (`Ci`) keeps it.
- **The two stages are one model.** It has E-1031's order of methods and its comparison of results, and E-1033's unions for memberships. Every example of both builds with it, and so do the nine refutations. The searches were run again. One verdict changed: C by need took a later definition that gives a checked caller a wrong value. It is repaired (§9, "Found on the way").
- **The trait says that its `T` is one type (E-1035): §10.** As worded the rule fails, in the form where the trait states it and in the form where its operations say it. Repaired, the search found no counterexample to either. With the statement a trait can gain operations and no caller changes; by the operations it cannot. And every repaired option of §3 and §9 has a hole that their searches did not reach. For the forms of C one rule closes it.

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
| `Formal/Stated.lean` | the trait says that its `T` is one type: both forms, the cases by hand, what each part is for (§10) |
| `Formal/Show.lean` | a program of the model as Julia source |
| `Formal/Generate.lean` | the programs of the searches |
| `Search.lean`, `search.sh`, `collect.py` | the search |
| `StatedSearch.lean`, `stated.sh`, `collect-stated.py` | the search of §10: two options call by call, a trait that grows, annotations, the trait's statement |
| `Compare.lean`, `compare.sh`, `collect-compare.py` | random programs and what the model says of them; the comparison with the build (§8) |
| `build/` | the same programs on the build: `known.jl`, `found.jl`, `families.jl`, `surface.jl`; the other reader of a random program, `compare.jl`; the cases that the comparison brought, by hand, `differ.jl`; the smallest of them as precompiled packages, `packages.sh`; the programs of §10, `stated.jl`; the order of two methods in v1.13.2 and the build, `plain.jl` |

To run: `source env.sh; lake build Formal` (20 seconds; it fails if an example fails). The build: `tools-local/onnode.sh -c 4 -- build/run.sh known`. The search: the head of `search.sh`; all eight shapes take about 25 minutes on 30 cores.

## 2. The model is held to the build

`build/logs/known.log`, `build/logs/found.log`: julia ad32c3a416, TraitWorld eee5c84, product setting, every method of a module read by its check. `Vec{T}`, a struct with two fields of type `T`, stands for a vector.

- **Wrong, 21 calls:** 1118 (with a bound and without), 1181, 1206, 1182 and 1184, each also through a checked caller, and nine that the work brought (§3, §4). All pass the package check and end in `MethodError`, but for `direct`, which the build's check refuses. The model says the same of each.
- **Right, 29 calls,** at one type, at a union, at boxes, at `OneOf{Union{M,S}}` (1211), and at a type that joins after the check. All pass and give their value, in both.
- **Programs that the model's check refuses** are in `Known.lean`, "Wrong, and refused by the check", so that it does not pass everything.
- **What the build corrected in the model.** A box hands an operation on by unwrapping the receiver alone, so `plus(box, M())` works and `plus(box, box)` does not. A declared result converts: `again(box)::T` is a box again. And a trait's declaration settles a call at a box too, but the result is then known by the trait only (1263; `direct`, §8).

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
| `family` 2 1 | 1,321,716 | 61 % | 91 % | 36 % | 36 % | 43 % | 21 % |
| `helper` 2 1 | 1,114,634 | 97 % | 97 % | 62 % | 61 % | 69 % | 43 % |

**Each repaired option has a counterexample after all,** where a trait has an operation at the type, or with `Self` inside another argument. The searches of this section and of §9 had neither (§10).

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
| `f` alone, 3 | 165,079 | 163,446 | 164,086 | 164,130 | 163,446 |
| `family`, 2 1 | 69,172 | 67,030 | 66,001 | 66,560 | 67,030 |
| `family`, 1 3 | 236,998 | 226,607 | 225,884 | 229,622 | 226,607 |
| `helper`, 2 1 | 146,869 | 145,453 | 135,125 | 134,689 | 145,453 |
| `helper`, 1 3 | 1,986,505 | 1,959,637 | 1,957,431 | 1,956,552 | 1,959,637 |
| `family helper later`, 1 1 1 | 1,759,033 | 1,705,111 | 1,571,246 | 1,613,615 | 1,705,111 |
| `family helper`, 1 2 (model of E-1027) | 4,478,067 | 4,133,289 | 3,923,972 | 4,055,502 | 4,133,289 |
| `helper later`, 1 1 3 (model of E-1027) | 8,202,633 | 7,821,726 | 7,934,446 | 7,863,096 | 7,821,726 |
| the same, 13 of 600 parts (model of E-1031, `later-part.log`) | 601,762 | 579,897 | 535,856 | 564,042 | 579,897 |

- Searched with the model of both stages, but for the rows marked. Under A, B, C, D, B', C', D' and `Cu` each count is the one that the model of E-1031 alone gave.
- Each log in `logs/` has its counts for every option and the smallest cases. Each shape also holds the programs without what stands before `f`, so the rows overlap and do not add up to a number of different programs.
- **No call of a repaired option ended in "no method" in any row.** Under today's rule 0.4 to 2.2 % of the calls that enter a method did. This is no proof, and only up to these sizes.
- **Nor with a value that does not convert** (the column `result`), which is a `MethodError` on the build too, in the rows searched again. S4 does not speak of it. With the model of E-1027 some did where a later definition came (finding 7 of §8's list for the model).

**Not covered:** two traits; a struct of its own with a typed field (1267 was found by hand); more than one method beside `f`; programs larger than the sizes named. In the search D is asked with every variable of `f` annotated and no other.

## 6. What the model leaves out

- Of the plan's §3: **tuples** (a method's argument list is the only one), and abstract types and declared supertypes are defined but in no example. Bounds on a struct's own parameters, so finding 1228 is not in it.
- A type as a value (`zero(Type{Self})`), mutation, Julia's numeric conversions, who owns a method, definitions inside a running call.
- The order of two methods by declared supertypes inside a parameter: `Vec{Vec{T}}` beside `Vec{<:Am{X}}` with `Vec{T} <: Am{T}`. Julia orders them (`build/logs/plain.log`), the model calls them ambiguous.
- Patterns such as `Vec{Union{Missing,T}}` in a signature: matching says "no" there.
- When a program runs, running out of fuel is an end of its own. In the check it counts as a fault, and a subtype question that runs out counts as "no".

## 7. Chosen here (mine)

- **A method narrower than another has a result within the other's,** or it is refused (`agree`). The build holds methods to declared signatures (traits §6.5). Without this rule a later method could hand a checked caller a value of another type, under every option. The two are compared wherever both take a call (`meetings`), at a finite list of types: the signature's stand-ins, a member of each trait, each plain struct, each type that a membership names, two arguments of one type, each part of a union.
- **A test `x isa X` of a type that is not in `X`** is read as if it were, since it may join later.
- **An argument typed by a union is read part by part.**
- **"Mixed" in B is read at any depth:** `Vec{Union{M,S}}` as an argument's type counts.
- **In C as worded a box is one type,** since Julia's concrete types hold it.
- **The model's annotation takes no union.** The build's `@enforce_concrete_only` takes small ones: `addc(v::Vec{T})` with the annotation passes at `Vec{Union{M,S}}` and raises (`found.log`), which is question 2 of the unions note.

## 8. The comparison by random programs (E-1031)

**The question:** does the model say what the build does? If not, the nine refutations and the repaired options speak of another language.

**In short**
- **The nine refutations hold,** read again on the build with every method checked (below), and after each repair of the model. One of them, C's at a box, needs its caller in a module of its own (1318).
- **Which method a call takes, how the run ends, and every subtype test agree** in the last two runs, with the model of both stages: 5,760 programs, 115,737 calls, 115,583 runs, 132,372 tests (`logs/bulk5.log`, `logs/bulk6.log`), **but for three calls and one run.**
  - The three calls, and how they end, are two pairs of methods that the model called ambiguous (fault 8 below). Repaired. Of the 5,760 programs the repair changes six; asked again, they agree (`logs/again.log`).
  - The run ends in the build's `ImplementError`: a family is judged there at its first use (traits §5.10), and in the model where it is stated.
  - Before these runs the comparison found eight other faults of the model, five in dispatch and three in the check; they are repaired.
- **The repaired options stand, with one rule put right.** S4 speaks of "no method" and was never broken. But with later definitions a checked call could still end with a value that does not convert to its declared result: 20,413 calls under B', 35,168 under C' (commit `48af8b7e7`, `logs/laterfamily.log`), a `MethodError` too on the build. The model compared the results of two methods at the signature only. Now it compares them wherever both take a call, and no option ends so (§5).
- **The package check is where the two differ.** On the build it passes programs that raise **with no union and no box at hand,** in six ways (1310 to 1314, 1319), and it refuses right programs in three others (1315 to 1317).

### What was compared

- **The generator** (`Compare.lean`): a seed and a number give one program, on any machine.
  - Types: `M`, `S`, `Vec{T}`; by chance `One{T}`, an abstract type with a struct below it, and one with a parameter.
  - One or two traits, each with one or two operations: `Self` alone, in a second place, as the result, or inside a `Vec`.
  - Memberships, with a variable and without. Functions with overlapping methods of one to three arguments.
  - Signatures: variables bounded by a trait, a union, an abstract type or nothing; `Vec{<:X}`, unions, boxes, `Any`.
  - Bodies: fields, calls, structs and boxes made, tests `x isa X`.
  - Of each program also calls at drawn values, and pairs of types for the subtype test.
- **Two readers of one program:** the model under option A, and the program printed as Julia in a module of its own (`build/compare.jl`). A program with no `Any` and no abstract type in a signature is a fully typed package in small, with everything exported, so that the check reads every method. The others, and the calls of a refused program, run in a plain module.
- **Made small by machine:** every program one step smaller is tried while the same kind of disagreement stays (`step`).
- **To run:** `tools-local/onnode.sh -c 12 -- compare.sh <name> <seed> <parts> <programs in a part>`; one program: `.lake/build/bin/compare gen <seed> <n> <n+1>`.

**Counts of the last run** (`logs/bulk6.log`, julia ad32c3a416, TraitWorld eee5c84, product setting; the other logs, `try1`, `try2` and `bulk3` to `bulk5`, are runs before the last repairs):

| What | Asked | The same | How they are distributed |
|---|---|---|---|
| (a) which method | 58,155 | 58,154 | a method 23,007, a box's own 4,098, none 30,946, ambiguous 103 |
| (b) `A <: B` | 33,115 | 33,115 | yes 6,106, no 27,009 |
| (b) by declared types alone | 33,115 | 33,115 | yes 4,968, no 28,147 |
| (d) how the run ends | 58,071 | 58,069 | a value 22,575, no method 32,767, a value does not convert 2,478, no such field 143, ambiguous 106 |

| (c) The check says of | taken by both | refused by both | model takes, build refuses | model refuses, build takes |
|---|---|---|---|---|
| a method | 9,146 | 962 | 531 | 61 |
| a membership | 5,555 | 216 | 0 | 1 |

- 2,880 programs: 2,121 with fully typed signatures, 759 without. The calls of 751 were asked in a module that passed the build's check, of 2,128 in a plain one.
- 427 calls of a checked module entered the method and lacked one inside, in the model and on the build: S4 is false under today's rule, and random programs meet it.
- 84 runs were not asked: endless recursion.
- Two methods' results: neither narrower: model taken, build refused: 122; one narrower: model taken, build refused: 43; model refused, build refused: 52; model refused, build taken: 5.

### The nine refutations, read again

- The package check reads a module's entries only: what it exports, and what it adds to others' functions. The modules of `found.jl` export little, so "passes the check" said nothing of `beside`, `double`, `selfres`, `direct`, `pairup`, `handon`, `addc`, the three of `P5` and `cplus`.
- `build/common.jl` now has every method read and prints how many. Of those eleven the build refuses one: `direct(x::Dynamic{Again}) = Vec(again(x), x)`. The model took it. It is in no refutation.
- All nine programs pass the build's check with every method read, and raise (`build/logs/known.log`, `found.log`). The nine theorems build on the repaired model.
- **`cplus(b::Dynamic{Adds}) = plus(b, b)`, in `C_fails_box`, passes because it stands in a module of its own.** In the trait's own module, with a member there, the build refuses the same line (1318). The model is one module and takes it.

### Faults of the model, repaired

Each is pinned by an example in `Formal/Known.lean`; v1.13.2's order of two methods is in `build/logs/plain.log`.

1. **The result of an operation at a box** is known by the trait only (`atBox`). It was read as a box again.
2. **A closed type comes before a trait** in dispatch, in the trait or not (traits §6.2), and inside a parameter.
3. **Two signatures are compared argument by argument** where neither holds the other, as Julia does. A union comes before an abstract type that takes a part of it.
4. **A box hands on another `Self` argument** only if it is in the trait.
5. **`x isa Vec{M}` at `x::Vec{T}`** was read as never true.
6. **A method with an equal signature replaces** the earlier one.
7. **The results of two methods are compared wherever both take a call** (`meetings` in `Check.lean`): at a member behind `x::X`, at each part of a union, at a family that is in the trait for some parameters, at two arguments of one type. Before: at the signature's own stand-ins. So `g(x::X)::Dynamic{X}` passed beside `g(x::T)::T where {T}`.
8. **The order of two methods, argument by argument, had two gaps:** a type comes before an abstract type that it is declared under, at other parameters too (`h(x::Vec{T})` before `h(x::Am{X})` with `Vec{T} <: Am{T}`); and a variable bounded by a union is read like the union. Both as in v1.13.2.

### Faults of the build's check

By hand in `build/differ.jl`, `build/logs/differ.log`; the smallest of each also as precompiled packages, with the same answers (`build/packages.sh`, `build/logs/packages.log`). v1.13.2 has no such check, so none of them can be said there.

**Passes, and raises with no union and no box among the values:**

| | Smallest program | Call |
|---|---|---|
| **1310** | `g(v::Vector{T}, x::T)::Int where {T}`, `f(v::Vector{T})::Int where {T<:Union{Int,Float64}} = g(v, 1)` | `f([1.5])` |
| **1311** | `g(x::Dynamic{X})::M`, `f(x::X)::M = g(x)` | `f(M())`, a member |
| | `g(x::T, y::T)::M where {T}`, `f(x::X, y::X)::M = g(x, y)`; `Vec(x, y)` too | `f(M(), S())`, two members |
| | `g(x::T)::T where {T} = x`, `g(x::X)::Dynamic{X}`, `f(x::T)::T where {T} = g(x)` | `f(M())` |
| **1312** | `f(x::T)::X where {T<:Y} = x`; a field typed `X`; `Vec{X}(x, x)` | a member of `Y` that is not in `X` |
| | `f(x::M)::Dynamic{X} = x`; a field typed `Dynamic{X}` | `f(M())`, not in `X` (a `TypeError`) |
| **1313** | `@implement X Vec{T} where {T}` and no method of `op`; `f(x::T) where {T<:X} = op(x)` | `f` at a `Vec` |
| **1314** | `g(x::T)::T where {T} = x`, `g(x::Union{M,S})::Union{M,S} = M()`, `f(x::T)::T where {T} = g(x)` | `f(S())` |
| | `f(x::M)::S`, `f(x::X)::X`, `g(x::X)::X = f(x)`, and after them `@implement X M` | `g(M())` |
| **1319** | `f(x::M, y::T)::M where {T}`, `f(x::T, y::M)::M where {T}`, `g(x::T, y::M)::M where {T} = f(x, y)` | `g(M(), M())`, where the two tie |

- **1310 needs no trait.** The check reads a variable bounded by a union at the union itself. `Vec{T}` is then `Vec{Union{M,S}}`, one type that the variable may stand for, and not `Vec{M}`. Traits §14.1 names no stand-in for such a variable. A call at `T` itself is read for each part, and is right (`f(x::T)::M = x` is refused).
- **1311: a value known by its trait is read at the box,** and the box is then taken for the value's type. So it fits a method for boxes, two values are of one type, and a box is "the same type again". Traits §14.1 says that the box stands for the value only where the code behaves the same at both, and that two values at `x::X`, `y::X` are two.
  - `x::X`: passes for each trait tried. `T<:X`: passes where the trait has no operation with `Self` twice, so where the variable has no stand-in of its own.
  - Inside a parameter it is refused: `Vec{T}` at `g(v::Vec{Dynamic{X}})`. Two fields typed `X` are refused too.
  - A callee with its own trait bound, `g(x::T) where {T<:X}`, is right. So this is about calls of methods that name the box, or want two values of one type.
- **1312** passes, for a variable, where `Y` has an operation with `Self` in a second place or as its plain result; a field passes for every trait. As an argument (`h(x::X)`, `h(x::T) where {T<:X}`) it is refused.
- **1313** is 728 once more: where the consumer uses only the bound, the consumer passes too.
- **1314:** the results of two methods are compared at the union, not at each part; and not again when a membership comes later.
- **1319:** at known types (`g(x::M) = f(x, x)`) the tie is seen. Where the tie is at the stand-in itself, `f(x::Vec{T}, y::Q)` and `f(x::T, y::Vec{Q})` called at `(x, x)`, it passes too, and every call raises. The model refuses this one; it takes the one in the table, for S4 speaks of "no method".

**Refuses a right program:**
- **1315: who may add a member.** A trait `Y` in one fully typed package, with a member of its own whose method states its result (`oy(x::N)::M = …`). Another fully typed package writes `oy(x::S)::M = …; @implement Y S` and is refused: "lies in no declared signature of `oy`". The method's own signature was declared, and the trait's declaration does not count. Without the `::M` on the first method, or without a member of its own, it is taken.
- **1316: the order of two methods.** `f(x::Vec{T})::Vec{T}` and then `f(x::T)::T` is refused (rule 22), the other order passes. And a method replaced by one with another result is held to the replaced one's.
- **1317: what is known is lost.** `Vec(x, x)` at `x::Vec{T}` ("no method for some type under the bound"; `Vec{Vec{T}}(x, x)` passes); `f(x::T)::T where {T<:Union{M,S}} = x` ("left to dispatch: convert"); `x isa X ? x : x` with the result `T`.

**Says two things of one line, 1318:** `f(x::Dynamic{X}) = op(x, x)`, where `op`'s second argument is `Self` too (1263; it always raises).
- In the trait's own module, with a member there, it is refused: the member's method is read. That is the right answer.
- In another module, in the trait's module without a member, or as `f(x::T) where {T<:X}` at a box, it passes.

**Small, no ID:** an argument named as the operation (`op(op::X)::M`): the box's method calls the argument.

### Questions of meaning

- **Two methods that tie:** does a pass promise that a checked call is not ambiguous? Between two packages the user has decided that it does not. Inside one module it is 1319.
- **Results where two signatures overlap and neither is narrower:** the build refuses results that do not nest; the model takes them, since the call ties and raises. Both hold S4.
- **Declared or inferred result of the narrower method:** `g(x::X)::X = x` beside `g(x::T)::T where {T} = x` is right. The build takes it, since it reads the body; the model compares declared results and refuses it.
- **A method whose every run goes on for ever** is taken by the build, and refused by the model where its declared result does not fit.
- **"A closed type is more specific than a trait"** is said of an argument (traits §6.2); the build holds to it inside a parameter too (`Vec{Vec{T}}` before `Vec{T} where {T<:X}`).

### Chosen here (mine)

- Everything is exported: a module's entries are its check.
- A program is asked in a fully typed module where its signatures allow it, and its calls in a plain one if anything was refused, so that one refusal hides no other answer.
- A value that does not convert (`MethodError` of `convert`, `TypeError` in `new`) is an end of its own, and so is a field that is not there.
- "Kind" in the logs: the two verdicts, and what the first fault of each is about. At most two programs of a kind are made small in a run.

**Not covered:** random programs as precompiled packages, or spread over several modules; `public` and unexported entries; supertraits, a trait's parameters, defaults, structs with bounds on their parameters, tuples; `--compile-by-facts=all` and strict mode; programs of more than about fifteen definitions.

## 9. Option C and the memberships (E-1033)

**The question.** C' binds a membership's variable to one type. Then `Vector{Union{Missing,Float64}}` leaves `Iterable`, since the library says `@implement Reiterable{T} AbstractArray{T} where {T}` (finding 1293). Does C hold with the unions note's rule (§9 there), *a membership covers a union where the member's methods do*?

**The answer**
- **Yes, as far as the search goes** (`Cf`): no call of a checked method ended in "no method".
- **From a script that hands `[1.0, missing]` to checked code it takes:** each method with the vector's element type as a named variable, `f(v::Vector{T}) where {T}`; and each trait whose methods a checked package wrote, TraitTables' `Column` first. It leaves `f(xs::Iterable)` and the other traits that Base's own methods serve.
- **The second loss is a raw union's alone.** (Corrected by the main session: `Option{T}` is a struct, one type. So `Vector{Option{Int}}`, a table's column with missing cells, stays a `Column`. A script's `Vector{Union{Missing,Float64}}` does not.)
- **The repair: one type only where the body needs it** (`Ci`, "C by need"). The check reads a method with its variable open. If that passes, the variable takes unions. The search found no counterexample to it either, and in the shapes below it keeps 74 to 91 % of the right calls, where C' keeps 30 to 65 %.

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
| `family` 2 1 (checked methods only) | 1,321,716 | 91 % | 36 % | 36 % | 54 % | 83 % |
| `helper` 2 1 (checked methods only) | 1,114,634 | 97 % | 62 % | 62 % | 62 % | 87 % |
| `family helper later` 1 1 1 (checked methods only) | 23,426,047 | 91 % | 34 % | 34 % | 52 % | 75 % |
| `family plain` 2 1 | 2,552,552 | not run | 36 % | 45 % | 54 % | 83 % |
| `helper plain` 2 1 | 2,138,388 | not run | 63 % | 63 % | 63 % | 87 % |
| `family later plain` 2 1 1 | 91,465,124 | not run | 33 % | 42 % | 51 % | 80 % |
| `family helper later plain` 1 1 1 | 188,388,048 | not run | 31 % | 39 % | 48 % | 74 % |

**What `Ci` costs**
- **What a method takes follows from its body.** A new line in a body can close the method to unions, and nothing in the signature shows it. A tool can: the check knows the line. For an exported function I would have the author write it, one way or the other.
- **A method that is redefined at the prompt** with a body that needs one type does not replace the old one at a union (`redefined`): the old body still runs there. The alternative is to replace it and judge the callers again, as the build does today for a changed result.
- **Still refused:** what B' refuses too, two places for one variable whose values happen to agree.
- **It refuses later definitions that C takes** (E-1031). An open variable may be `Any`, so a later method's result has to fit there too ("Found on the way"). In `helper later plain` 2 1 1 C by need takes 14.1 million programs and C' 15.5 million. Not built: to make the later method's variable one type where its result does not fit, rather than refuse the method. Then what it takes would also follow from what else is loaded.
- **Against B':** B' keeps 6 to 16 points more of the right calls in five of the six shapes where both ran, and 3 less in the sixth (`family` 1 3). But B' judges earlier callers again, and a package can be refused for what another one does. `Ci` reads each method once.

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
- **C by need took a later definition that breaks a checked caller** (E-1031, after the merge). `g(x::T, y::T)::T = x` and `f(x::T)::T = g(x, x)` pass. Then comes `g(v::Vec{T}, x::T)::T = v.b`. At `x = Vec{Any}(Vec(M(), S()), M())` Julia takes the later method, with `T` = `Any`, and it gives an `M` where `f` promised a `Vec{Any}`.
  - 13,736 calls in `family helper later` 1 1 1 and 27,472 in `helper later plain` 1 1 1 ended so (commit caf85904b).
  - Under C the variable of the later method is one type, so that method is not taken there.
  - The cause was in the comparison of results: it did not try `Any` itself for an open variable. Repaired (`World.tries`, `atAny` in `Formal/Families.lean`). The search of E-1033 did not make this program: by its order neither method is narrower, and `later` adds only narrower ones. v1.13.2 and the build take the later one.
  - It is the same rule as before, and no new one: results are compared wherever both methods take a call. But it shows what C by need costs: where a variable is open, `Any` and the traits are among its types, and the check has to ask at them.
- **The build's check reads only what an exported or public function reaches** (finding 1332, corrected by the main session: `build/surface.jl`, `build/logs/surface.log`). Modules Q2, Q2c and Q2e of `build/families.jl` export nothing, so nothing of them was read, and `pairit(S())` raises `MethodError`. With `pairit` exported the same module is refused. So this is no hole of the check. But a module that exports nothing passes in silence.

### What was searched, and what was not

| Shape (sizes of `f`, before, after) | accepted today | by Cf | by Ck | by Ci |
|---|---|---|---|---|
| `family`, 2 1 | 69,172 | 66,001 | 67,988 | 67,988 |
| `helper`, 2 1 | 146,869 | 135,125 | 135,125 | 144,425 |
| `family helper later`, 1 1 1 | 1,759,033 | 1,571,246 | 1,701,167 | 1,680,853 |
| `plain`, 3 (`f` alone) | 165,079 | 164,086 | 164,086 | 164,086 |
| `family plain`, 2 1 | 128,933 | 124,640 | 126,627 | 126,627 |
| `family plain`, 1 3 | 474,760 | 461,274 | 469,708 | 469,708 |
| `helper plain`, 2 1 | 284,327 | 270,654 | 271,190 | 280,490 |
| `helper plain`, 1 3 | 3,972,262 | 3,927,838 | 3,927,838 | 3,935,663 |
| `later plain`, 2 0 1 | 133,695 | 132,125 | 132,125 | 132,125 |
| `family later plain`, 2 1 1 | 4,519,141 | 4,366,582 | 4,426,967 | 4,426,967 |
| `helper later plain`, 2 1 1 | 15,972,973 | 15,531,018 | 15,541,962 | 14,109,754 |
| `family helper plain`, 1 1 | 214,564 | 197,182 | 206,058 | 210,550 |
| `family helper later plain`, 1 1 1 | 13,476,098 | 12,425,378 | 12,986,472 | 13,096,840 |

- **These counts are of the model of both stages** (§8). They differ from those of E-1033 alone: an equal signature replaces, and the order of two methods follows Julia's, so `later` has more programs.
- **No call of C', Cf, Cg, Ck or Ci ended in "no method" in checked code, in any row,** nor in an ambiguity or a result outside the declared one. The same holds for `Cu`, B' and D' in the rows without `plain`. This is a search, not a proof. It had no operation at the type and none with `Self` inside another argument; there these options fail (§10).
- Not finished: `helper later` 1 1 3 and `family helper plain` 1 2 with the new options; I stopped them.
- `plain`: each method before `f` is tried checked and plain; a membership's method also with an unnamed variable; `later` after a membership is one more method of the operation.
- **Not in the model:** a trait's parameter (`Indexable{T}`). `f(xs::Indexable{T}) where {T}` has a named variable, so I expect C to refuse it at a union and `Ci` to take it where the body allows; the search says nothing on it. Nor are fields of traits, default methods, and patterns such as `Vec{Union{Missing,T}}`.
- In the model a plain method has a declared result, which is asserted. A plain method whose result is only inferred is trusted for more than the model shows.
- Two variables and supertraits are in hand-made examples only, not in the search.

**Chosen here (mine):** the order of two variables; the order of methods as written, with one type as the tie-break; a result compared at a type below a trait, which refuses `keep(x::Adds)::Adds = x` beside `keep(x::T)::T` though its body is right (the build reads the body).

## 10. The trait says that its `T` is one type (E-1035)

**The question.** The unions note, §11, has a new rule for the type variables of checked methods. A trait may say that a `T` under it is one type; every other `T` may be a union. Does S4 hold with it, and what does it cost? Two forms were asked for:
- **S (stated):** the trait says it in a line of its own.
- **O (by the operations):** a trait says it as soon as one of its operations has `Self` at two places or at the type, as `a + b`, `one(a)::Self`, `zero(T)`.

**The answer**
- **As worded, both forms fail.** The smallest programs have two lines (below). The causes are two words of the rule, "no type that holds one in its place" and "no box of the trait". Each is read at the method, and a caller that only knows `x::X` is not asked.
- **Repaired, the search found no counterexample to either form,** in the shapes and sizes of §9 and in new ones: no call of checked code ended in "no method", in an ambiguity or in a result outside the declared one. This is a search and no proof.
- **Under S a trait can gain an operation with a default and no caller changes.** Under O the first operation on two `Self` takes the unions and the boxes away from each `T` under the trait.
- **No later definition makes a verdict false,** under either form, as far as the search goes.
- **The price of S is the annotation.** Where the trait is silent, 14 to 58 % of today's small programs are refused until the author writes one. It falls to 7 to 15 % if the check does not ask at a `T` that stands at arguments alone. Once it is written, 79 to 95 % of today's right calls are kept. (The shapes of §9. With an operation at the type: up to 60 %, up to 32 %, and 69 to 93 %.)
- **Every repaired option of §3 and §9 fails too,** B', C', D' and C by need, where a trait has an operation at the type or one with `Self` inside another argument. Their searches had no such trait. For the forms of C one rule closes it.
- **S with its annotations written by a tool is C by need,** but for the boxes. The search shows it call by call.

### The rule, exactly

`S'` and `O'` in `Formal/Stated.lean`. The differences from the words of the note are marked "repaired".

**A variable of a checked method**
- It is **one type** if its bound is a trait that says so, or a trait under one that does, or if the author wrote `@enforce_concrete_only T`.
- Every other named variable is **open**.
- A variable without a name (`Vec{<:X}`) is read at its bound, as under C'.

**What one type takes.** Each concrete type of Julia: no union, no trait, no `Any`.
- **Repaired:** `Vec{Union{M,S}}` is taken. It holds a union, and it is one type. As worded it was not.
- No box, where the variable's bound is a trait.
- **Repaired:** a value of which only a trait is known (`x::X`) goes to a one-type variable only where it cannot be a box. Else the caller is refused, at its line.

**What the check reads**
- Once, at the definition: a one-type variable at a stand-in that is one type, an open one at a stand-in that may be a union.
- A body that needs one type of an open `T` is refused.
- **An operation with a second `Self`,** or with `Self` at the type or inside another argument, is no operation of an open `T`, of a union, or of a box. So `a + b` at an open `T` is refused, even where the operation has a default that would take the two.

**A membership's variable** (`@implement X Vec{T} where {T}`). It follows the methods, as under `Cf` (§9). Where a method's variable is open, the membership covers the union; where it is one type, it does not. Decided once, where the membership is stated.
- So under S a plain method, or a checked one with no annotation, gives the union. Under C' a checked one with a name never does.
- An operation on two `Self` is not asked at the union, since no open `T` can call it.

**The boxes**
- **Repaired:** the box of a trait is in the trait, unless the trait says "one type".
- It has the operations with `Self` alone. Where the result is a plain `Self`, it gives a box again.

### As worded, both forms fail

`logs/s-worded.log`, `family helper` 2 1, 1,204,609 programs of today; `logs/s-worded-types.log`. "With a tool": the annotations that the check asks for are written, as an author would.

| | programs taken | wrong, with a union | wrong, with a box | a wrong result |
|---|---|---|---|---|
| S, the trait silent | 594,453 | 0 | 18,900 | 292 |
| the same, with a tool | 1,166,188 | 48,840 | 47,258 | 310 |
| S, the trait says it | 767,701 | 3,787 | 10,998 | 0 |
| the same, with a tool | 1,097,805 | 21,916 | 58,950 | 14 |
| O | 746,884 | 3,498 | 10,330 | 0 |
| O, with a tool | 1,104,271 | 23,564 | 55,443 | 14 |

The smallest programs, each a `#guard` in `Formal/Stated.lean`:

1. **A type that holds a union, at a caller that knows only the trait.** `Vec{Union{M,S}}` is in `X`, and the caller passes its check.
   ```julia
   keep1(x::T)::T where {@enforce_concrete_only T <: X} = x     # or X says "one type"
   hand(x::X)::X = keep1(x)
   hand(Vec{Union{M,S}}(M(), S()))        # no method of keep1
   ```
   Two repairs: take such a type (S'), or refuse the caller (`Sh`). `Sh` keeps less (69 % of the right calls against 87 %, `logs/s-others.log`) and breaks the promise on growing traits (below).
2. **A box at the same place:** `hand(Dynamic{X}(M()))`. The caller has to be refused. That is the price: `hand` is right at every value but a box.
3. **A box that the code names:** `f(x::Dynamic{X}) = op(x, x)`. This is 1263, and no part of the question on unions.
4. **A wrong result:** `op(x::X)::Self` at a box gives the object, not a box (1264).

### What the search found

The programs that are taken, of those that today's check takes. "Annotated": with the annotations that the check asks for, written by a tool. **No call of S and O, repaired, ended in "no method" in checked code, in "two methods fit" or in a result outside the declared one, in any row and any column.**

| Shape (sizes of `f`, before, after) | accepted today | S, trait silent | the same, annotated | S, trait says it | the same, annotated | O | O, annotated |
|---|---|---|---|---|---|---|---|
| `f` alone, 3 | 165,079 | 113,139 | 163,160 | 123,361 | 163,635 | 119,401 | 163,734 |
| `family`, 2 1 | 69,172 | 51,064 | 68,120 | 55,706 | 67,165 | 55,289 | 67,263 |
| `helper`, 2 1 | 146,869 | 72,596 | 144,876 | 97,975 | 141,193 | 86,488 | 143,023 |
| `family helper later`, 1 1 1 | 1,759,033 | 881,758 | 1,710,195 | 1,186,010 | 1,607,560 | 1,140,914 | 1,618,113 |
| `family plain`, 2 1 | 128,933 | 94,865 | 126,879 | 104,294 | 125,675 | 103,618 | 125,798 |
| `family plain`, 1 3 | 474,760 | 403,357 | 472,143 | 429,900 | 465,876 | 428,712 | 466,088 |
| `helper plain`, 2 1 | 284,327 | 150,063 | 282,169 | 204,981 | 276,078 | 179,881 | 279,066 |
| `helper plain`, 1 3 | 3,972,262 | 1,624,417 | 3,929,209 | 2,523,378 | 3,901,662 | 2,089,532 | 3,923,131 |
| `later plain`, 2 0 1 | 133,695 | 99,407 | 132,041 | 110,096 | 131,921 | 109,370 | 131,962 |
| `family helper plain`, 1 1 | 214,564 | 139,078 | 213,628 | 171,640 | 203,616 | 168,222 | 204,526 |
| `family later plain`, 2 1 1 | 4,519,141 | 3,274,969 | 4,432,675 | 3,636,867 | 4,389,536 | 3,631,165 | 4,390,849 |
| `helper later plain`, 2 1 1 | 15,972,973 | 6,155,693 | 14,236,229 | 9,496,449 | 13,955,218 | 8,318,472 | 14,059,240 |
| `family helper later plain`, 1 1 1 | 13,476,098 | 8,081,759 | 13,338,790 | 10,351,093 | 12,650,971 | 10,189,023 | 12,686,516 |
| `f` alone with `types`, 3 | 116,548 | 78,829 | 115,081 | 86,195 | 115,248 | 86,195 | 115,248 |
| `family helper types`, 2 1 | 148,938 | 56,256 | 145,159 | 98,134 | 142,024 | 98,134 | 142,024 |
| `family helper later plain types`, 1 1 1 | 786,670 | 311,066 | 713,035 | 551,517 | 696,316 | 551,517 | 696,316 |

- Each row is a log `logs/s-table-*.log`. The same holds for `Si` and `Oi`, where a `T` at arguments alone is not asked (below).
- The counts of C', Cf, Ck and Ci in these logs are those of §9. Theirs are 0 too, but for the rows with `types`.
- **Annotations by hand.** `logs/s-mix.log`, `s-mix-types.log`, `s-mix-plain-laterfamily.log` (13,476,098 programs): the annotation on each choice of `f`, `g` and `op`, so also where the check does not ask for one. 0 wrong. It found a hole in my first check, which is closed: an annotated `T` with no bound may hold a box, and a test `x isa X` then shows it (`shownByTest`).
- **The search can see a fault.** The same programs give thousands of wrong calls under today's rule, and under S and O as worded.

### What is kept, and how many annotations

Right calls kept, of those that run today. The values are chosen to be hard, so the shares compare the options and say nothing about real code. S and O are given with the annotations that the check asks for. B' is from the logs of §9.

| Shape | today | B' | C' | Cf | Ck | Ci | S, trait silent | S, trait says it | O |
|---|---|---|---|---|---|---|---|---|---|
| `f` alone, 3 | 1,836,684 | 97 % | 65 % | 65 % | 65 % | 91 % | 92 % | 84 % | 88 % |
| `family`, 2 1 | 1,321,716 | 91 % | 36 % | 36 % | 54 % | 83 % | 93 % | 60 % | 63 % |
| `helper`, 2 1 | 1,114,634 | 97 % | 62 % | 62 % | 62 % | 87 % | 88 % | 76 % | 82 % |
| `family helper later`, 1 1 1 | 23,426,047 | 91 % | 34 % | 34 % | 52 % | 75 % | 84 % | 52 % | 55 % |
| `family plain`, 2 1 | 2,552,552 | not run | 36 % | 45 % | 54 % | 83 % | 93 % | 66 % | 68 % |
| `family plain`, 1 3 | 7,998,522 | not run | 33 % | 41 % | 49 % | 82 % | 95 % | 63 % | 64 % |
| `helper plain`, 2 1 | 2,138,388 | not run | 63 % | 63 % | 63 % | 87 % | 89 % | 77 % | 83 % |
| `helper plain`, 1 3 | 26,554,880 | not run | 65 % | 65 % | 65 % | 84 % | 84 % | 74 % | 79 % |
| `later plain`, 2 0 1 | 2,782,970 | not run | 33 % | 42 % | 50 % | 82 % | 93 % | 64 % | 66 % |
| `family helper plain`, 1 1 | 2,977,854 | not run | 30 % | 39 % | 48 % | 77 % | 88 % | 56 % | 58 % |
| `family later plain`, 2 1 1 | 91,465,124 | not run | 33 % | 42 % | 51 % | 80 % | 93 % | 61 % | 62 % |
| `helper later plain`, 2 1 1 | 166,066,728 | not run | 54 % | 57 % | 61 % | 75 % | 79 % | 63 % | 66 % |
| `family helper later plain`, 1 1 1 | 188,388,048 | not run | 31 % | 39 % | 48 % | 74 % | 86 % | 54 % | 55 % |
| `f` alone with `types`, 3 | 1,321,614 | not run | 63 % | 63 % | 63 % | 88 % | 93 % | 84 % | 84 % |
| `family helper types`, 2 1 | 1,540,300 | not run | 45 % | 45 % | 52 % | 77 % | 69 % | 60 % | 60 % |
| `family helper later plain types`, 1 1 1 | 7,367,440 | not run | 43 % | 48 % | 53 % | 70 % | 70 % | 55 % | 55 % |

**How many programs need an annotation.** Programs of today that are refused as they stand, and pass once the annotations are written:

| Shape | S, trait silent | S, trait says it | O | S silent, `T` at arguments alone not asked | O, the same |
|---|---|---|---|---|---|
| `f` alone, 3 | 30 % | 24 % | 27 % | 8 % | 5 % |
| `family`, 2 1 | 25 % | 17 % | 17 % | 8 % | 3 % |
| `helper`, 2 1 | 49 % | 29 % | 38 % | 11 % | 8 % |
| `family helper later`, 1 1 1 | 47 % | 24 % | 27 % | 13 % | 5 % |
| `family plain`, 2 1 | 25 % | 17 % | 17 % | 8 % | 3 % |
| `family plain`, 1 3 | 14 % | 8 % | 8 % | 7 % | 3 % |
| `helper plain`, 2 1 | 46 % | 25 % | 35 % | 11 % | 7 % |
| `helper plain`, 1 3 | 58 % | 35 % | 46 % | 9 % | 6 % |
| `later plain`, 2 0 1 | 24 % | 16 % | 17 % | 9 % | 4 % |
| `family helper plain`, 1 1 | 35 % | 15 % | 17 % | 7 % | 2 % |
| `family later plain`, 2 1 1 | 26 % | 17 % | 17 % | 9 % | 3 % |
| `helper later plain`, 2 1 1 | 51 % | 28 % | 36 % | 15 % | 9 % |
| `family helper later plain`, 1 1 1 | 39 % | 17 % | 19 % | 10 % | 3 % |
| `f` alone with `types`, 3 | 31 % | 25 % | 25 % | 8 % | 5 % |
| `family helper types`, 2 1 | 60 % | 29 % | 29 % | 32 % | 6 % |
| `family helper later plain types`, 1 1 1 | 51 % | 18 % | 18 % | 28 % | 4 % |

- **By kind of method** (`logs/s-table-one.log`, `f` alone up to size 3, over the four traits):

| Where the variable stands | methods today | need an annotation under S, the trait silent | under O | can not pass at all under S |
|---|---|---|---|---|
| inside another type, `Vec{T}`, no bound | 33,475 | 7,290 (22 %) | 7,391 (22 %) | 179 |
| inside another type, `T <: X` | 21,157 | 2,753 (13 %) | 1,225 (6 %) | 37 |
| at arguments alone, no bound | 68,447 | 31,475 (46 %) | 32,537 (48 %) | 1,379 |
| at arguments alone, `T <: X` | 28,563 | 8,503 (30 %) | 3,180 (11 %) | 149 |

- **Most of them are for nothing.** In `f(x::T) where {T}` a `T` is never a union at a call: it is the type of the value. The check can read such a variable as one type, which may be a box or may hold a union. Then the third row falls to 0, and the fourth to 2,870 (10 %) under S and 452 (2 %) under O. The build's option `unions = true` does this already. The search found no counterexample to it (`Si`, `Oi` in the logs).
- **What is lost once the annotation is there** is each call at a union (and, under a trait, at a box) of a method that needs one type. For `f` alone S with a silent trait turns away the 28,682 calls that go wrong today, and 138,523 that are right, such as `Vec(v.a, x)` where the two values happen to be of one type. Of the right ones it loses 5 to 21 % by shape where the trait is silent. Where it says "one type" it loses 16 to 48 %, O 12 to 45 %: there the methods that would be right at a union close too.

### C by need is S with a tool

`logs/s-tool*.log`. The question was whether `Ci` and S with the annotations written by a tool are one option.
- **With the same boxes they are.** `Sb` is S with the tool, with the boxes of the unions note §8, and with an annotated `T` that may be a box, as a `T` of C by need may. Beside it `Ci` has the one rule for operations at the type (below). The two take the same programs, and every call ends the same way, with the same value: no difference in 1,204,609 programs and 15.5 million calls of `family helper` 2 1, nor with `types`, with plain methods, or with a later definition.
- So S and C by need differ in three things, and each difference has one of them for its cause:

| | programs lost, and gained, under S | right calls lost or changed | new right calls | where |
|---|---|---|---|---|
| An annotated `T` is no box. `f(x::T) where {T <: X} = Vec(x, x)` at a box; and a caller that only knows `x::X` is refused | 938, 0 | 154,106 | 0 | `Ci1>Su-t`, `s-tool.log` |
| A box is in its trait unless the trait says "one type" | 5,160, 16,836 | 382,854 | 1,897,135 | `Su-t>S'-t`, `s-tool.log` |
| An operation at the type, or with `Self` inside another argument, is none of an open `T` | 1,502, 0 | 212,906 | 190 | `Ci>Ci1`, `s-tool-types.log`. It is the repair of a fault |

- In the second row 54,852 of the calls that differ have no box. Where the box is in the trait, a value of which only the trait is known may be one. So `f(v::Vec{T}, x::T) where {T <: X} = g(x)`, with a `g` that needs one type, needs the annotation too, and no longer takes a `Vec{Union{M,S}}`. And a test for the trait does not open an operation on two values (below).
- What the counts do not show is who is told. C by need closes the method in silence. S refuses it until the author writes the word.

### The boxes: which of the two rules

The unions note, §8, has two rules. Rule 1: a box is in its trait only where `Self` is alone. Rule 2: an operation with the plain result `Self` gives a box again at a box.

| | S | O |
|---|---|---|
| Rule 1 | Not needed for S4 in this form. With it S4 holds too (`Su`), but then a trait cannot grow: its first operation on two `Self` takes the boxes out. In its place: a box is in its trait unless the trait says "one type", and it has no operation with a second `Self`. | The same thing: a trait with such an operation says "one type". |
| Rule 2 | **Needed.** Without it 672 calls are wrong in `logs/s-others.log` (`Sn`). | Not needed, since `again(x)::Self` closes the trait to its box. If O reads the arguments alone, it is needed: again 672 (`Oan`). |

The program for rule 2, right under S with the rule and "no method of `second`" without it:
```julia
second(v::Vec{T}, x::T)::T where {T} = x
chosen(v::Vec{T}, x::T)::T where {T <: Again} = second(v, again(x))      # again(x)::Self
chosen(Vec(box(M()), box(S())), box(M()))
```

### When a trait grows

A second operation `op2` is added to the trait, and no other body uses it. Nine ways: with a default, on one `Self`, on two, at the type; or with no default, where the members' authors add the method. `logs/s-grow.log`, `family helper` 1 1, 59,722 programs; S and O with the annotations. "Lost" counts what was right before: programs refused; calls refused, not taken or with another value.

| | right calls before | `op2` has `Self` alone: lost | `op2` has two `Self`, or is at the type: lost | the same with no default, and a family's new method needs one type: lost |
|---|---|---|---|---|
| Today's build | 808,780 | 0 | 0 | 0 |
| Traits §10.6 as a rule of dispatch | 736,582 | 0 | 132 programs, 7,999 calls; **316 of them raise in checked code** | the same |
| B' | 756,666 | 0 | 244 programs, 17,971 calls, each with a box and refused at its line; none for one at the type | the same |
| C' | 251,612 | 0 | 250 programs, 10,174 calls, each with a box | the same |
| C by need | 629,957 | 0 | 250 programs, 24,426 calls, each with a box | 5,225 programs, 294,923 calls |
| **S, trait silent** | 711,528 | 0 | **0** | 4,975 programs, 350,212 calls |
| **S, trait says it** | 414,590 | 0 | **0** | 2,549 programs, 112,180 calls |
| **O** | 440,160 | 0; with the result `Self` as in the next column | **397 programs, 25,754 calls,** 13,397 of them with no box | 2,946 programs, 137,892 calls |

- **S: nothing changes,** no verdict, no call, no value, for each operation with a default. The same holds with plain methods and with a later definition (`s-grow-plain.log`, `s-grow-later.log`).
- **The exception is the member's own method.** If the new method of a family has a one-type `T`, the family covers the union no longer. The `T` is one type by the annotation, or by the statement of its trait: under a trait that says it, a family of plain methods that gets its first checked one closes so (3,960 programs in `s-grow-plain.log`). Under C by need it happens with no word in sight.
- **The other repair does not give this.** If one type holds no union, as the note words it (`Sh`), a default that needs one type, `op2(x::T, y::T)::Vec{T}`, takes `Vec{Union{M,S}}` out of the trait: 4,149 programs, 263,693 calls.
- **With the box rules of the unions note, §8,** S loses boxes as C by need does (`Su`: 220 programs, 18,204 calls).
- Two of the defaults are refused themselves under today's rule, and one of them under B'. They are left out.
- **O:** the first operation on two `Self`, or at the type, closes every `T` under the trait. `first2(v::Vec{T}) where {T <: X} = v.a` is right at `Vec{Union{M,S}}` before and has no method there afterwards. A checked caller in another package is refused at its line; a script's call raises.
- **C' and C by need** lose the boxes, by rule 1. They lose no unions.
- **Without a default** a member that has no method is refused under every option. Whoever adds such an operation breaks the other packages' members.
- **The boxes today.** The note says that an operation on two `Self` closes the trait's variables to boxes already (traits §10.6). On the build this holds in the check of a closed program alone (read in the compiler, `closed_drop_kept_bindings`; not run). A package's check and a call at the prompt bind the box, before and after (`build/logs/stated.log`, `boxed`). So today nothing is lost, and a body that does use `op2` raises at a box (`hand2`).

**Adding the statement, or dropping it** (`logs/s-statement.log`; with a tool in both):
- Added: callers at a union or a box lose the method. Of 1,180,859 programs 66,666 are refused, at the caller's line. 6.3 million of 17.3 million right calls are not taken any more.
- **353,190 calls give another value, and nobody is told:** where a wider method stands beside, or a test `x isa X` now says "no" for a family at a union. No call of checked code raises.
- Dropped: a body that needed it is refused at its own line, until the author annotates it.

**Adding an annotation** to a method that others call (`logs/s-annotate.log`):
- On a helper `g`: 162,030 of 589,429 programs are refused, each at the line that calls `g`. No call changes its value, and none raises.
- On a method that serves a trait: the family loses the union. 127,538 programs are refused, 3.3 million calls are not taken, and **113,478 give another value in silence,** by the same two ways. The smallest, a `#guard` (`asks`):
  ```julia
  asks(v::Vec{Union{M,S}})::Any = v isa X ? v.a : v       # gives v.a; with op's T annotated it gives v
  ```

### A later definition

- **None makes a verdict false.** No call of checked code goes wrong in any shape with a later definition, and the check reads nothing again.
- **But a definition read again, after the later one, can be refused.** The logs count it (`unstable`). It is 0 in each shape but one. In `helper later plain` 2 1 1 it is 0.1 to 0.5 % of the programs, under S and O as under C' and C by need. The smallest:
  ```julia
  handle(x::T)::T where {T <: Num} = x
  dead(v::Vec{Num})::Vec{Num} = v isa Num ? handle(v) : v      # passes: no Vec is a Num, and handle gives a T
  handle(v::Vec{<:Num})::Any = v                               # later. `dead`, read now, is refused: its branch may give an Any
  ```
  The runs stay right. Whoever makes the branch live, by `@implement Num Vec{T}`, is refused, since the two results disagree there.
- So the order of the definitions can decide whether such a body passes. It is so under today's rule too, and has nothing to do with unions. On the build this body, and a second kind (`x isa X ? g(x) : x`), had one verdict in both orders (`build/logs/stated.log`).
- The count can see a fault: under B without its repair it is 21,546 of 1,708,790 programs, where C', S and B' have none (`logs/s-control.log`, `s-table-later.log`).

### The cases asked for

All are `#guard`s in `Formal/Stated.lean`.

- **`Shape`, `total`, `overlap`.** `total(v::Vec{T}) where {T <: Shape}` takes a vector of several shapes, and one of boxes. Under S it goes on doing so when `overlap(a, b::Self)` comes; under O it does not. A method that calls `overlap(v.a, v.b)` is refused until its author annotates `T` or the trait says "one type".
- **A trait under two, one of which says it.** A `T` under the lower trait is one type, for the operations of both. A `T` under the silent one is open, though each member of the lower trait is in it. So a caller whose `T` is under the silent trait cannot call a method whose `T` is under the lower one.
- **Two variables, one of each kind:** each for itself. `twok(v::Vec{T}, w::Vec{R}) where {T <: Num, R}` takes any `w`, and only a `v` of one type.
- **A trait's own default that calls its operation on two `Self`** (`self(x::T) = overlap(x, x)`). Where the trait is silent, its own author has to annotate the default. That is a sign that the trait should say it, and the check could note it. A box then hands `self` on to the value it holds.
- **`struct Steps{T <: Num}` and `step(s::Steps{T}) where {T}`.** By the method's own text `T` has no bound. So it is open, and a body that adds two of its values needs the annotation.
  - Nothing of this is needed for S4. It decides who writes the word: by the note's count 15 of ODECore's methods are of this kind.
  - The other reading (`byStruct`): the bound that the struct states counts. Then `step` needs nothing. But a method that only hands the struct on no longer takes a `Steps{Union{M,S}}`, and its text does not say so.
  - A third (`structsOne`): nobody can make a `Steps{Union{M,S}}`. Then both readings agree at each value there is. It refuses a type that Julia allows.
  - The search has no struct with a bound. These are by hand.
- **Under S, a test for the trait does not open its operations on two values.** `f(x::T) where {T} = x isa X ? op(x, x) : x` is refused, annotated or not: the value may be a box. Right is a test for a type (`x isa M`), or a trait that says "one type", or the form where an annotated `T` is never a box (`noBoxEver`, `Sx` in `logs/s-others.log`: no counterexample, and 83 % kept against 87 %).

### The other options fail at an operation at the type

Two traits were not in the searches of §5 and §9: `op(::Type{Self})`, and `op(x, v::Vec{Self})`.

```julia
has(v::Vec{X})::Int = isin(v.a, v)                            # isin(x, v::Vec{Self}); fails under every option of §3 and §9
zeroof(v::Vec{T})::T where {T <: Zero} = zero1(T)             # zero1(::Type{Self})::Self; fails under B', C by need, and D' where not annotated
```

- The cause: the trait's declaration settles the call, whatever `Self` is found to be.
- Wrong calls in `family helper types` 2 1, 148,938 programs (`logs/s-table-types.log`): C' and Cf 32, Ck 2,095, Ci 6,815; S and O 0. With B' 12,877 wrong calls, `Cu` 32, D' 556 (`logs/s-repaired-types.log`).
- **One rule closes it, and S and O have it:** such an operation is one of one type only. With it the search finds nothing in C', Cf, Ck and Ci either (`C'1` to `Ci1` in `logs/s-others-types.log`).
  - It changes no count of C by need in `family helper` 2 1 with the traits of §9 (`logs/s-others.log`).
  - B' and D' need another wording. With this one nothing is wrong either, but B' keeps 51 % of the right calls in place of 90 %: it refuses `zeroof` at one type too, since only a call knows more than that `T` is open.
- **On the build** (`build/logs/stated.log`) `zeroof`, and `has` at `v::Vec{In}`, pass the package check and raise. With `unions = true` the check names `zeroof`. It passes `has`, which has no type variable. `has` at `Vec{Union{M,S}}` is refused today.

### Beside each other

Each is given repaired. No order of preference is meant.

| | B' | C' | C by need | S | O |
|---|---|---|---|---|---|
| Who says that `T` is one type | nobody; each call is read at its types | the variable's name | the body | the trait in a line, or the author at the method | the trait's operations, or the author |
| Where a reader sees it | nowhere | at the signature | nowhere; a tool can show it | at the trait, and at the annotation | by reading all operations of the trait and of those above it |
| What an author writes | nothing | nothing | nothing | the annotation, where a body needs one type and the trait is silent | the same, more seldom |
| A new line in a body that needs one type | the callers are refused | nothing happens | the method closes to unions in silence | refused at the line | refused at the line, or nothing where the trait closes |
| Right calls kept | 91 to 97 % | 30 to 65 % | 74 to 91 % | trait silent 79 to 95 %, trait says it 52 to 84 % | 55 to 88 % |
| A trait gains an operation on two `Self`, with a default | a caller with a box can be refused at its line | callers with a box lose the method | the same | nothing | callers with a union or a box lose the method |
| A later definition | is judged against the earlier callers, and can be refused for them | changes nothing | changes nothing | changes nothing | changes nothing |
| A word to open a closed `T` | not needed | none | not needed | none | none |
| Boxes | rule 2 | rules 1 and 2 | rules 1 and 2 | rule 2, and "unless the trait says it" | rule 1 |

- Part of what S keeps over C by need is the rule for boxes, which C by need could have too: with the same boxes the two keep 77 % and 78 % (`Su-t`, `Ci` in `logs/s-others.log`).

### What was searched, and what was not

- The shapes are those of §5 and §9. New are `types` (the two traits above), a trait with its statement, annotations on each method, and a trait with one more operation.
- The sizes are in the first table. All are finished but these, which I did not start: `f` of size 3 beside anything else, `helper later` 1 1 3, and any shape of §9 at a size above its table.
- **Not searched:** two traits at once; a trait under two; a struct with a bound; two variables; a trait's parameter (`Indexable{T}`); operations with more than two arguments; unions of three types; two later definitions, one after the other; growth in more than one step. A trait under two, a struct with a bound and two variables have cases by hand.
- "Needs one type" is the model's check, at its stand-in for an open `T`. How many methods of real packages need the annotation is not in the model. The count over the twelve modules is E-1034's.
- B' ran with plain methods in `s-grow-plain.log` only. The 4,761 wrong calls that the log counts for it stand in a plain method, which calls `op(x, x)` at a box.
- On the build only the programs of `build/stated.jl` were run. S and O are not built.

### Chosen here (mine)

- **O reads "two places" as the build's check does** (`_same_type_trait`): a receiver and a plain result `Self` count. But `Self` inside another argument counts here too, and on the build it does not. Read by the arguments alone (`Oa`), O needs rule 2 and keeps 62 % in place of 57 %.
- A membership's variable follows the methods, and not the trait's statement. The statement speaks of a `T` under the trait, and a family's `T` mostly is not.
- "One type" takes a type that holds a union. The other way, and its price, is above.
- An operation on two `Self` is none of an open `T` even where a default would serve it. Otherwise dropping the default would refuse callers.
- **"With a tool":** each variable of a method starts as one type. In the order written each is opened where the method's check still passes. What stays one type has the annotation.

## 11. Next

- The user's decision on unions (§3, §9, §10). It can rest on the model: where the model and the build differ, no refutation and no repaired option is touched.
- S4 for C' looks provable first: its check looks at no caller. The statement should also say that a run does not end with a value that does not convert; the search finds none for the repaired options (§5).
- The faults of the build, 1310 to 1319. 1310 and 1311 first: both are about what the check reads a variable or a value at, and neither needs a union or a box among the values. 1315 before two fully typed packages share a trait.
- The comparison again after a change of the check: `compare.sh`, 10 minutes on 12 cores for some thousand programs. It finds a changed verdict at once.
