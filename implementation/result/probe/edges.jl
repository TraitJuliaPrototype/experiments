# What the rule records: the absences that compiled code rests on, by set, after the demonstration's steps (count/steps.jl) and the ODE of the session; the instances compiled; what a later package's memberships end.
# In a folder that holds work/*.csv:  julia --project=<work> edges.jl
const A = joinpath(@__DIR__, "..", "count", "steps.jl")
using TraitWorld; include_string(Main, replace(read(A, String), "Union{Missing, Float64}" => "Option{Float64}")); using TraitDifferentialEquations
for n in sort!(filter(n -> startswith(string(n), "step_"), names(Main; all = true, imported = false)); by = string); try redirect_stdout(() -> Base.invokelatest(getglobal(Main, n), "visit1.csv"), devnull) catch e; println(n, " ", typeof(e)) end; end
decay!(du, u, p, t) = (@. du = -p * u; nothing)
solve(ODEProblem(decay!, [1.0, 2.0], (0.0, 24.0), [0.1, 0.2]), Tsit5())
# the pieces of code in force, and the absences they rest on: an edge `0, Tuple{typeof(Core.implements), set, type}`, by the set's name
function code()
    live = 0; abs = Dict{Symbol,Int}(); holders = 0; P = typeof(Core.implements)
    Base.visit(Core.methodtable) do m
        m isa Method || return
        for mi in Base.specializations(m); isdefined(mi, :cache) || continue; ci = mi.cache
            while true
                if ci.max_world == typemax(UInt)
                    live += 1; es = ci.edges; k = 0
                    for i in 2:length(es); t = es[i]; es[i-1] === 0 && t isa Type && (u = Base.unwrap_unionall(t)) isa DataType && length(u.parameters) == 3 && u.parameters[1] === P || continue
                        x = Base.unwrap_unionall(u.parameters[2]); x isa TypeVar && (x = Base.unwrap_unionall(x.ub)); x = x isa DataType && x.name === Type.body.name ? Base.unwrap_unionall(x.parameters[1]) : x
                        x isa TypeVar && (x = Base.unwrap_unionall(x.ub)); k += 1; n = x isa DataType ? x.name.name : :other; abs[n] = get(abs, n, 0) + 1; end
                    holders += k > 0
                end
                isdefined(ci, :next) || break; ci = ci.next
            end; end
    end
    return live, abs, holders
end
n, a, h = code()
println("code in force: ", n, "; resting on an absence: ", h, "; absences: ", sum(values(a); init = 0), " at ", length(a), " sets; the most: ", join(("$k $v" for (k, v) in first(sort!(collect(a); by = last, rev = true), 10)), ", "))
module Later; using TraitWorld; @trait_module
struct Mine; v::Vector{Any}; end
@trait Elx{T} begin; itx(x::Elx{T}, i::Int)::T; end
itx(m::Mine, i::Int) = m.v[i]::Int; @implement Elx{Int} Mine
@trait Sz begin; Base.length(x::Sz)::Int; end
Base.length(m::Mine) = length(m.v); @implement Sz Mine
@implement Sz Vector{T} where {T}
end
println("code in force after a later module declared `length(x)::Int` and made `Mine` and every `Vector` members: ", code()[1], "; before: ", n)
