# J5 (findings 380, 355: another owner's call typed at the constants its caller knows; from ../../ne8-locate/rows): a field written at its declared type, fields of two types
(id = "J5", way = "a field written at its declared type, fields of two types", finding = "ne8-locate, 380", expect = :pass,
 package = raw"""
module N8_J5
using TraitWorld
@enforce_fully_typed @trait_module
export j5
mutable struct Rec; n::Int; s::String; end
function j5(x::Int)::Int
    r = Rec(x, "a")
    r.n = x + 1
    r.s = "b"
    return r.n
end
end
""",
 program = raw"""
module N8_ProgJ5; using ..N8_J5; main(args::Vector{String}) = j5(length(args)); end
""",
 check = (:holds, "N8_J5.j5(1) == 2"))
