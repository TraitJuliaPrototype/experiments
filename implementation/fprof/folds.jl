# folds.jl: which of Base's functions with an asserted effect lose it by facts, because a run-time site is left in them or in what they call (typeinfer.jl,
# "no asserted effect applies to a frame that holds a run-time site").  Every method of Base and Core whose `purity` asserts something, inferred at its own signature.
const CC = Base.Compiler; const I = CC.NativeInterpreter(Base.get_world_counter(); facts = true)
isconcretecall(t) = t isa DataType && (t <: Core.Builtin || t <: Core.IntrinsicFunction)
function sites(m)
    r = try; Base.code_typed_by_type(m.sig; interp = I, debuginfo = :none, optimize = true); catch e; return ["not inferred: " * first(string(typeof(e)), 60)]; end
    out = String[]
    for (src, _) in r
        src isa Core.CodeInfo || continue
        T(x) = x isa Core.SSAValue ? CC.widenconst(src.ssavaluetypes[x.id]) : x isa Core.Argument ? (x.n <= length(src.slottypes) ? CC.widenconst(src.slottypes[x.n]) : Any) : x isa GlobalRef ? (isdefined(x.mod, x.name) ? Core.Typeof(getglobal(x.mod, x.name)) : Any) : x isa QuoteNode ? Core.Typeof(x.value) : Core.Typeof(x)
        for st in src.code
            st isa Expr && st.head === :(=) && (st = st.args[2]); st isa Expr && st.head === :call || continue; f = T(st.args[1]); isconcretecall(f) && f !== typeof(Core._apply_iterate) && continue
            push!(out, first(string(f, "(", join((first(string(T(x)), 50) for x in st.args[2:end]), ", "), ")"), 200))
        end
    end; out
end
n = 0; lost = Tuple{Method,Any}[]
Base.visit(Core.methodtable) do m
    m isa Method || return true; (parentmodule(m) === Base || parentmodule(m) === Core || Base.moduleroot(parentmodule(m)) === Base) || return true
    o = Base.decode_effects_override(m.purity); (o.consistent && o.effect_free) || return true; global n += 1
    e = try; Base.infer_effects_by_type(m.sig; interp = I); catch; try; CC.typeinf_type(I, m, m.sig, Core.svec()); nothing; catch; nothing; end; end
    e === nothing && (e = try; f = Base.unwrap_unionall(m.sig).parameters; ty = f[1]; isdefined(ty, :instance) ? Base.infer_effects(ty.instance, Tuple{f[2:end]...}; interp = I) : nothing; catch; nothing; end)
    e === nothing ? push!(lost, (m, "?")) : CC.is_consistent(e) || push!(lost, (m, "lost")); true
end
println("methods of Base that assert consistent and effect free: ", n, "; lost by facts: ", count(x -> x[2] == "lost", lost), "; not judged: ", count(x -> x[2] == "?", lost))
for (m, w) in sort!(lost; by = x -> string(x[1].name)); w == "lost" || continue; println(m.module, ".", m.name, " ", basename(string(m.file)), ":", m.line, "  ", first(string(m.sig), 110)); for s in unique(sites(m)); println("      ", s); end; end
