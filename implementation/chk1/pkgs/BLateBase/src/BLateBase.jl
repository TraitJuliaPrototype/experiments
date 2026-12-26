# chk1, gate n252: a later plain package that adds methods of Base's functions for its own type: of one Base declares, and of one that was read
module BLateBase
struct My; x::Int; end
Base.iterate(v::Vector{My}) = "no pair"
Base.isassigned(v::Vector{My}, i::Int) = "no answer"
Base.iterate(p::Pair{My, V}, s = 1) where {V} = nothing
end
