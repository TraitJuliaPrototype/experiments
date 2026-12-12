# A4 (finding 1): dispatch one call down, in an owner-only callee that takes the open value from the entry.
(id = "A4", way = "dispatch: in an owner-only callee of the entry", finding = "1", expect = :refuse,
 package = raw"""
module MR_PA4
using TraitWorld
@enforce_fully_typed @trait_module
export total
conv(x) = 0
conv(x::Float64) = "a float"
step(acc::Int, x) = acc + conv(x)
function total(v::Vector{T})::Int where {T}
    acc = 0
    for x in v
        acc = step(acc, x)
    end
    return acc
end
end
""",
 program = raw"""
module MR_ProgA4; using ..MR_PA4; main(args::Vector{String}) = total([1.0 * length(args)]); end
""",
 check = (:fully_typed, :MR_ProgA4))
