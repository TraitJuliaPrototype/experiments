# shim: is a thin, declared shim around Base's undeclared code enough of a surface? (E-962)

The question (the user, 2026-12-23): "The surface problem becomes tolerable if it is possible to build thin fully typed shims around base code. Is that established?"
julia 09a15b530a, TraitWorld 0624bcd, one session each, the main session's probe. `run.sh <program> <label>` through `tools-local/onnode.sh`; `run-off.sh` with the engine off.

Twelve shims (`step`, `step` converted, `collect`, a pair's first, a tuple's second, `reverse`, `unique`, `setindex!`, `sum`, a broadcast, a map with a handed function, `split` to strings) in three forms:
**P**, a plain module with `@declare` on its own function and an assertion in the body; **F**, a fully typed module with an assertion; **F0**, a fully typed module without one (`logs/r1.log`).

| | P: declared, plain | F, F0: fully typed |
|---|---|---|
| a fully typed caller at open types passes | **10 of 12** | 8 of 12 (not `step`, `collect`: at an abstract type a refused shim is not used) |
| the shim's own check passes | not asked | **1 of 12** (`split`, whose types are concrete) |
| built at members, calls left to dispatch or without a method | 0 in every row asked | 0 |

- **Not passing with P:** the map (a function handed on: stage chk1), and `split`: at concrete types a declared function of an unchecked module is an obligation, not a settled call (641).
- **A module restricted to the surface** (`surface = TraitBase`) may use such shims, and passes the same (`logs/r1b.log`).
- **Speed:** `sum(a .+ b)` at 10^6 `Float64` through two shims 0.532 ms, plain 0.524 ms.
- **A member Base has no method for** (a range without `step`): the caller's verdict says pass, the closed check at the member says "no method".
- **A shim that breaks its declaration** (`map(x -> 1, v)` declared `Vector{T}`): with an assertion in the body, a `TypeError`; without, the wrong type comes out and nothing says so, engine on or off (640; `logs/on.log`, `off.log`).
- **Not checked:** shims in a package's image, what a later load ends, a shim whose body changes with Julia's version.

Findings, as text: **640** a plain module's method that breaks its own declaration is not reported where it is defined, and its caller at concrete types gets the undeclared type. **641** a declared function of an unchecked module is taken at open types and is "not yet"
at concrete ones. **642** a shim's own check cannot pass at open types: `Base.f(x)::Vector{T}` is refused twice, for the undeclared call and for "an assertion at a type that holds a stand-in".
