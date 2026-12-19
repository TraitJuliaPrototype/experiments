# Review of open issue 294's rule (f294), probe p5: inference's half of `nodyncall` alone (the frame's effects before the
# optimizer: what a caller in a recursion cycle reads, and what rule 10 reads of a widened frame still in a cycle), and
# both halves (the optimized frame), for p1's shapes S2 (abstract cases, not inlined), S4s (a splat of unknown length,
# the lookup at a vararg signature) and S1 (two concrete cases).
#     julia p5.jl
const CC = Base.Compiler
module P
Base.Experimental.@compiler_options facts=true owner_only=true
const R = Ref(0)
g1(x::Int) = x + 1
g1(x::Float64) = x + 2.0
@noinline a2(x::Integer) = (R[] += 1; 1)
@noinline a2(x::AbstractFloat) = (R[] += 2; 2)
s4(x::Int) = 1
end
f_S1(v::Vector{Any}) = P.g1(v[1])
f_S2(v::Vector{Any}) = P.a2(v[1])
f_S4s(v::Vector{Any}) = P.s4(v...)
println("# p5 julia ", Base.GIT_VERSION_INFO.commit_short)
for f in (f_S1, f_S2, f_S4s)
    mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), Vector{Any}}, 1, Base.get_world_counter())))
    for facts in (false, true)
        interp = CC.NativeInterpreter(Base.get_world_counter(); facts)
        inf = CC.typeinf_frame(interp, mi, false)
        opt = CC.typeinf_frame(interp, mi, true)
        println(rpad(string(f), 6), " facts ", rpad(facts, 5), " inference's half: nodyncall ", CC.is_nodyncall(inf.result.ipo_effects),
                " | both halves (optimized): nodyncall ", CC.is_nodyncall(opt.result.ipo_effects))
    end
end
