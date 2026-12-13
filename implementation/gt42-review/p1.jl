# P1: the bottom instance of a pattern left out at activation. Code compiled before GP1 at Vector{Union{}},
# Tag{Union{}}, Type{Union{}}; GP1 then puts each under S (Union{} <: S), where GD.f has a method.
#   julia --project=.. p1.jl image|session
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using Traits, GD
const VALS = Any[Union{}[], GD.Tag{Union{}}(), Union{}]
g(x) = GD.f(x)
for v in VALS; @assert g(v) === :any; end
mode = ARGS[1]
mode == "image" ? (@eval using GP1) : (@eval include(joinpath(@__DIR__, "pkgs", "GP1", "src", "GP1.jl")))
@eval begin
    println("P1 ", $mode, ": declared ", length(GP1.DECLARED), " patterns; activation skips = ",
            Int(ccall(:jl_membership_stat, Csize_t, (Cint,), 7)))
    nstale = 0
    for v in VALS
        T = v === Union{} ? Type{Union{}} : typeof(v)
        m = which(GD.f, Tuple{T})
        fresh = v isa GP1.S ? :s : :any   # what dispatch must select: isa (which can hold the old answer, P1b)
        r = g(v)
        stale = r !== fresh
        global nstale += stale
        println("  ", rpad(string(T), 28), " isa S: ", v isa GP1.S, "  which: ", m.sig === Tuple{typeof(GD.f), GP1.S} ? :s : :any, "  g (compiled before): ", r,
                "  f direct: ", GD.f(v), stale ? "   STALE" : "")
    end
    println("P1 ", $mode, ": stale ", nstale)
end
