# The ports' types (criterion 1): tables, summaries, schemas, a solution, figures, as `cases.jl`. `CASES=ports.jl`
module Cases
using TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations, Statistics
struct Visit
    group::String
    hour::Int
    conc::Union{Missing,Float64}
end
const VALUES = Dict{String,Function}()
const NAMES = String[]
macro value(name, ex)
    f = Symbol("v_", name)
    esc(quote; $f() = $ex; VALUES[$(string(name))] = $f; push!(NAMES, $(string(name))); end)
end
const FILE = "/p/projects/coen/julia-trait-bound/wt/prt-root/work/visit1.csv"
load() = TraitCSV.read(FILE, Visit)
fitdecay(d) = (k = -cov(d.hour, log.(d.conc)) / var(d.hour); c0 = exp(mean(log.(d.conc)) + k * mean(d.hour)); (; c0, k))
decay!(du, u, p, t) = (@. du = -p * u; nothing)
fits_(d) = [fitdecay(d[d.group .== g, :]) for g in unique(d.group)]
simulate(fits) = solve(ODEProblem(decay!, [f.c0 for f in fits], (0.0, 24.0), [f.k for f in fits]), Tsit5(); saveat = 1.0)
function plot(d)
    fig = Figure(); ax = Axis(fig[1, 1]; xlabel = "hours", title = "data")
    scatter!(ax, d.hour, d.conc; label = "a"); lines!(ax, [1.0, 2.0], [1.0, 2.0])
    return fig
end
clean() = dropmissing(load(), :conc)
@value table load()
@value small load()[1:3, :]
@value cleaned clean()
@value column load().conc
@value names_ TraitTables.colnames(load())
@value described describe(load())
@value summary1 describe(load())[1]
@value schema_ schema(load())
@value fits fits_(clean())
@value sol simulate(fits_(clean()))
@value sol_u simulate(fits_(clean())).u
@value sol_t simulate(fits_(clean())).t
@value sol_row simulate(fits_(clean()))[1, :]
@value figure_ plot(clean())
@value axis_ Axis(Figure()[1, 1])
@value lines_ lines!(Axis(Figure()[1, 1]), [1.0, 2.0], [1.0, 2.0])
@value problem ODEProblem(decay!, [1.0], (0.0, 1.0), [2.0])
include("ways.jl")
end
