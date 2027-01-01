# tjoin (E-1017): what asks the tree of types reads declared supertypes only

**The rule.** `a <: B` holds by `a`'s declared supertypes or by a membership. Whatever walks or compares by the tree of types asks the tree:
- a join of two types reads their declared supertypes (compiler §4.9);
- two types are the same one by their declared types (compiler §4.5). `==` of types is another question: a subtype question asked both ways, which a membership answers too.

So the join of two members of a trait is what v1.13.2 says of the two types with no memberships, and does not change with what is loaded.

**The fault.** `typejoin(S, D)`, with `@implement X S` and `struct D <: X`, saw `S <: X` and walked S's supertypes until it met `X`. `X` is not among them, so the walk did not end: `[S(), D()]` hung the session.

**Base of the comparison:** julia `next` a7867d742d (`opt` merged), TraitWorld e5f10ba. **Built:** julia `tjoin` f8d7124bbc, TraitWorld eee5c84. v1.13.2 is 45b6d15e34. Machine: PIK compute nodes, shared. (`logs/*-own.log` are of the first base, 6ae09a5637.)

## Results

| Condition of the brief | Result | Log |
|---|---|---|
| The forms of P22 end, with the rule's types | **Met.** 64 probes: the base hangs in 20 and raises in 1; the stage in none | `logs/instances-{base,tjoin}.log` |
| Plain code keeps v1.13.2's meaning | **Met.** `typejoin`, `promote_typejoin`, `promote_type`, `==` on 208,015 pairs of plain types: equal to v1.13.2's, line by line | `logs/plain.log` |
| Julia's own tests as on the base | **Met.** 12 files, the same counts and the same failures (`broadcast`, `iterators`: undocumented names; `Compiler/invalidation`: 3). There is no `promotion` file: its tests are in `core` and `tuple` | `logs/jltests-{base,tjoin}.log` |
| No slower | **Met for joins and inference.** `typejoin` is faster, inference the same. `==` of two types takes 0.3 to 0.5 ns more in the median (the table below) | `logs/time.log` |
| New gates | **Met.** n405 to n409, in the product setting and under `all`; the base fails all five in both settings (n405 and n406 do not end) | `logs/gates-{base,tjoin}.log` |
| The gates that failed in the first oracle run | **Met.** n41, n45, n49, n241, n297, n298 and `w155b/gate_d11` end well. On the base n241 alone fails: its allow list names the stage's questions | `logs/named-{base,tjoin}.log` |
| The nine oracles | **Met: no failure that `opt` does not have.** Gates 348 of 350 (n75, n130: known). corpus 479 of 484, lib 29 of 29, and in suites, base, scan and record the same failing items as `opt`, line by line. mbuilds and sagc pass. `record` read 422,995 calls (`opt`: 423,447), so it covers the library | `../oracle-runs/tjoin/summary.md`, `record.counts`, against `../oracle-runs/opt/` |
| The random programs of `edge`, `drops`, `late`, `cycle` | **No stale answer, and the base's counts.** One difference: of 12,000 codes 7,697 ended for nothing, 7,696 on the base. Three load orders of one program of `late` crash on both | `logs/random/*/*-{base,tjoin}.log` |

**The time** (`logs/time.log`: five rounds, the two builds by turns on one node that other jobs half filled; medians):

| | Base | Stage |
|---|---|---|
| `typejoin`, pairs of 22 numeric types | 78.4 ns | 62.3 ns |
| `typejoin`, pairs of 16 other types (arrays, tuples, `Dict`, unions) | 169.3 ns | 147.8 ns |
| `==`, numeric types | 35.0 ns | 35.5 ns |
| `==`, other types | 40.0 ns | 40.3 ns |
| inference of 3,900 methods (LinearAlgebra; Base's sort, broadcast, iterators) | 21.23 s | 21.24 s |

## n408: two records taken for one

**What failed.** On 0ffa0b48f0, in the product setting, 3 of 3 runs. One body calls `q` at `X` and at `Union{X,S}`, and no method covers either call. S leaves X, and `q(::S, ::S, ::D)` is added. The code still says that there is no method.

**The cause** (`logs/n408-before.log`, with the edges of the compiled code). The compiler records each such call, so that a method added later ends the code. It passes over a call that is recorded already, and it asked that with `==`. While S is in X, `Union{X,S} == X` is true: the second call was never recorded.
- The edges of the compiled code name one signature, `Tuple{q, X, X, X}`, where there are two. With the calls in the other order they name the other one.
- Under `--compile-by-facts=all` nothing is recorded for these calls, so the fault does not show there.
- The base has it too, and in one more place, the C table that the compiler hands the record to.
- The build before (8ea6a53699) passed, because there `==` itself read the declared types. That breaks a decided gate (n45: at the top level a membership counts), so the next commit gave `==` its meaning back. Every caller that meant "the same type" got it back too.

**The pattern:** `==` of types used for "the same type". It is not only the compiler's, and not only about speed of recompiling. `probes/recorded.jl` has 18 rows; in the product setting 11 are wrong on the base, 9 were on 0ffa0b48f0, none is now (`logs/recorded-{base,tjoin}.log`; 0ffa0b48f0's run was overwritten):

| Where | What went wrong |
|---|---|
| a call with no method, a call with several matches, two `invoke`s (`stmtinfo.jl`, `typeinfer.jl` `store_backedges`) | a method added after S left X is not seen |
| the image's check of a recorded absence (`reinfer.jl`) | the absence at `X` stands for the one at `Union{X,S}` |
| `is_lattice_equal` of two `Conditional`s and of two `PartialStruct`s (`typelattice.jl`) | two states are one, and a cached result of the one is given for the other |
| an opaque closure that returns from `X` to `Union{X,S}` (`tfuncs.jl`) | typed as returning `Union{X,S}` exactly, which a closure at `X` is not |
| two memberships of Y, at `Vector{<:Union{X,S}}` and at `Vector{<:X}` (`datatype.c`) | the second replaces the first; taken back, it leaves `Vector{S}` outside Y |
| two declared signatures of one function (`datatype.c`) | the second replaces the first |

**The repair,** at the rule:
- **C has one equality,** `jl_types_equal`, by the declared types. All its callers mean the same type. `==` of types has a question of its own, `jl_types_equal_now`, and no other caller.
- **Base has the same question,** `same_type(a, b)`. The compiler asks it in the 16 places that meant it, and asks `covers` in one more.
- **A tool finds the places:** `../audit/type_equalities.jl` infers every method and lists each comparison whose operands can be types. 52 are left, with a verdict each (`../audit/type_equalities.tsv`, `logs/type_equalities.log`).

**A fault of the repair itself, found by the oracles** (gate n337, `logs/n337.log`). On 2ef79d93d0 `same_edges` began with `a isa SimpleVector && b isa SimpleVector || return`. After that form inference no longer knows what `a` is, so the walk called `getindex` at a value of no known type. A package's `IteratorSize` of its own arrays then ended 401 pieces of the compiler's code. Two tests in two statements keep the types. f8d7124bbc differs from 2ef79d93d0 by these lines only; every check of this page was run again on it.

**The instrument of n49** asked the C function behind `==` for its reference answer. It asks the new one where the build has it (`../audit/set_folds.jl`, `set_folds_images.jl`). The compiled `==` it checks is unchanged.

## The instances

How they were found: `../audit/chain_walks.py` lists every step along a chain and every two-way subtype question (66 places, a verdict each in `../audit/chain_walks.tsv`, `logs/chain_walks.log`), `../audit/type_equalities.jl` every `==` of types. The callers that rely on `<:` with no loop of their own were read by hand; they are marked *read*. "Probe" is a row of `logs/instances-*.log`, `logs/identity-*.log`, `logs/taken_back-*.log` or `logs/recorded-*.log`.

**Fixed: they hung or gave a wrong answer.**

| File (tjoin) | What it assumed | On the base | Now |
|---|---|---|---|
| `base/promotion.jl` `typejoin` | `a <: B`, so `B` is on `a`'s chain | does not end | asks `subtype_declared`; walks to the name or to `Any` |
| `base/promotion.jl` `typejoin`'s parameters | `<:` both ways is the same parameter | `typejoin(P{Union{X,S}}, P{X})` is `P{Union{X,S}}`, which `P{X}` is not under | `P` |
| `src/subtype.c` `jl_types_equal` | `==` is the same type | see the next seven | one equality, by the declared types |
| – a struct declared again (`builtins.c`) | | `f::Tuple{Union{X,S}}` to `f::Tuple{X}` is ignored | the new type |
| – a global's type declared again (`toplevel.c`) | | accepted, and ignored | v1.13.2's error |
| – a method's specializations (`gf.c`) | | `h(::Union{X,S})` takes the result inferred for `h(::X)` | its own |
| – the record of a call no method covers (`gf.c`) | | the second of two signatures is not recorded: a later method is not seen | recorded |
| – a membership declared again or taken back (`datatype.c`) | | one at another pattern is ended | the one named |
| – a declared signature (`datatype.c`) | | one at another signature is replaced | both kept |
| – the methods of a build's replacements (`methodtable.jl` `sig_replaces`) | | (*read*) | the same signature only |
| the compiler's records and states: `stmtinfo.jl`, `typeinfer.jl`, `reinfer.jl`, `typelattice.jl`, `typelimits.jl`, `tfuncs.jl`, `abstractinterpretation.jl` | the same | above, "n408" | `same_type` |
| `base/array.jl` `collect`, `_collect`, `base/broadcast.jl` `copy` | elements under `T` join under `T` | `map(identity, X[D(), S()])` raises a `TypeError`; `X[S(), D()]` hangs | `Vector{Any}`; `elements_typejoin(T)` says what can be asserted |
| `base/show.jl` (a union's aliases) | an alias stands for what is under it | with `const GI = G{Int}`, `Union{G{Int}, S}` is printed `GI`; with `const U = Union{X,S}`, `Union{X, Nothing}` is printed `Union{Nothing, U}` | each type is named |
| `Compiler/src/typelimits.jl` `tmerge`, `typelattice.jl` `schanged`, `abstractlattice.jl` `is_lattice_equal`, the fixpoints of `abstractinterpretation.jl`, `ssair/passes.jl` `walk_to_defs` | what is under the other type may be dropped into it | after `delete_membership` the compiled code keeps `S() isa X`, in both settings | follows |

Reached through `typejoin`, and right with it: `collect_to!`, `grow_to!`, `Set`, `unique`, `Dict`, `vcat`, `promote_typejoin`, `promote_typejoin_union`, `typejoin_union_tuple`, a tuple's `eltype`, broadcast.

**Right as they are.** 60 of the 66 chain walks: they stop at the name or at `Any`. Among them, by probe or *read*:
- `supertypes`, `show_supertypes`, `subtypes`, `methodswith`: they show the declared tree, as their names say. `subtypes(X)` lists no member by `@implement`.
- `tname_intersect` and the walks of `tmerge_types_slow`: the name comes from both chains.
- C: the obvious-subtype walks, `subtype`, `intersect` and `morespecific` ask the memberships where the chains miss. The method tables keep methods at traits in linear lists, so a probe by supertype names misses none.

**Only precision or speed: recorded, not changed.**
- `Compiler/src/abstractinterpretation.jl` `closed_inputs_differ`: two inputs equal by a membership count as the same (*read*).
- `base/promotion.jl` `_promote_typesubtract`: `Nothing <: a` asks memberships where `a` holds a trait, so `promote_typejoin` of such types does not fold (*read*).
- `base/experimental.jl`: a hint registered at a trait is not shown for a member by `@implement` (probe).
- Seven comparisons of `type_equalities.tsv` (*precision only*), and four in closed builds, whose memberships are final.

**Left, by a decided rule:** `Union{X,S} == X` is true while S is in X, and the two have two hashes. So a `Dict` with the key `Tuple{X}` does not find `Tuple{Union{X,S}}`, which `isequal` calls equal (`logs/instances-tjoin.log`, rows `U == X` and `Tuple{U} == Tuple{X}`). In v1.13.2 equal types have one hash.

## Why inference's joins are sound and end

- **Sound.** A join never drops a member into its trait: `S ⊔ X` stays `Union{S, X}`, as in a normal form. What is not dropped needs no edge. A later question (`isa`, dispatch) is answered by a membership with its edge, as before.
- **They end.** The join and the test of the fixpoint ask one question, `covers`: `⊑` in world 1, where no membership is live. In world 1 a trait is an abstract type no member is under. So the order is v1.13.2's, and so is its argument: the union grows to the limit, then widens to a common name or to `Any`. The two tests that guard the limit, "is this call the frame's own" (`abstract_call_method`) and "is this type its own wrapper" (`issimpleenoughtype`), ask `same_type` for the same reason.
- **Why both must change together.** With the join alone, `X` would become `Union{S, X}` and the test would call that the same: the state would depend on the order of the blocks. With the test alone, a state would be merged again without end.

## The diff

`git diff a7867d742d tjoin`: 20 files, +139 −93.

| File | Lines | Why |
|---|---|---|
| `base/promotion.jl` | +22 −7 | the questions `subtype_declared` and `same_type`; `typejoin`'s three uses and its walk; `elements_typejoin` |
| `base/array.jl`, `base/broadcast.jl` | +4 −4 | the asserted element type |
| `base/show.jl` | +6 −6 | the aliases of a union |
| `base/operators.jl` | +2 −1 | `==` of types asks its own question |
| `src/subtype.c` | +30 −21 | `jl_types_equal` takes over what `jl_types_equal_declared` said, which goes; `jl_types_equal_now`; a question in world 1 does not count as asking a membership, so it does not stop folding |
| `src/jltypes.c`, `src/typemap.c`, `src/julia_internal.h` | +10 −11 | the renamed calls |
| `Compiler/src/stmtinfo.jl`, `typeinfer.jl`, `reinfer.jl`, `tfuncs.jl` | +23 −12 | the records ask `same_type`; `same_edges` |
| `Compiler/src/abstractlattice.jl` | +13 −1 | `covers`; `is_lattice_equal` asks it |
| `Compiler/src/typelimits.jl`, `typelattice.jl`, `abstractinterpretation.jl`, `ssair/passes.jl` | +27 −27 | the joins, the tests of a fixpoint and the states |
| `Compiler/src/Compiler.jl`, `typeutils.jl` | +2 −3 | `subtype_declared` and `same_type` are Base's |

**TraitWorld eee5c84** (+2 −2, `src/bounds.jl`): the check also takes `default_dynamic(A, f)` where `f` is known by `A` already. Inference no longer drops `Callable{A}` into `Callable`, so the check now meets that type (gate n298, one of 52 programs on 8ea6a53699).

**The allow list of n241** lost the questions that the joins no longer ask with `⊑` and `<:`. `covers` and `subtype_declared` ask by the declared types: their "no" holds in every world, so they need no class.

## The rule seen by users (finding 1200)

The rule holds, and for some forms its answer is not what a user expects. No other rule was built. `D`, `E` are under `X` by definition, `S` by `@implement`; `xs = X[D(), E()]` (`logs/trait_written.log`; the base: `logs/instances-base.log`).

| Form | v1.13.2, S unrelated to X | v1.13.2, `S <: X` | Base | Now | With the proposal |
|---|---|---|---|---|---|
| `typejoin(X, S)`, `promote_type(X, S)` | `Any` | `X` | `X` | `Any` | `X` |
| `vcat(xs, [S()])`, `[xs; S()]`, `union(xs, [S()])`, `replace(xs, D() => S())` | `Vector{Any}` | `Vector{X}` | `Vector{X}` | `Vector{Any}` | `Vector{X}` |
| `merge(::Dict{Int,X}, ::Dict{Int,S})` | `Dict{Int,Any}` | `Dict{Int,X}` | `Dict{Int,X}` | `Dict{Int,Any}` | `Dict{Int,X}` |
| `map(identity, X[S(), D()])`, `[x for x in X[S(), D()]]`, `identity.(X[S(), D()])` | cannot be written | `Vector{X}` | hangs (or raises, by the order) | `Vector{Any}` | `Vector{Any}` |
| `[S(), D()]` | `Vector{Any}` | `Vector{X}` | hangs | `Vector{Any}` | `Vector{Any}` |
| `[F(), D()]`, `F` under `Y`, `Y` a trait under `X` | `Vector{X}` | `Vector{X}` | hangs | `Vector{Any}` | `Vector{Any}` |
| `vcat(xs, [S()], [D()])` / `vcat([S()], [D()], xs)` | `Any` / `Any` | `X` / `X` | `X` / hangs | `Any` / `Any` | `X` / `Any` |

- **The case against the rule** is rows 2 to 4: the trait is in the types the user wrote, and the result forgets it. `h(::Vector{<:X})` then takes no such result.
- **The proposal, not built:** where one of the two types *is* the trait, `typejoin(X, S)` is a question about `S <: X`, not a search for a common supertype, and the join answers `X`. It was laid over `typejoin` in a session for the last column only.
  - It repairs rows 1 to 3. Row 4 needs more: the join never sees `X`.
  - **It makes the join depend on a membership:** the one between the two types it is given, and no other. `vcat(xs, [G()])` is `Vector{Any}`, after `@implement X G` `Vector{X}`, after `delete_membership(X, G)` `Vector{Any}` again.
  - By reasoning, not by a probe: where the trait's owner or the member's declares it in the module that defines the one or the other, the membership is there whenever both types are: loading another package changes no answer. It changes with a membership declared elsewhere: by a third package, by an extension, at the prompt.
  - **The order of three types matters** (last row). In v1.13.2 both orders give one answer.
  - Inference could no longer fold such a join without the membership's edge. Not measured.
- **What to write today:** `X[x for x in xs]`, `collect(X, xs)`, `map!`, `X[S(), D()]`.

## Findings

| ID | Finding | v1.13.2 has it |
|---|---|---|
| 1200 | The rule loses the trait the user wrote: `map` over a `Vector{X}`, `vcat`, `union`, `merge` give `Any` (above) | no: with abstract types it keeps `X` |
| 1201 | A supertrait is a membership: `[F(), D()]` with `F` under `Y`, `Y <: X`, is `Vector{Any}` | no |
| 1202 | Two types equal by a membership passed for one. Inference dropped a member into its trait, and recorded one call for two: stale code after `delete_membership`, in the product setting. A membership or a declared signature at the one ended the one at the other. Fixed here (n407, n408) | no memberships |
| 1203 | `map`, a comprehension and broadcast over a `Vector{X}` with members of both kinds raised or hung. Fixed here (n405). The cost: their inferred element type at an open trait is `Any`, not `<:X` | no |
| 1204 | A hint registered at a trait (`register_error_hint(f, X)`) is not shown for an exception that is a member by `@implement`. Not fixed | no |
| no ID left | `Union{X,S} == X` with two hashes: `isequal` types that a `Dict` keeps apart. By the decided rule for `==` (n45). Not fixed | no: one hash |

## How to run

`common.sh` names the trees. Each script's first lines say what it does and how: `instances.sh`, `identity.sh`, `taken_back.sh`, `recorded.sh`, `trait_written.sh`, `gates.sh`, `named_gates.sh`, `plain.sh`, `jltests.sh`, `time.sh`, `random.sh`. Depots and scratch are in `/p/tmp/$USER/tw/tjoin/`.

**Choices marked "mine":**
- `jl_types_equal` itself follows the rule, and `==` has the function of its own. The other way round (0ffa0b48f0) each caller had to be found, and nine in the probes were not. Code that comes from upstream gets the right question by default.
- `same_type` is the compiler's question in every place that records or keeps something by it, also where no probe shows a wrong answer (`same_lookup`, `issimpleenoughtype`, `PartialOpaque` in `tmerge`).
- Inference's joins are in the stage, although their fault did not hang.
- `elements_typejoin` says `Any` at a trait. The other way, no assertion at all, would lose plain code's inference.

**Not run, or not known:**
- What the proposal of finding 1200 costs inference.
- Julia's whole test suite: 12 files were run here, and six by the oracle `base`.
- A measurement of sessions, loads and compile times: these wait for a round.
- The nine oracles ran on experiments 96d63d5c9. What came after is this page, `random.sh` and logs.
