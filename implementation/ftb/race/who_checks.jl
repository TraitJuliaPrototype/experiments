# `fully_typed` and `check_bounds` (the engine compiled in) with `who.jl`, beside tasks that compile
#     JULIA_LOAD_PATH=@:<ne10/prefs-on>:@stdlib julia -t 3 --project=<TraitWorld> who_checks.jl
include("who.jl")
const LEFT = Ref(0)
for (f, s) in ("accept.jl" => "Accept", "bounds.jl" => "BoundsPart")
    # (each part as a module, its last line, the verdict's exit, taken out; the first argument is its seconds)
    src = replace(read(joinpath(@__DIR__, f), String), r"exit\(ok \? 0 : 1\)" => "ok || (Main.LEFT[] += 1)")
    empty!(ARGS); push!(ARGS, "10")
    M = Core.eval(Main, :(module $(Symbol(s)) end))
    Base.invokelatest(Base.include_string, M, src, joinpath(@__DIR__, f))
    println("after ", f); Base.invokelatest(who_report, Core.stdout)
end
exit(LEFT[])
