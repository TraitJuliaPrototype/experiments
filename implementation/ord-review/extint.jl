# extint.jl: an external interpreter as JET's and Cthulhu's are (its own cache and owner, `typeinf_edge`, `const_prop_call`, `is_same_frame`'s callers and `finish!` overloaded, one more that
# optimizes and one that does not), over programs of both policies; and the compiler's own modes: a plain run-time inference, the definition check's interpreter, a closed check.
const CC = Base.Compiler
struct Tok; id::Int; end
mutable struct Ext <: CC.AbstractInterpreter; world::UInt; cache::Vector{CC.InferenceResult}; opt::Bool; tok::Tok; edges::Int; consts::Int; frames::Vector{Any}; end
Ext(; opt = true, id = 1) = Ext(Base.get_world_counter(), CC.InferenceResult[], opt, Tok(id), 0, 0, Any[])
CC.InferenceParams(::Ext) = CC.InferenceParams(); CC.OptimizationParams(::Ext) = CC.OptimizationParams()
CC.get_inference_world(i::Ext) = i.world; CC.get_inference_cache(i::Ext) = i.cache; CC.cache_owner(i::Ext) = i.tok; CC.may_optimize(i::Ext) = i.opt
CC.typeinf_edge(i::Ext, m::Method, @nospecialize(at), sp::Core.SimpleVector, sv::CC.AbsIntState, a::Bool, b::Bool) = (i.edges += 1; @invoke CC.typeinf_edge(i::CC.AbstractInterpreter, m::Method, at::Any, sp::Core.SimpleVector, sv::CC.AbsIntState, a::Bool, b::Bool))
CC.const_prop_call(i::Ext, mi::Core.MethodInstance, r::CC.MethodCallResult, a::CC.ArgInfo, sv::CC.AbsIntState, c::Union{Nothing,CC.ConstCallResult}) = (i.consts += 1; @invoke CC.const_prop_call(i::CC.AbstractInterpreter, mi::Core.MethodInstance, r::CC.MethodCallResult, a::CC.ArgInfo, sv::CC.AbsIntState, c::Union{Nothing,CC.ConstCallResult}))
CC.finishinfer!(sv::CC.InferenceState, i::Ext, cy::Int, oc::IdDict{Core.MethodInstance,Core.CodeInstance}, cr::IdDict{Core.MethodInstance,CC.InferenceResult}) = (push!(i.frames, sv.linfo); @invoke CC.finishinfer!(sv::CC.InferenceState, i::CC.AbstractInterpreter, cy::Int, oc::IdDict{Core.MethodInstance,Core.CodeInstance}, cr::IdDict{Core.MethodInstance,CC.InferenceResult}))
module Q; @noinline call(f, x, n) = f(x, n); inl(f, x, n) = f(x, n); @eval bnd(f, x, n) = ($(isdefined(Core, :implements) ? Expr(:meta, :facts_boundary) : nothing); f(x, n)); end
module T; isdefined(Core, :implements) && Core.eval(T, :(Base.Experimental.@compiler_options facts = true)); import ..Q
a(x, n) = n <= 0 ? x : Q.call(b, x, n - 1); b(x, n) = n <= 0 ? 1.5 : Q.bnd(a, x + 1, n - 1); tot(v) = sum(x -> x isa Int ? 2x : tot(x), v; init = 0); c(x) = a(x, 3) isa Int ? Q.inl(a, 7, 2) : tot([1, 2]); K(n) = n == 0 ? (1, 2) : K(n - 1); useK() = K(5)[1]
box = Ref{Any}(1); dyn(n) = n <= 0 ? 0 : box[] + Q.call(dyn2, 1, n); dyn2(x, n) = dyn(n - 1); end
pa(x) = T.a(x, 4); pc() = T.c(1); pk() = T.useK(); pd(n) = T.dyn(n)
for (nm, f, S) in (("pa", pa, (Int,)), ("T.a", T.a, (Int, Int)), ("T.b", T.b, (Float64, Int)), ("pc", pc, ()), ("tot", T.tot, (Vector{Int},)), ("tot any", T.tot, (Vector{Any},)), ("pk", pk, ()), ("pd", pd, (Int,)))
    r = Any[]
    for opt in (true, false); i = Ext(; opt, id = opt ? 1 : 2); t = try only(Base.return_types(f, S; interp = i)) catch e; first(sprint(showerror, e), 200) end; push!(r, t, "$(i.edges) edges, $(i.consts) consts, $(length(i.frames)) frames"); end
    nat = only(Base.return_types(f, S)); pl = isdefined(Core, :implements) ? CC.typeinf_type(CC.NativeInterpreter(; plainrt = true), Base.method_instance(f, S; world = Base.get_world_counter()) isa Nothing ? CC.specialize_method(first(Base._methods_by_ftype(Tuple{typeof(f), S...}, 1, Base.get_world_counter()))) : Base.method_instance(f, S)) : "-"
    println(rpad(nm, 8), " external ", r[1], " (", r[2], "); no optimizer ", r[3], " (", r[4], "); native ", nat, "; return_type's ", pl, "; effects ", Base.infer_effects(f, S))
end
println("runs: ", (pa(1), T.b(1.0, 3), pc(), T.tot(Any[1, Any[2]]), pk(), pd(3)), "  return_type inside facts code: ", (Core.eval(T, :(rt(x) = Core.Compiler.return_type(Main.pa, Tuple{typeof(x)}))); Base.invokelatest(T.rt, 1)))
i = Ext(id = 3); ci = CC.typeinf_ext_toplevel(i, Base.method_instance(pa, (Int,)), CC.SOURCE_MODE_ABI); println("a code instance of the external owner: ", ci isa Core.CodeInstance ? (ci.owner, ci.rettype) : ci)
