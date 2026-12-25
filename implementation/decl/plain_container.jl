# decl, a limit of the repair of 887 (README): a plain module's array without `size`, read by a checked package. one.sh plain_container.jl limit
using TraitWorld
module P; export Vec; struct Vec{T} <: AbstractVector{T}; a::Vector{T}; end; end
module A; using TraitWorld
@enforce_fully_typed @trait_module
export f, H
struct H{T}; v::AbstractVector{T}; end
function f(h::H{T})::Int where {T}
return length(h.v)
end
end
try
include_string(Main, "module U\nusing TraitWorld, ..A, ..P\n@enforce_fully_typed @trait_module\ngo()::Int = f(H{Int}(Vec{Int}([1])))\nend")
println("U passes")
catch e; println("U refused: ", first(sprint(showerror, e), 700)); end
try println(Base.invokelatest(() -> U.go())) catch e; println("run: ", first(sprint(showerror, e), 200)) end
