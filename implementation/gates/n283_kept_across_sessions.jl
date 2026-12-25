# Gate (stage keep, E-984, finding 796; compiler §7.6, §9): what a session's checks leave for every program is loaded by the next session's
# first check, and a verdict that rests on it is the verdict of a check from nothing.
# Two sessions with an edit between them, each verdict against that of a third, which keeps nothing: no edit (the image is loaded, and the
# check makes little), a method of the package's, a more specific one, a method of Base's, a membership, a member's method; and an edit of
# the package's source, whose image is another. And the lock of a killed writer.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n283_kept_across_sessions.jl
include(joinpath(@__DIR__, "..", "kept", "sessions.jl"))
function locks(pid, host, age)
    f = joinpath(mktempdir(), "writer.pid"); write(f, string(pid, " ", host)); run(`touch -d @$(round(Int, time() - age)) $f`)
    return Base.SessionStore.trylock(() -> true, f)
end
@testset "n283: kept across sessions" begin
    first_ = write_checks()
    @test startswith(first_, "true ") && !startswith(first_, "true 0 ")
    edits = ["nothing", "a method", "a more specific method", "a method of Base", "a membership", "a member's method"]
    said = asyncmap(e -> both(cases, "across", e)[1], edits; ntasks = 3)
    for (e, s) in zip(edits, said)
        @test s == "same $(e == "nothing" ? "accepted" : "refused") loaded" || (println(e, ": ", s); false)
    end
    src = read(keeps_source, String)
    write(keeps_source, replace(src, "weigh(x::Float64) = 2x " => "weigh(x::Float64) = untyped(2x) "))
    s = both(cases, "across", "nothing")[1]
    @test startswith(s, "same refused") || (println(s); false)
    # (finding 956) the lock of a writer that was killed is taken after a minute, a live writer's never: (process, host, seconds since it was touched)
    dead, live = parse(Int, readchomp(`sh -c 'echo $$'`)), getpid()
    @test [locks(dead, gethostname(), 90), locks(dead, gethostname(), 20), locks(live, gethostname(), 600), locks(dead, "elsewhere", 90), locks(dead, "elsewhere", 400)] ==
        [true, false, false, false, true]
end
println("n283_kept_across_sessions: OK")
