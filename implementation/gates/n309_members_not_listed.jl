# Gate (stage mem, E-989, findings 948, 955; compiler §7.6): where a closed build cannot list a set's members it says so, in one line that names the set and
# the place: a value made by C code of a type that nothing in the program names (`made1`), a set that still grows after the last round (`rounds17`). It never guesses. And a
# member that a build missed is named as the build's fault: by the binary, past a split's branches (`Core._split_rest`), and never as a `MethodError` of the program's.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n309_members_not_listed.jl
using Test
const mem = joinpath(@__DIR__, "..", "mem")
said = withenv("MEM" => "built", "MAXLOG" => "20000") do
    read(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(joinpath(mem, "trim.jl")) $([joinpath(mem, "probes", p * ".jl") for p in ("made1", "rounds17")])`, String)
end
parts = Dict(first(split(x, ':')) => x for x in split(said, r"^== "m) if !startswith(x, "="))
struct Dog; end; struct Pet{T}; x::T; end
loud(x) = 1
@testset "n309: members that cannot be listed" begin
    for (p, line) in ("made1" => "saturated: Main.Animal: a value made by the C function `jl_load_`, whose type the program does not name, can reach it",
                      "rounds17" => "saturated: Main.Animal: it still has new members after the last of 16 rounds")
        text = get(parts, p, "")
        @test contains(text, "$p: build refused") && contains(text, line) && contains(text, "Error #1: unresolved call") || (println(text); false)
    end
    @test Core._split_rest(Tuple{typeof(loud),Dog}, loud, Dog()) === nothing
    e = try; Core._split_rest(Tuple{typeof(loud),Dog}, loud, Pet(1)); catch err; err; end
    @test e isa ErrorException && contains(e.msg, "missed a member: a value of type") && contains(e.msg, "Pet{Int64}") && contains(e.msg, "loud") && contains(e.msg, "a fault of the build")
end
println("n309_members_not_listed: OK")
