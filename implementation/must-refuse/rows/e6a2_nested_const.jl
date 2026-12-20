# E6A2 (stage ne6, F1's pattern): a constant two structs deep that holds the stand-in's type object (RV1 one level deeper)
(id = "E6A2", way = "a nested constant struct that holds the stand-in's type object, compared by ===", finding = "stage ne6, open issue 339", expect = :refuse,
 package = raw"""
module E6_A2
using TraitWorld
@enforce_fully_typed @trait_module
export e6a2
struct Box2
    t::Any
end
struct Tag2
    b::Box2
    n::Int
end
function e6a2(x::T)::Int where {T}
    return Tag2(Box2(T), 1) === Tag2(Box2(Int), 1) ? "an int" : 1
end
end
""",
 program = raw"""
module E6_ProgA2; using ..E6_A2; main(args::Vector{String}) = e6a2(length(args)); end
""",
 check = (:holds, "try E6_A2.e6a2(1) == 1 catch; false end"))
