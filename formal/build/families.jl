# E-1033: a later method at a trait whose result is not the argument's type; and families of plain and of checked methods.
# The build has option A: it shows which programs pass today and what they give, not what option C would say.
include("common.jl")
known = read(joinpath(@__DIR__, "known.jl"), String)
mod(match(r"mod\(\"\"\"(module Base0.*?\nend)\"\"\"\)"s, known)[1])
using .Base0
const U = Union{M,S}
v, vm = Vec{U}(M(), S()), Vec{M}(M(), M())
println("--- the later method gives an `M` where the wider one promises the argument's own type")
mod("""module Q1
using TraitWorld, ..Base0
@enforce_fully_typed @trait_module
export keep
function keep(x::T)::T where {T}; x; end
function pairit(x::T)::Vec{T} where {T}; Vec(keep(x), x); end
end""")
tr("pairit(S()), before", () -> Q1.pairit(S()))
mod("""module Q1later
using TraitWorld, ..Base0
import ..Q1: keep
@enforce_fully_typed @trait_module
@trait Mine begin both2(x::Mine, y::Self)::Self end
both2(x::M, y::M)::M = x
both2(x::S, y::S)::S = x
@implement Mine M; @implement Mine S
function keep(x::Mine)::M; M(); end
end""")
tr("pairit(S()), after", () -> Q1.pairit(S()))
mod("""module Q2
using TraitWorld, ..Base0
@enforce_fully_typed @trait_module
function keep(x::T)::T where {T}; x; end
function pairit(x::T)::Vec{T} where {T}; Vec(keep(x), x); end
function keep(x::Adds)::M; M(); end
end""")
tr("pairit(S()), both in one module", () -> Q2.pairit(S())); tr("pairit(M()), both in one module", () -> Q2.pairit(M()))
mod("""module Q2b
using TraitWorld, ..Base0
@enforce_fully_typed @trait_module
function keep(x::Adds)::M; M(); end
function keep(x::T)::T where {T}; x; end
function pairit(x::T)::Vec{T} where {T}; Vec(keep(x), x); end
end""")
tr("pairit(S()), the wide method written last", () -> Q2b.pairit(S()))
mod("""module Q2c
using TraitWorld, ..Base0
@enforce_fully_typed @trait_module
function keep(x::T)::T where {T}; x; end
function pairit(x::T)::Vec{T} where {T}; Vec(keep(x), x); end
function keep(x::S)::M; M(); end
end""")
tr("pairit(S()), the later method at one type", () -> Q2c.pairit(S()))
mod("""module Q2d
using TraitWorld, ..Base0
@enforce_fully_typed @trait_module
export keep
function keep(x::T)::T where {T}; x; end
function pairit(x::T)::Vec{T} where {T}; Vec(keep(x), x); end
function keep(x::S)::M; M(); end
end""")
mod("""module Q2e
using TraitWorld, ..Base0
@enforce_fully_typed @trait_module
function keep(x::T)::T where {T}; x; end
function keep(x::S)::M; M(); end
function pairit(x::T)::Vec{T} where {T <: Adds}; Vec(keep(x), x); end
end""")
tr("pairit(S()), bounded by a trait", () -> Q2e.pairit(S()))
println("--- a family whose method is plain, as Base's are, and a checked caller at the trait")
mod("""module Plain
using ..Base0
both(v::Vec{T}) where {T} = v.a
end""")
mod("""module Q3
using TraitWorld, ..Base0
import ..Plain: both
@trait Col begin both(x::Col)::Any end
@implement Col Vec{T} where {T}
export Col
end""")
mod("""module Q4
using TraitWorld, ..Base0, ..Q3
import ..Plain: both
@enforce_fully_typed @trait_module
function usetwo(c::Col)::Any; both(c); end
end""")
tr("Vec{U} isa Col", () -> v isa Q3.Col); tr("usetwo(Vec{M}(M(), M()))", () -> Q4.usetwo(vm)); tr("usetwo(Vec{U}(M(), S()))", () -> Q4.usetwo(v))
