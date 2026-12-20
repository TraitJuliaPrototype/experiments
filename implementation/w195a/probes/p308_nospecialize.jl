# W-195a, open issue 308: a fully typed caller of a covering match with a `@nospecialize` function argument. Inference
# reads the call at the instance of the call's own types (`h(::typeof(sin), ::Float64)`, settled); the session's code
# invokes the match's compileable instance (`h(::Function, ::Float64)`), whose code dispatches `f(x)`. Printed: the
# caller's bits and record, the invoke in its code, each instance of `h` with its `nodyncall`.
#     julia p308_nospecialize.jl
const CC = Base.Compiler
@noinline h(@nospecialize(f::Function), x) = f(x)
eval(Base.pushmeta!(:(ft2(x::Vector{Float64}) = h(sin, x[1])), :fully_typed_warn))
const T = Vector{Float64}
ft2(T([1.0]))
function show_ci(f, T)
    mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T}, 1, Base.get_world_counter())))
    ci = mi.cache
    while !(ci.owner === nothing && ci.max_world == typemax(UInt)); ci = ci.next; end
    e = CC.decode_effects(ci.ipo_purity_bits)
    println(mi, ": bits nortsite ", CC.is_nortsite(e), " nodyncall ", CC.is_nodyncall(e))
    rec = CC.call_record(ci)
    rec === nothing || for r in rec.rows
        println("  row ", r.pc, " kind ", r.kind, " flags ", string(r.flags; base = 16), " below ", r.below, " targets ", r.targets)
    end
end
show_ci(ft2, T)
println("ft2's code: ", code_typed(ft2, (T,))[1].first.code[end-1])
for mi in Base.specializations(only(methods(h)))
    mi isa Core.MethodInstance && println("h's instance ", mi, ": nodyncall ", CC.is_nodyncall(CC.decode_effects(mi.cache.ipo_purity_bits)))
end
