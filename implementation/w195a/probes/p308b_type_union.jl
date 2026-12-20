# W-195a, open issue 308 (b): a fully typed caller of `Core.typename` at a union of two `Type{…}` constants. Inference splits
# the union and evaluates each part to a constant; the record reads the call settled (a fact, no target); the
# optimizer keeps a dynamic call (as vanilla's does). Printed: the caller's bits and record, the call in its code.
#     julia p308b_type_union.jl
const CC = Base.Compiler
eval(Base.pushmeta!(:(ft(x::Vector{Union{Type{Int},Type{Float64}}}) = Core.typename(x[1])), :fully_typed_warn))
const T = Vector{Union{Type{Int},Type{Float64}}}
ft(T([Int]))
mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(ft), T}, 1, Base.get_world_counter())))
let ci = mi.cache
    while !(ci.owner === nothing && ci.max_world == typemax(UInt)); ci = ci.next; end
    e = CC.decode_effects(ci.ipo_purity_bits)
    println(mi, ": bits nortsite ", CC.is_nortsite(e), " nodyncall ", CC.is_nodyncall(e))
    rec = CC.call_record(ci)
    rec === nothing || for r in rec.rows
        println("  row ", r.pc, " kind ", r.kind, " flags ", string(r.flags; base = 16), " below ", r.below, " targets ", r.targets)
    end
end
println("ft's code: ", code_typed(ft, (T,))[1].first.code[end-1])
