# Question 4: what a later membership ends. After the demonstration's steps and the ODE: the pairs (trait, type) whose absence the most code rests on; then four packages with members of their own types are loaded
# (comp/typed: RingBuffers, SortedMaps, Uncertain, Numerics); then the steps again: the code ended and the compile time of a run of all steps before and after.    LOAD=0: the same without the packages
const CNT = joinpath(ENV["STAGE"], "count", "steps.jl")
using TraitWorld; include_string(Main, replace(read(CNT, String), "Union{Missing, Float64}" => "Option{Float64}")); using TraitDifferentialEquations
decay!(du, u, p, t) = (@. du = -p * u; nothing)
const ST = sort!(filter(n -> startswith(string(n), "step_"), names(Main; all = true, imported = false)); by = string)
function steps() for n in ST; try redirect_stdout(() -> Base.invokelatest(getglobal(Main, n), "visit1.csv"), devnull) catch e; println(n, " ", typeof(e)) end; end; solve(ODEProblem(decay!, [1.0, 2.0], (0.0, 24.0), [0.1, 0.2]), Tsit5()); nothing end
tm(what) = (r = @timed steps(); println(rpad(what, 44), round(r.time; digits = 2), " s, of it compile ", round(r.compile_time; digits = 2), ", compiled again ", round(r.recompile_time; digits = 2)))
const P = typeof(Core.implements); name(x) = (x = Base.unwrap_unionall(x); x isa TypeVar ? name(x.ub) : x isa DataType && x.name === Type.body.name ? name(x.parameters[1]) : x isa DataType ? string(x.name.name) : "?")
function live()
    s = Base.IdSet{Any}(); pairs = Dict{Any,Int}()
    Base.visit(Core.methodtable) do m
        m isa Method || return
        for mi in Base.specializations(m); isdefined(mi, :cache) || continue; ci = mi.cache
            while true
                if ci.max_world == typemax(UInt); push!(s, ci); es = ci.edges; seen = Set{Any}()
                    for i in 2:length(es); t = es[i]; es[i-1] === 0 && t isa Type && (u = Base.unwrap_unionall(t)) isa DataType && length(u.parameters) == 3 && u.parameters[1] === P && push!(seen, (name(u.parameters[2]), string(Base.rewrap_unionall(u.parameters[3], t)))); end
                    for p in seen; pairs[p] = get(pairs, p, 0) + 1; end; end
                isdefined(ci, :next) || break; ci = ci.next
            end; end
    end; s, pairs
end
tm("the steps, first"); tm("again"); tm("again")
s, pairs = live(); println("code in force ", length(s), "; pairs recorded absent: ", length(pairs), "; the most code at one pair:")
for (k, v) in first(sort!(collect(pairs); by = last, rev = true), 25); println("    ", v, "  ", k[1], " at ", first(k[2], 110)); end
ended(what) = (n = count(c -> c.max_world != typemax(UInt), s); println(rpad(what, 44), n, " of the pieces in force before have ended"))
if get(ENV, "LOAD", "1") == "1"
    r = @timed @eval import RingBuffers, SortedMaps, Uncertain, Numerics; println("load: ", round(r.time; digits = 2), " s"); ended("after the load of the four packages")
end
tm("the steps again")
@eval begin; struct Temp <: Real; x::Float64; end; Base.zero(::Type{Temp}) = Temp(0.0); Base.length(::Temp) = 1; end
s2 = live()[1]
# one membership of each common trait at a type the code has met (declared as the library declares them, whatever the type can do: only what ends is asked)
for (X, T) in ((TraitWorld.BaseTraits.Keyed, Vector{Float64}), (TraitWorld.BaseTraits.Iterable, Int), (TraitWorld.BaseTraits.Indexable, String))
    r = try; Core.eval(Main, :(@implement $X $T)); "taken" catch e; while e isa LoadError; e = e.error; end; "refused: " * first(replace(sprint(showerror, e), "\n" => " "), 160) end
    println("a later `@implement ", name(X), " ", T, "`: ", r, "; ended ", count(c -> c.max_world != typemax(UInt), s2), " of ", length(s2), " pieces so far")
    tm("  the steps after it")
end
