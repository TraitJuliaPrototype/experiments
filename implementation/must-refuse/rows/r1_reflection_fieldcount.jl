# R1: reflection. `fieldcount(T)` folds to 0 at the stand-in, so the branch that reads the field is dead there.
(id = "R1", way = "reflection: fieldcount(T) decides a branch", finding = "§5 (the corpus)", expect = :refuse,
 package = raw"""
module MR_PR1
using TraitWorld
@enforce_fully_typed @trait_module
export firstint
only_int(a::Int) = a
function firstint(x::T)::Int where {T}
    return fieldcount(T) == 0 ? 0 : only_int(getfield(x, 1))
end
end
""",
 program = raw"""
module MR_ProgR1; using ..MR_PR1; main(args::Vector{String}) = firstint((string(length(args)),)); end
""",
 check = (:fully_typed, :MR_ProgR1))
