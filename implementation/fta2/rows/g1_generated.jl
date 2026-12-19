# G1 (E-645, written for move 2's probe: the corpus had no row for a generated function): a generated function whose
# generator reads the argument's type. At the stand-in it expands to `x`; at `T = Int` to a `String`, converted to `T`.
(id = "G1", way = "a generated function at an open value: its generator reads the type", finding = "E-645", expect = :refuse,
 package = raw"""
module MR_PG1
using TraitWorld
@enforce_fully_typed @trait_module
export pickg
@generated gsel(x) = x <: Int ? :("an int") : :(x)
function pickg(x::T)::T where {T}
    return gsel(x)
end
end
""",
 program = raw"""
module MR_ProgG1; using ..MR_PG1; main(args::Vector{String}) = pickg(length(args)); end
""",
 check = (:fully_typed, :MR_ProgG1))
