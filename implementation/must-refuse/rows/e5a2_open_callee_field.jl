# E5A2 (stage ne5, 2026-12-20): an open callee read from a field of the module's struct
(id = "E5A2", way = "an open callee read from a field of the module's struct", finding = "stage ne5", expect = :refuse,
 package = raw"""
module N5_PE5A2
using TraitWorld
@enforce_fully_typed @trait_module
export e5a2, H5
struct H5{F}
    f::F
end
function e5a2(h::H5{F}, n::Int)::Int where {F}
    return h.f(n) + 1
end
end
""",
 program = raw"""
module N5_ProgE5A2; using ..N5_PE5A2; main(args::Vector{String}) = e5a2(H5(string), length(args)); end
""",
 check = (:fully_typed, :N5_ProgE5A2))
