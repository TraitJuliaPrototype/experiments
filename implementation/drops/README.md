# drops (E-990): an image keeps the code that nothing changed

A lookup at a type that names a set drops the methods that do not meet the call. A membership could bring some of them back, so the code records what the drop rests on (compiler §4.8). Two faults of that record, found by stage `ode` (`../ode/README.md`, "The first solve"):
- **941:** a method that no membership can bring back counts as dropped at the set, and a method's type that names a set is recorded as every type.
- **942:** the record "every membership of the set" means "none was added since", and an image's validation reads it as "there is none". The code is lost at its own load.

**Builds.** Base: julia f62ad2edb9 (`wt/ends-julia`), TraitWorld 1a8859d; after the merge of stage `keep`: julia 580bb7066a (`wt/keep-julia`), TraitWorld 5df2936. Stage: julia c6ebde54d0 (`wt/drops-julia`, branch `drops`), TraitWorld 5df2936: the library is not changed. The first line of each log names its build. The stage's costs, times, the tests of stage `ends`, the further seeds and the branches `ode` were measured on ff90592357, one commit earlier. That last commit changes only what a trimmed image holds. The random tests, the lost code, `comp`'s trimmed programs and the full oracles ran again on c6ebde54d0.

# What decides

Written before the first run on a changed build. The base is julia f62ad2edb9 with TraitWorld 1a8859d and the ports as merged (`P=main`), or the branches `ode` of the library (4dedaf4) and the port (ee63f2c) (`P=ode`).

1. **No code of an image is lost at its own package's load without a cause that can be named** (`lost.sh`: the four ports in two orders, comp's packages in two orders, the cell; every package of the environment is loaded alone, its dependencies first).
   - At the base (`logs/lost-base-*.log`), `P=main`: 3 lost with the ports in the first order, 10 in the second; `P=ode`: 15 and 22. By a record of every membership: 1 and 1, 13 and 13. The others rest on code of the system image that an earlier load ended (TraitWorld 2, ForwardDiff's `Real` 7). comp's packages: 0. The cell: lost.
   - Wanted: by a record of every membership 0, everywhere. The cell holds. What is left has its cause in the log, and none is a record of a drop.
   - Records of every membership in the images: 1 at the base with `P=main`, 4 with `P=ode`. Wanted: 0, or each explained.
2. **ODECore's first solve** (`P=ode`, `first.sh`): 23.4 ms on the library and port before `ode`, 58.5 ms with them (`../ode/logs/first-times.log`). Wanted: the 34.6 ms are gone; at most 25 ms where the control measures 23.4.
3. **No "no" stays that a membership changes.**
   - The tests of stage `ends` as they are: sweep 0 of 46,312, images 0 of 324,184, `relate` 0 of 108, `callside` 0 of 26, `failed` 0 of 75, m510's random test 0, the fuzz without take-backs 0 of 569,964.
   - New, for what this stage could break: `rand.sh`, random lookups that drop methods (`gen.jl`: another callee, a bound, a nested bound, a supertype, a union, a vararg, an intersection, a kind, `Type{T}`, a variable shared between arguments), asked again after each of a row of memberships. At the base **35 stale answers** of 12,000 lookups in 200 seeds, 20 memberships each (`logs/rand-base.log`): the record of a drop has holes of its own. Wanted: 0.
   - The same lookups in package images, with the memberships in two other packages, in both orders of loading (`randimg.sh`). Wanted: 0.
4. **Fewer codes ended for nothing.** In the same test the base ends 69,593 codes whose lookup finds the same methods, and 2,459 whose lookup changed; 7,963 of its 11,681 records name every type. There is no wanted number; it must fall much, or the narrowing does nothing.
5. **A lookup is not slower**, in instructions: loads (TraitWorld 1.658 G, the ports 5.553 G, four plain packages 1.255 G at the base), a plain definition 6000 times (18.83 G), inference (`comp`'s check, the target session). At most 1 % more on each.
6. **Plain code untouched:** a signature that names no set takes no new step. A trimmed binary grows by at most 1 %.
7. The full oracles once on the final heads: only known failures. `comp`'s verdicts as `../rec/logs/comp`.

(The base's random test gives 33 since its search for a witness asks dispatch itself; the 35 above are of the search before. The base's 33 of 28,800 in images were not known when this was written.)

# What holds

| | wanted | base | stage | log |
|---|---|---|---|---|
| lost at the own load, the ports, two orders | none by a drop's record | 3, 10 (1 and 1 by such a record) | **0, 7** (none) | `lost-base-keep-main.log`, `lost-stage-main.log` |
| the same with the branches `ode` | none | 15, 22 (13 and 13) | **0, 7** (none) | `lost-base-ode.log`, `lost-stage-ode.log` |
| comp's packages, two orders | none | 0, 0 | 0, 0 | `lost-*-main.log` |
| the cell | holds | lost | **holds**, both forms | the same |
| records of every membership in these images | 0 | 1; `ode` 4 | **0; 0** | the same |
| ended by later loads, the ports, two orders | not more | 807, 799 | 793, 785 | the same |
| ODECore's first solve, `ode` (control: 21.1 ms) | the 34.6 ms gone | 52.4 ms | **21.7 ms** | `first.log` |
| random lookups, one session, 200 seeds | 0 stale | 33 | **0**; 400 more seeds: **0** | `rand-*.log` |
| random lookups in images, 60 seeds, four orders | 0 stale | 33 | **0**; 60 more seeds: **0** | `randimg-*.log` |
| codes ended for nothing, one session | much fewer | 69,593 | 7,543 | `rand-*.log` |
| codes lost at a load for nothing, images | much fewer | 14,614 | 1,069 | `randimg-*.log` |
| stage `ends`' tests: sweep, images, `relate`, `callside`, `failed`, m510, the fuzz | 0 wrong | 0 | 0 of 46,312; 324,184; 108; 26; 75; 200; 569,964 | `../ends/logs/*-drops-julia.log` |
| load TraitWorld; all ports; four plain packages; nothing (instructions) | at most +1 % | 1.703; 5.679; 1.266; 0.443 G | **-14.8 %; -5.6 %;** -0.3 %; +0.2 % | `cost.log` |
| 6000 plain definitions | at most +1 % | 13.676 G | +0.2 % | `cost.log` |
| inference of Base's functions; with the ports loaded | at most +1 % | 20.35; 75.05 G | +0.6 %; -0.6 % | `cost.log` |
| the first check of a new session, target program; a second one | not slower | 2140; 784 ms | 2106; 755 ms | `turns.log` |
| the target session, 7 rounds | not slower | 4.50 s | 4.44 s (within the noise) | `session.log` |
| the full oracles | known failures only | | yes, with one known row added (969) | `../oracle-runs/drops/verdicts.txt` |
| `comp`'s verdicts | as `../rec/logs/comp` | | the same: checks, what passes and does not build, tests, rows by order, errors of the trimmed builds | `comp/` |
| a trimmed binary's size: `closed` typed; `closed` plain; the nine programs that pass and do not build | at most +1 % | 6.140; 4.745; 4.175 MB | **+1.3 % (6.225), missed**; -0.4 % (4.727); -1.3 % (4.121) | `comp/trim-*.log` |

**What is still lost, each with its cause.** The 7 with the ports in the second order are code of Colors and one `promote`: they rest on `Colon` and `_promote` at `(Real, Int64)`, which the load of ForwardDiff ends by its own methods at a `Real`. Plain Julia's rule, no membership takes part. In the first order Colors is loaded before ForwardDiff, and nothing is lost.

**What ends the 793 codes that later loads end** (the ports, first order; `lost-stage-main.log` gives each its chain down to a call and a new method). **None rests on a call at a concrete signature**: the tool marks such a row `[concrete]`, and no row has it, here or for comp's packages. 756 have their root in the log:
- `promote_rule(Type{Int64}, Type{S} where S<:Real)` and its like, by ForwardDiff's method for a `Dual`: 689;
- `reduce_first(add_sum, Any)`, by FixedPointNumbers: 30; `string` with a base at `Any`, by Printf: 12; `fma(Any, BigFloat, BigFloat)`, by ForwardDiff: 12; `is_valid_toml_value(Any)`, by Dates: 8; `convert`, by ForwardDiff: 3; `reinterpret(Type, UInt16)`: 1;
- one by a membership: TraitCSV's columns, below.

The tool does not name 37. Julia's own log of what a load ends (`ended-by-traitworld.log`) names the root of the 36 that TraitWorld ends. It is a method that TraitWorld lays over Base's for a build (`src/build_io.jl`: `join`, `show`), in a method table of its own: see "Findings". The code looked at a call of any length (`join(::IOBuffer, ::Vector{String}, ::Any...)`), so these do not rest on a concrete signature either. One code is open: `abstract_invoke` of the compiler, ended by ForwardDiff's load.

**Why TraitWorld loads faster.** The base compiles `Base.Experimental.register_error_hint` and `Base._atexit` again after TraitWorld is loaded: `_atexit` rested on "every membership of `Callable`", and TraitWorld declares two; `register_error_hint` rested on a `setindex!` at pairs with a `Callable`, whose cause the log does not name. `--trace-compile` shows the two at the base and neither at the stage.

**What was missed.** Of codes ended for nothing 7,543 are left in the random test, and 270 records of every membership. In the real packages there is no such record, and one code is ended by a pair: `TraitTables._fitting`, by TraitCSV's family of columns, which could hold an `AbstractScopedValue`. That is right for what the record can say.

# What was wrong

A lookup at a type that names a set drops the methods that do not meet the call, and records what a membership could bring back (`ml_matches_dropped`, compiler §4.8). Four faults.

- **Too many drops were recorded (941).** A position settles a drop where the two types can never meet. The old test gave up as soon as either type named a set, in a bound too. So `DiffEqArray{E}(...) where {E<:Interpolable}` counted as dropped at a call of `PartialFn(f, p)`, which is another function for good.
- **They were recorded too wide (941).** A method's type that names a set was written as "every type". So any new member of the set ended the code.
- **The wide record was read wrongly at a load (942).** "Every membership of `Callable`" was saved as "no membership at `Any`". Julia's own sets have members, so the image's code was lost at its own load.
- **Some were not recorded at all, and code then answered wrongly.** The random test found them. 965: a tuple of any length, a supertype inside a supertype, a part of an `All`. 966: a method that others cover at the call, and whose part of the call grows with a membership (`f(::Union{D1,V{D2}})` beside `f(::D1)`).

# The rule

1. **A drop that no membership can undo records nothing.** Asked once for the whole call: do the two meet by what could join?
2. **Every other drop records the pair it lacks:** the set, and what could join it. Of positions that must all meet, one that does not is enough; one whose pair has a name is preferred. Each member of a union is recorded. It holds for a set on either side.
3. **What could join is the other type with its own sets opened:** at `Vector{<:Y}` it is `Vector`, since a later member of `Y` can put a `Vector` there.
4. **The memberships there are now are part of the record.** The edge lists them (`-n, signature, method...`), an image keeps the list, and validation asks for no other than those. A membership declared twice counts once.
5. **An argument whose type takes no member of a set records nothing.** A membership's walk asks the method again (§5.5). See "The architecture review's two tests".
6. **A method left out because others cover its part of the call is recorded where that part can grow.**
7. **A match that no type is in does not count against a lookup's limit (967).** An image's validation asks with the number of recorded methods as the limit; one such match made it lose code that had not changed.
8. **A trimmed image holds no edges.** Nothing is loaded after it, so nothing asks them. The longer edges of rule 4 kept methods and types in the binary: `closed` typed was 6.496 MB with them (+5.8 %).

**The proposal, judged.**
- Its 1 is right and is rule 1, asked of the whole call and not per position: positions can be possible each and impossible together.
- Its 2 is right in its aim. A pair and "its bound's absences" would be two records for one drop. Opening the member's side needs one, and holds for a bound inside a bound.
- Its 3 is right, and belongs to every pair and not only to the wide record: with members in force, a pair was read as wrongly as "every membership".
- What it did not see: rules 6 and 7, and the drops not recorded (965).

## Where the code is

- `src/gf.c`, "the drops a membership could undo": `drop_tuple`, `drop_position`, `drop_pair`, `drop_members_in_force` (rules 1 to 5), `drop_sorted_out`, `grow_position` (6), `ml_matches_visitor` (7).
- `src/datatype.c`: `jl_membership_final_cell` keeps its member; a kind (`DataType`) as a member stands for every type of its kind.
- `src/staticdata.c`: a trimmed image leaves the edges out (8).
- `Compiler/src/methodtable.jl` (`_findall`: the list), `typeutils.jl` (`add_absence_edge!`), `reinfer.jl` (`verify_absence`).

## The new predicates, each condition where it holds and where it fails

`n313` prints each row; its columns are the call's types, the method's, and the record.

| Predicate | Holds | Fails |
|---|---|---|
| no meeting by what could join: nothing recorded | `(X, Int)` against `(D1, String)`; `X` against `(D1, D2)`; `All{D1,X}` against `D2` | `(X, Vararg{X})` against `(D1, D2)`: `X: D1` |
| `takes_members`: the argument takes members of a set | `X`, `V{<:X}`, `Union{Int,X}` | `V{X}`, `Type{X}`, `D1` against `Y`: nothing, the walk asks |
| the same, only at the call's own positions | `D1` against `Y` as an argument | inside `All{V,X}` against `Y`: `Y: Vector` |
| `opened_type`: the member's side names a set | `V{<:Y}`: `Vector`; `V{<:V{<:Y}}`: `Vector{<:Vector}`; `Tuple{Int,Y}`: `Tuple{Int,Any}` | `V{D1}`: itself |
| `drop_members_in_force`: members of the set lie under what could join | `Tuple{Int,Y}` with `X Tuple{Int,D3}`: a pair `Y: D3` too | no such member: the one pair |
| `bounds_a_variable`: a variable bounds another | `Union{Nothing,T}, V{<:T}`: recorded by the signature, `Vector{<:T} where T` | `Type{T}, V{T}`: by the value the call gives it, `Vector{D1}` |
| `grow_position`: a covered part of the call can grow | `f(::Union{D1,V{D2}})` beside `f(::D1)` (n312, "a type, beside a union") | a part whose meet is an `All`: it is exact already |
| `ties_parts`: a variable ties two parts of a covered method | "every membership": one of the three places where a wide record is left (the others: deeper than 8, and a signature whose parts say nothing) | the parts are recorded one by one |
| `verify_absence`: a membership not in the list | `n311`, after `DrL` | members in force at the compile (`DrV`), declared again |
| a match that no type is in, and the limit | `randimg.sh` with 967 | a match with types counts as before |

# The architecture review's two tests

Asked by the review (`writeup/reviews/2026-12-25-architecture.md`, proposal 7), run on this stage's build before the merge of `keep` (julia 23b6726073) and on f62ad2edb9.

## 1. The random test with the walk's invalidation off

`NOWALK=1 LABEL=nowalk rand.sh 200 60 20`. The switch is `jl_set_membership_walk_invalidates`, which is there already: the walk ends no code and still lowers the dispatch caches.

| 12,000 lookups, 200 seeds | walk on | walk off | ended for nothing, on | off |
|---|---|---|---|---|
| base f62ad2edb9 | 33 | **135** | 69,593 | 68,803 |
| stage | 0 | **72** | 7,543 | 6,781 |
| stage, rule 5 off (a test build) | 0 | **17** | 7,589 | 6,883 |

**It rises, so the two records do not hold one fact.** What the edges lack, by form:

- **55 of 72: an argument that takes no member, against a method's set** (rule 5). The call is `(D1, X)`, the method `(Y, D2)`: `D1` may join `Y`. The stage leaves these to the walk on purpose. Recorded too, they cost 139 more pairs on 6,209 (`logs/rand-drops-walk-nowalk.log`; the switch is in a copy of the build, `wt/drops-walk`, and not merged).
- **17 of 72: a lookup at types that name no set at all**, here a union split into its parts: `g(::Vector{D1})` against `g(::Y)`. Such a lookup records nothing, and it is the lookup of plain code.

**What I think follows.**
- Both kinds of record are needed, and the border between them is clear. The edge answers "the *call* names a set, and its type may take in more". The walk answers "the *method* names a set, and may take in the call's type". The method's side has an index already, its own signature, so no caller must record it.
- The edges could take over the first 55 for 2 % more pairs. They could take the 17 only if every plain lookup recorded each method of the function that names a set. That puts a cost on plain code, so the walk stays.
- The walk alone ends 762 of the 7,543 codes that end for nothing. The other 6,781 are ended by the records.

## 2. How many memberships of real loads join a type and a set that both existed

`joins.sh`: the loads of `lost.sh`, each package alone, its dependencies first (`logs/joins-stage-main.log`). A pair counts as "both existed" where every name in the type and in the set belongs to another package or to Base. The question is asked of the worlds too: is a type under an old set after the load that was not before, also through a new set that lies under the old one, or by a family (`Vector{T} where T<:New`)?

| Declared by | memberships | new type and set | new set | new type | **neither new** |
|---|---|---|---|---|---|
| TraitWorld | 64 | 3 | 56 | 3 | **2** |
| ODECore | 77 | 22 | 36 | 19 | 0 |
| TraitMakie | 42 | 19 | 23 | 0 | 0 |
| TraitNonlinearSolve | 20 | 4 | 4 | 12 | 0 |
| TraitIndexing | 12 | 1 | 8 | 3 | 0 |
| TraitCSV | 12 | 0 | 11 | 1 | 0 |
| TraitRodas | 5 | 0 | 0 | 5 | 0 |
| TraitTables, TraitArrayTools | 3, 3 | 0, 1 | 3, 2 | 0 | 0 |
| **the ports' environment, both orders** | **238** | 50 | 143 | 43 | **2** |
| comp's packages beside TraitWorld, both orders | 4 | 0 | 0 | 4 | 0 |

- **The two are TraitWorld's own:** `Core.Dynamic{Z}` and `Core.Compiled{Z}` under `Core.Callable`, for `Z <: Callable`. Both could be declared in Base.
- Through a new set or a family, no old type came under an old set. The log's other `OLD` rows (`bound`) are boxes over a new set, `Dynamic{Z} where Z<:Indexable`: their types cannot be written without the new name.
- No extension and no pirate among these packages. They are the project's own, so the count says what careful packages do, not what the ecosystem does.

**What I think follows.** In real loads, a "no" about two things that both exist is not changed by a later package. The records guard the prompt, an extension and a pirate. So what matters for caches is that the record is exact and costs nothing where nothing comes, which is this stage's aim. An orphan rule, as Rust's, would make such a "no" final and need no record in images; that is a choice of the design, and the prompt would still need the records.

# Findings

- **941** (repaired): a drop that no membership can undo was recorded, and a method's type that names a set was recorded as every type.
- **942** (repaired): "every membership of the set", saved in an image, was read as "there is none" at its load.
- **965** (repaired): the drop of a tuple of any length, of a supertype inside a supertype, and of a part of an `All` recorded nothing; code answered the fallback after the membership. n312, n313.
- **966** (repaired): a method that others cover at the call was not recorded where a membership makes its part larger: `f(::Union{D1,V{D2}})` beside `f(::D1)`. n312.
- **967** (repaired): a lookup's limit counted matches that no type is in, so an image lost code at its own load whose lookup finds the same methods.
- **968** (open): a set does not meet a tuple type that is not concrete, though a member lies under it: `typeintersect(X, Tuple{D1,Vararg{D2}})` is `Union{}` with `Tuple{D1,D2,D2}` in `X`. New code answers the fallback too. `intersect_membership` (`src/subtype.c`) asks only for members above the type.
- **969** (open, old): the record of calls says settled where a build asserts a split's branch whose code is the frame itself: `getproperty` at a box, whose object may be such a box. Rule 7 lets the check of ODECore reach that frame; julia 580bb7066a gives the same row where the methods' limit is 5 (`logs/record-limit.log`). No verdict reads this record.
- Without a number, for the coordinator to number (the stage's range is used up; plain Julia has it too): **a method laid over in a method table of its own ends code of Julia's own table**, where the code found "no method covers all of the call". `overlay.jl` shows it on v1.13.2, 580bb7066a and the stage (`logs/overlay.log`). `jl_method_table_activate` asks every such record, whatever the new method's table. It breaks no guarantee of a trait, so it is recorded and not repaired. It matters here: TraitWorld says of its replacements for a build "a session's methods are not touched", and their load ends 36 codes of Base.
- Without a number: a process that exits with 0 can lose its last line of standard output. 1 of 1,000 runs of `rand.jl` on julia 580bb7066a, 1 of 320 on the stage; 0 of 4,000 runs of a trivial program on each of v1.13.2, 580bb7066a and the stage. The cause was not looked for.

# Rule choices (mine)

- **A pair lists the members there are.** The other way is a record of its own for "no more than these". One form for every pair is simpler, and an image's validation compares as a call's edge does.
- **A union's members are each recorded, of positions the best one.** Recording every position would end more code for nothing.
- **An argument that takes no member stays with the walk** (rule 5): test 1 above gives its price, 2 % more pairs.
- **Rule 7 holds for inference's lookups too, not only for validation.** A limit counts methods that can be called. So a call can now be followed where it had "too many methods"; `comp`'s verdicts and the trimmed programs do not change, the check of ODECore reaches one frame more (969).

# What is left

- **934** (the reverse direction after a membership is taken back): not in. It asks the walk of a removal about calls, which this stage does not touch.
- 968 and 969, and the two findings without a number.
- **No further record in images, on purpose.** Rule 5's pairs (2 % more, test 1) and any other new form are not built. The second review (`writeup/reviews/2026-12-25-bigger-picture.md`) proposes that images later record no negative about a concrete type at all. The count above agrees with it: of the 792 codes with a known cause, none ended by a call at a concrete signature.
- One code whose cause is open (`abstract_invoke`), and the typed `closed` binary's 1.3 %.
- A membership of `Y` asks every caller at `X` of a method at `AP{<:Y}` again, whatever its lookup recorded. That is the walk's, as before.
- The call `Type{<:X}` against constructors records large unions of types.

# How to run

Each script's first line names its job. `common.sh` holds the trees (`A=base|stage`, `P=main|ode`).

- `lost.sh`: the code that images lose, with causes. `first.sh`: the first solve. `cost.sh`, `turns.sh`, `session.sh`: the costs.
- `rand.sh`, `randimg.sh`: the random lookups (`gen.jl`, `genimg.jl`), in one session and in images.
- `overlay.jl`: the finding on a method table of its own, run with each julia.
- `joins.sh`, and `rand.sh` with `NOWALK=1`: the review's two tests. `record-limit.sh`: finding 969 on the base.
- The gates: `../gates/n311_images_keep_code.jl`, `n312_drops_brought_back.jl`, `n313_what_a_drop_records.jl`; their rows are in `rows.jl`.
