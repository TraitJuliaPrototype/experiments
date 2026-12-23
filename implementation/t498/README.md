# t498: a signature whose variables bound each other is read right (finding 498)

- **Build:** TraitWorld `t498` eae563b, off `unified` 4cdd2d5. Julia is `next` e3ca681860 (`wt/m424-julia`), unchanged.
- **State:** built; gate n213; the full oracles on the final commit (below). Not reviewed, not merged.
- **Which build a log is of:** its first line. `base` is 4cdd2d5, `fix` is this branch.

## The defect

With the library loaded, `r(x::S) where {T,S<:T} = 1` raised "unhandled TypeVar". It names no trait. The method was added, the statement failed, and a package that holds it did not precompile (gate n213, part 2).

- **The cause:** the library read a variable one step up its bounds: `p isa TypeVar && (p = p.ub)`. Under a chain that leaves a variable where a type is expected. The pattern stood in 16 files.
- **How often:** of 2000 random signatures written with chains, 1377 raised in a plain module (`logs/pairs-base.log`).

## The rule

**A definition hook reads every signature Julia accepts, and reads two writings of one signature alike.**

- **Above:** a variable is read at the end of its chain. `f(x::S) where {X<:Tr, S<:X}` is `f(x::Tr)`. One function does it, `_upper` (`contract.jl`).
- **Below:** a lower bound asks nothing of an argument that is the only place of its variable. `y::Z` with `Z>:S` is an untyped argument.
- **Fixed by another argument:** in `v::Vector{T}, x::S` with `S<:T`, `x` is of the type `T` or one below it, not of every type under `T`'s bound.

What a chain that ends at a trait means in each check:

| check | the reading |
|---|---|
| bounded check (`box_signature`) | the box of the trait at the chain's end |
| forwarder of an erasing trait | boxed as without the chain. The variables below keep their links, and none is left unused |
| check signature of a fully typed module (rule 7) | the stand-in of the chain's end. A variable that only bounds others is read out. One that another argument fixes is the union of its stand-in and of those below it |
| pirate rule | each member of a union reached through variables counts by itself |
| `Callable` | a variable that only the bounds of an unbound one name is unbound too |
| declared functions, ambiguities, residuals, hints, operations | the trait at the chain's end |

## What else the readings got wrong

The replay below and the pairs found these. The rule does not hold without them, so they are fixed.

- **A type written bare took another argument's value.** `f(x::S, v::Vector) where {S<:Tr} = (area(x), sin(v[1]))` was read with `v` a vector of boxes, and a trait module refused it. No chain is needed. The cause: `UnionAll(v, t){x}` applies `t` itself where `t` does not name `v`.
- **The check signature could not be formed for a union with an arm it cannot read** (`StridedMatrix`). It raised a TypeError; now it says so.
- **A variable bounded by a family written bare** (`A<:AbstractVector`) was read only by the accident above. It is now read at an argument built from the family, with the bound that a type it is a parameter of gives it.
- **A constructor at a union, a method at `Type{Union{}}`, `NamedTuple`'s constructors, a vararg of `Vector{<:S}`** raised in the readings of a fully typed module.
- **The pirate rule gave up above 256 combinations** of the arguments' unions, and then took a pirate for owned. It now asks each argument by itself, which is the same question with no product and no limit.

## Before and after

**E-860, the replay** (`sweep.sh`, `prog/analyses.jl`): each method of the session through 35 readings of the hooks. Tables: `logs/summary-*.log`.

| session | methods | readings that raise, 4cdd2d5 | the fix | methods they are of | answers that changed |
|---|---|---|---|---|---|
| `std`: Julia and the standard libraries | 38936 | 519 | 0 | 516 → 0 | 326 |
| `demo`: the demonstrators, CairoMakie, Distributions | 90148 | 746 | 0 | 743 → 0 | 1964 |
| `forks`: DataFrames, CSV | 39353 | 433 | 0 | 430 → 0 | 372 |
| `nd`: Graphs, NetworkDynamics | 68558 | 705 | 0 | 702 → 0 | 1173 |

The counts leave out Julia's 68 builtins, which have no code: four readings raise on each, on both builds, and no definition statement makes one.

- **The answers that changed** are mostly of two readings. The check signature: bare types, varargs and bounds, as above. `names_own_type`: its depth counts nested types, not variables. Eight texts of constructors name the trait at a variable, as they do at an argument. In `demo` 12 box signatures changed too: each had a value where none belongs, `NamedTuple{Float64}` for `NamedTuple` or `Dynamic{Float64}` for `Dynamic`. So did four texts of the bounded check that name one. No verdict of the pirate rule and no forwarder of these methods changed.

- **Formed or not:** of the `demo` session's methods in both, 933 have a check signature that had none, or raised; 26 had one through the value put where none belongs, and have none now (listed in `logs/formed-demo.log`; finding 506 is one cause).

**E-861, the pairs** (`pairs.sh`, `prog/pairs.jl`): 2000 random signatures, each written plainly and with chains, defined in five kinds of module (plain, bounded, `no_pirates`, warning, enforcing). Compared: what the definition raises, warns and adds, and each reading.

| | 4cdd2d5 | the fix |
|---|---|---|
| pairs that differ | 2000 of 2000 | 0 of 2000 |
| chained definitions that raise an internal error: plain, bounded, enforcing | 1377, 1166, 1634 | 0, 0, 0 |
| plainly written ones that do: warning, enforcing | 7, 6 | 0, 0 |

Logs: `logs/pairs-base.log`, `logs/pairs-fix.log`.

**Gate n213** (`logs/n213_chained_variables-*.log`): 39 of its 110 cases fail on 4cdd2d5; all pass on the fix. It has 18 methods with no trait in three kinds of module, a package that holds them and precompiles, each check with and without the chain, and the shapes above.

**E-862, the cost** (`cost.sh`, `logs/cost.log`; five runs each, alternating, on a shared node): no difference beyond the spread.

| | 4cdd2d5 | the fix |
|---|---|---|
| `using TraitWorld` | 185 to 190 ms | 187 to 189 ms |
| a method with no trait, no chain, each (median of 20 blocks of 100) | 372 to 388 µs | 378 to 385 µs |
| a method with no trait, with a chain, each | 416 to 428 µs (the statement raises) | 412 to 416 µs |

## The oracles

`../oracle-runs/t498/summary.md`, against `../oracle-runs/merge-m424-m1/summary.md`:

| oracle | result | against the run before |
|---|---|---|
| corpus | 222 of 273 pass, 51 known | the same rows |
| gates | 202 pass, 1 known (n75, finding 289) | n213 is new |
| lib | 25 pass, 1 known (`declsigs.jl`, finding 309) | the same |
| suites | 2 known (E-373) | the same |
| base | 2 known (304) | the same |
| scan | 4 known | the same |
| record | 708 known | the same count, none new |
| sagc | pass | the same |

`mbuilds` reads the workspace's own checkout of the library; it is left to the merge.

Gate n86's list has ten methods of `convert` more (`convert(::Type{T}, x::AbstractSet) where T<:AbstractSet`). Each is `vacuous`, as its listed siblings are (`T<:AbstractString`). Their bound could not be read before, so the check took them as written.

## Findings

- **505. Rule 17 does not see a trait at a vararg.** `two(xs::Sh...)` and `two(xs::Add...)` of two packages are ambiguous at a common member. The call raises, and the ambiguity check lists nothing (`prog/findings.jl`, `logs/findings.log`). The cause: `_sets_at` (`composing.jl`) reads no `Vararg`. Not fixed.
- **506. An argument at a family whose parameter is bounded by a family is not read by the check signature** (`x::Symmetric`, whose `S<:AbstractMatrix{<:T}`). The check says that it cannot form the signature. In a bare session 840 methods are not formed for this, of 2992 not formed and 28393 in all (`logs/findings.log`). Not fixed.

507 to 509, E-863, E-864, gate n214 and T-240 to T-242 are not used.

## Rule choices

All are the builder's.

1. An argument of an erasing trait is not boxed where its variable, or a link above it, has a lower bound, or where another argument fixes a link above it. The box's type is not under the member's type.
2. The check signature puts a fixed variable at the union of the stand-ins at and below it. So `v[1] = w[1]` is accepted for `v::Vector{X}, w::Vector{S}` with `S<:X`, and `w[1] = v[1]` is refused.
3. A variable bounded by a family written bare is read, and no longer reported as unreadable. A fully typed module can have a new refusal from it, as the ten `convert` methods show.
4. A constructor at a union is owned by the module of the union's first member, and has no name to be public by.
5. The report of an unbound `Callable` variable names also the variables that only its bounds name.

## To run

`precompile.sh`, `sweep.sh`, `pairs.sh`, `gate.sh`, `cost.sh`, each with `base` or `fix`, on a compute node (`tools-local/onnode.sh`). `env.sh` names the trees and depots; `FIX` names another tree of the fix.
