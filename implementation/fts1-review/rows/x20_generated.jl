# X20 (the review of FT-S1): a generated function of the package at an open value (a fault by §14.1): control.
(id = "X20", way = "a generated function at an open value", finding = "FT-S1 review", expect = :refuse,
 package = raw"""
module MR_PX20
using TraitWorld
@enforce_fully_typed @trait_module
export pickg
@generated gen(x) = x === Int ? :("an int") : :(x)
function pickg(x::T)::T where {T}
    return gen(x)
end
end
""",
 program = raw"""
module MR_ProgX20; using ..MR_PX20; main(args::Vector{String}) = pickg(length(args)); end
""",
 check = (:fully_typed, :MR_ProgX20))
