# engjudge: P2 with no second package. A function of Julia's read at one fresh type under the bound, where Julia has a method of its own
# for one of its own types under that bound (`Base.add_sum` at the small integers gives an `Int`).
include("/p/projects/coen/julia-trait-bound/experiments/implementation/engrev/probes/lib.jl")
for (i, (bound, body, call)) in enumerate([
        ("Arithmetic", "pair(sum(v), v[1])", "Int8[1, 2]"), ("IntegerLike", "pair(sum(v), v[1])", "Int8[1, 2]"),
        ("Arithmetic", "pair(prod(v), v[1])", "Int8[1, 2]"), ("IntegerLike", "pair(cumsum(v)[1], v[1])", "Int8[1, 2]"),
        ("Arithmetic", "pair(sum(v), v[1])", "[1.5, 2.5]")])
    println("-- T <: $bound: $body at $call")
    ok = mod("Q$i", "export both\npair(a::T, b::T) where {T} = (a, b)\nfunction both(v::Vector{T})::Tuple{T,T} where {T<:$bound}\n    return $body\nend"; n = 700)
    ok || quiet(() -> Base.invokelatest(include_string, Main, "module Q$i\npair(a::T, b::T) where {T} = (a, b)\nboth(v::Vector{T}) where {T} = $body\nend"))
    run("Q$i.both($call)")
    ok && typed("Q$i.both($call)")
end
