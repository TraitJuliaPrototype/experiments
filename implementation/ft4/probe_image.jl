# What a package's image holds after its precompile ran the package check (X-5's image size): loaded from the image
# written with `JULIA_TW_PACKAGE_CHECK=<module>`, the instances at a stand-in in every method of the session, and the
# code instances by owner. `julia --project=env-<label> probe_image.jl <package> <module>`
using TraitWorld
pkg, modname = ARGS[1], ARGS[2]
with = get(ARGS, 3, "with") == "with"      # "without": the control, the image written with no check
J = joinpath(Sys.BINDIR, "julia")
env = copy(ENV); with ? (env["JULIA_TW_PACKAGE_CHECK"] = modname) : delete!(env, "JULIA_TW_PACKAGE_CHECK")
run(setenv(`$J --startup-file=no --project=$(Base.active_project()) -e "Base.compilecache(Base.identify_package(\"$pkg\"))"`, env))
holds(T) = ccall(:jl_has_standin_type, Cint, (Any, Cint), T, 0) != 0
before = Dict{Symbol,Int}()
function census()
    c = Dict{String,Int}()
    Base.visit(Core.methodtable) do m
        m isa Method || return
        for mi in Base.specializations(m)
            k = holds(mi.specTypes) ? "instances at a stand-in" : "instances"
            c[k] = get(c, k, 0) + 1
            if isdefined(mi, :cache)
                ci = mi.cache
                while true
                    o = ci.owner
                    key = string("code instances, owner ", o === nothing ? "nothing" : o isa Symbol ? repr(o) : string(typeof(o)),
                                 holds(mi.specTypes) ? " at a stand-in" : "")
                    c[key] = get(c, key, 0) + 1
                    isdefined(ci, :next) || break
                    ci = ci.next
                end
            end
        end
    end
    return c
end
c0 = census()
@eval using $(Symbol(pkg))
c1 = census()
println(with ? "with the check: " : "without the check: ", "loaded ", pkg, " from its image (", Base.isprecompiled(Base.identify_package(pkg)), "); what the load added:")
for k in sort!(collect(union(keys(c0), keys(c1))))
    d = get(c1, k, 0) - get(c0, k, 0)
    d == 0 || println("  ", rpad(k, 60), " ", d)
end
# examples of instances at a stand-in
n = 0
Base.visit(Core.methodtable) do m
    m isa Method || return
    for mi in Base.specializations(m)
        holds(mi.specTypes) || continue
        global n += 1
        n <= 12 && println("  e.g. ", mi.specTypes, isdefined(mi, :cache) ? string(" owner ", mi.cache.owner === nothing ? "nothing" : typeof(mi.cache.owner)) : "")
    end
end
