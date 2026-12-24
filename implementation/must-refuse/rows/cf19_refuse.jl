# CF19 (chk4): the same, its result taken for a member
(id = "CF19", way = "the same, its result taken for a member", finding = "chk4", expect = :refuse,
 package = raw"""
module N_CF19
using TraitWorld
@enforce_fully_typed @trait_module
export Cell, Col
@trait Cell begin
Base.tryparse(::Type{Self}, s::String)::Union{Self, Nothing}
end
@implement Cell Int
@implement Cell Float64
export g
function g(::Type{T}, s::String)::T where {T <: Cell}
return tryparse(T, s)
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF19, :(g(Int, "1"))); Core.eval(N_CF19, :(g(Int, "x"))); true; catch; false; end"""))
