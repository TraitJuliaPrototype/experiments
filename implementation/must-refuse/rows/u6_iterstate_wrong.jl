# U6 (the review of FT-T1; traits §10.6): the owner declares a state type that `iterate` does not return. The membership's
# check compares `iterstate` with what `iterate(c)` infers: refused.
(id = "U6", way = "an owner's iterstate that iterate does not return", finding = "FT-T1 review", expect = :refuse,
 package = raw"""
module MR_PU6
using TraitWorld
@enforce_fully_typed @trait_module
export ItU6
struct ItU6; end
Base.iterate(::ItU6)::Union{Nothing, Tuple{Float64, Int}} = (1.0, 1)
Base.iterate(::ItU6, s::Int)::Union{Nothing, Tuple{Float64, Int}} = s > 2 ? nothing : (1.0, s + 1)
Base.eltype(::Type{ItU6}) = Float64
TraitWorld.iterstate(::Type{ItU6}) = Float64
@implement Iterable{Float64} ItU6
end
""",
 check = (:holds, "!(MR_PU6.ItU6 <: Iterable)"))
