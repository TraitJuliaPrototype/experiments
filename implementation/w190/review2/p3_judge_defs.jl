const CC = Base.Compiler
struct PlusOne <: CC.MethodTableView; world::UInt; m::Method; end
CC.isoverlayed(::PlusOne) = false
newmatch(@nospecialize(ti), env, m, full::Bool) =
    ccall(:jl_new_structv, Any, (Any, Ptr{Any}, UInt32), Core.MethodMatch, Any[ti, env, m, full], 4)::Core.MethodMatch
function CC.findall(@nospecialize(sig::Type), v::PlusOne; limit::Int = -1)
    r = CC._findall(sig, nothing, v.world, limit)
    m = v.m
    te = ccall(:jl_type_intersection_with_env, Any, (Any, Any), sig, m.sig)::Core.SimpleVector
    ti = te[1]
    ti === Union{} && return r
    r === nothing && return nothing
    mm = newmatch(ti, te[2], m, sig <: m.sig)
    out = Any[]; placed = false; ambig = r.ambig
    for x in r.matches
        xm = x.method
        xm.sig == m.sig && continue
        mspec = ccall(:jl_type_morespecific, Cint, (Any, Any), m.sig, xm.sig) != 0
        xspec = ccall(:jl_type_morespecific, Cint, (Any, Any), xm.sig, m.sig) != 0
        mspec && x.spec_types <: m.sig && continue
        mspec && !placed && (push!(out, mm); placed = true)
        (!mspec && !xspec && typeintersect(x.spec_types, ti) !== Union{}) && (ambig = true)
        push!(out, x)
    end
    placed || push!(out, mm)
    limit >= 0 && length(out) > limit && return nothing
    return CC.MethodLookupResult(out, r.valid_worlds, ambig)
end
CC.findsup(@nospecialize(sig::Type), v::PlusOne) = CC._findsup(sig, nothing, v.world)

mutable struct Token end
struct Judge <: CC.AbstractInterpreter
    world::UInt
    mt::PlusOne
    inf_cache::Vector{CC.InferenceResult}
    owner::Token
end
Judge(world::UInt, m::Method) = Judge(world, PlusOne(world, m), CC.InferenceResult[], Token())
CC.InferenceParams(::Judge) = CC.InferenceParams()
CC.OptimizationParams(::Judge) = CC.OptimizationParams()
CC.get_inference_world(j::Judge) = j.world
CC.get_inference_cache(j::Judge) = j.inf_cache
CC.cache_owner(j::Judge) = j.owner
CC.method_table(j::Judge) = j.mt
