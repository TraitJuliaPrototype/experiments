"A checked module with a trait, a member in it, and an entry that leaves a call to run time at `Any` (gate n294)."
module Settled
using TraitWorld
@enforce_fully_typed @trait_module check = bounds
export Bag, kinds, Held, items
public told
@trait Bag begin
    items(b::Bag)::Vector{String}
end
struct Held; xs::Vector{String}; end
@implement Bag Held begin
    items(h) = h.xs
end
shown(e) = sprint(showerror, e)
"a method at the trait: its code at `Held` is compiled ahead, at the module's end"
function told(b::Bag)::String
    try; return items(b)[1]; catch e; return shown(e); end
end
function kinds(v::Vector{T})::Int where {T}
    seen = Set{T}()
    for x in v; push!(seen, x); end
    return length(seen)
end
end
