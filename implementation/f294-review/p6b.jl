# Review of open issue 294's fix (f294 69996fbfb2), probe p6: inference's half of `nodyncall` at a covering lookup, which
# the fix leaves unchanged, in a recursion cycle of plain code. Julia merges a cycle's effects before the optimizer
# (`finish_cycle`); only a cycle with a method in a fully typed mode merges `nodyncall` after the passes (compiler §2.7).
# So a call only the optimizer's half sees clears the bit of the member whose code holds it, not the other members'.
# p6b: the fully typed callers pass the count as an argument (no constant to propagate into the cycle).
# Two plain cycles ca <-> cb: in cb a covering `@noinline` match at `Integer` (rule 4, F3's shape), and in db a call with
# more methods than inference splits (no lookup at all). A fully typed caller calls the first member. Printed: each
# member's bits and record row of the call, whether its optimized code keeps a dynamic call, and the caller's bits.
#     julia p6.jl
const CC = Base.Compiler
module Q
const R = Ref(0)
@noinline leaf(x::Integer) = (R[] += 1; 1)
function ca(n::Int, v::Vector{Integer})
    n <= 0 && return 0
    return cb(n - 1, v) + 1
end
function cb(n::Int, v::Vector{Integer})
    leaf(v[1])
    return ca(n - 1, v)
end
m(x::Int) = 1
m(x::Float64) = 2
m(x::String) = 3
m(x::Symbol) = 4
function da(n::Int, v::Vector{Any})
    n <= 0 && return 0
    return db(n - 1, v) + 1
end
function db(n::Int, v::Vector{Any})
    m(v[1])
    return da(n - 1, v)
end
end
eval(Base.pushmeta!(:(ftc(n::Int, v::Vector{Integer}) = Q.ca(n, v)), :fully_typed_warn))
eval(Base.pushmeta!(:(ftd(n::Int, v::Vector{Any}) = Q.da(n, v)), :fully_typed_warn))
@assert precompile(ftc, (Int, Vector{Integer}))
@assert precompile(ftd, (Int, Vector{Any}))

instance(tt) = CC.specialize_method(only(Base._methods_by_ftype(tt, 1, Base.get_world_counter()))::Core.MethodMatch)
function code(mi)
    ci = mi.cache
    while !(ci.owner === nothing && ci.max_world == typemax(UInt)); ci = ci.next; end
    return ci
end
bits(ci) = (e = CC.decode_effects(ci.ipo_purity_bits); (nortsite = CC.is_nortsite(e), nodyncall = CC.is_nodyncall(e)))
val(a) = a isa GlobalRef ? (isdefined(a.mod, a.name) ? getglobal(a.mod, a.name) : nothing) : a isa QuoteNode ? a.value : a
function dyncalls(tt, facts)
    interp = CC.NativeInterpreter(Base.get_world_counter(); facts)
    src, _ = only(Base.code_typed_by_type(tt; optimize = true, interp))
    [string(st) for st in src.code if Meta.isexpr(st, :call) && val(st.args[1]) isa Function && !(val(st.args[1]) isa Core.Builtin)]
end
println("# p6b julia ", Base.GIT_VERSION_INFO.commit_short)
for tt in (Tuple{typeof(Q.ca), Int, Vector{Integer}}, Tuple{typeof(Q.cb), Int, Vector{Integer}},
           Tuple{typeof(Q.da), Int, Vector{Any}}, Tuple{typeof(Q.db), Int, Vector{Any}},
           Tuple{typeof(ftc), Int, Vector{Integer}}, Tuple{typeof(ftd), Int, Vector{Any}})
    mi = instance(tt)
    ci = code(mi)
    facts = CC.ci_policy_facts(ci)
    println(rpad(string(tt), 60), " policy facts ", facts, " bits ", bits(ci), " | dynamic calls in its code: ", dyncalls(tt, facts))
end
