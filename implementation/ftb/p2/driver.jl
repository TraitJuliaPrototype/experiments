# driver.jl: a build's driver for `one.sh`: the packages of P2_PKGS loaded, then the tree's juliac-buildscript.jl as it is. With P2_DUMP the
# instances of the output are listed (dump.jl); such a run is not a timed one.
const P2_T0 = time()
Sys.__init__(); Base.init_depot_path(); Base.init_load_path(); Base.init_active_project()
for p in split(get(ENV, "P2_PKGS", "")); @eval using $(Symbol(p)); end
Core.println(Core.stderr, "phase: packages loaded ", time() - P2_T0)
haskey(ENV, "P2_DUMP") && include("dump.jl")
let d = joinpath(Sys.BINDIR, "..", "..")
    bs = joinpath(d, "test", "trimming", "juliac-buildscript.jl")
    include(isfile(bs) ? bs : joinpath(d, "contrib", "juliac", "juliac-buildscript.jl"))
end
Core.println(Core.stderr, "phase: script done ", time() - P2_T0)
