# U3 (the review of FT-T1; traits §10.6, rule 10): the union of `IteratorSize`'s results is closed only if no package
# adds a value: a fully typed module declares its own subtype of `Base.IteratorSize` and returns it for its type. Outside
# the declared union: refused at the module's end.
(id = "U3", way = "a new subtype of Base.IteratorSize returned for a package's type", finding = "FT-T1 review", expect = :refuse,
 package = raw"""
module MR_PU3
using TraitWorld
@enforce_fully_typed @trait_module
export WU3
struct WU3; end
struct ChunkedU3 <: Base.IteratorSize; end
Base.iterate(::WU3)::Union{Nothing, Tuple{Int, Int}} = (1, 1)
Base.iterate(::WU3, s::Int)::Union{Nothing, Tuple{Int, Int}} = s > 2 ? nothing : (s, s + 1)
Base.IteratorSize(::Type{WU3}) = ChunkedU3()
end
""",
 check = (:holds, "false"))
