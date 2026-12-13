# Probe P8 (rule 8a, the Opus review of FT-A1 §8): a pattern a walk derives that is bounded by a set new with the image
# and whose bottom instance holds no value can still have instances at older types that hold values: older code at
# H8{M8}, Compiled{M8} (what compiled_for makes) or Dynamic{M8} selects k(::Any) before the image and k(::X8) after.
#   julia --project=<experiments/implementation> p8.jl image|session     (JULIA_MEMBERSHIP_MOVE1: 11, 7, 0)
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using Traits, Q8D
const VALS = Any[Q8D.H8{Q8D.M8}(Q8D.M8()), Core.Compiled{Q8D.M8}(Q8D.M8()), Core.Dynamic{Q8D.M8}(Q8D.M8()), Q8D.M8()]
g(x) = Q8D.k(x)
for v in VALS; @assert g(v) === :any; end
mode = ARGS[1]
mode == "image" ? (@eval using Q8P) : (@eval include(joinpath(@__DIR__, "pkgs", "Q8P", "src", "Q8P.jl")))
@eval begin
    nstale = 0
    for v in VALS
        fresh = v isa Q8D.X8 ? :x8 : :any
        r = g(v)
        stale = r !== fresh
        global nstale += stale
        println("  ", rpad(string(typeof(v)), 32), " isa X8: ", v isa Q8D.X8, "  g (compiled before): ", r, "  k direct: ",
                Q8D.k(v), stale ? "   STALE" : "")
    end
    println("P8 ", $mode, " move1=", get(ENV, "JULIA_MEMBERSHIP_MOVE1", "default"), ": stale ", nstale)
end
