# E6A1 (stage ne6, F1's pattern): a type's parameter that is a value, a tuple holding the stand-in's type object
# (`Val{(T, 1)}`): ne5's predicate reads no value parameter; Julia folds `===` at the stand-in
(id = "E6A1", way = "a value parameter (a tuple holding the stand-in's type object) compared by ===", finding = "stage ne6, open issue 339", expect = :refuse,
 package = raw"""
module E6_A1
using TraitWorld
@enforce_fully_typed @trait_module
export e6a1
function e6a1(x::T)::Int where {T}
    return Val{(T, 1)} === Val{(Int, 1)} ? "an int" : 1
end
end
""",
 program = raw"""
module E6_ProgA1; using ..E6_A1; main(args::Vector{String}) = e6a1(length(args)); end
""",
 check = (:holds, "try E6_A1.e6a1(1) == 1 catch; false end"))
