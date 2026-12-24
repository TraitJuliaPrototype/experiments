# CF18 (chk4): an operation at the type, at a variable bounded by the trait
(id = "CF18", way = "an operation at the type, at a variable bounded by the trait", finding = "chk4", expect = :pass, deviation = "T-247",
 package = raw"""
module N_CF18
using TraitWorld
@enforce_fully_typed @trait_module
export Cell, Col
@trait Cell begin
Base.tryparse(::Type{Self}, s::String)::Union{Self, Nothing}
end
@implement Cell Int
@implement Cell Float64
export g
function g(v::Vector{T}, s::String)::Bool where {T <: Cell}
x = tryparse(T, s)
x === nothing && return false
push!(v, x)
return true
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF18, :(g(Int[], "1"))); Core.eval(N_CF18, :(g(Float64[], "x"))); true; catch; false; end"""))
