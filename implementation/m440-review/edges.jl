using TraitWorld; @trait Q; @trait R; struct HT end; struct E{T<:Q}; x::Int; end
g1() = Vector{HT} <: Q; g2(x) = x isa Q; g3() = E{Vector{HT}}
sh() = for (f, t) in ((g1, ()), (g2, (Vector{HT},)), (g3, ()))
    mi = Base.method_instance(f, t); r = try string(Base.invokelatest(f, map(T -> T(undef, 0), t)...)) catch e; typeof(e) end
    if mi === nothing || !isdefined(mi, :cache); println("  ", f, " ", r, " no code"); continue; end
    c = mi.cache; while true; println("  ", f, " ", r, " ", Base.code_typed(f, t)[1][2], " worlds ", Int(c.min_world), ":", c.max_world == typemax(UInt) ? "inf" : Int(c.max_world), " edges ", first(string(collect(c.edges)), 300)); isdefined(c, :next) || break; c = c.next; end; flush(stdout)
end
sh(); println("--"); sh()
@implement Q Vector{T} where {T<:R}
println("family"); sh(); println("--"); sh()
@implement R HT
println("member"); sh()
