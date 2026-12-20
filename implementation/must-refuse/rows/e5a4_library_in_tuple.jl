# E5A4 (stage ne5, 2026-12-20): the library's unwrap at an open value read from a tuple
(id = "E5A4", way = "the library's unwrap at an open value read from a tuple", finding = "stage ne5", expect = :refuse,
 package = raw"""
module N5_PE5A4
using TraitWorld
@enforce_fully_typed @trait_module
export e5a4
function e5a4(x::T)::Int where {T}
    unwrap((x, 1)[1])
    return 1
end
end
""",
 program = raw"""
module N5_ProgE5A4; using ..N5_PE5A4; main(args::Vector{String}) = e5a4(1.5 * length(args)); end
""",
 check = (:fully_typed, :N5_ProgE5A4))
