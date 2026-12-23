# m440: what a field asks of an open set, the application asks (finding 440)

- **Build:** julia `m440` 1730ae0a5e, off `next` e3ca681860; TraitWorld 4cdd2d5. The baseline `next` is `wt/m424-julia`.
- **Which build a log is of:** its first line. `*-next.log` is `next`, `*-fix.log` the fix.
- **State:** built, not reviewed, not merged.

## The defect

`struct Fi{T<:Q}; x::T end; struct Node{T}; v::Union{Nothing,Fi{T}} end`, and `Node{HT}` applied while `HT` is no member of `Q`.
- Julia makes the types of the fields once, with the type, and turns a failed bound into `Union{}`. After `@implement Q HT` the same error stays, and names `Union{}`.
- The layout is wrong with the field: `Vector{Node{HT}}` keeps other elements than the declaration says.
- Two package images, one written with the membership and one without, hold one type with two layouts: **the session ends with signal 11** (`logs/images-next.log`, `both`).

## The rule

**A field's type rests on no membership. What a field's bound asks of an open set, the application asks, in its world, each time.**

1. **The field's type** (`inst_ftypes`, `bound_holds` in `src/jltypes.c`): a bound there holds if a membership that can be declared makes it hold (the could-join mode, compiler §4.7). So `Node{HT}` has the field `Union{Nothing,Fi{HT}}` whoever makes it, and whenever. A bound that no membership can meet gives `Union{}`, as in v1.13.2.
2. **The application** (`ask_open_bounds`): m424's rule asks the bounds of a type and of its supertypes at each application, with edges for inference. It now goes into the fields too. A field that names no parameter was asked at the declaration. The fields of a type with free variables are not asked, as in Julia.
3. **The two bits** `applies_open_bounds` and `applies_param_bounds` count the fields. A type made while its declaration has no fields yet has both, and `_typebody!` settles those it finds (`jl_add_declared_bounds`).
4. **The message** names the way: `TypeError: in Node, in field v, in Fi, in T, expected T<:Q, got Type{HT}`.

### Why this one

The proposal was "the application raises, and nothing with the failed answer is kept"; the other candidate "the fields stay uncomputed until the bound holds". What the user sees is the proposal's. Both fail as mechanisms:
- **Raise and keep nothing.** A type is also made where nothing may throw: a method's meet with a call, a signature with free variables (`places.jl`). And the types made on the way (`Vector{Tree{HT}}` inside `Tree{HT}`) are in the cache before the field that fails; they would have to be found and taken out, or two objects of one type exist.
- **Fields uncomputed.** `Vector{Node{HT}}`, a type with a `Node{HT}` inside, and compiled code need the layout, and would keep the one of the unfinished type. (By reading; that wrong layouts crash is `both` on `next`.)

With this rule there is no failed answer to keep, and no type to take back.

## The probe table

| probe | `next` | the fix |
|---|---|---|
| E-855, `table.sh`: 44 conditions, a call and a call inside `try`, each through none, member, the older world, ended, a new caller then, again (`logs/table-*.log`) | 12 of 88 right: the 6 conditions where the rule does not apply | 86 of 88; the other 2 are finding 500 |
| E-856, `places.jl`: 35 rows, the types made with no application, before and after the membership (`logs/places-*.log`) | 9 wrong | all right |
| E-856, `errors.jl`: the messages, 6 (`logs/errors-*.log`) | 1 right | all right |
| E-856, `worlds.jl`: 3 tasks beside a declaration, 40 rounds (`logs/worlds-*.log`) | ends with an error | all right |
| E-855, `plain.jl`: plain bounds, 79 lines against v1.13.2 (`logs/plain-*.log`) | the same | the same |
| E-857, `fuzz.sh`: random declarations; the answer, the fields and the layout computed from the declarations and memberships (`logs/fuzz-*.log`) | 2 of 28 seeds right | 40 of 40 |
| E-858, `images.sh`: types and code in images, the membership in the session, after, before, with them, both (`logs/images-*.log`) | 12 rows right, 24 wrong, one of them signal 11 | 44 of 44 |
| E-795, `../m424/bits.jl`, the fields added: the two bits of 83000 types (`logs/bits-fix.log`) | gate n182 fails | none missing; 6 too many (`Type{Q}` made during `@trait`; cost only) |
| gates n210, n211, n212 (`logs/gates-*.log`) | fail | pass |
| gates n180, n181, n183, n192 to n194 | pass | pass |

- **Conditions where the rule holds:** the field is the bound type, in a union, a tuple, a vector, a mutable type, a `where`; a field's field; recursive types; a bound on a nested set, by another parameter, a lower bound, the bound of the field type's supertype, a union with a set; two traits. The application by constant, `typeof`, static parameter, alias, run-time value, inside `Vector{…}`, `isa`, `fieldtype`, a `:foldable` call, `new` with the field undefined, not used.
- **Where it does not:** plain bounds met and failed, a set given to a plain bound, a number given to a set's bound, a bound met without a membership, free variables, a type given that exists in its own right.

## Costs (E-859)

One node, alternating runs (`logs/cost.log`, `logs/instr.log`).

| | `next` | the fix |
|---|---|---|
| a new plain parametric type of three fields | 1104 to 1134 ns; 185196 instructions in a longer run | 1126 to 1157 ns; 185226 instructions |
| a plain declaration, evaluated | 1260 to 1284 us | 1216 to 1236 us |
| applied at run time: `Vector`, `Set`, `P3` | 64 to 67, 50, 50 to 51 ns | 65 to 66, 50 to 52, 50 ns |
| applied, a bound that names a set | 198 to 201 ns | 221 to 226 ns |
| applied, **a field that asks** (`Node`; `Rec`, recursive with four fields) | 50 to 51; 50 to 51 ns (not asked) | 205 to 207; 912 to 930 ns |
| the library's load | 0.172 to 0.173 s | 0.172 to 0.188 s |

- **Plain code pays nothing that shows.** The build before the last (e02d484692, one line apart) took about 170 ns more for a new type at the same instructions, in the unchanged `jl_idset_put_key`; the last does not. So such a difference is where the linker places a loop (that build's log is not kept).
- **No type of Base or the library's image has a field that asks** (`logs/bits-fix.log`: open 0), so nothing there pays.
- Code whose types are known pays nothing at run time.

## The oracles

The full matrix on 1730ae0a5e with TraitWorld 4cdd2d5 (`../oracle-runs/m440-full/summary.md`): **no FAIL**. Every count of a verdict but the record's is that of `next` (`../oracle-runs/merge-m424-m1/summary.md`), the gates with the three new ones.

| oracle | verdict |
|---|---|
| corpus | known: 222 of 273 pass, 51 expected failures of deviation rows |
| gates | known: 204 passed, 1 failed (`n75`, issue 289) |
| lib, suites | known (309, E-373): 25 of 26 files; the TDE suite passes |
| mbuilds | PASS: 0 errors, output equal in every program |
| base | known (304), the counts of `next` |
| scan | known (301, E-615) |
| record | known (299, 308, T-207, T-208): 708 items, as on `next` |
| sagc | PASS: 4 files, 0 findings (one on e02d484692, a null pointer that could not be; the last commit) |

## Findings

- **440, fixed.** On `next` it is also a crash, with two images.
- **500, open:** `@implement Q R{HT}` cannot be written where `R{HT}` itself has a field `Fi{R{HT}}`: naming the type asks for the membership that the line declares. The family, `@implement Q R`, works (`self`; `self_one`). On `next` the line passes and the type stays broken. Proposal: the declaration names its type without asking.
- **501, open, on `next` too:** `h(::Type{T}, y::Fi{T}) where T` called with `HT` and a value inference does not know, compiled while `HT` is no member: inference drops the method, since the meet makes no `Fi{HT}`, and keeps no edge; after the membership the old caller still raises `MethodError`, a new one is right (`meet.jl`, `logs/meet-*.log`).
- **502, open, on `next` too after a membership ends (by reading):** the meet of 501 depends on whether `Fi{HT}` exists in the type cache: `Union{}` before, `Tuple{Type{HT},Fi{HT}}` after `Node{HT}` was tried (`logs/meet-fix.log`). The larger answer is the safe one.

## Rule choices (mine)

- **`Node{HT}` raises where a field's bound at an open set fails,** also inside `Vector{Node{HT}}`, in `isa` and in a signature, and also where the field would stay undefined or `nothing`. The message names the type, the field and the trait. Before, the type could be made, and no value put in the field.
- **After a membership has ended, and in an older world, it raises again.** Values made before stay.
- **The fields of a type with free variables are shown as declared,** and not asked: `fieldtype(Node{S,HT} where S, :v)` is `Fi{HT}`.
- **A plain bound that fails in a field stays `Union{}`,** also where a set is the argument (`P{Q}` with `P{T<:Real}`).

## Where to press

- `bound_could_hold` against `ask_open_bounds`: a bound taken as possible in a field that no application asks would give a type that breaks its bound silently. The random test looks for it.
- `jl_add_declared_bounds`: a type made during a declaration and not found keeps both bits.
- `making_fields` is set while a field's bound runs `jl_subtype`, which can make types itself.

## How to run

`table.sh`, `images.sh`, `fuzz.sh <label> <seeds> <families>`, `run.sh <label> places errors worlds` take a label and the tree in `JT`, write `logs/<name>-<label>.log`, and run through `tools-local/onnode.sh`. One case: `table.sh <label> union`. Costs: `cost.sh 5`, `instr.sh`.
