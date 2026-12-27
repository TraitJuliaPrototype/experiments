# tjoin (E-1017): what asks the tree of types reads declared supertypes only

**The rule.** `a <: B` holds by `a`'s declared supertypes or by a membership. Whatever walks or compares by the tree of types asks the tree:
- a join of two types reads their declared supertypes (compiler §4.9);
- two types are the same one by their declared types (compiler §4.5).

So the join of two members of a trait is what v1.13.2 says of the two types with no memberships, and does not change with what is loaded.

**The fault.** `typejoin(S, D)`, with `@implement X S` and `struct D <: X`, saw `S <: X` and walked S's supertypes until it met `X`. `X` is not among them, so the walk did not end: `[S(), D()]` hung the session.

**Base of the comparison ("own"):** julia `next` 6ae09a5637. **Built:** julia `tjoin` 8ea6a53699. TraitWorld `unified` 4a29fc0 in both, v1.13.2 45b6d15e34. Machine: PIK compute nodes, shared.

## Results

| Condition of the brief | Result | Log |
|---|---|---|
| The forms of P22 end, with the rule's types | **Met.** 60 probes: the base hangs in 19 and raises in 1; the stage in none | `logs/instances-{own,tjoin}.log` |
| Plain code keeps v1.13.2's meaning | **Met.** `typejoin`, `promote_typejoin`, `promote_type`, `==` on 208,015 pairs of plain types: equal to v1.13.2's, line by line | `logs/plain.log` |
| Julia's own tests as on the base | **Met.** 12 files, the same counts and the same failures (`broadcast`, `iterators`: undocumented names; `Compiler/invalidation`: 3). There is no `promotion` file: its tests are in `core` and `tuple` | `logs/jltests-{own,tjoin}.log` |
| No slower | **Met.** Below | `logs/time.log` |
| New gates | n405 to n409, in the product setting and under `all` | `logs/gates-{own,tjoin}.log` |
| The nine oracles | @@ORACLES | `../oracle-runs/tjoin/summary.md`, against `../oracle-runs/own/` |

**The timings** (one process at a time, by turns, five rounds; the range over the rounds):

| | own | tjoin |
|---|---|---|
| `typejoin`, all pairs of 22 numeric types | 73.1 to 73.3 ns | 62.6 to 62.9 |
| `typejoin`, all pairs of 16 other types | 162.2 to 166.7 ns | 151.4 to 155.5 |
| `==`, numeric types / other types | 34.4 to 35.0 / 38.6 to 39.8 ns | 35.4 to 36.2 / 39.8 to 41.4 |
| inferring 3,900 methods of LinearAlgebra, `Base.Sort`, `Base.Broadcast` and `Base.Iterators` | 21.4 to 23.1 s, one round 31.5 | 21.4 to 22.9 s |

- `typejoin` asks one subtype question less at each step of the walk.
- `==` of types costs about 1 ns more: an equality found is asked whether a trait occurs in it.

## The instances

How they were found: `../audit/chain_walks.py` lists every step along a chain and every two-way subtype question (65 places, a verdict each in `../audit/chain_walks.tsv`). The callers that rely on `<:` with no loop of their own were read by hand; they are marked *read*. "Probe" is a row of `logs/instances-*.log`, `logs/identity-*.log` or `logs/taken_back-*.log`.

**Fixed: they hung or gave a wrong answer.**

| File, line (tjoin) | What it assumed | On the base | Now |
|---|---|---|---|
| `base/promotion.jl` 43, 45, 116 `typejoin` | `a <: B`, so `B` is on `a`'s chain | does not end | asks `subtype_declared`; walks to the name or to `Any` |
| `base/promotion.jl` 137 `typejoin`'s parameters | `<:` both ways is the same parameter | `typejoin(P{Union{X,S}}, P{X})` is `P{Union{X,S}}`, which `P{X}` is not under | `P` |
| `src/subtype.c` 3697 `jl_types_equal` | the same | see the next five | one equality, by the declared types |
| – `==` of types (`base/operators.jl`) | | `Union{X,S} == X` with two hashes: a `Dict` misses | unequal |
| – a struct declared again (`builtins.c` 2481) | | `f::Tuple{Union{X,S}}` to `f::Tuple{X}` is ignored | the new type |
| – a global's type declared again (`toplevel.c` 354) | | accepted, and ignored | v1.13.2's error |
| – a method's specializations (`gf.c` 159, 186, 211) | | `h(::Union{X,S})` takes the result inferred for `h(::X)` | its own |
| – the record of a call no method covers (`gf.c` 4277, 4285) | | the second of two signatures is not recorded: a later method is not seen | recorded |
| `base/array.jl` 836, 856, `base/broadcast.jl` 948 | elements under `T` join under `T` | `map(identity, X[D(), S()])` raises a `TypeError`; `X[S(), D()]` hangs | `Vector{Any}`; `elements_typejoin(T)` says what can be asserted |
| `base/show.jl` 889 to 936, 974 (a union's aliases) | an alias stands for what is under it | with `const GI = G{Int}`, `Union{G{Int}, S}` is printed `GI`; with `const U = Union{X,S}`, `Union{X, Nothing}` is printed `Union{Nothing, U}` | each type is named |
| `Compiler/src/typelimits.jl` `tmerge`, `typelattice.jl` `schanged`, `abstractlattice.jl` `is_lattice_equal`, `abstractinterpretation.jl` 4087, 4124, 6861, 6874, 6884, 7081, `ssair/passes.jl` 322 | what is under the other type may be dropped into it | after `delete_membership` the compiled code keeps `S() isa X`, in both settings | follows |

Reached through `typejoin`, and right with it: `collect_to!`, `grow_to!`, `Set`, `unique`, `Dict`, `vcat`, `promote_typejoin`, `promote_typejoin_union`, `typejoin_union_tuple`, a tuple's `eltype`, broadcast.

**Right as they are.** 60 of the 65 places: they stop at the name or at `Any`. Among them, by probe or *read*:
- `supertypes`, `show_supertypes`, `subtypes`, `methodswith`: they show the declared tree, as their names say. `subtypes(X)` lists no member by `@implement`.
- `tname_intersect` and the walks of `tmerge_types_slow`: the name comes from both chains.
- C: the obvious-subtype walks, `subtype`, `intersect` and `morespecific` ask the memberships where the chains miss. The method tables keep methods at traits in linear lists, so a probe by supertype names misses none.

**Only precision or speed: recorded, not changed.**
- `Compiler/src/abstractinterpretation.jl` 1149 (`closed_inputs_differ`): two inputs equal by a membership count as the same (*read*).
- `base/promotion.jl` `_promote_typesubtract`: `Nothing <: a` asks memberships where `a` holds a trait, so `promote_typejoin` of such types does not fold (*read*).
- `base/experimental.jl` 360: a hint registered at a trait is not shown for a member by `@implement` (probe).

## Why inference's joins are sound and end

- **Sound.** A join never drops a member into its trait: `S ⊔ X` stays `Union{S, X}`, as in a normal form. What is not dropped needs no edge. A later question (`isa`, dispatch) is answered by a membership with its edge, as before.
- **They end.** The join and the test of the fixpoint ask one question, `covers`: `⊑` in world 1, where no membership is live. In world 1 a trait is an abstract type no member is under. So the order is v1.13.2's, and so is its argument: the union grows to the limit, then widens to a common name or to `Any`.
- **Why both must change together.** With the join alone, `X` would become `Union{S, X}` and the test would call that the same: the state would depend on the order of the blocks. With the test alone, a state would be merged again without end.

## The diff

`git diff 6ae09a5637 tjoin`: 15 files, @@DIFF.

| File | Lines | Why |
|---|---|---|
| `base/promotion.jl` | +18 −7 | the question `subtype_declared`; `typejoin`'s three uses and its walk; `elements_typejoin` |
| `base/array.jl`, `base/broadcast.jl` | +4 −4 | the asserted element type |
| `base/show.jl` | +6 −6 | the aliases of a union |
| `src/subtype.c` | +18 −20 | `jl_types_equal` takes over what `jl_types_equal_declared` said, which goes; a question in world 1 does not count as asking a membership, so it does not stop folding |
| `src/jltypes.c`, `src/typemap.c`, `src/julia_internal.h` | +10 −11 | the renamed calls |
| `Compiler/src/abstractlattice.jl` | +13 −1 | `covers`; `is_lattice_equal` asks it |
| `Compiler/src/typelimits.jl`, `typelattice.jl`, `abstractinterpretation.jl`, `ssair/passes.jl` | +20 −20 | the joins and the tests of a fixpoint |
| `Compiler/src/Compiler.jl`, `typeutils.jl` | +1 −2 | `subtype_declared` is Base's |

## The rule seen by users

The rule holds, and for some forms its answer is not what a user expects. No other rule was built (`logs/instances-tjoin.log`, the rows `u:`).

| Form, with `D`, `E` under `X` by definition and `S` by `@implement` | Base | Now |
|---|---|---|
| `map(identity, X[S(), D()])`, `[x for x in X[S(), D()]]`, `identity.(X[S(), D()])` | hangs (or raises, by the order) | `Vector{Any}` |
| `vcat(X[D(), E()], [S()])`, `[xs; S()]`, `union(xs, [S()])`, `replace(xs, D() => S())` | `Vector{X}` | `Vector{Any}` |
| `merge(::Dict{Int,X}, ::Dict{Int,S})` | `Dict{Int,X}` | `Dict{Int,Any}` |
| `promote_type(X, S)` | `X` | `Any` |
| `[D(), E(), S()]` | `Vector{X}`; `[S(), D(), E()]` hangs | `Vector{Any}`, in any order |
| `[F(), D()]`, `struct F <: Y`, `@trait Y <: X` | hangs | `Vector{Any}`; with v1.13.2's abstract types it is `Vector{X}` |
| `[x for x in Any[D(), E(), S()]]` / `Any[S(), D(), E()]` | `Vector{X}` / hangs | `Vector{X}` / `Vector{Any}`: `S()` fits in the vector that is there |

- **The first three rows are the case against the rule:** the trait is in the types the user wrote (`X[...]`), and the result forgets it. `h(::Vector{<:X})` then takes no such result.
- **A proposal, not built:** where one of the two types *is* the trait, `typejoin(X, S)` is a question about `S <: X`, not a search for a common supertype. The join could answer `X` there, with the membership's edge. That repairs rows 2 to 4. It makes the join depend on a membership between the two types it is given, and on no other. Row 1 needs more: the join never sees `X`.
- **What to write today:** `X[x for x in xs]`, `collect(X, xs)`, `map!`, `X[S(), D()]`.

## Findings

| ID | Finding | v1.13.2 has it |
|---|---|---|
| 1200 | The rule loses the trait the user wrote: `map` over a `Vector{X}`, `vcat`, `union`, `merge` give `Any` (above, rows 1 to 4) | no: with abstract types it keeps `X` |
| 1201 | A supertrait is a membership: `[F(), D()]` with `F` under `Y`, `Y <: X`, is `Vector{Any}` (row 6) | no |
| 1202 | Inference dropped a member into its trait with no edge: stale code after `delete_membership`. Fixed here (n407) | no memberships |
| 1203 | `map`, a comprehension and broadcast over a `Vector{X}` with members of both kinds raised or hung. Fixed here (n405). The cost: their inferred element type at an open trait is `Any`, not `<:X` | no |
| 1204 | A hint registered at a trait (`register_error_hint(f, X)`) is not shown for an exception that is a member by `@implement`. Not fixed | no |

## How to run

`common.sh` names the trees. Each script's first lines say what it does and how: `instances.sh`, `identity.sh`, `taken_back.sh`, `gates.sh`, `plain.sh`, `jltests.sh`, `time.sh`. Depots and scratch are in `/p/tmp/$USER/tw/tjoin/`.

**Choices marked "mine":**
- `jl_types_equal` itself follows the rule, where a second function did beside it: every identity question in C is right by one change.
- Inference's joins are in the stage, although their fault did not hang.
- `elements_typejoin` says `Any` at a trait. The other way, no assertion at all, would lose plain code's inference.

**Not run:** @@NOTRUN
