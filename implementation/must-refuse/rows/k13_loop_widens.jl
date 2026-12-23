# K13 (findings 380, 355: another owner's call typed at the constants its caller knows): an index that is a constant at a loop's first turn only: t[i] at the second is a String
(id = "K13", way = "an index that is a constant at a loop's first turn only: t[i] at the second is a String", finding = "ne9, 380", expect = :refuse, deviation = "T-215",
 package = raw"""
module N9_K13
using TraitWorld
@enforce_fully_typed @trait_module
export k13
function k13(x::Int)::Int
    t = (x, "a")
    v = Int[]
    i = 1
    while i < 3
        push!(v, t[i])
        i += 1
    end
    return length(v)
end
end
""",
 program = raw"""
module N9_ProgK13; using ..N9_K13; main(args::Vector{String}) = k13(length(args)); end
""",
 check = (:holds, "try N9_K13.k13(1); true catch e; !(e isa MethodError) end"))
