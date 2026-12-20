# E5B2 (stage ne5, 2026-12-20): the module's own function inside a tuple given to Base's foreach at an open value
(id = "E5B2", way = "the module's own function inside a tuple given to Base's foreach at an open value", finding = "stage ne5", expect = :refuse,
 package = raw"""
module N5_PE5B2
using TraitWorld
@enforce_fully_typed @trait_module
export e5b2
hc5b(y::Integer) = 2
function e5b2(x::T)::Int where {T}
    foreach(t -> t[1](t[2]), ((hc5b, x),))
    return 1
end
end
""",
 program = raw"""
module N5_ProgE5B2; using ..N5_PE5B2; main(args::Vector{String}) = e5b2(1.5 * length(args)); end
""",
 check = (:fully_typed, :N5_ProgE5B2))
