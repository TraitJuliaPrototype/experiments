# FT-L: TraitIndexing._read's instances at Dynamic{SeriesProvider{Float64,Float64}} and Dynamic{ValueProvider{...}}: valid
# after the ODE port's load? Each edge of the valid instance against dispatch in the latest world.
haskey(ENV, "FTL_CUT") && ccall(:jl_set_membership_activation_cut, Cint, (Cint,), parse(Int, ENV["FTL_CUT"]))
using TraitDifferentialEquations
TI = only(m for (k, m) in Base.loaded_modules if k.name == "TraitIndexing")
w = Base.get_world_counter()
println("cut ", get(ENV, "FTL_CUT", "-"))
for m in methods(TI._read), mi in Base.specializations(m)
    mi isa Core.MethodInstance || continue
    s = string(mi.specTypes); occursin("Provider{Float64, Float64}", s) || continue
    ci = isdefined(mi, :cache) ? mi.cache : nothing
    while ci !== nothing
        if ci.owner === nothing
            valid = ci.min_world <= w <= ci.max_world
            println("  ", s, ": owner nothing, worlds ", ci.min_world, ":", ci.max_world == typemax(UInt) ? "∞" : ci.max_world, valid ? " VALID" : " ended")
            if valid
                e = ci.edges; i = 1
                while i <= length(e)
                    x = e[i]
                    if x isa Int   # a count of matches, then the call's signature and the methods
                        n = x; sig = e[i+1]; ms = e[i+2:i+1+n]
                        now = Base._methods_by_ftype(sig, -1, w)
                        nowm = now === nothing ? Any[] : [mm.method for mm in now]
                        same = Set(ms) == Set(map(y -> y isa Core.MethodInstance ? y.def : y isa Core.CodeInstance ? y.def.def : y, nowm))
                        println("    edge (", n, ") ", sig, same ? " same" : "  DIFFERS: now " * string(nowm))
                        i += 2 + n
                    elseif x isa Core.CodeInstance || x isa Core.MethodInstance
                        mi2 = x isa Core.CodeInstance ? x.def : x
                        cur = Base._methods_by_ftype(mi2.specTypes, -1, w)
                        m2 = mi2.def
                        ok = cur !== nothing && length(cur) >= 1 && cur[1].method === m2
                        println("    edge ", mi2.specTypes, " -> ", m2 isa Method ? m2.name : m2, ok ? " same" : "  DIFFERS: now " * string(cur === nothing ? "-" : [c.method for c in cur]))
                        i += 1
                    else
                        println("    edge item ", typeof(x), " ", x); i += 1
                    end
                end
            end
        end
        ci = isdefined(ci, :next) ? ci.next : nothing
    end
end
