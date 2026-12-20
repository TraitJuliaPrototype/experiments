# E6A4 (stage ne6, F1's pattern): an argument of a union of 14 members, the stand-in in one of them (ne5's predicate
# counts a union's members as depth: a member past 12 is not read); `y::T` binds the variable
(id = "E6A4", way = "a union of 14 members, the stand-in in one: isa folded", finding = "stage ne6, open issue 339", expect = :refuse,
 package = raw"""
module E6_A4
using TraitWorld
@enforce_fully_typed @trait_module
export e6a4
function e6a4(x::Union{Int8, Int16, Int32, Int64, Int128, UInt8, UInt16, UInt32, UInt64, UInt128, Float16, Float32, Float64, Vector{T}}, y::T)::Int where {T}
    return x isa Vector{Int} ? "an int" : 1
end
end
""",
 program = raw"""
module E6_ProgA4; using ..E6_A4; main(args::Vector{String}) = e6a4([length(args)], 1); end
""",
 check = (:holds, "try E6_A4.e6a4([1], 1) == 1 catch; false end"))
