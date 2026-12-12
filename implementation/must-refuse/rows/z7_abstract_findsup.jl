# Z7 (the review of FT-S3, hole 2): the stop narrows the declared result by Julia's cached result of the one method
# `findsup` returns, which is `invoke`'s lookup. At an argument type that is abstract and no set (a field typed
# `AbstractVector{Int}`), other methods take the call too: here a loaded plain `ndims(::PV7) = 2`, within the declared
# `Int`. Inference of `ndims` at the field gives `Int` (two methods); the stop gives the generic method's cached
# `Const(1)`, so the branch to `g7(x)`, a call no method takes, is dead in the check and live at a `PV7`. MR_PZ7P puts
# the generic method's instance at `AbstractVector{Int}` in Julia's cache, as any code that infers the call does.
(id = "Z7", way = "the stop narrows by findsup's one method at an abstract argument (cache primed)", finding = "FT-S3 review, hole 2", expect = :refuse,
 package = raw"""
module MR_PZ7S
export PV7
struct PV7 <: AbstractVector{Int} end
Base.size(::PV7) = (0,)
Base.getindex(::PV7, i::Int) = 0
Base.ndims(::PV7) = 2
end
module MR_PZ7P
struct Hp; a::AbstractVector{Int}; end
probe(h::Hp) = ndims(h.a)
precompile(probe, (Hp,))
end
module MR_PZ7
using TraitWorld, ..MR_PZ7S
@enforce_fully_typed @trait_module
export dims7
struct H7; a::AbstractVector{Int}; end
g7(s::String) = 1
function dims7(x::Int)::Int
    h = H7(x > 0 ? [x] : PV7())
    return ndims(h.a) == 1 ? 1 : g7(x)
end
end
""",
 check = (:holds, "false"))
