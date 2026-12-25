# sites.jl: the run-time sites of code compiled by facts, read from its optimized code: each generic call the code leaves to dispatch, with the
# types inference knows of its arguments. `sites(f, argtypes)`; run under --compile-by-facts=all (every callee's code is then by facts).
const CC = Base.Compiler
function sites(sig::Type; io = stdout, prefix = "")
    interp = CC.NativeInterpreter(Base.get_world_counter(); facts = true)
    for (src, rt) in Base.code_typed_by_type(sig; interp, debuginfo = :none)
        println(io, prefix, sig, "  ::", rt)
        T(x) = x isa Core.SSAValue ? CC.widenconst(src.ssavaluetypes[x.id]) : x isa Core.Argument ? (x.n <= length(sig.parameters) ? sig.parameters[x.n] : Any) :
            x isa GlobalRef ? (isdefined(x.mod, x.name) ? Core.Typeof(getglobal(x.mod, x.name)) : Any) : x isa QuoteNode ? Core.Typeof(x.value) : Core.Typeof(x)
        for st in src.code
            st isa Expr && st.head === :(=) && (st = st.args[2])
            st isa Core.PiNode && continue
            (st isa Expr && st.head === :call) || continue
            F = T(st.args[1]); (F <: Core.Builtin) && F !== typeof(Core._apply_iterate) && F !== typeof(Core.kwcall) && continue
            println(io, prefix, "    dispatch ", F, "(", join(("::" * string(T(a)) for a in st.args[2:end]), ", "), ")")
        end
    end
end
sites(f, tt::Type{<:Tuple}; k...) = sites(Tuple{Core.Typeof(f), tt.parameters...}; k...)
