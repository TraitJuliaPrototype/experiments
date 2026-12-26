# odeinit.jl (item 5): the dispatched calls in the code by facts of `init`'s body, by source line, as it was compiled for a solve in place.
using OrdinaryDiffEqTsit5; const OC = OrdinaryDiffEqTsit5.OrdinaryDiffEqCore; const CC = Base.Compiler
ode!(d, u, p, t) = (d[1] = -0.5 * u[1]; d[2] = 0.5 * u[1] - 0.1 * u[2]; nothing); init(ODEProblem(ode!, [1.0, 0.0], (0.0, 50.0)), Tsit5(); reltol = 1e-8, abstol = 1e-8, save_everystep = false)
const byfacts = isdefined(CC, :ci_policy_facts) && ccall(:jl_compile_by_facts_all, Cint, ()) != 0; const I = byfacts ? CC.NativeInterpreter(Base.get_world_counter(); facts = true) : CC.NativeInterpreter(Base.get_world_counter())
T(src, x) = x isa Core.SSAValue ? src.ssavaluetypes[x.id] : x isa Core.Argument ? (x.n <= length(src.slottypes) ? src.slottypes[x.n] : Any) : x isa GlobalRef ? (isdefined(x.mod, x.name) ? Core.Typeof(getglobal(x.mod, x.name)) : Any) : x isa QuoteNode ? Core.Typeof(x.value) : Core.Typeof(x)
W(x) = CC.widenconst(x); sh(x, n = 70) = first(replace(string(x), r"\s+" => " "), n)
body = only(getglobal(OC, n) for n in names(OC; all = true) if startswith(string(n), "#_ode_init#"))
n1043 = 0
for m in methods(body), mi in Base.specializations(m); src, rt = Base.code_typed_by_type(mi.specTypes; interp = I, debuginfo = :source)[1]; println("== ", sh(rt, 200)); 
    for (i, st) in enumerate(src.code); st isa Expr && st.head === :(=) && (st = st.args[2]); st isa Expr && st.head === :call || continue; f = W(T(src, st.args[1]))
        b = f <: Core.Builtin || f <: Core.IntrinsicFunction; b && !(f in (typeof(Core.apply_type), typeof(Core._apply_iterate))) && continue
        loc = Base.IRShow.buildLineInfoNode(src.debuginfo, m, i); w = join([string(basename(string(l.file)), ":", l.line) for l in loc], " < ")
        if endswith(w, "solve.jl:1043") && (global n1043 += 1) == 1; println("   the call at 1043: what is called: ", sh(T(src, st.args[1]), 900)); for (k, x) in enumerate(st.args[2:end]); t = W(T(src, x)); isconcretetype(t) || println("      argument ", k, ": ", sh(t, 150)); end; end
        println(w, "   ", b ? "BUILTIN " : "DISPATCH ", sh(f, 50), "(", join((sh(W(T(src, x)), 60) for x in st.args[2:end]), ", "), ") -> ", sh(W(src.ssavaluetypes[i]), 60)); end; end
