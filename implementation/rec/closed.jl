# closed.jl <case> : chains.jl's case checked as a program (`closed_check`, the build's own rounds), in this session's compiler, so that patch.jl reaches it: time, rounds, code.
include("util.jl"); using TraitWorld; const CC = Base.Compiler
src = readlines(joinpath(@__DIR__, "chains.jl")); i = findfirst(startswith("module M end"), src); j = findfirst(startswith("Base.invokelatest(ask"), src)
include_string(Main, join(filter(l -> !startswith(l, "ask("), src[i:j-1]), "\n") |> s -> replace(s, "ARGS[1] == \"facts\" && byfacts!(M)" => "", "ARGS[2]" => "ARGS[1]"))
base = TraitWorld._build_base(); world = Base.get_world_counter()
keep = CC.ClosedCheck(base); CC.closed_errors!(keep.tables)
mi = Base.method_instance(f, T); t = @elapsed r = CC.closed_check(Any[mi], world, base; keep)
println("CLOSED ", rpad(s, 8), lpad(round(t; digits = 2), 8), " s ", lpad(r[4], 3), " rounds ", lpad(length(keep.codes), 6), " codes, ", length(r[1]), " refusals, members at most ", maximum(p -> length(p[2]), r[3]; init = 0))
