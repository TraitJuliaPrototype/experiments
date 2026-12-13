# P1 (FT-L; the review of 2026-12-13, hole A): a pattern bounded by an image's set S covers its bottom instance (the
# bounded variable at Union{}), a type older than the image, and the pattern at that instance, and so on. Code
# compiled at each before GP1 loads must select GD.f(::S) after. Values: the bottom instances of Vector{Z} and Tag{Z}
# (values exist), and nested ones; the activation must walk those two patterns and may leave out Holder{Z} and
# Dynamic{Z} (no value at the bottom).
#   julia --project=<experiments/implementation> p1.jl image|session      prints "P1 <mode>: stale <n>"
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using Traits, GD
const VALS = Any[Union{}[], GD.Tag{Union{}}(), Vector{Union{}}[], GD.Tag{GD.Tag{Union{}}}(), GD.Tag{Vector{Union{}}}(),
                 Vector{GD.Tag{Union{}}}[]]
g(x) = GD.f(x)
for v in VALS; @assert g(v) === :any; end
mode = ARGS[1]
mode == "image" ? (@eval using GP1) : (@eval include(joinpath(@__DIR__, "pkgs", "GP1", "src", "GP1.jl")))
@eval begin
    st(i) = Int(ccall(:jl_membership_stat, Csize_t, (Cint,), i))
    println("P1 ", $mode, ": declared ", length(GP1.DECLARED), " patterns; activation: left out ", st(7),
            ", walked for a bottom instance that holds a value ", st(8))
    nstale = 0
    for v in VALS
        T = typeof(v)
        fresh = v isa GP1.S ? :s : :any   # what dispatch must select (isa: `which` can hold an old answer)
        r = g(v)
        stale = r !== fresh
        global nstale += stale
        println("  ", rpad(string(T), 36), " isa S: ", v isa GP1.S, "  g (compiled before): ", r, "  f direct: ", GD.f(v),
                stale ? "   STALE" : "")
    end
    println("P1 ", $mode, ": stale ", nstale)
end
