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

**The rule it asks for:** *reading and writing a property belongs to the type of the object.* `setproperty!` at a known object and a known name is a fact, whatever is known of the value: only the type's owner may add a method there. The write is then compiled in place, with the test of the value's type. A method that somebody else adds ends the code by its edge, as today at every other fact. What is left of the short solve is in the start of a solve (15 and 34 µs, E-999), not looked at.

## The loops

| | v1.13.2 | `all` | without the tuple | tested guess |
|---|---|---|---|---|
| `enumerate` over `Vector{Any}` | 0.36 ms | 7.75 (22) | **0.43 (1.2)** | 0.09 (0.25), without the tuple too |
| an open function with two methods | 0.0094 | 0.30 (32) | – | **0.079 (8.4)** |
| `map`, boxed function | 0.31 | 2.86 (9.2) | not tried | not tried |
| `map` over `Vector{Any}` | 0.40 | 7.09 (18) | not tried | not tried |

- **`enumerate` and `map` lose in tuples,** not in the calls on the values: each step makes a tuple whose type has to be looked up (`lookup_type_setvalue`, `int64hash`), and takes it apart by dispatched calls (`indexed_iterate`, `iterate`). It is 995's proposal, and it is worth more than its first proxy said: E-993 found no gain for `enumerate`, and here the loop without the tuple is at 1.2. Why that proxy did not reach it is the first thing to look at.
- **A tested guess:** where a call is left to dispatch, the types that today's methods suggest are tested, each hit calls at a concrete signature (a fact), and any other value is dispatched. Nothing rests on the guess but speed. In October guards at such sites were postponed by the user, since a guard that fails is a slowdown for good and in silence (`writeup/design/alternatives.md`, "Further options not taken"). In this form a new type is dispatched, and the types known before stay fast.
