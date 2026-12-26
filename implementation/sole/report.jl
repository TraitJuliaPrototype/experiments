# what `check_fully_typed` prints of a module that passes, one that reads Julia's code, and one refused
using TraitWorld, TraitTables
show(stdout, MIME("text/plain"), check_fully_typed(TraitTables.TableCore)); println("\n")
module Bad
using TraitWorld
@warn_not_fully_typed @trait_module
export least, f
least(v::Vector{T}) where {T} = first(sort(v))
f(x::T) where {T <: Real} = x + 1
end
r = check_fully_typed(Bad); show(stdout, MIME("text/plain"), r); println("\n", isfullytyped(r))
