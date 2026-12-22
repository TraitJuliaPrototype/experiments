# J12 (findings 380, 355: another owner's call typed at the constants its caller knows): two fields of a struct family read by name at an open value
(id = "J12", way = "two fields of a struct family read by name at an open value", finding = "ne9, 355", expect = :pass,
 package = raw"""
module N9_J12
using TraitWorld
@enforce_fully_typed @trait_module
export j12
mutable struct Gec{T}; n::Int; s::String; x::T; end
function j12(x::T)::Int where {T}
    r = Gec{T}(1, "a", x)
    v = Int[]
    push!(v, r.n)
    return length(v) + ncodeunits(r.s)
end
end
""",
 program = raw"""
module N9_ProgJ12; using ..N9_J12; main(args::Vector{String}) = j12(length(args)); end
""",
 check = (:holds, "N9_J12.j12(1) == 2"))
