# ask.jl: the target program's check, and the second program's, each asked for once in a new session: the time and the verdict
# (OUT: the verdicts' file); COMPILE=1 also names what Julia compiled of the check's own code
const FIRST = true
include(joinpath(@__DIR__, "session.jl"))
if get(ENV, "PARTS", "") != ""
    t0 = time_ns(); TW._read_loaded!(); t1 = time_ns(); TW._load_left!(); t2 = time_ns()
    println("replacements in packages loaded since: ", div(t1 - t0, 1000), " us; the image of what checks left: ", div(t2 - t1, 1000), " us")
end
Base.cumulative_compile_timing(true)
for (what, sig) in ("target" => M1, "second" => M2)
    let c0 = Base.cumulative_compile_time_ns()[1], (r, t) = ask(sig), c = Base.cumulative_compile_time_ns()[1] - c0
        println(what, ": ", t, " ms, of it compiling ", round(Int, c / 1e6), " ms")
        haskey(ENV, "OUT") && open(io -> println(io, text(r)), ENV["OUT"], what == "target" ? "w" : "a")
        get(ENV, "ELSE", "") == "" || foreach(x -> println("  ", x), r.nomethods_elsewhere)
    end
end
