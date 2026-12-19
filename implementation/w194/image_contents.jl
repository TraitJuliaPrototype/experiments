# W-194 (E-619, p5): what a package image keeps of a recursion over growing types, the image question probed. In a
# depot of its own, `pkg/PkgGrow` is precompiled; then a fresh process loads it and lists `PkgGrow.tt`'s instances
# that have code before any call (the image's), calls `tt(["a", "b", "c"], ("",))`, which runs the recursion at tuples
# of length 1 to 4, and lists them again (the session's compiles added). The rule (compiler §9): an image keeps the
# instances its code names by invoke within the bound; the instance past the bound is compiled by the session at its
# first call, as Julia compiles every such call.
#     julia --startup-file=no image_contents.jl            (the precompile under the guard: 3 GB, 120 s)
include(joinpath(@__DIR__, "guard.jl"))
const J = joinpath(Sys.BINDIR, Base.julia_exename())
depot = mktempdir()
env = ("JULIA_DEPOT_PATH" => depot * ":", "JULIA_LOAD_PATH" => joinpath(@__DIR__, "pkg") * ":@stdlib")
status, peak, dt, out = guarded(addenv(`$J --startup-file=no -e 'using PkgGrow'`, env...); rss_mb = 3000, seconds = 120)
println("# image_contents: julia ", Base.GIT_VERSION_INFO.commit_short)
println("precompile: ", status, ", ", round(dt, digits = 1), " s, peak ", peak, " MB")
if status === :ok
    code = raw"""
    using PkgGrow
    function listing(what)
        for mi in Base.specializations(only(methods(PkgGrow.tt)))
            mi isa Core.MethodInstance || continue
            println(what, isdefined(mi, :cache) ? " with code    " : " without code ", mi.specTypes.parameters[3])
        end
    end
    listing("loaded:")
    PkgGrow.tt(["a", "b", "c"], ("",))
    listing("called:")
    """
    print(read(addenv(`$J --startup-file=no -e $code`, env...), String))
end
rm(depot; recursive = true, force = true)
