# K31 (finding 480): K22 in an inner constructor
(id = "K31", way = "K22 in an inner constructor", finding = "ne9's review, 480", expect = :refuse,
 package = raw"""
module N9_K31
using TraitWorld
@enforce_fully_typed @trait_module
export k31
struct P; x::Int; P(a::Tuple{Vararg{Int}}) = (length((1, a...)) > 2 ? push!(Int[], "x")[1] : 1; new(1)); end
export P
k31(x::Int)::Int = x
end
""",
 program = raw"""
module N9_ProgK31; using ..N9_K31; main(args::Vector{String}) = k31(length(args)); end
""",
 check = (:holds, "try N9_K31.P((1, 2)); true catch e; !(e isa MethodError) end"))
