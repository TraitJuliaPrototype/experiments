# chk1-review: a fully typed package that makes no assumption and uses one that does; `srt` rests on Base's undeclared sort.
module RUse
using TraitWorld, RShim
@enforce_fully_typed @trait_module
export u1, u2, srt, viagen
function u1(x::T)::T where {T}; return inbody(x)
end
function u2(x::T)::Int where {T}; return handed(x)
end
function viagen(x::Int)::Int; return ingen(x)
end
function srt(v::Vector{T})::Vector{T} where {T}; return sort(v)
end
end
