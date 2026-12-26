# upstream.jl none|first [<library>]: loads CSV, DataFrames, CairoMakie and OrdinaryDiffEqTsit5, with the library before them or not, runs a small program with them, and lists the methods by nobody's right
const FIRST = ARGS[1] == "first"
FIRST && (pushfirst!(LOAD_PATH, ARGS[2]); @eval using TraitWorld)
using CSV, DataFrames, CairoMakie, OrdinaryDiffEqTsit5
df = CSV.read(IOBuffer("g,x\na,1.5\nb,2.5\na,3.5\n"), DataFrame)
g = combine(groupby(df, :g), :x => sum => :s)
g.t = g.s .* 2; df[1, :x] = 7.25; push!(df, ("c", 0.5))
println(g); println(df)
s = solve(ODEProblem((u, p, t) -> -p * u, 1.0, (0.0, 1.0), 0.5), Tsit5()); println("ode ", length(s.t), " ", s.u[end])
f = Figure(); ax = Axis(f[1, 1]); lines!(ax, s.t, s.u); hist!(ax, df.x); ax.title = "t"; save(joinpath(mktempdir(), "a.png"), f); println("plot ", length(ax.scene.plots))
if FIRST
    n = 0
    Base.visit(Core.methodtable) do m
        m isa Method && !TraitWorld._julias_own(m.module) || return
        global n += 1
        TraitWorld._owned_or_julia(m) || println("PIR\t", m.name, "\t", m.module, ": ", replace(first(string(m.sig), 160), '\n' => ' '))
    end
    println("package methods ", n)
end
