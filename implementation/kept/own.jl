# own.jl: what a new session's first check of the target program infers itself, with the image of what earlier checks left: how many
# instances, the time of each, and which
const FIRST = true
include(joinpath(@__DIR__, "session.jl"))
ms(x) = 1000 * Float64(reinterpret(Float16, x))
t = ask(M1)[2]; println("target: ", t, " ms")
keep = only(c for c in values(TW._CHECKS_KEPT) if c isa CC.ClosedCheck)
own, left = keep.codes, TW._LEFT
println("own ", length(own), " instances, ", round(sum(c -> ms(c.time_infer_self), own)), " ms (", count(c -> c.max_world == typemax(UInt), own), " valid, ", length(unique(CC.get_ci_mi.(own))), " method instances); left ", length(left), ", ", round(sum(c -> ms(c.time_infer_self), left; init = 0.0)), " ms; readers ", length(keep.opinsts), "; noted ", length(keep.reads))
name(c) = string(CC.get_ci_mi(c))
for (what, cs) in ("own" => own, "left" => left)
    println("== ", what)
    for c in first(sort(cs; by = c -> -c.time_infer_self |> x -> -ms(c.time_infer_self)), parse(Int, get(ENV, "TOP", "40")))
        println(rpad(round(ms(c.time_infer_self); digits = 1), 7), c.max_world == typemax(UInt) ? "  " : "x ", first(name(c), 220))
    end
end
