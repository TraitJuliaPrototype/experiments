# A fully typed package as a user writes it: its check, at the module's end, makes instances of its methods at the
# library's stand-ins, and the image leaves them out.
module Lm384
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
struct Padded{C}
    col::C
    n::Int
end
Padded(c::C, pad::Tuple) where {C<:Col} = Padded{C}(c, clen(c) + 1)
function rows(c::C)::Int where {C<:Col}; Padded(c, (1, 1)).n; end      # the check reads the constructor at a stand-in
total(v::Vector{Int})::Int = Padded(v, (1, 1)).n
precompile(total, (Vector{Int},))
end
