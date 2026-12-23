# K9 (findings 380, 355: another owner's call typed at the constants its caller knows): a raise on purpose in a branch the constant does not select, beside a raise of a MethodError it does
(id = "K9", way = "a raise on purpose in a branch the constant does not select, beside a raise of a MethodError it does", finding = "ne9, 380", expect = :refuse, reason = "every run raises", deviation = "T-215",
 package = raw"""
module N9_K9A
using TraitWorld
@enforce_fully_typed @trait_module
export Rec, put
mutable struct Rec; n::Int; s::String; end
function put(r::Rec, s::Symbol, v::String)
    s === :zz && throw(ArgumentError(string("no ", s, r.n)))
    println(devnull, r.n)
    setproperty!(r, s, v)
    return nothing
end
end
module N9_K9
using TraitWorld, ..N9_K9A
@enforce_fully_typed @trait_module
export k9
function k9(x::Int)::Int
    r = Rec(x, "a")
    put(r, :n, "one")
    return 0
end
end
""",
 program = raw"""
module N9_ProgK9; using ..N9_K9; main(args::Vector{String}) = k9(length(args)); end
""",
 check = (:holds, "try N9_K9.k9(1); true catch e; !(e isa MethodError) end"))
