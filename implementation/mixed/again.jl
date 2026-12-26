# What is compiled again in packages after events in a session (E-999): the same three uses after each event, with what is compiled, ms, and of it again.
using Sink, OrdinaryDiffEqTsit5, DataFrames
rate(u) = 0.5 * u
rhs!(d, u, p, t) = (d[1] = -rate(u[1]); nothing)
rhsb! = (function () k = 0.4; g = (d, u, p, t) -> (d[1] = -k * u[1]; nothing); k = 0.5; return g end)()
struct Disk <: Shape; r::Float64; end
Sink.area(d::Disk) = 3.0 * d.r^2
df = DataFrame(g = repeat(1:10, 10), x = collect(1.0:100))
shapes = Shape[Square(1.0), Disk(2.0)]
const USES = ["solve" => () -> solve(ODEProblem(rhs!, [1.0], (0.0, 5.0)), Tsit5()).u[end][1], "solve boxed" => () -> solve(ODEProblem(rhsb!, [1.0], (0.0, 5.0)), Tsit5()).u[end][1],
    "combine" => () -> sum(combine(groupby(df, :g), :x => (x -> sum(rate, x)) => :m).m), "total" => () -> Sink.total(shapes)]
function use(event)
    print(rpad(event, 44))
    for (n, g) in USES; r = @timed Base.invokelatest(g); print("\t", n, " ", round(1e3r.compile_time; digits = 1), " (", round(1e3r.recompile_time; digits = 1), ")"); end
    println()
end
use("first"); use("nothing happened")
f1(x) = x + 1; f1(2); use("a function defined")
struct New; x::Int; end; use("a type defined")
Base.show(io::IO, n::New) = print(io, "New"); use("show at the type")
Base.:+(a::New, b::New) = New(a.x + b.x); Base.:*(a::Float64, b::New) = b; use("+ and * at the type")
Base.length(::New) = 1; Base.iterate(n::New) = (n, nothing); Base.iterate(::New, ::Nothing) = nothing; use("length and iterate at the type")
Base.convert(::Type{Float64}, n::New) = Float64(n.x); Base.promote_rule(::Type{New}, ::Type{Float64}) = Float64; use("convert and promote_rule at the type")
Base.getindex(n::New, i::Int) = n; Base.:(==)(a::New, b::New) = true; Base.isless(a::New, b::New) = false; use("getindex, == and isless at the type")
struct Tri <: Shape; b::Float64; end; Sink.area(t::Tri) = t.b; use("a new Shape with its area")
rate(u) = 0.6 * u; use("the helper of the right-hand side redefined")
rhs!(d, u, p, t) = (d[1] = -0.7 * u[1]; nothing); use("the right-hand side redefined")
using CSV; use("CSV loaded")
using CairoMakie; use("CairoMakie loaded")
