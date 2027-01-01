# E-1024: the laws of types and memberships, asked of the build

**The question.** Declared subtyping and subtyping by memberships are two relations. Seven laws say how they must behave ([the model](../../../writeup/plans/2027-01-01-types-as-sets.md)). Does the build keep them, on random small types?

**The tool:** [`../../tools/laws/`](../../tools/laws/README.md): how to run it, how to read a report, what to do with a new violation. It repairs nothing.

**The answer.** The build breaks a part of each of the seven laws, by 15 rules of its own (ten of them new) and by 8 of plain Julia's. Some laws of the note do not hold as they are worded ("The note's laws", below).

**Baseline.** v1.13.2, asked the same case with no trait: each trait an abstract type, each membership a declared supertype, or left out.

**Builds.**

| Name | Julia | TraitWorld |
|---|---|---|
| tjoin | f8d7124bbc | eee5c84 |
| wrap (`next`) | ad32c3a416 | eee5c84 |
| opt | a7867d742d | e5f10ba |
| v1.13.2 | 45b6d15e34 | none |

The tool's runs are on a compute node (the probes ran on the login node), in the product's setting unless `--all` is named, strict mode off. The node and its load stand in the first line of each log.

## How it is judged

1. **The known faults, without being told.** `--until ID` takes the worlds in order until the rule's first violation. Two jobs each, side by side ([log](logs/known.log), with every program):

| Finding | Build | Seed 1: world, questions, seconds | Seed 2 | The smallest program |
|---|---|---|---|---|
| 1228 | tjoin | 4; 97,037; 16 | 19; 301,529; 20 | `abstract type A{T<:X} end`, `A{Int} <: A` after the membership of `Int` is taken back: false |
| 1227 | tjoin | 7; 142,513; 23 | 4; 58,716; 16 | `Tuple{X} == Tuple{Union{X,Int}}` with `Int` in `X`: true, but `isa Type{…}` and a parameter say no |
| 1236 | v1.13.2 | 19; 194,402; 13 | 761; 7,806,580; 63 | `Type{Tuple{T} where T<:A} <: Type{Tuple{A}} <: DataType`; the first is not under `DataType` |
| 1164 | opt | 11; 52,465; 346 | 16; 81,975; 205 | `typejoin(All{X,Int}, S)` for `struct S <: X`: does not end |
| 442 | tjoin | 48; 723,573; 67 | 120; 1,787,921; 73 | `convert(X, S())` after the removal: gives `S` |
| 934 | tjoin | not in 179 worlds, 304 | 105; 1,575,825; 84 | `g(::Vector{T}, ::T)` at `(Vector{X}(), Vector{Int}())` after the removal: still taken |
| 470 | tjoin | not run | not in 3,467 worlds, 302 | found in the deep runs: seed 112 world 65, and with `--all` seed 207 world 320 |

   The time holds the shrinking. 1164 is slow because each hang waits for its limit.

2. **Every new violation is real.** The run asks each smallest program again in a fresh process, without the tool, and prints the answers beside it. What does not come out again is listed apart. By hand, each new rule once more: [`probes/new.jl`](probes/new.jl), [`escape.jl`](probes/escape.jl), [`crash.jl`](probes/crash.jl), [log](logs/probes-new.log).
3. **The time.** The default run takes 67 s: 663 worlds, 10.4 million questions ([log](logs/default-tjoin.log)). `deep.sh` splits by seeds and leaves out the seeds that are done.
4. **Expected violations** stand in [`expected.jl`](../../tools/laws/expected.jl), each with its finding. A run fails on a new one only, and says when an old one is gone: on tjoin it says so of 1164, on wrap of 1228.

## How often each law fails

tjoin, seeds 101 to 116, 240 s each: 14,125 worlds, 219 million questions ([log](logs/deep-tjoin.log)). Laws that end in `0` ask the declared relation.

| Law | It says | Worlds | Times | Looked at | Plain's |
|---|---|---:|---:|---:|---:|
| `L1.meet` | a value in A and in B is in typeintersect(A, B) | 76 | 731 | 85 | 44 |
| `L1.trans` | A <: B and B <: C give A <: C | 315 | 1,105 | 94 | 36 |
| `L1.trans0` | A under B and B under C give A under C, by declared types | 217 | 1,325 | 93 | 59 |
| `L1.typeof` | typeof(v) <: A and v isa A agree | 3 | 3 | 3 | 0 |
| `L1.value` | v isa A and A <: B give v isa B | 125 | 661 | 90 | 26 |
| `L2.above` | two spellings lie above the same types | 130 | 289 | 91 | 11 |
| `L2.above0` | two spellings lie above the same types, by declared types | 38 | 198 | 71 | 58 |
| `L2.holds` | two spellings hold the same values | 39 | 218 | 57 | 20 |
| `L2.same` | two spellings are one type | 5 | 6 | 6 | 3 |
| `L2.under` | two spellings lie under the same types | 111 | 428 | 87 | 76 |
| `L2.under0` | two spellings lie under the same types, by declared types | 106 | 423 | 87 | 80 |
| `L3.back` | memberships taken back give the answers from before | 190 | 3,548 | 87 | 0 |
| `L4.old` | code compiled earlier answers as the question in a fresh session with the same memberships | 1,034 | 1,286 | 85 | 0 |
| `L4.ref` | the answer is a fresh session's with the same memberships | 242 | 322 | 83 | 0 |
| `L5.under` | an application lies under its wrapper | 2,394 | 4,396 | 82 | 0 |
| `L5.under0` | an application lies under its wrapper, by declared types | 2,870 | 10,629 | 82 | 0 |
| `L6.eq` | ==, isequal, Type{T} and a type parameter agree | 3,118 | 10,204 | 82 | 2 |
| `L6.hash` | types that are one have one hash and are one key | 1,808 | 6,670 | 79 | 77 |
| `L7.join` | typejoin is above both | 5,997 | 94,424 | 79 | 74 |
| `L7.join0` | typejoin is above both, by declared types | 6,322 | 144,460 | 79 | 34 |
| `L7.promote` | promote_typejoin is above both | 3 | 10 | 9 | 8 |
| `L7.tmerge` | inference's join is above both | 1 | 1 | 1 | 0 |
| `L7.world` | typejoin does not depend on the memberships | 1 | 4 | 4 | 0 |
| `answers` | every question at types that can be made ends, raises nothing and ends no session | 371 | 595 | 79 | 1 |

- Never broken: `L1.contains`, `L1.refl`, `L1.refl0`, `L3.grow`, `L6.method`, `L7.map`.
- "Times" counts every pair or triple of types, so one fault counts often. "Looked at" is how many were made small. "Plain's" are those that v1.13.2 breaks too, at the same case with no trait.
- With `--all`, seeds 201 to 208: 6,194 worlds, 97 million questions, the same rules, no new one ([log](logs/deep-tjoin-all.log)).
- On wrap, seeds 501 to 508: 7,221 worlds, 113 million questions, no new rule. 1164 and 1228 are gone, 1273 is there ([log](logs/deep-wrap.log); the default run: 66 s, [log](logs/default-wrap.log); with `--all`: 75 s, [log](logs/default-wrap-all.log)).
- On v1.13.2, seeds 401 to 404: 5,212 worlds, 53 million questions, plain Julia's rules only ([log](logs/deep-plain.log)). The build without traits gives the same rules ([log](logs/deep-plain-tjoin.log)).
- On opt, seeds 301 to 304: 155 worlds only, because its `typejoin` hangs ([log](logs/deep-opt.log)). 14 programs are listed as new. 8 of them are gone on tjoin: `typejoin` asked memberships, or did not end. The other 6 print the same on tjoin; 1228's rule does not take them on opt, because its witness asks `Base.subtype_declared`, which opt lacks.

## The violations by the rule that produces them

Counts: the violations made small in the deep runs, 16 seeds on tjoin and 8 on wrap.

| Finding | The rule | Laws | tjoin | wrap |
|---|---|---|---:|---:|
| 1228 | a type is not under its own wrapper by declared types where a membership meets the bound | L5, L1, L2, L7 | 276 | 0 |
| 1273 | what a type gives by being made is given at its own wrapper only: not at the wrapper's supertype, and not to another spelling of the type | L1, L2, L5, L7 | 0 | 108 |
| **1248** | a variable's bounds ask memberships, a parameter does not: `Vector{Union{X,Int}}` is under `Vector{T} where X<:T<:X` and not under `Vector{X}`, though these two are one type | L2, L1 | 168 | 69 |
| 442 | after a removal, `convert(X, v)` and a method with a diagonal variable answer as before it | L4 | 107 | 48 |
| **1249** | `delete_membership(X, Y)` ends the supertrait that `Y` was declared with | L3, L4 | 95 | 37 |
| **1254** | a type whose bound no longer holds, or never did, raises as a parameter once a variable stands in it, and in `typejoin` and `typeintersect` | answers | 71 | 29 |
| 1227 | `==` of types asks the memberships; `isa Type{T}`, a parameter and `hash` do not | L6 | 66 | 28 |
| **1250** | a type, as a value, is in no intersection of traits | L1, L2 | 44 | 21 |
| 934 | after a removal, a method that relates two arguments by a variable answers as before it | L4 | 39 | 16 |
| **1247** | `typeintersect` loses a member that is a tuple type | L1 | 32 | 15 |
| **1252** | an intersection with a variable or a bare wrapper in it: `==`, `<:` and `isa` do not fit together | L1, L2, L6, L7 | 18 | 10 |
| **1256** | the declared relation asks a membership where it walks up to a supertype with a parameter | L7 | 4 | 0 |
| **1251** | `@implement` accepts an instance that its trait does not allow | L1 | 1 | 2 |
| 470 | after a removal, a type whose bound is an application of a type with a bound comes from the cache | L3 | 1 | 1 |
| **1253** | code that made, or could not make, `W{Type{Q}}` is not compiled again when `Type{Q}` joins or leaves | L4, answers | 0 | 0 |
| **1255** | `typeintersect` overflows the stack at a variable bound that names itself under `Type` | answers | 0 | 0 |

- Bold: new. 1253 and 1255 came in runs of other seeds, while the tool was built. Their programs stand in `probes/`, and their witnesses in `expected.jl`.
- By hand, all ten new ones come out on wrap as on tjoin ([log](logs/probes-new.log)).
- On wrap 1228 is gone, and 1273 holds what is left of it. 1236 also comes with memberships: 5 on tjoin, 1 on wrap.

**The ones that give a wrong answer in ordinary code**, with memberships added only:
- 1247: with `@implement X Tuple{Int}`, compiled code that knows its argument as `Tuple{Any}` calls the wrong method for `(1,)`.
- 1251: with two instances of `Y{T}` for one type, the method depends on what the compiler knows.
- 1253: a membership for `Type{Type{X}}` ends the session ("Unreachable reached").
- 1250: `Int isa All{X,Y}` is false, though `Int isa Y` and `Y <: All{X,Y}`.

**1254 has a part that hides.** Base declares `typeintersect` as a question that cannot raise. So the compiler removes a `try` around it, and the error goes past the `catch`: [`probes/escape.jl`](probes/escape.jl), on tjoin. On wrap this example raises nothing.

## Plain Julia's own

v1.13.2 breaks these too. By hand: [`probes/plain.jl`](probes/plain.jl), [`probes/plain-session.sh`](probes/plain-session.sh), [log](logs/probes-plain.log). They have no number yet, except 1236.

| Rule | An example in v1.13.2 |
|---|---|
| 1236: `Type{T}` lies under the kind of `T`, and holds a spelling of `T` of another kind | `V = Vector{T} where Int<:T<:Int` is in `Type{Vector{Int}}`, which is under `DataType`; `V` is not a `DataType` |
| hash: types that are `==` have two hashes | `Union{T,Int} where T` and `Any`; a `Dict` does not find one by the other |
| join: `typejoin` gives the bare wrapper and does not ask its bounds | `typejoin(W, W{<:Float64})` is `W` for `W{T<:Int}` |
| range: a variable whose lower bound is not under its upper bound breaks transitivity | `Tuple{B} <: (Tuple{T} where B<:T<:A) <: Tuple{A}`, not `Tuple{B} <: Tuple{A}` |
| union: a variable in a union under a parameter | `Vector <: (Vector{<:Union{T,Int}} where T)`, and a `Vector{Vector{<:Int}}` is not in it |
| Type: `Type{T}` of a type with a variable of its own | `Type{Tuple{T} where T<:Int}` is under `Type{Tuple{Int}}` and not under `Type{Tuple{T}} where T` |
| vararg: `typeintersect` at `Vararg` loses values | `(UInt8(1),)` from `Tuple{Integer,Vararg{Signed}}` and `Tuple{Vararg{T}} where T` |
| call: a compiled call at types picks another method than the top level | `g(T where T, Int)` with `g(::T, ::T) where T` |

Two answers depend on more than the program:
- `Vector{Any} == Vector{Union{T,Int} where T}` is true, and false once `Vector{Union{Type{T},T} where T}` was made.
- One `typejoin` of two unions ends or does not end by the name of its module, because a union sorts its members by it.

## Two builds side by side

`compare.sh` asks two builds the same questions about the same worlds. tjoin against wrap, seed 1: 1,798 worlds in 30 s, 58 s in all ([log](logs/compare-tjoin-wrap.log)).

| Question | Memberships | Asked | Yes to no | No to yes | One raises |
|---|---|---:|---:|---:|---:|
| `A <: B` | in force | 3,447,602 | 0 | 0 | 0 |
| | taken back | 3,409,745 | 0 | 3,777 | 0 |
| `A` under `B`, declared | in force | 3,447,602 | 0 | 4,641 | 0 |
| | taken back | 3,409,745 | 0 | 4,596 | 0 |
| `v isa A` | in force | 830,415 | 0 | 0 | 0 |
| | taken back | 821,943 | 0 | 1,133 | 0 |
| `A` and `B` meet | in force | 3,447,602 | 0 | 13 | 9 |
| | taken back | 3,409,745 | 0 | 10,028 | 28 |
| `typejoin` is above both | in force | 3,447,602 | 756 | 1 | 0 |
| | taken back | 3,409,745 | 1,054 | 5,590 | 0 |
| `typejoin` is not `Any` | in force | 3,447,602 | 0 | 8,406 | 0 |
| | taken back | 3,409,745 | 0 | 8,340 | 0 |

- wrap answers yes where tjoin answers no, as its repair intends. No `<:` and no `isa` goes from yes to no.
- Every yes→no is `typejoin`. `typejoin(W{Int}, W{<:Float64})` was `Any` and is `W`, which is not above `W{<:Float64}`. It is plain Julia's rule "join": v1.13.2 gives the bare wrapper too.

## The note's laws

What I would change in [the note](../../../writeup/plans/2027-01-01-types-as-sets.md):

- **L2, as worded, is false.** `===`, `typeof(T)` and `T isa UnionAll` see the spelling, and may. Say: two spellings hold the same values and stand in `<:` alike.
- **L2 and a variable's bounds contradict each other** (1248). Two types that are one by declared types need not be alike under `<:`. Either L2 asks for "one in every world", or a bound inside a parameter asks the declared types.
- **L3, growth, holds for `<:` and `isa`, not for dispatch.** A new membership may make a call ambiguous, so `applicable` may go from yes to no.
- **L4 needs a session to compare with.** After a removal the memberships may be a set that no fresh session can build: one whose own type needs a membership that is gone. The tool leaves these out.
- **L5 with transitivity asks for more than wrap gives** (1273). `W{Int}` is under `W`, and `W` is under `A{<:X}`; L1 then wants `W{Int}` under `A{<:X}`.
- **L7, "the element type of `[a, b]`".** `[a, b]` converts. The tool asks the element type that `map` works out.
- **Plain Julia breaks L1 (transitivity), L5, L6 (hash) and L7 (join above both)**, at the cases above. The note should say that the aim is no violation beyond plain Julia's. Its premise for 1227, that equal types have equal hashes in v1.13.2, is false in general ("hash", above).

## Choices (mine)

- A rule is a test of the smallest program: its law, its question, its shape. So it is an approximation. A test that is too wide hides the next fault.
- The first rule that fits and still stands takes a program. When a fault is gone, its programs go to the next rule, or are new.
- A violation that does not come out of a fresh process is listed apart and fails no run.
- A violation is plain Julia's if v1.13.2 breaks the law at the same case, with the memberships declared or left out. Where v1.13.2 cannot be asked, two rules ("plain range", "plain union") take it by its shape.
- A question that hangs, raises or ends the session is a law of its own, `answers`.
- A share of the worlds goes to histories of memberships (221 of 663 in the default run). They cost more time each and find 442, 470, 934, 1249 and 1253.
- No gate number is used. 1247, 1251 and 1253 deserve one when they are repaired.
- 1251 and 1253 hold two cases each, under one rule.

## Not covered

- Value parameters (`Array{T,1}` beyond `Vector`), `NamedTuple`, keyword and vararg methods.
- Packages, precompiled images and the session store: everything is one session.
- Strict mode, and Julia 1.14.
- 1253 and the 442/934 family are not traced to a line of code. The tool names the rule from outside.
- One violation is open: in a session of some 2,000 worlds, `Vector{Union{T,Int} where T}` raised a `TypeError` once (seed 20, world 2065). Alone it does not.

**Next:** nothing open in this stage. Run the tool on a build before its merge.
