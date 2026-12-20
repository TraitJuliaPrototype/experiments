# ne-review: the review of the new engine's probes (E-658, E-659)

The review: `writeup/reviews/2026-12-20-new-engine.md` (design repository, branch `ne-review`). It reviews TraitWorld
`ne3` a141563 (on `ne2` 97924bc, `fta2` e1473b3, `unified` 47e4f2b), julia `ne3` f5889f50ce and the stages' write-up.
The stage's trees are read only: julia `wt/ne3-julia`, TraitWorld `wt/ne3-tw`. Depots: `wt/ne-review-depot` (first,
written), then `wt/ne3-depot` and the workspace's depot (read).

## How to run

```
tools-local/onnode.sh -c 4 -t 0:30:00 -m 16G -- bash wt/ne-review-exp/implementation/ne-review/run.sh <label> [ids...]   # probes.jl
tools-local/onnode.sh -c 4 -t 0:40:00 -m 16G -- bash wt/ne-review-exp/implementation/ne-review/rows.sh <label>           # rows/ through ../ne2/corpus.jl
tools-local/onnode.sh -c 4 -t 0:20:00 -m 16G -- bash wt/ne-review-exp/implementation/ne-review/worlds.sh <label>         # worlds.jl (E-659)
```

- `probes.jl`: each probe a module checked three ways: (a) `check_bounds(M)` on the module defined plain
  (`@trait_module`, its exports the entries); (b) the module's end with `bounds_engine!(true)` and
  `@enforce_fully_typed`; (c) a call at a type under the bound. W1 checks one module twice with an unrelated method
  between; E1 defines a method after the module's end with the switch on (L1's shape), and with the present engine;
  O1 is Z1's shape with a passing module between.
- `rows/`: the probes in the corpus's format (`../must-refuse/`), for the corpus; `rows.sh` runs them through the bounds
  engine and through the present engine (a control).
- `worlds.jl`: after the library's load, the compile time of a first `typeinf_ext` of a `NativeInterpreter` from the
  latest world (as `Bounds._julia_rt` calls it) and through `Base.invoke_in_typeinf_world` (as the library's member
  check, `src/checkinstance.jl`, and Julia's reflection call it).

## Results, 2026-12-20

Node csp14c01, 4 cores, QoS standby, load 6 to 10 of 128 (each log's header); one run (probes, rows), three (worlds).

### E-658: soundness

`logs/probes-r1.log`, `logs/rows-r1.log` (`grep '^R' logs/rows-r1.log`).

| probe / row | the shape | bounds engine | present check | run time at a type under the bound |
|---|---|---|---|---|
| S1 / RS1 | `T === Int` (two constant type objects) | accepts | refuses | `s1(1)`: `convert(Int, ::String)` raises |
| S2 / RS2 | `typeof(x) === Int` | accepts | refuses | raises |
| S3 / RS3 | `v isa Vector{Int}` at `v::Vector{T}` | accepts | refuses | raises |
| S4 / RS4 | `(x, 1) isa Tuple{Int,Int}` | accepts | refuses | raises |
| S5 / RS5 | `x isa B` at `x::A` | accepts | **accepts** | raises |
| S6 / RS6 | `x::Integer` (typeassert), the rest dead | accepts | refuses | raises (`s6(1)`; `s6("a")` TypeError) |
| S7 / RS7 | `W7{T}` with `W7{X<:Real}` (apply_type), the rest dead | accepts | refuses | raises |
| S9 / RS9 | `fieldtype(T, 1)`, the rest dead | accepts | refuses | raises |
| S8 | `Core.sizeof(T) === 0` | refuses | | |
| S10 | `isdefined(T, :instance)` | refuses | | |
| N1 / RN1 | the own function's arm at `Real` calls `hn(::Integer)` | accepts | refuses | `n1(1.5)`: no method `hn(::Float64)` |
| N2 / RN2 | the own function's arm at `Real` reads `getfield(x, :num)` | accepts | refuses | `n2(1.5)`: FieldError (the corpus's program check does not see it) |
| N3 | control: `hn(x)` at `T <: Real` | refuses | | |
| G1 | the own function at `Any` (`Vector{Any}`'s element) | `check_bounds` accepts; the module's end refuses by rule 6 (the signature) | | raises |
| M1 / RM1 | `first` at a four-member union: `Any` above `max_methods`; the own call at `Any` | accepts | refuses | raises |
| M1c | control: a two-member union | refuses ("no method takes the call") | | |
| A1 | `hasmethod(sin, (T,))` (types as a tuple value) | accepts, typed `Bool` (both branches read) | | returns |
| W1 | the same module checked again in a later world | refused, then **accepted** (and after `reset!`) | | raises |
| E1 | L1's edit after the module's end, switch on | **accepted** (the method stays) | refuses (PackageCheckError) | raises |
| O1 / RO1 | Z1 with a passing module checked between | accepts | refuses | `NotFullyTypedError` at the call |

The rows: bounds engine `rows: 1 of 12 pass` (every row defines; RN2 counted as passing by its program's check),
present engine `rows: 11 of 12 pass` (RS5 fails).

### E-659: Julia's inference from the latest world against the compiler's world

`logs/worlds-r1.log` (`grep '^worlds' logs/worlds-r1.log`), the first native inference's compile time, three runs each:

| arm | compiling |
|---|---|
| julia `ne3`, no library, latest world | 0.019 to 0.020 s |
| julia `ne3`, TraitWorld `ne3`, latest world (as `_julia_rt`) | **0.874 to 0.884 s** |
| julia `ne3`, TraitWorld `ne3`, the compiler's world (`invoke_in_typeinf_world`) | 0.019 s |
| julia `next`, TraitWorld `unified` (no engine), latest world | 0.019 to 0.020 s |

The library's load ends native inference's code through the engine's interpreter type's methods (open issue 322); called
from the compiler's world, as the library's own member check calls it, nothing is compiled again. The library's load
itself: 0.24 to 0.30 s on both builds.
