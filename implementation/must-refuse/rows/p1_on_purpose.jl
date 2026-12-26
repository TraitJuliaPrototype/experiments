# P1: no false refusal. A method that raises on purpose where a type test fails, and returns within at the narrowed
# type: the stand-in's `Union{}` is a raise on purpose (it raises at the bound too), and the branch at `Int` is within.
(id = "P1", way = "no false refusal: a raise on purpose beside a narrowed branch", finding = "4 (second bullet)", expect = :pass, deviation = "T-285",
 package = raw"""
module MR_OwnP1
using TraitWorld
@enforce_fully_typed @trait_module
export onlyint
function onlyint end
@declare onlyint(::Type{T}, x)::T where {T}
end
module MR_PkP1
using TraitWorld
import ..MR_OwnP1
@enforce_fully_typed @trait_module
struct Mine; v::Int; end
MR_OwnP1.onlyint(::Type{T}, m::Mine) where {T} = T === Int ? m.v : error("only Int")
end
""",
 check = (:holds, "MR_OwnP1.onlyint(Int, MR_PkP1.Mine(3)) === 3"))
