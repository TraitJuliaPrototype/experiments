# Gate for compiler §10.4, what a failure ends (the review of 2026-12-11, item 2 (b)): an ending applied to code that is
# not filled yet is kept and applied when the code is filled. The order is forced with the runtime's own entry points:
# a CodeInstance is made as inference makes one (`jl_new_codeinst_uninit`: the placeholder's worlds) and stands for code
# another task is still inferring; inference notes a member's use with it (`jl_member_note_use`); the queue is drained
# (`jl_member_queue_drain`) and the check fails; only then is the code filled (`jl_fill_codeinst`). Its worlds must be
# empty. The same for code filled before the ending and updated after it (`jl_update_codeinst`), whose world store
# would open the ended code again. A third code instance, noted with a member whose check passes, keeps its worlds.
using Traits
struct CheckFailed91 <: Exception; T; end
function hook91(@nospecialize(T), @nospecialize(X))
    T === W91{Float64} && throw(CheckFailed91(T))
    return nothing
end
ccall(:jl_set_member_hook, Cvoid, (Any,), hook91)
@trait Sized91
struct W91{P}; x::P; end
twice91(x::Sized91) = 2
@implement Sized91 W91{P} where {P}
u91(x) = x
u92(x) = x
u93(x) = x
mi_of(f, T) = Base.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T}, -1, Base.get_world_counter())))
newci(mi) = ccall(:jl_new_codeinst_uninit, Any, (Any, Any), mi, nothing)::Core.CodeInstance
fillci!(ci, w) = ccall(:jl_fill_codeinst, Cvoid, (Any, Any, Any, Any, Int32, UInt, UInt, UInt32, Any, Any, Any),
                     ci, Int, Union{}, nothing, Int32(0), w, w, UInt32(0), nothing, nothing, Core.svec())
update!(ci, w) = ccall(:jl_update_codeinst, Cvoid, (Any, Any, Int32, UInt, UInt, UInt32, Any, Float64, Float64, Float64, Any, Any),
                       ci, nothing, Int32(0), w, w, UInt32(0), nothing, 0.0, 0.0, 0.0, nothing, Core.svec())
ended(ci) = ci.max_world < ci.min_world
w = Base.get_world_counter()
a = newci(mi_of(u91, Int))               # not filled: the placeholder's worlds
b = newci(mi_of(u92, Int)); fillci!(b, w)  # filled, not yet updated
c = newci(mi_of(u93, Int))               # noted with a member whose check passes
# (the last argument, the compiler's measure of a recursion: none here)
# the three notes in one compiled call, nothing else run between: a task about to run code answers the notes that wait
# (`member_wait_queue`), so the next statement's calls may answer them, before the drain below
note3(s1, s2, m, a, b, c) = (ccall(:jl_member_note_use, Cint, (Any, Any, Any, Any), s1, m, a, nothing),
                             ccall(:jl_member_note_use, Cint, (Any, Any, Any, Any), s1, m, b, nothing),
                             ccall(:jl_member_note_use, Cint, (Any, Any, Any, Any), s2, m, c, nothing))
const s1, s2, m91 = Tuple{typeof(twice91), W91{Float64}}, Tuple{typeof(twice91), W91{Int}}, which(twice91, (W91{Float64},))
@assert which(twice91, (W91{Int},)) === m91
const noted = note3(s1, s2, m91, a, b, c)
@assert noted === (Cint(3), Cint(3), Cint(3)) "each is noted for the queue: $noted"
ccall(:jl_member_queue_drain, Cint, ())   # (an outermost inference since the notes may have drained them already)
@assert ccall(:jl_member_note_use, Cint, (Any, Any, Any, Any), Tuple{typeof(twice91), W91{Float64}}, which(twice91, (W91{Float64},)), nothing, nothing) == 1 "the check failed"
@assert ended(b) "code filled before the failure is ended: $(b.min_world):$(b.max_world)"
fillci!(a, w)
@assert ended(a) "code filled after the failure is ended: $(a.min_world):$(a.max_world)"
update!(b, w)
@assert ended(b) "the update keeps ended code ended: $(b.min_world):$(b.max_world)"
fillci!(c, w)
@assert !ended(c) "code resting on a member that passed keeps its worlds: $(c.min_world):$(c.max_world)"
println("n91_member_unfilled: OK")
