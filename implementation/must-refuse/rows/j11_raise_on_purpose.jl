# J11 (findings 380, 355: another owner's call typed at the constants its caller knows): a raise on purpose the constant selects: every run of the call raises, none by a missing method
(id = "J11", way = "a raise on purpose the constant selects: every run of the call raises, none by a missing method", finding = "ne9, 380", expect = :pass,
 package = raw"""
module N9_J11A
export fail
function fail(s::Symbol, x::Int)
    s === :neg && throw(DomainError(x, string(s)))
    return x
end
end
module N9_J11
using TraitWorld, ..N9_J11A
@enforce_fully_typed @trait_module
export j11
function j11(x::Int)::Int
    y = x < 0 ? fail(:neg, x) : fail(:pos, x)
    return y
end
end
""",
 program = raw"""
module N9_ProgJ11; using ..N9_J11; main(args::Vector{String}) = j11(length(args)); end
""",
 check = (:holds, "N9_J11.j11(1) == 1"))
