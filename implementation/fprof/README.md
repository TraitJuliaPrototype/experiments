# fprof (E-1001): where code compiled by facts loses its time

**The question** (the user, 2026-12-25): "making the new pieces we have added as performant as possible. Debugging and profiling facts mode makes sense on its own." First: why does a typed solve lose (finding 1038), and where do the loops of 1037 lose?

**How:** `prof.jl` profiles a long typed solve of upstream's OrdinaryDiffEqTsit5 and lists the calls its code leaves to dispatch; `proxy.jl` profiles the other cases and tries each candidate rule by hand, written in the source as the compiler would leave it. Julia 0b4faef7e2 under `all`, against v1.13.2; one process each on a busy node (load 84 to 89 of 128), least of about a second of calls.

## The typed solve: one line

`OrdinaryDiffEqCore/src/integrators/integrator_utils.jl`:1180, `integrator.derivative_discontinuity = continuous_modified | discrete_modified`: 30 % of the samples by facts, none in v1.13.2 (`logs/prof-all.log`, `prof-plain.log`).
- The callbacks are in a `Vector{Any}`, so what a callback returns has no type by facts. There are none here, and the branch never runs, but its value joins the `false` of the other branch, and the join is `Any`.
- So each step dispatches `|` and then `setproperty!(integrator, name, ::Any)`. The second is dear: compiled for a name that is an argument, it searches the integrator's 60 fields by name, twice (`ijl_field_index`).

| | v1.13.2 | `all` | the field written directly | typed by hand (the bound) |
|---|---|---|---|---|
| scalar, 30,243 steps | 5.55 ms | 8.72 (1.57) | **6.21 (1.14)** | 6.26 |
| in place, 84 steps | 0.044 | 0.073 (1.65) | 0.065 (1.50) | 0.066 |

**The rule it asks for:** *reading and writing a property belongs to the type of the object.* `setproperty!` at a known object and a known name is a fact, whatever is known of the value: only the type's owner may add a method there. The write is then compiled in place, with the test of the value's type. A method that somebody else adds ends the code by its edge, as today at every other fact. What is left of the short solve is in its start: the next section.

## The loops

| | v1.13.2 | `all` | without the tuple | tested guess |
|---|---|---|---|---|
| `enumerate` over `Vector{Any}` | 0.36 ms | 7.75 (22) | **0.43 (1.2)** | 0.09 (0.25), without the tuple too |
| an open function with two methods | 0.0094 | 0.30 (32) | – | **0.079 (8.4)** |
| `map`, boxed function | 0.31 | 2.86 (9.2) | not tried | not tried |
| `map` over `Vector{Any}` | 0.40 | 7.09 (18) | not tried | not tried |

- **`enumerate` and `map` lose in tuples,** not in the calls on the values: each step makes a tuple whose type has to be looked up (`lookup_type_setvalue`, `int64hash`), and takes it apart by dispatched calls (`indexed_iterate`, `iterate`). It is 995's proposal, and it is worth more than its first proxy said: E-993 found no gain for `enumerate`, and here the loop without the tuple is at 1.2. Why that proxy did not reach it is the first thing to look at.
- **A tested guess:** where a call is left to dispatch, the types that today's methods suggest are tested, each hit calls at a concrete signature (a fact), and any other value is dispatched. Nothing rests on the guess but speed. In October guards at such sites were postponed by the user, since a guard that fails is a slowdown for good and in silence (`writeup/design/alternatives.md`, "Further options not taken"). In this form a new type is dispatched, and the types known before stay fast.

## The first solve and the start of a solve (E-1002): one function that can no longer be evaluated at compile time

A first `solve` with tolerances takes 1.2 s by facts and 0.21 s in v1.13.2; without options the solver's code in the package's image is used in both (`types.jl`: 19 ms by facts after an `init`). `init` takes 11.6 µs for 1.1, `ODEProblem` 20.5 for 12.6 (`start.jl`; the profile: element types of named tuples computed at run time).
- **What is compiled is a second solver, for an integrator that never exists** (`why.jl`): the image's code is for a callback set of two `Vector{Any}`, the new code for one of two empty tuples. The integrator built has the first type in both settings (`types.jl`).
- **By facts, collected keywords of mixed types have no known type** (`join.jl`): with `f(; kws...) = values(kws)`, `f(x = 1, y = 2)` is known and `f(x = 1, y = 2.0)` is `Any`. The element type in `Pairs{Symbol, V}` comes from `typejoin(Int, Float64)`, which is not evaluated at compile time.
- **Why:** by facts an asserted effect (`@_foldable_meta`) does not count in a function that holds a dispatched call (compiler §1.5). `typejoin` holds one kind: `c[i] = ...`, an element of unknown type written into a `Vector{Any}`. Its other calls already go through `invoke` for this reason. With the six writes through `invoke` too, a copy has every effect that v1.13.2 finds, and nothing dispatched is left in it.
- **How wide it is** (`foldable.jl`): of the 50,651 pieces of Base's code in both system images, v1.13.2's policy can evaluate 26,528 at compile time, facts 26,078. 461 are lost, and the large groups are those that call `typejoin`: `promote_result` 44, `promote_typejoin` 28, `_compute_eltype` 18, `eltype` 34, `Pairs` and `pairs` 28, `promote_type` 13 (`logs/foldable-lost.log`).

**The repair, built** (branch `fast`, 42026c5a6d: one file of Base, `after.sh`, `logs/after-*.log`; v1.13.2 from E-999's `../mixed/logs/solve.log`, another run):

| | v1.13.2 | `all` before | `all` after |
|---|---|---|---|
| first solve, in place | 237 ms | 1016 | **196** |
| first solve, scalar | 1041 | 1473 | **981** |
| first solve, nothing saved | 123 | 157 | **94** |
| `init` | 1.1 µs | 11.5 | **2.8** |
| `ODEProblem` | 12.6 µs | 20.6 | 20.4 |
| in place, 84 steps | 43 µs | 72 | 62 |
| scalar, 30,243 steps | 5.5 ms | 8.7 | 9.0 |

So the second solver was the lost folding's. The long solve is unchanged, as expected: its loss is the field write above. Keywords of mixed types keep their type. Open: `ODEProblem`.

## Who writes into another owner's type because of the value (`census-writes.sh`)

The rule for writes (`setproperty!`, `setindex!`) and the rule for reading tuples (995) each say that no package adds such a method, or that one which does ends code compiled before it. That narrows what plain code may define, so both are the user's to decide.
- Of 69,891 methods of upstream's packages 287 write; 13 write into a type that is not the definer's; **none does so because of a value of its own type**. In the library and the ports (13,197 methods) none either. Three planted methods are found (the control).
- One case is near: ImageCore writes an `AbstractRGB`, which is ColorTypes', into Base's `ReinterpretArray`.

## The two sessions, before and after (`sessions.sh`; 0b4faef7e2 against fb7cd8f45d, `all`, five runs by turns)

| | before | after | the runs |
|---|---|---|---|
| upstream's session | 26.9 s | 24.8 | 22.6 to 34.1; 24.1 to 30.1 |
| the target session | 3.8 s | 3.6 | 2.9 to 4.2; 3.0 to 4.5 |

**No gain is shown at the length of a session:** the runs differ by more than the medians. Two session jobs shared the node, so these times are no reference for E-998's. Upstream's session compiles 975 instances for 999, the target session 180 for 180.
- Neither session gives `solve` tolerances, which is where the repair counts: `solve` takes 0.45 s for 0.48, and 0.11 for 0.11.
- What is left of upstream's session is `using` (12 s, 43 instances), the first plot saved (5.7 s, 429 instances) and the second plot (2.6 s). The 975 instances take 12.4 s together, the twelve dearest 2.8: no single cause.
