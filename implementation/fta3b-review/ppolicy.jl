# The review of FT-A3 (b): the policy at which a session reaches a plain callee from code compiled by facts (the query of
# `fully_typed` makes its on-demand record by facts, `_SessionRecords`).
#     julia --startup-file=no ppolicy.jl
const CC = Base.Compiler

mi(f, T...) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T...}, 1, Base.get_world_counter())))
deeper(v::Vector{Any}) = first(v) + 1
for (n, m) in (("first(::Vector{Any})", mi(first, Vector{Any})), ("+(::Any,::Int)", mi(+, Int, Int)), ("user deeper", mi(deeper, Vector{Any})),
               ("sum(::Vector{Any})", mi(sum, Vector{Any})))
    println(n, ": method policy ", CC.method_policy(m.def), " at facts ", CC.mi_policy_facts_at(m, true), " at plain ", CC.mi_policy_facts_at(m, false))
end
