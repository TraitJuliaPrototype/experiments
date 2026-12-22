# E-781: callees of Cm384r, their callers in two images; instances made by user code in between; then a change of the
# callee, one of four. A caller that keeps the old value is counted, and whether its callee's instance (its edge) is
# still in the callee's list.
include("../m384/layout.jl")
using Cm384r, Dm384r; const C = Cm384r; const D = Dm384r
struct U{i} end
function edges(caller, T, g)      # the callee's instance that the caller's code rests on
    mi = Base.method_instance(caller, (T,)); isdefined(mi, :cache) || return nothing
    for e in mi.cache.edges
        x = e isa Core.CodeInstance ? Base.Compiler.get_ci_mi(e) : e
        x isa Core.MethodInstance && x.def === g && return x
    end
    return nothing
end
wrong = Dict{String,Int}(); tot = 0; assoc = zeros(Int, 2, 2)
for k in 1:C.NG
    global tot
    g = getfield(C, Symbol(:g, k)); m = only(methods(g))
    callers = Any[(getfield(C, Symbol(:c, k, :_, i)), C.A{i}, C.A{i}()) for i in 1:C.NC]
    push!(callers, (getfield(C, Symbol(:n, k)), Vector{C.Tag}, C.Tag[(nothing, 1)]))
    push!(callers, (getfield(D, Symbol(:d, k)), D.B{1}, D.B{1}()))
    T = Tuple{Union{D.B{1},Nothing},Int}; push!(callers, (getfield(D, Symbol(:e, k)), Vector{T}, T[(nothing, 1)]))
    for (c, _, x) in callers; @assert Base.invokelatest(c, x) == 1; end
    es = Any[edges(c, t, m) for (c, t, _) in callers]
    # user code: 0 to 3 instances with no hash, or with one
    for i in 1:k % 4; C.inst(g, iseven(k >> 2) ? Union{U{i},Symbol} : U{i}); end
    k % 8 == 5 && (C.inst(g, Union{U{9},Symbol}); C.inst(g, U{9}))
    kind = ("redefined", "a more specific method", "deleted", "redefined twice")[(k >> 3) % 4 + 1]
    inlist = Any[e === nothing ? nothing : (s = m.specializations; s isa Core.MethodInstance ? s === e : any(x -> x === e, s)) for e in es]
    if kind == "a more specific method"
        for X in (C.A, D.B{1}, Tuple{Any,Int}); @eval C @noinline $(Symbol(:g, k))(x::$X) = 2; end
    elseif kind == "deleted"
        Base.delete_method(m); @eval C @noinline $(Symbol(:g, k))(x::Any...) = 2
    else
        kind == "redefined twice" && @eval C @noinline $(Symbol(:g, k))(x) = 3
        @eval C @noinline $(Symbol(:g, k))(x) = 2
    end
    for ((c, _, x), i) in zip(callers, inlist)
        v = Base.invokelatest(c, x); tot += 1; v == 2 || (wrong[kind] = get(wrong, kind, 0) + 1)
        i === nothing || (assoc[i ? 1 : 2, v == 2 ? 1 : 2] += 1)
    end
end
println(tot, " callers, stale: ", isempty(wrong) ? "none" : join(sort!([string(k, " ", v) for (k, v) in wrong]), ", "))
println("the callee's instance in the list: new value ", assoc[1, 1], ", old value ", assoc[1, 2], "; lost: new value ", assoc[2, 1], ", old value ", assoc[2, 2])
println(isempty(wrong) ? "STALE: OK" : "STALE: WRONG")
