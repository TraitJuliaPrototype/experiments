# Gate (compiler §7.6, §9, C-194; open issue 302): a package image is written where the package's code reaches a
# recursion over growing types. The build's queue, which every native output runs, follows an instance an invoke
# names only where it is no more complex than the instance of its method that reached it; past that the call is left to
# the session's compiler, as Julia without the trait design leaves every such call. `../w194/pkg/PkgGrow` precompiles
# a recursion that grows a tuple's length (JuliaLang/julia#57873), two methods that call each other with a longer
# tuple, and a union that grows by a component. Its image is written in a depot of its own under 3 GB and 120 s
# (`../w194/guard.jl`), and the loaded package runs each recursion as Julia does.
#     julia n120_named_recursion_image.jl
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const W = let p = joinpath(@__DIR__, "..", "w194"); isdir(p) ? p : @__DIR__ end
include(joinpath(W, "guard.jl"))
depot = mktempdir()
code = """
t = time(); using PkgGrow; println("loaded after ", round(time() - t, digits = 1), " s")
println("tt: ", length(PkgGrow.tt(["a", "b", "c"], ("",))), ", mutual: ", PkgGrow.mutual_f([1, 2, 3], (0,)),
        ", grow: ", PkgGrow.grow(Int, Val(1), 3))
"""
cmd = addenv(`$J --startup-file=no -e $code`, "JULIA_DEPOT_PATH" => depot * ":",
             "JULIA_LOAD_PATH" => joinpath(W, "pkg") * ":@stdlib")
status, peak, dt, out = guarded(cmd; rss_mb = 3000, seconds = 120)
images = let d = joinpath(depot, "compiled")
    isdir(d) ? [f for (r, _, fs) in walkdir(d) for f in fs if basename(r) == "PkgGrow" && endswith(f, ".so")] : String[]
end
println("PkgGrow: ", status, ", ", round(dt, digits = 1), " s, peak ", peak, " MB, images ", images)
for l in split(out, '\n')
    occursin(r"^(loaded|tt:)", l) && println("    ", l)
end
fails = String[]
status === :ok || push!(fails, "the package's load and image: $status after $(round(dt, digits = 1)) s, peak $peak MB")
isempty(images) && push!(fails, "no image written")
occursin("tt: 0, mutual: 4, grow: 3", out) || push!(fails, "the package's functions do not return Julia's values")
rm(depot; recursive = true, force = true)
isempty(fails) || error("n120_named_recursion_image: " * join(fails, "; "))
println("n120_named_recursion_image: OK")
