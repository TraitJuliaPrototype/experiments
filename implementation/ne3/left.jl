# ne3: what a package check leaves on the package's own methods (traits §14.1, "the check leaves nothing in the world"):
# the package loaded from its image, then the bounds check, then `drop_code!` (what the check does at a module's end while
# an image is written); after each, the package's method instances, those at a stand-in, and their code instances by the
# owner's type. What is left after the drop is written into the package's image by a precompile.
#     julia --project=<env> left.jl <package> <module>
pkg, modname = ARGS
using TraitWorld
@eval using $(Symbol(pkg))
M = getfield(getfield(Main, Symbol(pkg)), Symbol(modname))
const B = TraitWorld.Bounds
const CC = Base.Compiler
function census(M)
    n_mi = 0; n_standin = 0; owners = Dict{String,Int}()
    Base.visit(Core.methodtable) do m
        m isa Method || return
        B.within(m.module, M) || return
        for mi in Base.specializations(m)
            mi isa Core.MethodInstance || continue
            n_mi += 1
            CC.has_standin(mi.specTypes) && (n_standin += 1)
            ci = isdefined(mi, :cache) ? mi.cache : nothing
            while ci isa Core.CodeInstance
                k = string(typeof(ci.owner)); owners[k] = get(owners, k, 0) + 1
                ci = isdefined(ci, :next) ? ci.next : nothing
            end
        end
    end
    return "method instances $n_mi, at a stand-in $n_standin; code instances by owner $(sort(collect(owners)))"
end
println("left.jl ", modname, ": julia ", Base.GIT_VERSION_INFO.commit_short, "; TraitWorld ", readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`))
println("loaded:      ", census(M))
r = B.check_bounds(M)
println("after check: ", census(M))
n = B.drop_code!()
println("after drop:  ", census(M), " (dropped ", n, ")")
