# F6B (finding 6, probes V1, V2, V4): no false refusal. Another package's declared function, the module's own, and a
# declared result that names the variable, each called at a value of an unbounded variable.
(id = "F6B", way = "no false refusal: declared functions called at an unbounded variable", finding = "6 (V1, V2, V4)", expect = :pass,
 package = raw"""
module MR_OwnF6B
using TraitWorld
@enforce_fully_typed @trait_module
export tag, keepv
@declare tag(x)::String
tag(x) = "a"
@declare keepv(x::T)::T where {T}
keepv(x::T) where {T} = x
end
module MR_PF6B
using TraitWorld
import ..MR_OwnF6B
@enforce_fully_typed @trait_module
export tagfirst, tagfirst2, renew!
@declare tag2(x)::String
tag2(x) = "b"
function tagfirst(v::Vector{T})::String where {T}; return MR_OwnF6B.tag(v[1]); end
function tagfirst2(v::Vector{T})::String where {T}; return tag2(v[1]); end
function renew!(v::Vector{T})::Vector{T} where {T}; v[1] = MR_OwnF6B.keepv(v[1]); return v; end
end
""",
 program = raw"""
module MR_ProgF6B
using ..MR_PF6B
main(args::Vector{String}) = length(tagfirst(args)) + length(tagfirst2([1])) + length(renew!(args))
end
""",
 check = (:fully_typed, :MR_ProgF6B))
