# Gate for compiler §10.4, what inference notes (the review of 2026-12-11, item 2 (a)): a use is noted in every frame,
# the IR interpreter's included. `g90(h, y)` reads a field typed by the family `W90` and calls `twice90`, a method at
# the set, not inlined: its own inference sees the call at `W90` only, which notes no member. At a constant `h`,
# semi-concrete evaluation infers `g90`'s code again and resolves the call at the member `W90{Float64}`, whose check
# fails. The use is noted against the caller's code (`k90`'s), the failure ends that code, and the call is left to
# dispatch, which raises the check's error. Without the note, `k90` folds the IR interpreter's constant and never runs
# the member's check. `W90{Int}`, whose check passes, keeps its constant. The gate installs its own hook.
using Traits
struct CheckFailed90 <: Exception; T; end
const CHECKED90 = Any[]
function hook90(@nospecialize(T), @nospecialize(X))
    push!(CHECKED90, T)
    T === W90{Float64} && throw(CheckFailed90(T))
    return nothing
end
ccall(:jl_set_member_hook, Cvoid, (Any,), hook90)
@trait Sized90
struct W90{P}; x::P; end
sz90(w::W90) = w.x === nothing ? 1 : 3
@noinline twice90(x::Sized90) = 2 * sz90(x)          # a method at the set, left a call in its callers' code
@implement Sized90 W90{P} where {P}
struct H90; w::W90; end                              # a field typed by the family: not concrete
g90(h::H90, y::Int) = twice90(h.w)                    # `y` keeps the call from concrete evaluation
const HF = H90(W90(1.0))
const HI = H90(W90(1))
k90(y) = g90(HF, y)
ki90(y) = g90(HI, y)
@assert Base.infer_return_type(g90, (H90, Int)) === Int "g90's own inference: $(Base.infer_return_type(g90, (H90, Int)))"
ri = ki90(1)
@assert ri == 6 "a member whose check passes: $ri"
r = try k90(1) catch e; e end
@assert r isa CheckFailed90 "a member whose check fails, met only by the IR interpreter at a constant, raises: $(repr(r))"
@assert W90{Float64} in CHECKED90 "the member's check ran"
println("n90_member_irinterp: OK")
