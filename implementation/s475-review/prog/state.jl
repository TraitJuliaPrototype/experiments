# the order's bit of the query world: after a throw, a stack overflow, an interrupt, a finalizer and a task switch while an
# order is asked. After each, a plain membership question and a dispatch at a member must answer as before.
using TraitWorld
@trait Q; @trait R; struct HT end; @implement Q HT; struct HU end; @implement Q HU; @implement R HU
struct Fi2{T<:Q,N} end
bits() = Int(ccall(:jl_membership_query_world, Csize_t, ())) , ccall(:jl_set_membership_could, Cint, (Cint,), 0)
f(::Q) = 1; f(::Any) = 2; f(::Union{R,Int}) = 3
good() = (HT <: Q, HU <: R, Base.invokelatest(f, HT()), (try Base.invokelatest(f, HU()) catch e; :A end), Base.morespecific(Tuple{Int}, Tuple{Q}), !Base.morespecific(Tuple{Q}, Tuple{R}))
const G = (true, true, 1, :A, true, true)
bad = 0; chk(n) = (g = good(); g == G || (global bad += 1); println(rpad(n, 26), g == G ? "ok" : "WRONG $g", " ", bits()); flush(stdout))
chk("start")
# a throw out of the order: a type made there whose bound fails (finding 552); then a stack overflow inside it
r = try Base.morespecific(Tuple{Q,NTuple{N,Real},Fi2{HU,N},Vararg{Int,N}} where N, Tuple{Q,Tuple{Real,Real,Real},Any,Int,Int,Int}) catch e; typeof(e) end; println("the order says ", r); chk("throw")
deep = Tuple{Union{Int,Q}}; for i in 1:4000; global deep = Tuple{deep}; end
deep2 = Tuple{Union{Float64,R}}; for i in 1:4000; global deep2 = Tuple{deep2}; end
@noinline over(k) = (Base.morespecific(Tuple{Union{Int,Q,Val{k}},Q}, Tuple{Union{R,Val{k}},R}); 1 + over(k + 1))
for i in 1:4; r = try over(0) catch e; typeof(e) end; chk("overflow $i $r"); end
@noinline over2(a) = (Base.morespecific(a, Tuple{a, Q}); 1 + over2(Tuple{a, Union{Int,Q}}))
r = try over2(Tuple{Q}) catch e; typeof(e) end; chk("overflow deep $r")
# interrupts
Base.exit_on_sigint(false); pid = getpid(); n = 0
let a = Tuple{Union{Int,Q},Vector{<:Union{Q,R}},Q}, b = Tuple{Union{Float64,Int,R},Vector{<:Union{Q,Int}},R}
    for i in 1:60
        run(pipeline(`sh -c "sleep 0.0$(rand(1:9)); kill -INT $pid"`), wait = false)
        try; t = time(); while time() - t < 0.4; Base.morespecific(a, b); Base.morespecific(b, a); end; catch e; e isa InterruptException && (global n += 1); end
    end
end; println("interrupts taken: ", n); chk("interrupts")
# finalizers that ask memberships while an order is asked (they run where a lock is given back or memory is allocated)
fin = Ref(0); wrong = Ref(0); mutable struct Z; x::Int; end
mk() = finalizer(z -> (fin[] += 1; (Base.invokelatest(<:, HT, Q) && ccall(:jl_subtype, Cint, (Any, Any), HU, R) == 1) || (wrong[] += 1)), Z(1))
for k in 1:300; for _ in 1:50; mk(); end; T = Val{k}
    Base.morespecific(Tuple{NTuple{N,Real},Vector{<:Union{Q,T}},Vararg{Int,N}} where N, Tuple{Tuple{Real,Real},Vector{<:Union{R,T}},Int,Int}); k % 20 == 0 && GC.gc(false); end
GC.gc(); println("finalizers ", fin[], " wrong ", wrong[]); chk("finalizers")
# tasks
ts = [Threads.@spawn begin; ok = true; for i in 1:2000; Base.morespecific(Tuple{Union{Int,Q},Val{i}}, Tuple{Union{R,Int},Val{i}}); i % 50 == 0 && yield(); ok &= HT <: Q && !(HT <: R); end; ok; end for _ in 1:8]
println("tasks ", all(fetch, ts)); chk("tasks")
println("state: wrong $bad")
