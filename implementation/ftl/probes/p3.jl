# P3 (FT-L; the review of 2026-12-13, hole B): 40 patterns bounded by GP3's S, members of S, and Int in S. Code compiled before GP3 at B_k{Int}.
#   julia --project=.. p3.jl image|session      (GP3_ORDER=member-first|patterns-first for the session)
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using Traits, GD
const VALS = Any[getfield(GD, Symbol(:B, k)){Int}() for k in 1:40]
g(x) = GD.f(x)
for v in VALS; @assert g(v) === :any; end
mode = ARGS[1]
mode == "image" ? (@eval using GP3) : (@eval include(joinpath(@__DIR__, "pkgs", "GP3", "src", "GP3.jl")))
@eval begin
    fresh = [which(GD.f, Tuple{typeof(v)}).sig === Tuple{typeof(GD.f), GP3.S} for v in VALS]
    stale = [k for (k, v) in enumerate(VALS) if fresh[k] && g(v) !== :s]
    println("P3 ", $mode, " (", GP3.ORDER, "): derived max ", Int(ccall(:jl_membership_stat, Csize_t, (Cint,), 10)), "; B_k{Int} isa S: ", count(v -> v isa GP3.S, VALS), " of 40; which at S: ",
            count(fresh), "; stale ", length(stale), " ", stale, "; activation skips = ",
            Int(ccall(:jl_membership_stat, Csize_t, (Cint,), 7)))
end
