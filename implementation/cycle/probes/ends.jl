# ends.jl <package…>: which kept code of the process ends when the package loads, by module, by its cause, and by the edge that ended it.
#   LIST=<file>: the ended instances, one a line.
const Cm = Base.Compiler
function instances()
    out = Core.CodeInstance[]
    Base.visit(Core.methodtable) do m
        m isa Method || return
        for mi in Base.specializations(m)
            mi isa Core.MethodInstance && isdefined(mi, :cache) || continue
            ci = mi.cache
            while true
                ci.owner === nothing && ci.max_world == typemax(UInt) && push!(out, ci)
                isdefined(ci, :next) || break
                ci = ci.next
            end
        end
    end
    return out
end
root(ci) = (m = Cm.get_ci_mi(ci).def; m isa Method ? (occursin("Compiler", string(m.module)) ? :Compiler : nameof(Base.moduleroot(m.module))) : :other)
short(x, n = 200) = first(replace(string(x), r"\s+" => " "), n)
facts(ci) = (getfield(ci, :flags, :monotonic)::UInt8 & 0x20) != 0
deep(ci) = (getfield(ci, :flags, :monotonic)::UInt8 & 0x10) != 0
function main()
    have = instances()
    log = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
    for p in ARGS; t = @elapsed Core.eval(Main, :(import $(Symbol(p)))); println("LOADED\t", p, "\t", round(t; digits = 2), " s"); end
    ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
    ended = [ci for ci in have if ci.max_world != typemax(UInt)]
    println("ENDED\t", length(ended), " of ", length(have))
    d = Dict{Any,Int}(); for ci in ended; k = (root(ci), facts(ci) ? :facts : :plain, deep(ci) ? :deep : :wide); d[k] = get(d, k, 0) + 1; end
    for (k, v) in sort!(collect(d); by = last, rev = true); println("   of\t", v, "\t", join(k, " ")); end
    if haskey(ENV, "LIST"); open(ENV["LIST"], "w") do io; for s in sort!([string(root(ci), "\t", facts(ci) ? "F" : "p", "\t", short(Cm.get_ci_mi(ci).specTypes, 400)) for ci in ended]); println(io, s); end; end; end
    # the log: (instance, depth)*, then the kind and the cause
    n = 0; i = 1; first1 = nothing
    causes = Dict{String,Int}()
    while i <= length(log)
        x = log[i]
        if (x isa Core.CodeInstance || x isa Core.MethodInstance) && i < length(log) && log[i+1] isa Int32
            n += 1; first1 === nothing && (first1 = x)
            i += 2
        elseif x isa String
            c = string(x, " <- ", i > 1 ? short(log[i-1], 160) : "", first1 === nothing ? "" : string("  FIRST ", short(first1 isa Core.CodeInstance ? Cm.get_ci_mi(first1) : first1, 200)))
            causes[c] = get(causes, c, 0) + n; n = 0; first1 = nothing; i += 1
        else; i += 1; end
    end
    for (c, v) in first(sort!(collect(causes); by = last, rev = true), parse(Int, get(ENV, "CAUSES", "14"))); v > 0 && println("   cause\t", v, "\t", c); end
end
main()
