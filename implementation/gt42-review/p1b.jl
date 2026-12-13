# P1b: as P1, but nothing is called at the bottom instances before GP1 loads (image) or is declared (session):
# what a fresh session decides at Vector{Union{}} and Tag{Union{}} after the memberships.
#   julia --project=.. p1b.jl image|session
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using Traits, GD
mode = ARGS[1]
mode == "image" ? (@eval using GP1) : (@eval include(joinpath(@__DIR__, "pkgs", "GP1", "src", "GP1.jl")))
@eval for v in Any[Union{}[], GD.Tag{Union{}}()]
    println("P1b ", $mode, ": ", rpad(string(typeof(v)), 20), " isa S: ", v isa GP1.S, "  f: ", GD.f(v),
            "  which: ", which(GD.f, Tuple{typeof(v)}).sig)
end
