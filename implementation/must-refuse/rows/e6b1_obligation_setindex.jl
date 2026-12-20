# E6B1 (stage ne6, F2's pattern): at concrete types, another owner's call every run of which raises a MethodError inside
# (`v[1] = "one"` at `Vector{Int}`: `convert(Int, ::String)` in `setindex!`), its branch dead
(id = "E6B1", way = "an obligation at concrete types Julia types Union{} by a MethodError inside (setindex!)", finding = "stage ne6, open issue 340", expect = :refuse,
 package = raw"""
module E6_B1
using TraitWorld
@enforce_fully_typed @trait_module
export e6b1
function e6b1(x::Int)::Int
    v = [x]
    x > 0 && (v[1] = "one")
    return v[1]
end
end
""",
 program = raw"""
module E6_ProgB1; using ..E6_B1; main(args::Vector{String}) = e6b1(length(args) + 1); end
""",
 check = (:holds, "try E6_B1.e6b1(1) == 1 catch; false end"))
