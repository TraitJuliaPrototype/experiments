# J7 (findings 380, 355: another owner's call typed at the constants its caller knows; from ../../ne8-locate/rows): J5 at an open value: a field of a struct family written at its declared type
(id = "J7", way = "J5 at an open value: a field of a struct family written at its declared type", finding = "ne8-locate, 380", expect = :pass,
 package = raw"""
module N8_J7
using TraitWorld
@enforce_fully_typed @trait_module
export j7
mutable struct Gec{T}; n::Int; s::String; x::T; end
function j7(x::T)::Int where {T}
    r = Gec{T}(1, "a", x)
    r.n = 2
    return r.n
end
end
""",
 program = raw"""
module N8_ProgJ7; using ..N8_J7; main(args::Vector{String}) = j7(length(args)); end
""",
 check = (:holds, "N8_J7.j7(1) == 2"))
