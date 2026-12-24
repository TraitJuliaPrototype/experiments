# Gate (stage keep, E-984, finding 796; compiler §7.6, §9): what a session's checks leave for every program is loaded by the next session's
# first check, and a verdict that rests on it is the verdict of a check from nothing.
# Two sessions with an edit between them, each verdict against the same session's with nothing kept: no edit (the image is loaded, and the
# check makes little), a method of the package's, a more specific one, a method of Base's, a membership, a member's method; and an edit of
# the package's source, whose image is another.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n283_kept_across_sessions.jl
include(joinpath(@__DIR__, "..", "kept", "sessions.jl"))
@testset "n283: kept across sessions" begin
    first_ = write_checks()
    @test startswith(first_, "true ") && !startswith(first_, "true 0 ")
    edits = ["nothing", "a method", "a more specific method", "a method of Base", "a membership", "a member's method"]
    said = asyncmap(e -> session(cases, "across", e), edits; ntasks = 3)
    for (e, s) in zip(edits, said)
        @test s == "same $(e == "nothing" ? "accepted" : "refused") loaded\n" || (println(e, ": ", s); false)
    end
    src = read(keeps_source, String)
    write(keeps_source, replace(src, "weigh(x::Float64) = 2x " => "weigh(x::Float64) = untyped(2x) "))
    s = session(cases, "across", "nothing")
    @test startswith(s, "same refused") || (println(s); false)
end
println("n283_kept_across_sessions: OK")
