module PkA
using TraitWorld
@enforce_fully_typed @trait_module
export f
function f(io::IO)::Int
return get(io, :compact, false) ? 1 : haskey(io, :k) ? 3 : 2
end
end
