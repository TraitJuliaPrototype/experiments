# As Lm384, with a constructor that is only called with a tuple that may hold `nothing`: every instance of it has a type
# with no hash, one of them at a stand-in (the shape of Rm384).
module Tm384
using TraitWorld
@enforce_fully_typed @trait_module
export Col, clen, total, rows
@trait Col{T} begin
    T = eltype(Self)
    clen(c::Col)::Int
end
@implement Col{T} Vector{T} where {T} begin
    clen(c) = length(c)
end
const Tag = Tuple{Union{Int,Nothing},Int}
struct Tagged{C}
    col::C
    n::Int
end
Tagged(c::C, tag::Tag) where {C<:Col} = Tagged{C}(c, clen(c) + tag[2])
function rows(c::C, tags::Vector{Tag})::Int where {C<:Col}; Tagged(c, tags[1]).n; end
total(v::Vector{Int}, tags::Vector{Tag})::Int = Tagged(v, tags[1]).n
precompile(total, (Vector{Int}, Vector{Tag}))
end
