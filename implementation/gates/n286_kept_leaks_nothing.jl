# Gate (stage keep, E-984, finding 796; compiler §7.6): kept code is read by checks alone, and holds nothing of a program. In a session that
# loaded the image of an earlier one's checks, after two programs' checks, and once those are dropped: no code of the session's names a check's
# code or kept code, no kept code names other code, none of it is of a function that read the members; the image held no check's own code.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n286_kept_leaks_nothing.jl
include(joinpath(@__DIR__, "..", "kept", "sessions.jl"))
@testset "n286: kept code leaks nowhere" begin
    write_checks()
    said = join(filter(contains(r"^(loaded|checked|dropped): "), split(session(cases, "leaks", ""), '\n'; keepempty = false)), '\n') * "\n"
    clean(when, check) = "$when: kept true, a check's $check, mixed Any[], kept that read the members 0\n"
    @test said == clean("loaded", false) * clean("checked", true) * clean("dropped", false) || (println(said); false)
end
println("n286_kept_leaks_nothing: OK")
