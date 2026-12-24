# chk4: ordinary code passes the check (E-974)

**Builds.** julia 62d9fc68ef (`wt/ops-julia2`). TraitWorld: branch `chk4` (`wt/chk4-tw`), off `unified` 76fc0f6 (`wt/chk3-tw`), which is "before". The packages of the path at their merged heads: TraitTables e1ec1f4, TraitCSV 094dcb2, TraitMakie 1888698, TraitDifferentialEquations 21797a5, read only. The engine is on, unless said.

**The question.** The aim is one session from a CSV file to a binary (`writeup/plans/2026-12-24-one-session.md`). No package on that path is in a fully typed mode, so the check's guarantee does not reach it. This stage brings the check to where they can be: it repairs what ordinary code meets, by rule, and counts what is left on the path's four trait modules and whose it is.

# What decides, written before the first change

*Nothing in this section is changed after the first run on a changed library.*

- **No wrong acceptance added** on any earlier file: the corpus, the twins of `chk1` to `chk3`, the probes, the random programs, the pairs.
- **The named programs pass, run and build:**
  - 740: a right-hand side that ends in `@. du = -p * u`, given to `ODEProblem`, in a session and in a binary; boxed, kept by `compiled_for`, and stored as itself in a `Vector{Callable{A, Nothing}}`. The caller sees `nothing`. At any other declared result nothing changes: a wrong result raises, or is refused, as before.
  - 730: a checked package makes a value of another checked package's struct whose constructor is Julia's implicit one, plain and parametric. An argument that does not convert to its field's type is refused at the caller. A constructor its owner wrote is read by its owner, as before.
  - 717 and the rest: `findfirst(isequal(x), v)` at an open `T`; `h.a === nothing ? … : h.a + h.b` at an immutable struct; `any(isequal(k), v) ? a : b`; `map` with an answer of several types; `accumulate!`; dispatch on two variables. By a rule; what would need a list of functions is left out and said so. Each right program has a wrong twin beside it that stays refused.
- **No verdict depends on the load order:** `mine.jl`, `many1.jl`, `many2.jl`, `pairs1.jl`, `settle.jl` as at chk3, and the new cases with a second package in both orders.
- **ODECore's first check in a session is no slower than before,** and the 8 % that chk3 added is located by a profile.
- **The path's four modules:** no entry that passes before is lost without a reason in one line; each cause left is the port's, the check's, or a missing declaration of Base's.
- **What would show a repair wrong as a rule:** it needs a list of functions; it accepts one of the wrong twins; it drops a result that a caller reads.
