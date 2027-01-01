# formal (E-1027): a model of a small core, in Lean

The plan: `writeup/plans/2027-01-01-formal-semantics.md` (W-200), step 1. The question: **does a generic method that passes its check ever lack a method?** That is the plan's S4, asked of each option of `writeup/plans/2026-12-26-unions.md` §4.

**In short**
- The model is 790 lines, longer than the plan's "some hundred"; the known cases and the proofs are 300 more. It agrees with the build on all 50 calls that were run on both, 21 wrong and 29 right.
- **S4 is false under each of A, B, C and D as the notes word them.** Each has a small program, checked by Lean's kernel (`Formal/Options.lean`) and run on today's build (`build/found.jl`).
- Each of B, C and D can be repaired. For the repaired options the search found no counterexample (§3).
- **The boxes are a question of their own.** They break all four options in the same way, and the same two rules close them whatever is chosen for unions (§4).
- **Only C gives a pass that no later definition breaks,** as far as the search goes. B and D have to judge the earlier callers again, and refuse the later package for a fault in an earlier one (§4).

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
| `Formal/Show.lean` | a program of the model as Julia source |
| `Search.lean`, `search.sh`, `collect.py` | the search |
| `build/` | the same programs on the build: `known.jl`, `found.jl` |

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
| `family helper later`, 1 1 1 | 815,391 | 760,712 | 693,092 | 712,373 | 760,712 |
| `family helper`, 1 2 | 4,478,067 | 4,133,289 | 3,923,972 | 4,055,502 | 4,133,289 |
| `helper`, 1 3 | 1,987,185 | 1,958,757 | 1,957,497 | 1,956,618 | 1,958,757 |
| `helper later`, 1 1 3 | 8,202,633 | 7,821,726 | 7,934,446 | 7,863,096 | 7,821,726 |

- The logs name three commits: the model is the same in all of them, and the later ones changed examples and this page. "dirty" is this page and the logs.
- Each log in `logs/` has its counts for every option and the smallest cases. Each shape also holds the programs without what stands before `f`, so the rows overlap and do not add up to a number of different programs.
- **No call of a repaired option ended in "no method" in any row.** Under today's rule 0.5 to 2.3 % of the calls did. This is no proof, and only up to these sizes.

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

## 8. The comparison by random programs (E-1031)

**Read first (2027-01-01): the nine refutations hold, and the record of why was thinner than it said.**
- The package check reads a module's entries only: what it exports, and what it adds to others' functions. The modules of `found.jl` export little, so "passes the check" said nothing of `beside`, `double`, `selfres`, `direct`, `pairup`, `handon`, `addc`, the three of `P5` and `cplus`.
- `build/common.jl` now has every method read and prints how many. Of those eleven the build refuses one: **`direct(x::Dynamic{Again}) = Vec(again(x), x)`.** The model took it. An operation at a box gives the object, and the check knows it by the trait only. The model is repaired (`atBox` in `Check.lean`).
- `direct` is in no refutation. All nine programs pass the build's check with every method read, and raise; the nine theorems still build.

Next: the generator and the two readers.

## 9. Next

- The user's decision. Then step 2 of the plan, the comparison by random programs: `Formal/Show.lean` already writes a program as Julia source, so what is missing is a run of many in one process.
- S4 for C' looks provable first: its check looks at no caller.
