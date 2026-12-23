# m368: what could join says which methods meet, not which one hides another (finding 368; E-825 to E-827)

A session dispatched to the wrong method (the triaged class: a wrong value on code a user writes):

    f(x::Union{Grow,Int}) = 4;  f(@nospecialize(x::Grow)) = 2;  f(@nospecialize(x)) = 3
    f(1)            # 4
    f("s"); f(1)    # 3, and for good

From the recheck of stage w352b ([`../w352-review/`](../w352-review/README.md), `fuzz357.jl`). Written while the design
documents are paused: no reference, open issue or registry row; the findings and the rule choices are in the last two
sections.

- **Status:** built, reviewed ([`../m368-review/`](../m368-review/README.md)), and finished on top of m424: §8. Sections 1 to 7
  are the stage as it went to the review, on 8a48c036c7.
- **Julia:** branch `m368`. As reviewed: 8a48c036c7 (four commits) on `next` 89d9f2c4a3 (`src/gf.c`, `src/jltypes.c`,
  `src/subtype.c`). Final: 0086605708, with `next` e3ca681860 merged in and the fixes of 495 and 497.
- **Library:** unchanged, TraitWorld f09d0c3, read from `wt/ne8b-tw`.
- **The baseline** "`next`" is `wt/w352c-julia`, exactly 89d9f2c4a3: a regression control. Every log names its commits.

## 1. The cause

The likely cause in the task is right, and there is more of it.

- `f("s")` makes the wide entry `Tuple{typeof(f), Any}`. `cache_method` guards it by the methods a call under it could
  take, found by `ml_matches` in the could-join mode (`jl_set_membership_could`): there every type that is not barred from
  a set counts as under it, so a method met only through a later member is found too.
- The lookup then sorts its matches and leaves out the ones another hides. It asked that in the same mode.
  `check_interferences_covers` asks two questions of a pair: is one more specific, and does it cover the other's match.
  - `Union{Int,Grow} <: Grow` holds in the mode, because `Int` could join.
  - So the two signatures look equal, the newer method counts as the more specific one, and it covers the other.
  - The method at the union was dropped, and nothing guarded the entry at an `Int`.
- This is why the order of definition mattered (row `union-r` was right).

The same confusion in four more places, each found by a row or by the fuzzer:

| Place | What the mode answered wrongly | Row |
|---|---|---|
| `ml_matches_visitor`: a match "covers the query" | true for a method the query only could come under; it opened the fast stop and the sort's `minmax` | `two`, cost §5 |
| the guard itself: a match's `spec_types` | a type that only could join stands for itself (`Tuple{f, NV, Any}` for a method at `Gro`), so the guard turned away every call of the entry's own method | cost §5 |
| the type cache (`typekey_eq` and the normal forms, `jltypes.c`) | `Tuple{Union{Gro,Nam}}` and `Tuple{Gro}` equal: the first asked for came back for the other, and half of a guard was lost | n147's last vararg case (`fuzz368` found it on an earlier build of the fix) |
| `jl_subtype_declared` | asked in the mode, it answered by the mode | (findings 402, 432) |

## 2. The rule and the fix

**What could join decides which methods meet; whether one method hides another is never asked of what could join.**

- **Order, and cover of the query:** by the memberships in force in the query's world (`method_morespecific_in_world`,
  `query_covered_in_world`).
- **Cover of one match by another:** by the declared types alone (`match_covered`), since a membership that makes it hold
  can end and nothing at the entry would say so.
- **An order that runs in a circle:** a method is not hidden by one that it is itself more specific than. `Number` comes
  before `Sbs`, `Sbs` before `Union{Gro,Int}`, and `Union{Gro,Int}` before `Number`. The chain through `Sbs` hid the union
  behind `Number`. This is asked only where a set occurs, in both modes, so inference gets the same answer.
- **A guard says the calls its method takes** (`guard_of_match`): the match's types where they are under the method's
  signature in the world, else the signature. A signature with variables gives no such guard; the entry is then made at the
  call's own types.
- **Identity of types** is by the declared types (`types_equal_declared`; compiler §4.9, "a membership never absorbs").
- **A variable that an invariant position fixes has that one value** (`var_gt`, `equal_var`; finding 479). `Vector{T}` at
  `Vector{X}` beside a `T` at a member S gave `T = Union{X,S}`. The type cache's equality by memberships used to hide this
  in places: `Dynamic{Union{X,S}}` came back as `Dynamic{X}`. With the cache by the declared types, gate n33 failed in the
  first full oracles (`logs/oracles-first.log`): a box of a subset was given a box at the union. The value is now right
  where it is made.
- **An insertion** passes over an entry (`invalidate_mt_cache`, `could_lower_mt_cache`), or stops its search
  (`get_intersect_visitor`), only where the cover holds by the declared types.
- **A lock:** `cache_method` returned with the method cache's write lock held where the entry was already there
  (finding 478). The false guards reached that path: row `abstract` hung at exit on `next`.

## 3. The uses of the mode

| Use | Asks | Before | Now |
|---|---|---|---|
| `cache_method`, the guards | meet, order, cover | wrong | right: §2 |
| `jl_promote_mi_to_current`, "one method" at an image's load | meet, order, cover (`ml_matches`, limit 1) | wrong: a hidden method made two look like one | right, by the same lookup |
| the library's engine, `bounds.jl` `lookup(…; couldmode = true)` | meet, order, cover (`_methods_by_ftype`) | wrong in the same way (by reading; no case built) | right, by the same lookup |
| `could_meet_more`, the interference sets at an insertion | meet; its search stopped at a covering method | right for the pairs it lists; the stop trusted a membership (row `end-added`) | right: the stop asks the declared types |
| `could_lower_mt_cache` | meet in the mode; the guard's cover outside it, by the memberships | meet right; the cover could end | right |
| `membership_removal_unorder` | meet only | right: the order is updated after, in the world | unchanged |

Not users of the mode:

- `which`, `methods` and `hasmethod` ask in the world. They read the method cache first, so a wrong entry misled `which`
  (the column "refl" in §4).
- Inference's `findall` asks in the world. It shares the lookup, so the circle was wrong there too: gate n147 has a
  caller compiled at `Number`.
- An image's methods go through the insertion at the load.
- 1.13's `interferences` lists are recorded at an insertion and re-asked at each use where a set occurs
  (`listed_interference_holds`). That re-asking was in the mode when the reader was; it now is not.

## 4. The table (E-825)

`cover.sh`: 32 rows, each in a session and with its methods in a package's image, each a process. Six functions per
process: called by a caller that dispatches (`dyn`), by a compiled caller (`stat`) and at top level (`top`), warm against a
cold function and against the value the rules name. "refl": `which`, `hasmethod` or `methods` differ from the cold ones.
Logs: `logs/cover-next.log`, `logs/cover-fix.log`.

| Row | `next`, session | `next`, image | fix, both |
|---|---|---|---|
| the set in a union (`union`), definition order reversed (`union-r`) | wrong, refl; ok | ok; ok | ok |
| a variable's bound (`bound`); nested (`nested`); a parameter in the union (`param`) | wrong, refl | ok | ok |
| varargs (`vararg`, `vararg2`) | wrong, refl | wrong, refl; ok | ok |
| keyword methods (`keyword`); `Type{T}` (`type`); a tuple (`tuple`, `tuple-2`) | wrong; wrong, refl; wrong, ok | ok | ok |
| a diagonal variable; two sets (4 rows); a set and a subset | ok | ok | ok |
| an abstract type beside two sets (`abstract`) | right values, then hangs at exit | the same | ok |
| the order in a circle (`circle`, `circle-join`) | wrong | wrong | ok |
| added after the entry: a method (`add-union`, `add-member`) | ok | ok | ok |
| added after the entry: a membership (`join`, `join-second`, `join-equal`) | wrong; ok; ok | ok | ok |
| ended after the entry: `end`, `end-subset` | ok | ok | ok |
| ended after the entry: a cover (`end-cover`); a method added under it (`end-added`) | wrong, refl | wrong, refl | ok |
| two signatures equal through a membership (`join-equal-r`, `end-union`, `end-union-r`) | wrong | wrong | **wrong**: finding 475 |
| **rows right / wrong, of 64** | | 39 / 25 | 58 / 6 |

(The two hangs of `abstract` are not among the 25: its values are right.)

The fuzzers (E-826), warm against cold:

| | `next` | fix | Log |
|---|---|---|---|
| `fuzz357.jl`, seeds 1 to 16, 90 s | 10 mismatches in 74,280 calls | **0** in 72,560 | `logs/fuzz357-1.log` |
| `fuzz368.jl`, seeds 1 to 16, 60 s | 100 in 60,328 | 9 in 59,704 | `logs/fuzz368-1-next.log`, `-1-fix.log` |
| `fuzz368.jl`, seeds 101 to 120, 90 s | 163 in 92,480 | 8 in 90,680 | `logs/fuzz368-101.log` |

- `fuzz368.jl` adds unions with sets, bounds, varargs, two sets, equal signatures, and in each function a method added, a
  membership added and one ended.
- The 17 left are read one by one. 15 of them, in 6 functions, rest on a plain type's membership that ended (finding 476);
  2, in one function, are finding 477.
- The runs are cut by time, so the trials reached differ a little from run to run.

## 5. The cost (E-827)

`cost.sh 3 12`, `logs/cost.log`: three rounds, alternating processes, one thread, per call; the ranges are over the rounds.

| | `next` | fix |
|---|---|---|
| **plain code** | | |
| guards in the process | 110 entries, 208 guards | the same |
| the process, instructions | 19.01 G | 18.99 to 19.00 G |
| a warm call through a wide entry, one guard / three guards | 0.04 / 0.09 µs | the same |
| a first call, a specialized function | 8.2 to 8.6 µs | 8.3 to 8.4 µs |
| **trait code** | | |
| `Union{Gro,Int}`, `Gro`, `Any`: the guards | 1 (one is missing) | 2 |
| the same, a warm call | 0.057 µs | 0.091 µs |
| one method at `Gro` and one at `y::Int`, a warm call | 0.046 µs | the same |
| two sets, a member of one: a warm call | 180 to 185 µs | 0.057 µs |
| the same: entries for 500 argument types | 1000, none serving a call | 1 |
| two sets, a signature with a variable: first / warm | 65 / 183 µs | 4.9 / 0.11 µs |
| six sets: a warm call | 212 µs | 0.15 µs |

- The rows for two and six sets are `next`'s false guards (§1): each call was a full lookup and left an entry more.
- The dearer row is the missing guard, now checked.
- Loading TraitWorld from its image: 1.621 G instructions on `next`, 1.619 G on the fix (`logs/load.log`).
- Plain code's paths through the changed runtime, by instructions (`first.sh`, `logs/first.log`): 8000 new types and a first
  call for each, 2.260 G on `next` and 2.292 G on the fix; 4000 methods, 10.671 and 10.696 G.
  - Another build of `next`'s own commit (the checkout `julia-next`) gives 2.277 and 10.689 G. So about half to
    two thirds of the difference is what two builds of one source differ by.
  - A profile puts it in `jl_idset_put_key`, the hash set of global roots, which this stage does not touch and whose
    probing depends on the image. No changed function shows.

## 6. Gates and oracles

`logs/gates-next.log`, `logs/gates-fix.log`. Each fails on `next` and passes on the fix:

- **n147**: the case, in a union, a bound, nested, varargs, keywords, type values, two sets in a vararg, and the circle,
  called and compiled.
- **n196**: a guard turns away no call of its own method; the entry's lock is given back. A second shape: n147 asks for a
  guard that is missing, this one for a guard that is false.
- **n197**: a cover that rests on a membership ends with it; types keep their identity, and a fixed variable its value.
  A third shape: neither n147 nor n196 ends a membership.

n146 passes on both.

The full oracles on 8a48c036c7 with TraitWorld f09d0c3 and experiments 5a03a1a0: every one PASS or known, the failing items
exactly those of `next`'s run `merge-w352-m1` ([`../oracle-runs/m368-full/summary.md`](../oracle-runs/m368-full/summary.md)).

- Gate n144: main's fix c55c192f was merged into this branch before the runs, so its false failure on a node without a home
  directory could not occur. It passes.
- The first full run, on the first commit 78b5bac030, had one unexpected failure, n33: finding 479 (§2).

## 7. What is not checked

- No case was built for the engine's lookup (§3): the `lib` and `corpus` oracles are its only check.
- The load of a large trait package's image and the count of `promote_refusals` before and after. The refusals can only
  grow.
- No measurement on a demonstrator; the cost is of small functions.
- Threads: no test races an insertion against a lookup in the mode. The mode is a field of the task.

## 8. After the review

The review: merge after the fix of 497. Taken with it, both the reviewer's patches as they stood
([`../m368-review/fix-495-497.patch`](../m368-review/fix-495-497.patch)):

- **497:** `Type`'s parameter (`jl_isa`, the method cache's two comparisons) and a variable that two invariant positions fix
  compare by the declared types, as the type cache does since this stage. Without it `vcat` and `append!` between
  `Vector{Union{A1,PP}}` and `Vector{Union{A2,PP}}`, `A1` and `A2` in `PP`, raised an error that `next` did not. Gate n208.
- **495:** where a set joins a set, the order of the methods at its two sides is updated, as where it ends. Gate n207.
- One function answers for the type cache and for these places (`jl_types_equal_declared`); it was written twice.
- **The cost of 495's walk at a load** (E-828, `load495.sh`, `logs/load495-merge.log`, `logs/load495-fix.log`): a process that
  loads a package from its image, G instructions without the walk (87b8d30fa7) and with it (36e188a0a2): TraitWorld 1.629 and
  1.631, TraitTables 1.569 and 1.569, TraitMakie 2.440 and 2.444, TraitDifferentialEquations 3.748 and 3.751; the table
  program's session 2.763 and 2.766, the ODE program's 6.361 and 6.362. At most 0.2%.
  - Not measured: a set joined to a set in a session with many methods at both (each pair of methods is compared, and the
    shared leaf cache is emptied).

The review's findings 496, 498 and 499 stay open; they are in its README and in the findings list.

## How to run

From the workspace root, `source env.sh`, on a compute node (`tools-local/onnode.sh -c 16 -m 60G -t 0:40:00 -- …`):

    bash experiments/implementation/m368/cover.sh <label> <julia tree> [library]             # E-825; ONLY=<regex>, GUARDS=1
    bash experiments/implementation/m368/fuzz.sh <fuzz357|fuzz368> <s> <seed> <K> [next|fix]  # E-826
    bash experiments/implementation/m368/cost.sh <rounds> <F>                                # E-827; first.sh, load.sh
    bash experiments/implementation/m368/gates.sh <label> <julia tree> <depot under wt/> <gate>...
    julia --project=<TraitWorld> experiments/implementation/gates/n147_wide_entry_union_guard.jl   # and n196, n197

## Findings

- **475 (open).** Two methods whose signatures are equal only through a type's membership take each other's place, for
  every argument. `f(x::Union{Gro,EM})` and `f(x::Gro)` with `EM` in `Gro`: the second definition replaces the first,
  silently in a session, as an error while precompiling. When the membership ends, the first is not in force again for
  code compiled meanwhile. Where `Int` joins `Gro` after `f(x::Union{Gro,Int})` and `f(x::Gro)`, the newer one wins, also
  at types that were in `Gro` before. Rows `join-equal-r`, `end-union`, `end-union-r`; the same on `next`. The rule:
  `get_intersect_visitor`'s "replaced" and `jl_method_morespecific`'s case for equal types ask the memberships. Proposal:
  a method replaces another only where the declared types are equal; two signatures equal by memberships are ordered by
  the declared types. Proposed deviation C-222.
- **476 (open).** The order of two methods can rest on a plain type's membership: `f(@nospecialize(x::Union{Gro,S})) = 1`,
  `f(x::Union{Gro,Int}) = 2` with `S` in `Gro`. When the membership ends the two are ambiguous, and the entries made before
  keep answering 1 (`fuzz368` seed 111). Only the end of a set's place in a set lowers them
  (`membership_removal_unorder`). Proposal: the same for a type that a method's signature names beside a set. On `next`
  too. Proposed deviation C-223.
- **477 (open).** The order of methods at sets is not transitive, and two places trust that it is.
  - It can run in a circle: a type comes before a set, a set before a union that holds it, that union before the type. This
    stage makes the lookup answer by the direct order where two of the three apply. Where all three apply, the call is
    ambiguous.
  - An insertion can leave an entry's answer standing: a later method makes the call ambiguous, and the warm function still
    answers (`fuzz368` seed 8, trial 18). On `next` too. Not traced; the code is Julia's own rule for insertions.
- **478 (fixed here).** `cache_method` returned with the method cache's write lock held where the entry exists. The
  same path is in Julia v1.13.2 (by reading). Another task's first call then waits for ever.
- **479 (fixed here).** A method's variable fixed at a set by an invariant position took the union with a member met beside
  it: `f(::Vector{T}, ::T) where {T} = Vector{T}` at `X[]` and a member S gave `Vector{Union{X,S}}` on `next`.
- Findings **402 and 432** (`jl_subtype_declared` in the mode): their proposal is applied.
- Finding **442** (a diagonal variable after a membership ends) does not look like this cause: row `diagonal` is right on
  both builds. That row ends no membership, so it does not test 442 itself.

## Rule choices

All mine; none needs the user before the merge.

- The rule of §2. The alternative for the order was the declared types, as for the cover. It would make a set and a set in
  it ambiguous in the mode, and the smaller set's entry would be guarded against its own calls.
- In a circle, the direct order of two methods decides over a chain. What users see: `f(1)` takes the method at
  `Union{Gro,Int}` over the one at `Number`, whatever third method there is.
- `T` in `f(::Vector{T}, ::T)` at `X[]` and a member is `X`. What users see: `Vector{T}` is the argument's own type.
- `Tuple{Union{X,S}}` and `Tuple{X}` are two types while S is in X, always; before, the one made first could be given for
  the other. The reference says so already (compiler §4.9).
- A guard may be wider than the match's types (the whole signature). The calls it turns away get entries of their own.
- A signature with variables gets no guard where its match only could apply: the call's own types are cached, more entries
  for a right answer.
