# ownint.jl [n]: a package with its own interpreter, as JET is one: it follows each call, records what it meets, and keeps a cache of its own.
# Then what its first and its later uses cost, and what of the compiler they compile again.
module Watch
const CC = Base.Compiler
struct Token end
struct Watcher <: CC.AbstractInterpreter
    world::UInt; inf_params::CC.InferenceParams; opt_params::CC.OptimizationParams
    inf_cache::Vector{CC.InferenceResult}; seen::Vector{Any}
end
Watcher(world = Base.get_world_counter()) = Watcher(world, CC.InferenceParams(; max_methods = 5), CC.OptimizationParams(), CC.InferenceResult[], Any[])
CC.InferenceParams(w::Watcher) = w.inf_params
CC.OptimizationParams(w::Watcher) = w.opt_params
CC.get_inference_world(w::Watcher) = w.world
CC.get_inference_cache(w::Watcher) = w.inf_cache
CC.cache_owner(::Watcher) = Token()
CC.bail_out_toplevel_call(::Watcher, ::CC.InferenceLoopState, ::CC.InferenceState) = false
function CC.abstract_call_gf_by_type(w::Watcher, @nospecialize(f), a::CC.ArgInfo, si::CC.StmtInfo, @nospecialize(t), sv::CC.InferenceState, m::Int)
    push!(w.seen, t)
    @invoke CC.abstract_call_gf_by_type(w::CC.AbstractInterpreter, f::Any, a::CC.ArgInfo, si::CC.StmtInfo, t::Any, sv::CC.InferenceState, m::Int)
end
watch(f, T) = (w = Watcher(); r = Base.code_typed(f, T; interp = w); (r[1][2], length(w.seen)))
end
f(x) = sum(sin, x) + length(x); g(x) = map(string, x); h(x) = [string(k, v) for (k, v) in x]
for (n, a) in (("first", (f, (Vector{Float64},))), ("second", (g, (Vector{Any},))), ("third", (h, (Dict{Symbol,Int},))), ("the first again", (f, (Vector{Float64},))))
    t = @elapsed r = Watch.watch(a...); println("USE\t", n, "\t", round(1e3t; digits = 1), " ms\t", r)
end
