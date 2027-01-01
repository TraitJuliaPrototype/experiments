# The counterexamples that the search found, as Julia programs on the build. The build has option A; what is asked of it is whether
# the program passes today's check and what the run does. The names of the model: X, op; here the traits of known.jl.
include("common.jl")
known = read(joinpath(@__DIR__, "known.jl"), String)
mod(match(r"mod\(\"\"\"(module Base0.*?\nend)\"\"\"\)"s, known)[1])
using .Base0
const U = Union{M,S}
v, vm = Vec{U}(M(), S()), Vec{M}(M(), M())
box(X, x) = Dynamic{X}(x)
println("--- against A: the smallest that the search found")
mod("""module P0
using TraitWorld, ..Base0
@enforce_fully_typed @trait_module
function beside(v::Vec{T}, x::T)::Vec{T} where {T}; Vec(v.a, x); end
function double(x::T)::T where {T <: Adds}; plus(x, x); end
end""")
tr("beside(Vec{M}(M(), M()), M())", () -> P0.beside(vm, M())); tr("beside(Vec{U}(M(), S()), S())", () -> P0.beside(v, S()))
tr("double(M())", () -> P0.double(M())); tr("double(Dynamic{Adds}(M()))", () -> P0.double(box(Adds, M())))
println("--- against B, C and D: an operation with the plain result `Self`, at a box")
mod("""module P1
using TraitWorld, ..Base0
@enforce_fully_typed @trait_module
function selfres(x::T)::Vec{T} where {T <: Again}; Vec(again(x), x); end
function direct(x::Dynamic{Again})::Vec{Dynamic{Again}}; Vec(again(x), x); end
end""")
tr("selfres(M())", () -> P1.selfres(M())); tr("selfres(Dynamic{Again}(M()))", () -> P1.selfres(box(Again, M())))
tr("direct(Dynamic{Again}(M())): no variable", () -> P1.direct(box(Again, M())))
println("--- against B without judging again: a narrower method comes later")
mod("""module P2
using TraitWorld, ..Base0
@enforce_fully_typed @trait_module
export g, f
function g(v::Vec{T})::T where {T}; v.a; end
function f(x::M, y::S)::Union{M,S}; g(Vec{Union{M,S}}(x, y)); end
end""")
using .P2
tr("f(M(), S()), before", () -> P2.f(M(), S()))
mod("""module P2later
using TraitWorld, ..Base0
import ..P2: g
@enforce_fully_typed @trait_module
@trait Mine begin both2(x::Mine, y::Self)::Self end        # a trait of its own makes the method its own
both2(x::M, y::M)::M = x
both2(x::S, y::S)::S = x
@implement Mine M; @implement Mine S
function g(v::Vec{T})::T where {T <: Mine}; both2(v.a, v.b); end
end""")
tr("f(M(), S()), after", () -> P2.f(M(), S()))
println("--- against C: the variable without a name and without a bound")
mod("""module P3
using TraitWorld, ..Base0
@enforce_fully_typed @trait_module
function pairup(v::Vec{<:Adds})::Adds; Vec(v.a, v.b).a; end
end""")
tr("pairup(Vec{U}(M(), S()))", () -> P3.pairup(v)); tr("pairup(Vec{M}(M(), M()))", () -> P3.pairup(vm))
mod("""module P3b
using TraitWorld, ..Base0
@enforce_fully_typed @trait_module
function same2(v::Vec{T})::Vec{T} where {T}; v; end
function handon(v::Vec{<:Adds})::Union{M,S}; same2(v).a; end
end""")
tr("handon(Vec{U}(M(), S())): right today", () -> P3b.handon(v))
println("--- against D: the annotation, and a union one level down")
mod("""module P4
using TraitWorld, ..Base0
@enforce_fully_typed @trait_module
export Col, both, ann
@trait Col begin both(c::Col)::Bool end
function yes(x::T, y::T)::Bool where {T}; true; end
function both(v::Vec{T})::Bool where {T}; yes(v.a, v.b); end
@implement Col Vec{T} where {T}
@enforce_concrete_only T function ann(c::T)::Bool where {T <: Col}; both(c); end
@enforce_concrete_only T function addc(v::Vec{T})::T where {T <: Adds}; plus(v.a, v.b); end
end""")
tr("ann(Vec{M}(M(), M()))", () -> P4.ann(vm)); tr("ann(Vec{U}(M(), S()))", () -> P4.ann(v))
tr("addc(Vec{M}(M(), M()))", () -> P4.addc(vm)); tr("addc(Vec{U}(M(), S()))", () -> P4.addc(v))
println("--- a value's type forgotten at a field that is not typed")
mod("""module P5
using TraitWorld, ..Base0, ..P4
@enforce_fully_typed @trait_module
struct Cell; held::Any; end
function put(v::Vec{Union{M,S}})::Cell; Cell(v); end
function look(c::Cell)::Bool; x = c.held; x isa Col ? both(x) : false; end
function through(v::Vec{Union{M,S}})::Bool; look(put(v)); end
end""")
tr("through(Vec{U}(M(), S()))", () -> P5.through(v)); tr("through(Vec{U}(M(), M()))", () -> P5.through(Vec{U}(M(), M())))
