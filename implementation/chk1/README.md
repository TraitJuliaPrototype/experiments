# chk1: the bounds check's false refusals, repaired at its rules (E-958 to E-961)

- **Why:** `../arch2/README.md`, "The causes of the false refusals"; the user's decision of 2026-12-23 that the check at the bound stays.
- **Builds:** julia 09a15b530a (`wt/s475r-julia2`), read only; TraitWorld `chk1` off fb7d288 (`wt/chk1-tw`), "before" is fb7d288 (`wt/chk1-base`). The engine on, unless said.

# The rule for a function handed on, written before anything was built

*Nothing between this line and "What was built" is changed after the first run.*

**A function handed on is read at the types it is called at, by the one who knows them.** Three cases, one idea:
1. **The callee's declaration knows them** (an argument typed `Callable{A, S}`, the module's own callee or another package's): the function is read where it enters the box, as a call at `A`, and its result must lie in `S`. The callee's
   own check has read that it calls the box within `A` only; so it may keep it, and call it whenever. The call itself is typed by its declaration, as before.
2. **Julia's compiled code knows them** (`any(f, v)` at concrete types): the edges of that code name each instance of the function it calls. Each is read, whether it is an entry or not. Code left to dispatch names none: not yet, as before.
3. **Neither** (`sum(f, v)` at `Vector{T}`): Julia's method is read itself, at the stand-in, under every rule of the engine, as the module's own code is; it reaches the function's calls. Where that reading finds a fault, it does not count, and the call is as before.
   A place that keeps code without naming it in its type (a `Ref{Any}`, a global, a task) is a fault of such a reading.

**Case 3 is no rule about functions:** it types any call of Julia's at an open value in the variable's terms (`iterate(::Dict{K, V})`, a pair taken apart, `convert(W{K}, x)`, `v[i]`). So it should repair causes 1, 2 and 3 of arch2 too, and need fewer rows of the surface.

**The alternatives, and why not:**
- *The declaration alone* (`sum(f::Callable{Tuple{T}, F}, v)::F` on Base's `sum`): nobody has checked that Base calls `f` at `T` only, or does not ask `promote_op` of it. A pass would rest on the row's author.
- *Every handed function an entry:* a closure cannot be one, and `asfloat` at an open value is not read by being one.
- *Type Julia's code by native inference at the stand-in:* it folds tests at the stand-in's identity (the review of ne4).

**The references allow it:** rule 7 speaks of "code followed into Base", rule 14 keeps the call a residual. No change to Julia.

**What would show it wrong:** a must-refuse twin accepted (the function raises at a member, returns another type, is called at a type nobody named, mutates or is kept, is generated, gets a method later); a precompile of `ODECore` that grows
by more than the reading is worth; or readings of Base so often unclean that `sum(asfloat, A)`, `any`, `findfirst`, `sort!` stay refused, so that the rule is right and useless.

# What was built
