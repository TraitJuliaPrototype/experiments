# E6A3 (stage ne6, F1's pattern): the stand-in only inside a `Vararg` of an argument's tuple type (`Tuple{Int, Vararg{T}}`):
# ne5's predicate reads no `Vararg` (it is no `Type`); Julia's `isa` folds the test at the stand-in
(id = "E6A3", way = "the stand-in only in a Vararg of an argument's tuple type: isa folded", finding = "stage ne6, open issue 339", expect = :refuse,
 package = raw"""
module E6_A3
using TraitWorld
@enforce_fully_typed @trait_module
export e6a3
function e6a3(x::Tuple{Int, Vararg{T}})::Int where {T}
    return x isa Tuple{Int, Int, Vararg{Int}} ? "an int" : 1
end
end
""",
 program = raw"""
module E6_ProgA3; using ..E6_A3; main(args::Vector{String}) = e6a3((length(args), 2)); end
""",
 check = (:holds, "try E6_A3.e6a3((1, 2)) == 1 catch; false end"))
