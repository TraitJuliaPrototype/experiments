# E-878: the pirate rule against its definition, by brute force: a method is owned where every alternative (one arm of each
# argument's union, each arity of a tail that may be empty) names an own type or the own function.
#     pirates.jl <seed> <cases>
using TraitWorld, Random
module F; function pf end; struct G; end; end
module Q; struct Own end; struct OwnP{T} end; function own end; end
const TW = TraitWorld
const ARMS = Any[Int, String, Q.Own, Vector{Q.Own}, Vector{Int}, Q.OwnP{Int}, Nothing, Type{Q.Own}, Type{Int}]
const T1 = TypeVar(:T1)
function arg(r)       # (the type as written, its arms)
    n = rand(r, 1:4); as = Any[rand(r, ARMS) for _ in 1:n]; q = rand(r)
    if q < 0.25                                   # a union under a variable: `Union{Vector{T}, Own} where T`
        T = TypeVar(:T, rand(r, Any[Any, Q.Own, Real])); xs = Any[Vector{T}, as...]
        return UnionAll(T, Union{xs...}), Any[UnionAll(T, Vector{T}), Base.uniontypes(Union{as...})...]
    end
    U = Union{as...}
    return U, Any[Base.uniontypes(U)...]
end
owned(def, t) = TW._owns_any(def, TW._owners!(Base.IdSet{Any}(), t))
function main(seed, cases)
    r = Xoshiro(seed); bad = 0; own = 0; two = 0
    for c in 1:cases
        n = rand(r, 1:4); ps = Any[]; arms = Any[]; vars = TypeVar[]
        fn = rand(r) < 0.1 ? Q.own : F.pf
        for i in 1:n
            U, as = arg(r)
            tail = i == n && rand(r) < 0.3
            if rand(r) < 0.4            # through a chain of variables
                v = TypeVar(Symbol("V", i), U); push!(vars, v); p = v
                rand(r) < 0.5 && (w = TypeVar(Symbol("W", i), v); push!(vars, w); p = w)
            else p = U end
            if tail; push!(ps, Vararg{p}); push!(arms, Any[as..., nothing]) else push!(ps, p); push!(arms, as) end
        end
        sig = Tuple{typeof(fn), ps...}; for v in reverse(vars); sig = UnionAll(v, sig); end
        want = all(Iterators.product(arms...)) do combo
            owned(Q, typeof(fn)) || any(a -> a !== nothing && owned(Q, a), combo)
        end
        got = TW.owner(Q) === Q ? any(p -> TW._owns_argument(Q, p), Base.unwrap_unionall(sig).parameters) : missing
        want && (own += 1)
        want === got || (bad += 1; bad < 8 && println("DIFF ", sig, "  brute ", want, "  library ", got))
    end
    println("COUNT seed $seed: $cases signatures, owned $own, that differ $bad")
end
main(parse(Int, ARGS[1]), parse(Int, ARGS[2]))
