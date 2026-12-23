# K5 (findings 380, 355: another owner's call typed at the constants its caller knows; from ../../ne8-locate/rows): a field that is not there: every run raises a FieldError
(id = "K5", way = "a field that is not there: every run raises a FieldError", finding = "ne8-locate, the review of ne6's V5", expect = :refuse, deviation = "T-215",
 package = raw"""
module N8_K5
using TraitWorld
@enforce_fully_typed @trait_module
export k5
mutable struct Rec; n::Int; s::String; end
function k5(x::Int)::Int
    r = Rec(x, "a")
    return length(r.nofield)
end
end
""",
 program = raw"""
module N8_ProgK5; using ..N8_K5; main(args::Vector{String}) = k5(length(args)); end
""",
 check = (:holds, "try N8_K5.k5(1) == 0 catch; false end"))
