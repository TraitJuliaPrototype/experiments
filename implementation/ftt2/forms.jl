# FT-S3 (item 3; FT-T1, E-583): what of Base, Core and the standard libraries a port's core uses outside the fully typed surface
# `TraitBase` (traits §13): each use by kind, each syntax form and name by count. It ranks the surface's next tier.
#     julia --project=<env> forms.jl <package> <module>
pkg, modname = ARGS
using TraitWorld
@eval using $(Symbol(pkg))
M = Symbol(pkg) == Symbol(modname) ? getglobal(Main, Symbol(pkg)) : getglobal(getglobal(Main, Symbol(pkg)), Symbol(modname))
println("surface forms of ", M, ": julia ", Base.GIT_VERSION_INFO.commit_short, ", TraitWorld ",
        readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`), "; TraitBase holds ", length(names(TraitBase)), " names")
uses = surface_uses(M, TraitBase)
bykind = Dict{Symbol,Int}()
for u in uses; bykind[u.kind] = get(bykind, u.kind, 0) + 1; end
println("uses outside the surface: ", length(uses), " (", join(["$k $n" for (k, n) in sort(collect(bykind); by = x -> -x[2])], ", "), ") in ",
        length(unique(u.method for u in uses)), " methods")
println("by syntax form:")
sf = Dict{String,Int}()
for u in uses; u.kind === :syntax && (sf[u.form] = get(sf, u.form, 0) + 1); end
for (k, n) in sort(collect(sf); by = x -> -x[2]); println("  ", rpad(k, 60), n); end
println("by name, the first 60:")
for (k, n) in first(surface_forms(M, TraitBase), 60); println("  ", rpad(k, 90), n); end
