# debugging the existential at a place (not a gate)
using TraitWorld
const TW = TraitWorld
module G
using TraitWorld
@trait_module bounded = false
export Col3, n3, get3, put3!, Tab3, mix3!
@trait Col3{T} begin
    T = eltype(Self)
    n3(c::Col3)::Int
    get3(c::Col3{T}, i::Int)::T
    put3!(c::Col3{T}, x::T)::Nothing
end
@implement Col3{T} Vector{T} where {T} begin
    n3(c) = length(c)
    get3(c, i) = c[i]
    put3!(c, x) = (push!(c, x); nothing)
end
struct Tab3
    cols::Vector{Col3}
end
mix3!(t::Tab3) = put3!(t.cols[1], get3(t.cols[2], 1))
end
m = only(methods(G.mix3!))
sig = Tuple{typeof(G.mix3!), G.Tab3}
seeds, vars = TW._place_seeds(sig, 2)
@show seeds
esig = TW._make_entry(sig, seeds)
@show esig
r = TW.fully_typed_by_type(esig; package = true)
show(stdout, MIME"text/plain"(), r); println()
for m2 in methods(G.put3!); println(m2); end
world = Base.get_world_counter()
base = TW._build_base()
keep = TW._CHECKS_KEPT[(esig, base, true)]
mi = Base.Compiler.specialize_method(Base._methods_by_ftype(esig, 1, world)[1])
_, parents = TW._with_build_settings(() -> Base.Compiler.closed_check(Any[mi], world, base; keep))
for (k, v) in Dict()
    cmi = Base.Compiler.get_ci_mi(k)
    println("CI ", cmi.specTypes, "  <- ", Base.Compiler.get_ci_mi(v[1]).specTypes)
    if occursin("mix3", string(cmi.specTypes)) || occursin("put3", string(cmi.specTypes))
        inf = k.inferred
        src = inf isa Core.CodeInfo ? inf : Base._uncompressed_ir(k, inf)
        for (i, st) in enumerate(src.code); println("   ", i, ": ", st, " :: ", src.ssavaluetypes[i]); end
    end
end
println("own raises: ", TW._own_raises(esig, G))
w = Base.get_world_counter()
O1 = TW.Opaque{100001}; O2 = TW.Opaque{100002}
println("mismatch: ", TW._mismatched_standins(Any[typeof(convert), Type{O1}, Union{O1, O2}], w))
println(Base._methods_by_ftype(Tuple{typeof(convert), Type{O1}, O2}, -1, w))
c = TW.check_method(m)
println(c.faults, c.notes)
