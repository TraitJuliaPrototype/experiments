# X16 (the review of FT-S1): another (plain) module adds a method to the package's owner-only function after its end.
(id = "X16", way = "another module adds a method to an owner-only function after the end", finding = "FT-S1 review (S7: a plain module's pirate after the end is reported to it, the package not named at fault)", expect = :report, report = "MR_PX16b answers for it",
 package = raw"""
module MR_PX16
using TraitWorld
@enforce_fully_typed @trait_module
export pick16
helper(x) = x
function pick16(x::T)::T where {T}
    return helper(x)
end
end
""",
 after = raw"""
module MR_PX16b; import ..MR_PX16; MR_PX16.helper(x::Int) = "an int"; end
""",
 program = raw"""
module MR_ProgX16; using ..MR_PX16; main(args::Vector{String}) = pick16(length(args)); end
""",
 check = (:fully_typed, :MR_ProgX16))
