# hooks (W-199, E-1026): AD and symbolic tools on trait code, for information only

**The question** (`writeup/plans/2027-01-01-one-live-program.md` §6): what happens when tools that read or rewrite code meet trait code, and a generated function meets a declaration? No gate. Nothing repaired; no source changed.

## Short answer

- **No wrong number on trait code.** Every gradient and expression that came out was right.
- **Mooncake fails at a box** (an operation at a box, a `Callable` box). **Enzyme fails at a `Callable` box.** Both with an error.
- **ForwardDiff and Symbolics work**, where the contract is declared in the number type `T`. A `Float64` contract refuses their numbers, as `::Float64` would.
- **A declared signature does not hold a generated function's body.**
- **A wrong number without an error was found on plain v1.13.2:** Enzyme, through a computed function pointer.

## Builds and versions

- v1.13.2 (`julia-vanilla`), the baseline, and `next`: julia f8d7124bbc (`wt/tjoin-julia`), TraitWorld eee5c84 (`wt/tjoin-tw`).
- The `result` arm (julia f493fafdd4, TraitWorld 2d0ddaa) was dropped, since its builder is changing that build. Its runs of steps 2 to 4 were already done, on those heads, before 21:53 on 2027-01-01 (`logs/*-r-*`). They agree with `next` in every verdict. The reductions (`min*.jl`) were not kept for it.
- ForwardDiff 1.5.1, Enzyme 0.13.247, Mooncake 0.5.84 (reverse only), Symbolics 7.56.14 (`env/Manifest.toml`).
- Compute nodes, QoS standby. Depots and environment in `/p/tmp/$USER/tw/hooks/`. Scripts: `common.sh` and the files named below.

## 1. Do they load?

All four precompile and load on v1.13.2, `next` and `result` (`load.sh`, `logs/load-*.summary`). None was left out.

## 2. Gradients of the simulation

A fixed-step RK4 of a saturating decay, three starting values, gradient in three rates (`plain.jl`, `trait.jl`, `grad.jl`). "right": within 1e-5 of central differences of the plain twin, and the value equal to the plain twin's. Logs: `logs/grad.summary`, `logs/grad-<build>-<tool>-<form>.log`, `logs/grad-fwd64.summary`.

Plain code, on v1.13.2 and `next`: every tool right on all three forms (one member type; two in a `Vector{Any}`; a closure). One log line each.

Trait code on `next`:

| Form, contract in `T` | ForwardDiff | Enzyme reverse | Enzyme forward | Mooncake |
|---|---|---|---|---|
| member at its own type | right | right | right | right |
| `compiled_for(member)` | right | right | right | right |
| two member types in `Vector{Model{T}}` | right | right | right | right |
| boxed member | right | right | right | **error** (M) |
| `Vector{Dynamic{Model{T}}}`, two types | right | right | right | **error** (M) |
| closure in a written `Dynamic{Callable}` | right | **error** (E) | **error** (E) | **error** (M) |
| `compiled_for(closure)` | right | right | right | right |

| Form, contract at `Float64` | ForwardDiff | Enzyme reverse, forward | Mooncake |
|---|---|---|---|
| member at its own type; in `Vector{Model64}` | refused (F) | right | right |
| boxed member; `Vector{Dynamic{Model64}}` | refused (F) | right | **error** (M) |
| closure passed to a `Callable` argument | refused (F) | right | right |

- (M) `MooncakeRuleCompilationError … no method matching __extract_foreigncall_name(::Core.SSAValue)`.
- (E) `EnzymeNoDerivativeError: No augmented forward pass found for jl_split_table_ptr` (forward mode: "No forward mode derivative found").
- (F) `MethodError: no method matching Float64(::ForwardDiff.Dual…)`; for the closure, `TypeError: in Callable, … infers as ForwardDiff.Dual…, expected Float64`. Expected: the annotation.

**On their own** (`min.jl <enzyme|mooncake> <callable|box>`, `logs/min-n-*.log`), with the call behind a `@noinline` function: Enzyme is right at the box of a member and errors at the `Callable` box; Mooncake errors at both.

**The cause, as far as it was read** (`split.jl`, `logs/split-n.log`): a call at a box can be a split table, a `foreigncall` of `jl_split_table_ptr` and then a `foreigncall` through the pointer it gives, an `SSAValue`. Mooncake has no rule for a computed callee. Enzyme has no derivative for the runtime function. Not every box call has the table: at `Dynamic{Model{Float64}}` it was branches. That v1.13.2 has no such error at a plain dynamic call is checked (the `Vector{Any}` row).

**A design question, not answered here:** one line of a rule or a declared derivative for the split table in each tool, or a way to turn the table off for a tool. [One live program](../../../writeup/plans/2027-01-01-one-live-program.md) §5 says hooks need not keep the guarantees.

### Found beside it, on plain v1.13.2: a wrong number

`min-plain.jl`, `logs/min-v-enzyme-pointer.log`: `ccall` of `cos` through a pointer read from a global `Ref`, `f(k) = cos(3k)`. Value -0.505, Enzyme reverse gradient **0.0**, no error; the gradient is -3 sin(2.1) = -2.59. Mooncake errors there (`logs/min-v-mooncake-pointer.log`). The split tables also call through computed pointers. In the runs where Enzyme failed on one, it failed loudly, on the miss function. Why the `Float64`-contract box forms came out right, though the code of `rate64` alone at a box has a table, was not read. That no trait code can reach the silent case is **not** shown.

## 3. Symbolics

`symb.jl`, `logs/symb-<build>.log`. Each expression evaluated at numbers, against the plain right-hand side.

| Trait code, contract in `T` | v1.13.2 (plain) | `next` |
|---|---|---|
| one call: plain; member at its type, boxed, `compiled_for` | right | right |
| three steps of the simulation: plain; known, boxed, `Callable` box | right | right |
| a function made by `build_function`, passed as a `Callable`, boxed and `compiled_for` | | right |
| `Float64` contract, given a `Num` | | refused: `MethodError: no method matching rate64(::Sat64, ::Num)` |

## 4. A tool loaded after the library

`inval.jl <tool> <time|log> [trait]`, `rest.sh`, `rest2.sh`. A small program runs, then the tool is loaded.

**Compiled instances ended by the load** (`logs/inval-*-log.log`, one run each):

| Tool | v1.13.2 | `next`, plain program | `next`, trait program | of those: of TraitWorld |
|---|---|---|---|---|
| ForwardDiff | 14 | 41 | 21 | 0 |
| Enzyme | 925 | 698 | 709 | 14 |
| Mooncake | 840 | 909 | 1107 | 11 |
| Symbolics | 1433 | 1779 | 2138 | 48 |

- None of the program's own methods ended. Its calls, run again after the load, took 0.1 to 0.2 ms (`logs/rest.summary`).
- The TraitWorld methods are the checker's (`TraitWorld.Bounds`). By the log's filter, for the last three tools 94 to 183 instances are of TraitWorld or name it or a box in their types; most are the compiler compiled for the checker.

**A new trait declared, joined and called after the load** (three runs each, `logs/after-n-<tool>-<i>.log`):

| Loaded | none | ForwardDiff | Enzyme | Mooncake | Symbolics |
|---|---|---|---|---|---|
| seconds | 0.10 to 0.12 | 0.12 to 0.15 | 0.17 to 0.20 | 0.18 to 0.19 | 0.31 to 0.37 |
| load of the tool itself, s | | 0.13 to 0.21 | 1.90 to 1.95 | 0.50 to 0.56 | 2.3 to 2.7 |

## 5. A generated function with a declared signature

`gen.jl`, `gen2.jl`, `gen3.jl`; logs of the same names. Nothing was built for it. This is what is said today.

| Case | What happens |
|---|---|
| `@declare gsum(t::Tuple)::Float64`, then `@generated gsum` | accepted |
| called from a trait method, in a plain trait module, at a member and at the box | right |
| fully typed, at a concrete tuple or behind an operation declared `NTuple{3, Float64}` | right; the report says fully typed |
| fully typed, behind an operation declared `Tuple` | refused at the first run: `NotFullyTypedError`, "`items(b)` is a `Tuple`, not a concrete type". The same with and without `@declare` |
| the generator returns a `String` for some element types, under `::Float64` | **nothing** where the generator is made or at a concrete call; the `String` is returned, in fully typed code too |
| the generator returns an `Int` under `::String` at every type | a warning at the definition ("returns Int64, outside String"); the `Int` is returned; no `TypeError` |
| the generator is wrong for one member only, a fully typed caller uses the `String` | no word at any definition; `MethodError: no method matching ncodeunits(::Int64)` at the caller's run |
| generated body reads a field only one member has | the caller at the trait is refused: `TraitUseError … gx(b) only throws` |
| `@generated gann(t::Tuple)::Float64` | **the annotation is dropped**, on v1.13.2 too (`logs/gen-vanilla-annotation.log`) |

A method that is not generated, with a wrong result under a declaration, also only warns in a plain module (`gen3.jl`, `pn`). So the generated case differs where the generator depends on the type: nothing looks at a body when it is made. That is [§4](../../../writeup/plans/2027-01-01-one-live-program.md)'s proposal, not built.

## Not done

- Mooncake's forward mode. Enzyme with `set_runtime_activity` (no run asked for it).
- The demonstration's own program: the small simulation is in its manner; `TraitDifferentialEquations` was not taken.
- A closed build with a generated function.
- Which method of each tool's load ends the checker's code.
