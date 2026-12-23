# K40 (finding 455): a recursive call with a literal whose every run raises: a call of a frame that is still inferred is not read at constants
(id = "K40", way = "a recursive call with a literal whose every run raises: a call of a frame that is still inferred is not read at constants", finding = "ne9, 455", expect = :refuse, deviation = "455",
 package = raw"""
module N9_K40
using TraitWorld
@enforce_fully_typed @trait_module
export k40
mutable struct Rec; n::Int; s::String; end
export Rec
o(r::Rec, s::Symbol, n::Int)::Nothing = n == 0 ? (setproperty!(r, s, "one"); nothing) : o(r, :n, n - 1)
function k40(x::Int)::Int
    o(Rec(1, "a"), :s, 5)
    return 0
end
end
""",
 program = raw"""
module N9_ProgK40; using ..N9_K40; main(args::Vector{String}) = k40(length(args)); end
""",
 check = (:holds, "try N9_K40.k40(1); true catch e; !(e isa MethodError) end"))
