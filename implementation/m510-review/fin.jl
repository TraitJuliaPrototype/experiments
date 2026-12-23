# m510-review: a finalizer that runs while a type is made in a meet: does it see a bound as it is? (the form of ../m440-review/fin.jl)  And a stack overflow, an interrupt: is a bound asked after them?   fin.jl
using TraitWorld; @trait Q; struct HT; x::Int; end; struct Fi{T<:Q}; x::T; end; struct Bo{S,T<:Q}; x::Int; end
mutable struct Gb; x::Int; end
const log_ = Any[]; const ARGS_ = Any[Fi, HT, Tuple{HT}, Tuple{Q}]
@noinline ap(@nospecialize(F), @nospecialize(H)) = try (Core.apply_type(F, H); "made") catch; "raises" end
@noinline st(@nospecialize(A), @nospecialize(B)) = A <: B
fin(g) = (names = [f.func for p in backtrace() for f in Base.StackTraces.lookup(p)]; push!(log_, (ap(ARGS_[1], ARGS_[2]), st(ARGS_[3], ARGS_[4]), any(n -> occursin("intersect", string(n)) || occursin("meet_substitute", string(n)), names))); nothing)
@noinline mk(i) = (g = Gb(i); finalizer(fin, g); nothing)
fin(Gb(0)); println("alone: ", log_[1])
const P = Ptr{Cint}(ccall(:jl_get_ptls_states, Ptr{Cvoid}, ())); snap() = [unsafe_load(P, i) for i in 1:200]
a = snap(); ccall(:jl_gc_disable_finalizers_internal, Cvoid, ()); b = snap(); ccall(:jl_gc_disable_finalizers_internal, Cvoid, ()); c = snap()
const OFF = only(findall(i -> b[i] - a[i] == 1 && c[i] - b[i] == 1, 1:200)); unsafe_store!(P, a[OFF], OFF)
sig(i) = (T = TypeVar(:T); UnionAll(T, Tuple{Type{T}, Core.apply_type(Bo, Val{i}, T)})); const CALL = Tuple{Type{HT},Any}
typeintersect(sig(0), CALL); ins = 0; bad = 0
for i in 1:5
    A = sig(i); empty!(log_); ccall(:jl_gc_disable_finalizers_internal, Cvoid, ()); mk(i); mk(i); ccall(:jl_gc_collect, Cvoid, (Cint,), 1)
    unsafe_store!(P, a[OFF], OFF); I = ccall(:jl_type_intersection, Any, (Any, Any), A, CALL); r = copy(log_)
    global ins += count(x -> x[3], r); global bad += any(x -> x[1] != "raises" || x[2], r) + (ap(Fi, HT) != "raises") + (I === Union{})
end
println("finalizers run inside a meet: ", ins, "; wrong ", bad)
# a stack overflow inside meets: a recursion that meets at each level
@noinline deep(k) = (I = ccall(:jl_type_intersection, Any, (Any, Any), sig(k % 50), CALL); z = deep(k + 1); (I, z)); over = 0
for _ in 1:6; try deep(0) catch e; global over += e isa StackOverflowError; end; ap(Fi, HT) == "raises" || (println("after an overflow: Fi{HT} made"); global bad += 1); end
println("overflows ", over, "; wrong ", bad)
# tasks that meet on one thread, while others ask
ts = [@async(for i in 1:300; ccall(:jl_type_intersection, Any, (Any, Any), sig(1000k + i), CALL); yield(); ap(Fi, HT) == "raises" || (global bad += 1); end) for k in 1:4]; foreach(wait, ts)
println("tasks: wrong ", bad)
# interrupts: another thread's timer sends them while this one meets
Base.exit_on_sigint(false); n = 0; t0 = time(); done = Threads.Atomic{Bool}(false)
pr = run(pipeline(`sh -c "for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do sleep 0.15; kill -INT $(getpid()); done"`), wait = false)
while time() - t0 < 4.5
    try; for i in 1:100000; ccall(:jl_type_intersection, Any, (Any, Any), sig(rand(1:10^9)), CALL); Base.typesof(i); end; catch e; e isa InterruptException || rethrow(); global n += 1; end
    try; ap(Fi, HT) == "raises" || (global bad += 1); catch e; e isa InterruptException || rethrow(); global n += 1; end
end
println("interrupts ", n, "; wrong ", bad, bad == 0 ? "   right" : "   WRONG")
