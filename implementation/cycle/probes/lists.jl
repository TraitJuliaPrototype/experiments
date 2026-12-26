# lists.jl (finding 996): the code that says it rests on facts only and holds a lookup at a signature that is no fact, by what the lookup's list names.   ARGS: packages loaded first
for p in ARGS; Core.eval(Main, Meta.parse("using $p")); end
const C = Base.Compiler; n = Dict{String,Int}(); ex = Dict{String,Vector{String}}(); tot = 0; meth = 0
Base.visit(Core.methodtable) do m; m isa Method || return
    for mi in Base.specializations(m); mi isa Core.MethodInstance && isdefined(mi, :cache) || continue; ci = mi.cache
        while true
            if ci.owner === nothing && ci.flags & 0x10 != 0; global tot += 1; es = ci.edges; i = 1
                while i < length(es); k = es[i]; k isa Int || (i += 1; continue); sig = es[i+1]
                    any(j -> es[j] isa Method, i+2:i+1+abs(k)) && (global meth += 1)
                    if !(C.is_fact_sig(sig) || C.is_absence_sig(sig))
                        key = string(ci.flags & 0x20 != 0 ? "facts" : "plain", " names ", join(sort!(unique!([es[j] isa Method ? "a method" : es[j] isa Core.CodeInstance ? "code" : "an instance" for j in i+2:i+1+abs(k)])), " and "), k > 0 ? "" : ", not covering", abs(k) == 1 ? "" : ", $k")
                        n[key] = get(n, key, 0) + 1; push!(get!(ex, key, String[]), first(string(mi.specTypes), 120) * "   at   " * first(string(sig), 120)); end
                    i += 2 + abs(k); end; end
            isdefined(ci, :next) || break; ci = ci.next; end; end; end
println("SUM code that says it rests on facts: ", tot, ", lists in it that name a method ", meth, ", lists at no fact ", sum(values(n); init = 0)); for (k, v) in n; println("  ", v, "  ", k); for s in first(ex[k], 6); println("        ", s); end; end
