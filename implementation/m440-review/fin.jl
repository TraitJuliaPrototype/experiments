# m440-review (E-867): a finalizer that runs while the fields of a type are made: does it see a bound as it is?   fin.jl
# The finalizer is left pending on this thread (the thread's counter of inhibitions is set back with no run), so it runs at
# the next place where the runtime runs pending ones: a lock given back, a handler left.
using TraitWorld; @trait Q; struct HT; x::Int; end; struct Fi{T<:Q}; x::T; end
struct Mx{S,T}; s::S; a::Union{Nothing,Fi{T}}; b::Vector{Fi{Vector{T}}}; end
mutable struct Gb; x::Int; end
const keep = Any[]; const log_ = Any[]; const ARGS_ = Any[Fi, HT, Tuple{HT}, Tuple{Q}]
@noinline ap(@nospecialize(F), @nospecialize(H)) = try (Core.apply_type(F, H); "made") catch; "raises" end
@noinline st(@nospecialize(A), @nospecialize(B)) = A <: B
fin(g) = (names = [f.func for p in backtrace() for f in Base.StackTraces.lookup(p)]; push!(log_, (ap(ARGS_[1], ARGS_[2]), st(ARGS_[3], ARGS_[4]), any(n -> occursin("fieldtypes", string(n)) || n === :inst_ftypes, names))); nothing)
@noinline mk(i) = (g = Gb(i); finalizer(fin, g); push!(log_, g); empty!(log_); nothing)
fin(Gb(0)); println("alone: Fi{HT} ", log_[1][1], ", Tuple{HT} <: Tuple{Q} ", log_[1][2]); fieldtype(Core.apply_type(Mx, TypeVar(:S), Val{0}), 2)
# the counter's place in the thread's state
const P = Ptr{Cint}(ccall(:jl_get_ptls_states, Ptr{Cvoid}, ())); snap() = [unsafe_load(P, i) for i in 1:200]
a = snap(); ccall(:jl_gc_disable_finalizers_internal, Cvoid, ()); b = snap(); ccall(:jl_gc_disable_finalizers_internal, Cvoid, ()); c = snap()
const OFF = only(findall(i -> b[i] - a[i] == 1 && c[i] - b[i] == 1, 1:200)); unsafe_store!(P, a[OFF], OFF)
function trial(i)
    V = Core.apply_type(Mx, TypeVar(:S), Val{i})
    ccall(:jl_gc_disable_finalizers_internal, Cvoid, ()); mk(i); mk(i); ccall(:jl_gc_collect, Cvoid, (Cint,), 1)
    unsafe_store!(P, a[OFF], OFF); push!(keep, Core.fieldtype(V, 2)); nothing
end
bad = 0
for i in 1:5
    empty!(log_); trial(i); r = copy(log_); global bad += any(x -> x[1] != "raises" || x[2], r)
    println("while the fields of Mx{S,Val{$i}} are made: ", join(["Fi{HT} $(x[1]), Tuple{HT} <: Tuple{Q} $(x[2]), inside `inst_ftypes` $(x[3])" for x in r], "; "))
end
println(bad == 0 ? "   right" : "   WRONG")
