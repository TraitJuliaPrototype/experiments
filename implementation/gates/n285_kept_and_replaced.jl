# Gate (stage keep, E-984, finding 796; compiler §7.6; traits §16): kept code rests on the build's Base, the methods it lays over the session's. A
# replacement laid after the code was kept, one of a method that a replacement or the session's own already had, and a session's method that is
# more specific than a replacement, laid late or of the build's own files, each end the code that they change; so does one more specific than a replacement that was asked for before. Before a session's first check and between two of its checks.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n285_kept_and_replaced.jl
include(joinpath(@__DIR__, "..", "kept", "sessions.jl"))
@testset "n285: kept, and replaced" begin
    edits = ["a replacement", "a method over a replacement", "a method over the build's", "a replacement of a replaced", "a replacement more specific than one asked for"]
    # (within a session first, where what is kept is its own; then across, where it is an image's)
    for m in ("within", "across")
        m == "across" && write_checks()
        for (e, s) in zip(edits, asyncmap(e -> both(cases, m, e)[1], edits; ntasks = 5))
            @test s == (m == "within" ? "same refused" : "same refused loaded") || (println(m, " ", e, ": ", s); false)
        end
    end
end
println("n285_kept_and_replaced: OK")
