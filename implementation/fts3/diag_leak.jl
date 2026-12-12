# E-581 (FT-S3): which phase of the package check leaves code at stand-ins in Julia's global cache (owner `nothing`), in
# the checked package's own methods' caches, which the image then keeps and compiles. In a session, after each phase.
#     julia --project=<env-odecore-heads> diag_leak.jl
using TraitWorld, ODECore
const TW = TraitWorld; const CC = TW.CC
hasstandin(@nospecialize(t)) = try CC.has_standin(t) catch; false end
function count_left(M)
    n = 0; nmi = 0; pol = Dict{String,Int}(); ex = String[]
    for name in names(M; all = true)
        isdefined(M, name) || continue
        f = getglobal(M, name)
        (f isa Function || f isa Type) || continue
        for m in methods(f)
            m.module === M || continue
            for mi in Base.specializations(m)
                mi isa Core.MethodInstance || continue
                nmi += 1
                hasstandin(mi.specTypes) || continue
                isdefined(mi, :cache) || continue
                ci = mi.cache
                while ci isa Core.CodeInstance
                    if ci.owner === nothing
                        n += 1
                        k = string("facts ", CC.ci_policy_facts(ci), ", ", isdefined(ci, :inferred) && ci.inferred !== nothing ? "inferred" : "no source",
                                   ci.invoke != C_NULL ? ", compiled" : "")
                        pol[k] = get(pol, k, 0) + 1
                        length(ex) < 3 && push!(ex, first(string(mi.specTypes), 160))
                    end
                    ci = isdefined(ci, :next) ? ci.next : nothing
                end
            end
        end
    end
    return n, nmi, pol, ex
end
show_left(what) = (r = count_left(ODECore); println(rpad(what, 50), " stand-in code instances (owner nothing) ", r[1], "; own instances ", r[2], "; ", r[3]); foreach(e -> println("    ", e), r[4]))
show_left("after the load")
es = TW.package_entries(ODECore; own = true)
TW._check_methods(es; root = ODECore, walk = false)
show_left("after the closed check, no walk")
TW._check_methods(es; root = ODECore, walk = true)
show_left("after the closed check with the walk")
TW.check_fully_typed(ODECore; own = true)
show_left("after check_fully_typed")
