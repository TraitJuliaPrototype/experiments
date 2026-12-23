# s475: the order of methods at sets (findings 475, 476, 477, 496; E-887 to E-891)

One rule for four defects of the triaged class: a method replaced silently, an answer that outlives what it rests on, a
wrong method where an ambiguity error is due. Written while the design documents are paused: the findings and the rule
choices are in the last two sections.

## 1. The rule, as a user reads it

Written before the code was changed.

**Which method comes first.** Two methods are compared argument by argument, as in plain Julia. Where neither argument
type is a trait, or has one in its union, nothing differs from plain Julia. Where one is or has:

1. A closed type comes before a trait. `f(::Real)` comes before `f(::Shape)`, whoever is a `Shape`.
2. A subtrait comes before its supertrait. Two traits that are not so related are unordered.
3. **A union is as specific as its least specific part:** it comes before a type only where every part does.
   - `f(::Union{RowTable, Circle})` and `f(::Shape)` are unordered, because `RowTable` and `Shape` are. A `Circle` that is
     a `Shape` is ambiguous there.
   - `f(::Union{Circle, Shape})` ranks as `f(::Shape)` does. So `f(::Real)` comes before `f(::Union{Int, Shape})`, as it
     comes before `f(::Shape)`.
4. An intersection is as specific as its most specific part: `All{X, Y}` comes before `X` and before `Y`.
5. Where two types rank the same, the narrower one as written comes first: `Shape` before `Union{Int, Shape}`.

**The same method.** Two definitions are one method, the later replacing the earlier, only where their signatures are the
same as written (the same types by their declared supertypes). `f(::Union{Shape, Circle})` and `f(::Shape)` are two methods,
and the second comes first, whether or not `Circle` is a `Shape`.

**When a membership comes or goes.**
- A *type* that joins or leaves a trait changes which methods apply to it. It never changes the order of two methods, and it
  never makes two methods one.
- A *trait* that joins or leaves a trait orders the methods at the two, or takes that order back, as if the methods had been
  defined after it.

**What follows:** the order is transitive wherever a trait is involved, so a chain of comparisons and a direct one agree, and
dispatch, an insertion, inference and compiled code can each ask in its own way. One exception is plain Julia's own: between
two *closed* types it puts a union first where one part is more specific (`Union{A1,V1}` before `AW`), and a chain through
such a pair is no more transitive with a trait at its end than without one.

## 2. The code

Branch `s475` of julia, head 8c3d0db29b, on `next` 377500eb5a: `src/subtype.c`, `src/gf.c`, `src/typemap.c`, +132 -64 lines
(`git diff --stat 377500eb5a 8c3d0db29b`). The library is not changed.

- **One order** (`subtype.c`). `sets_morespecific` answers for every pair of signatures with a set. Dispatch, the insertion,
  `ml_matches` and `Base.morespecific` ask it; a pair without a set takes v1.13.2's path.
  - It runs in a mode of the task's query world (`MEMBERSHIP_ORDER_BIT`) in which subtyping reads the sets' own entries and no
    plain type's. The caller's could-join mode is set aside.
  - `parts_cover` is rules 1 to 4 at one argument; it replaces the branch for `All` alone.
  - Two signatures are also compared as wholes with a closed type under every set. The comparison by arguments misses this where
    variables bound one another (`f(x::S, y::Z) where {X<:Er,S<:X,Z>:S}` against the method kept for its erased form).
- **One method** (`gf.c`, `typemap.c`): "replaced", the exact lookup and "the newer of two equal" ask the declared types.
- **Hidden** (`gf.c`): a match is hidden by a method that covers it by the declared types, in every lookup. Before, a lookup for
  compiled code took a membership's word for it, and the code outlived the membership.
- **A set that joins or leaves a set** also ends the callers that had found no single method where the reordered pairs meet.
- **Gone:** the special case for circles in `check_interferences_covers`, `method_morespecific_in_world`, `match_covered`.

## 3. What was checked

`base` is `next`: 2894fa5e8d or 377500eb5a, as each log's first line says (they differ in a task's wait alone; `fuzz357-base.log`
names 377500eb5a and ran on the binary of 2894fa5e8d). `fix` is 8c3d0db29b. Library: TraitWorld e5e2a9a.

| What | base | fix | Log |
|---|---|---|---|
| E-887, 118 types at one argument: circles with a set | 2913 | 0 | `brute-{base,fix}.log` |
| chains with a set, not transitive | 8167 | 166, each through a closed pair that plain Julia's union rule orders | the same |
| pairs that differ from the rule of §1, computed without Julia | 1220 | 0 | the same |
| two arguments, 700 sampled signatures: circles with a set | 1026 | 0 | the same |
| the same, not transitive but for plain Julia's union rule | 421,090 | 0 | the same |
| E-888, 36 rows, in a session and in a package's image: right | 34 of 72 | 70 of 72 (the two: finding 533) | `cover-{base,fix}.log` |
| E-889, pairs of methods in the library and three ports whose order changes | | 0 of 343, 345, 366, 499 that meet | `count.log` |
| E-890, 2,880 random functions, 256,718 calls: wrong answers | 736 | 29, each on base too | `dispatch-{base,fix}.log` |
| warm against cold calls, 32 processes of 60 s: mismatches (m368's probe; w352-review's) | 12; 0 | 0; 0 | `fuzz368-*`, `fuzz357-*` |
| plain types, 4,800 pairs and 4,800 functions: lines that differ from v1.13.2 | | 0 | `plain.log` |
| gates n226, n227: failing rows | 20 of 30 | 0 | `gates-{base,fix}.log` |

- **The reviewer's narrower proposal,** only a union against a set changes, leaves 2592 circles (`brute-base.log`, "a union against
  a set only"): `AV > PP > Union{V2,PP} > AV`. This is why the rule covers a closed type against a union with a set too.
- **What E-890 still finds** on `fix`: compiled code raises a MethodError where one method applies, as finding 499 in plain Julia,
  and finding 534. It asks Julia for the order, so it checks who reads the order, not the order.
- **E-891, the cost** (`cost.log`; user instructions, two runs each, 10^9, base and fix): 900 methods at sets defined 13.79 and
  13.77; 2,000 plain ones 16.03 and 16.05; 60 methods at sets with their traits 18.79 and 19.08; 500 further queries for all
  methods over them 353 and 181.
- **Gates that change:** `m2_ambiguity_declared_super` (H) and `n147_wide_entry_union_guard` (its last two checks) pinned the old
  order of a union; they follow the rule now.
- **Not checked:** intersections of three and more parts; two arguments beyond the sample; bounds below (`T>:X`) by brute force
  (gate n213 and the fuzz have some). The count covers methods that were defined, not those a user would write.

How to run: the first lines of `one.sh`, `cover.sh`, `many.sh`, `plain.sh`, `count.sh`, `cost.sh`.

## 4. The oracles

Once, on julia 8c3d0db29b, TraitWorld e5e2a9a, experiments 009146d5: `../oracle-runs/s475/verdicts.txt`. **No unexpected
failure.** The items that fail are known exceptions, and their counts are those of `../oracle-runs/merge-m391-m1`:

| Oracle | Verdict |
|---|---|
| corpus | known: 51 (222 of 273 rows pass) |
| gates | known: `n75_load_compiles` (open issue 289); 224 passed, n226 and n227 among them |
| lib | known: `declsigs.jl` (309); 25 of 26 files passed |
| suites | known: two files of NetworkDynamics (E-373); the ODE port's tests passed |
| mbuilds | pass: four programs, 0 errors, outputs equal |
| base | known: `ambiguous` and `detect_ambiguities(Base)` (304); `subtype`, `core`, `worlds`, `inline`, `inference` as vanilla |
| scan | known: 4 (301, E-615) |
| record | known: 708 (318 below, 386 settled, 4 verifier-only); 36,035 invokes of images' code not read |
| sagc | pass: 11 files, 0 findings |

## Findings

- **475, 476, 477, 496: closed** by one order (gates n226, n227). In a session and in an image, each with its row in
  `prog/rows.jl`: `same-*` (475), `*-end`, `end-*`, `join-*` (476), `insert-*` (477), `chain*` (496).
- **533** (not fixed; `next` has it): `f(::All{AV,Gro})` beside `f(::AV)`, called through an untyped caller at a value in both:
  compiled code takes the method at `AV`, a direct call the right one. The lookup is right; the inliner's split over the matches
  drops the branch at the intersection. A wrong value on code a user writes. Row `4-closed`.
- **534** (plain Julia v1.13.2 has it; recorded only): `f(@nospecialize(x1::T), x2, x3::S, xs::Int...) where {T,S<:T}`, compiled at
  wide types: `T` is not determined, and `S` is read past the end of the static parameters: an UndefRefError, another object, or a
  segfault. `prog/sparam534.jl`, `logs/sparam534.log`. Seed 175 of E-890 meets it, on both builds.

## Rule choices

Mine, each with the alternative and the reason.

- **A union ranks as its least specific part, against closed types too.** `f(::Number)` comes before `f(::Union{Int, Shape})`, also
  at `1`; no message says so. On `next` the union came first there. The alternatives: only a union against a trait changes (the
  review of m368), which leaves circles; or that pair is ambiguous, which breaks the chain `Number`, `Shape`, `Union{Int, Shape}`.
- **An ambiguity where the union won before.** `f(::Union{RowTable, Circle})` and `f(::Shape)` at a `Circle` in `Shape`: a
  MethodError that names both, and a warning at the `@implement`. The alternative, the closed part decides at its own values, is
  an order for each value and not one order.
- **No type's membership is read for the order.** So the order of two methods can be told from their signatures and the traits'
  declarations. The alternative, orders that are taken back when a membership ends, needs a record of what each order rests on.
- **The same method is the same as written** (by the declared types). The alternative, an error at the second definition, would
  depend on what is loaded.
- **Plain Julia's rule between closed types stays,** though it is not transitive: plain signatures keep v1.13.2's order.
