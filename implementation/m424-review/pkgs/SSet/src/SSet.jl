module SSet   # m424-review (E-824): a set, a function with a method at it, and types whose bounds name it
using TraitWorld
export Q, kk, kt, Box, D
@trait Q
kk(y) = 1; kk(y::Q) = 2
@noinline kt(@nospecialize y::Type) = 1; @noinline kt(@nospecialize y::Type{<:Q}) = 2
struct Box; v::Any; end
struct D{T<:Union{Nothing,Q},S<:Q}; end
end
