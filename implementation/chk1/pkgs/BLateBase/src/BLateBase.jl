# chk1, gate n252: a later plain package that adds methods of the functions of Base's that were read, for its own type
module BLateBase
struct My; x::Int; end
Base.iterate(v::Vector{My}) = "no pair"
Base.iterate(p::Pair{My, V}, s = 1) where {V} = nothing
end
