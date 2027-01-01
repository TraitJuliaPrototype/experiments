# Gate (stage whole, E-986): the packages of the target session pass the bounds check whole, in `@enforce_fully_typed`: TraitTables' `TableCore`,
# TraitCSV's `CSVCore`, TraitMakie's `PlotCore` and `Backend`; and `TraitArrayTools` of the ODE library (stage join, E-994). Of the library's `ODECore` one
# entry is left, `sol.ps[:x]`: the parameters' getters are dynamic by design. What they assume stands in `Backend`, and one in `TableCore` (the order of a
# column's cells, E-1016); each assumption of `Backend` holds.
# One process in the ports' environment (`<root>/work`), its library replaced by this gate's, the check compiled in.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n297_the_ports_are_whole.jl
using Test
const WS = normpath(joinpath(@__DIR__, "..", "..", ".."))
const R = normpath(get(ENV, "TW_ROOT", WS))                 # the workspace: TW_ROOT (tools/oracles/oracles.sh sets it), else from this path
if get(ENV, "N297_CHILD", "") != "1"
    lib = dirname(Base.active_project()); env = mktempdir()
    for f in ("Project.toml", "Manifest.toml")
        s = read(joinpath(R, "work", f), String)
        s = replace(s, r"path = \"\.\./TraitWorld\"" => "path = \"$lib\"")
        write(joinpath(env, f), replace(s, "path = \"../" => "path = \"$R/"))
    end
    ok = success(pipeline(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$env $(@__FILE__)`, "N297_CHILD" => "1",
        "JULIA_LOAD_PATH" => "@:@stdlib"); stdout, stderr))
    @test ok
    ok && println("n297_the_ports_are_whole: OK")
    exit(ok ? 0 : 1)
end
using TraitWorld, TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations
lib(n) = only(m for m in Base.loaded_modules_array() if nameof(m) === n)
@testset "the packages of the session, whole" begin
    for (M, n) in ((TraitTables.TableCore, 26), (TraitCSV.CSVCore, 18), (TraitMakie.PlotCore, 108), (TraitMakie.Backend, 24), (lib(:TraitArrayTools), 13))
        r = Base.invokelatest(check_bounds, M)
        @test TraitWorld._module_mode(M) == 2 && length(r.verdicts) >= n
        bad = [v for v in r.verdicts if v.verdict !== :pass]
        foreach(v -> println(M, ": ", v.verdict, " ", v.method.name, " ", first(string(v.faults), 300)), bad)
        @test isempty(bad)
        # (a table's sort: a column's cells have no bound, so nothing states their order)
        own = M === TraitMakie.Backend ? String[] : String[string(a.site.text) for a in assumptions(M; own = true)]
        @test own == (M === TraitTables.TableCore ? ["sortperm(v)::Vector{Int}"] : String[])
        Core.eval(Main, :(const $(gensym()) = 1))           # a world of its own for the next (finding 907)
    end
    r = Base.invokelatest(check_bounds, lib(:ODECore)); left = [v for v in r.verdicts if v.verdict !== :pass]
    foreach(v -> println("ODECore: ", v.verdict, " ", v.method.sig), left)
    @test length(r.verdicts) >= 173 && length(left) == 1 && left[1].method.name === :getindex && occursin("ParamView", string(left[1].method.sig))
    rows = Base.invokelatest(check_assumptions, TraitMakie.Backend).rows
    @test length(rows) == 24 && all(x -> x.state === :holds, rows)
end
