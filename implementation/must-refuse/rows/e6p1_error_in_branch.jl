# E6P1 (stage ne6, the raise rule's must-pass side): `error("…")` in a branch, every run of that call raising on purpose
(id = "E6P1", way = "error(...) in a branch (a raise on purpose, rule 7)", finding = "stage ne6, open issue 340", expect = :pass,
 package = raw"""
module E6_P1
using TraitWorld
@enforce_fully_typed @trait_module
export e6p1
function e6p1(x::Int)::Int
    x < 0 && error("negative: ", x)
    return x + 1
end
end
""",
 program = raw"""
module E6_ProgP1; using ..E6_P1; main(args::Vector{String}) = e6p1(length(args)); end
""",
 check = (:fully_typed, :E6_ProgP1))
