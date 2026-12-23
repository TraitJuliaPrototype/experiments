# CB30 (chk1): an own method of `copy`: at one instance another returns another type
(id = "CB30", way = "an own method of `copy`: at one instance another returns another type", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB30
using TraitWorld
@enforce_fully_typed @trait_module
export g
struct Wr{T}; v::Vector{T}; end
export Wr
Base.copy(w::Wr{T}) where {T} = Wr{T}(copy(w.v))
Base.copy(w::Wr{Int}) = 1
function g(w::Wr{T})::Wr{T} where {T}
    return copy(w)
end
end
""",
 check = (:holds, raw"""try N_CB30.g(N_CB30.Wr([1])); true catch; false end"""))
