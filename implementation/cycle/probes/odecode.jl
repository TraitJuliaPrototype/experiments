# odecode.jl (item 5): the calls that the code by facts of the start of a solve leaves to dispatch or to a builtin that computes a type at run time, function by function, with what inference knows of the arguments.
using OrdinaryDiffEqTsit5; const CC = Base.Compiler; const S = OrdinaryDiffEqTsit5.OrdinaryDiffEqCore.SciMLBase; const OC = OrdinaryDiffEqTsit5.OrdinaryDiffEqCore
ode!(d, u, p, t) = nothing
const byfacts = isdefined(CC, :ci_policy_facts) && ccall(:jl_compile_by_facts_all, Cint, ()) != 0
const I = byfacts ? CC.NativeInterpreter(Base.get_world_counter(); facts = true) : CC.NativeInterpreter(Base.get_world_counter())
T(src, x) = x isa Core.SSAValue ? CC.widenconst(src.ssavaluetypes[x.id]) : x isa Core.Argument ? (x.n <= length(src.slottypes) ? CC.widenconst(src.slottypes[x.n]) : Any) : x isa GlobalRef ? (isdefined(x.mod, x.name) ? Core.Typeof(getglobal(x.mod, x.name)) : Any) : x isa QuoteNode ? Core.Typeof(x.value) : Core.Typeof(x)
sh(x, n = 90) = first(replace(string(x), r"\s+" => " "), n)
function show_calls(tt, seen = Set{Any}(), d = 0)
    tt in seen && return; push!(seen, tt)
    r = Base.code_typed_by_type(tt; interp = I, debuginfo = :source); isempty(r) && return println(" "^d, "no code ", sh(tt)); src, rt = r[1]
    rows = String[]; inv = Any[]
    for (i, st) in enumerate(src.code); st isa Expr && st.head === :(=) && (st = st.args[2]); st isa Expr || continue
        if st.head === :invoke; mi = st.args[1]; mi isa Core.CodeInstance && (mi = CC.get_ci_mi(mi)); push!(inv, mi.specTypes); continue; end
        st.head === :call || continue; f = T(src, st.args[1]); g = st.args[1]
        n = f <: Core.Builtin || f <: Core.IntrinsicFunction ? (f in (typeof(Core.apply_type), typeof(Core._apply_iterate), typeof(Core.kwcall)) ? "BUILTIN " : nothing) : "DISPATCH "
        n === nothing || push!(rows, string(n, sh(f, 60), "(", join((sh(T(src, x), 45) for x in st.args[2:end]), ", "), ")  -> ", sh(CC.widenconst(src.ssavaluetypes[i]), 40))) end
    if !isempty(rows) || d == 0; println(" "^d, "== ", sh(tt, 200), " -> ", sh(rt, 80)); for s in rows; println(" "^d, "     ", s); end; end
    d < 6 && foreach(t -> Base.moduleroot(parentmodule(Base.unwrap_unionall(Base.unwrap_unionall(t).parameters[1]))) === Core ? nothing : show_calls(t, seen, d + 1), inv)
end
for tt in (Tuple{Type{ODEProblem}, typeof(ode!), Vector{Float64}, Tuple{Float64,Float64}}, Tuple{Type{ODEFunction{true, S.AutoSpecialize}}, typeof(ode!)}, Tuple{typeof(S.isinplace), typeof(ode!), Int}, Tuple{typeof(S.numargs), typeof(ode!)}, Tuple{typeof(hasfield), Type{typeof(ode!)}, Symbol})
    println("######## ", sh(tt)); show_calls(tt); end
