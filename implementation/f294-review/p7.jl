# Review of open issue 294's fix (f294 69996fbfb2), probe p7: what `fully_typed` and fully typed mode's bits say for a
# program whose fully typed `main` calls a plain recursion cycle with a call the session dispatches in one member (p6b's
# shape: a covering `@noinline` match at `Integer`, rule 4). Plain Julia's view: `cb`'s code keeps `leaf(%17)`.
#     julia --project=TraitWorld p7.jl
using TraitWorld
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
end
module RY
using TraitWorld
@trait_module
using ..Q
function main(args::Vector{String})
    v = Integer[1, Int8(2)]
    return Q.ca(length(args) + 3, v)
end
end
println("# p7 julia ", Base.GIT_VERSION_INFO.commit_short)
@assert RY.main(String[]) == 2
r = fully_typed(RY.main, (Vector{String},))
println("isfullytyped(r) = ", isfullytyped(r), "; isfullytyped(r; session = true) = ", isfullytyped(r; session = true))
println("session sites: ", [s.call for s in r.session_sites])
for tt in (Tuple{typeof(RY.main), Vector{String}}, Tuple{typeof(Q.ca), Int, Vector{Integer}}, Tuple{typeof(Q.cb), Int, Vector{Integer}})
    mi = CC.specialize_method(only(Base._methods_by_ftype(tt, 1, Base.get_world_counter())))
    ci = mi.cache
    while !(ci.owner === nothing && ci.max_world == typemax(UInt)); ci = ci.next; end
    e = CC.decode_effects(ci.ipo_purity_bits)
    println(rpad(string(tt), 50), " policy facts ", CC.ci_policy_facts(ci), " nortsite ", CC.is_nortsite(e), " nodyncall ", CC.is_nodyncall(e))
end
