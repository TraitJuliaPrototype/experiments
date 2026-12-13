# U4 (the review of FT-T1; traits §10.6, rule 10): a fully typed module's method of `convert` within the identity's
# declaration `convert(::Type{T}, x::T)::T` that returns another type. Refused at the module's end.
(id = "U4", way = "a fully typed convert(::Type{Foo}, ::Foo) returning another type", finding = "FT-T1 review", expect = :refuse,
 package = raw"""
module MR_PU4
using TraitWorld
@enforce_fully_typed @trait_module
export FooU4, BarU4
struct FooU4; end
struct BarU4; end
Base.convert(::Type{FooU4}, x::FooU4) = BarU4()
end
""",
 check = (:holds, "false"))
