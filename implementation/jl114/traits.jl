using TraitWorld
@trait X begin; end
struct S end; @implement X S
const T = X; const U = Union{X,S}; const V = Tuple{X}; const W = Tuple{Union{X,S}}
show1(n, x) = println(rpad(n, 62), x)
try1(f, a...) = try; repr(Base.invokelatest(f, a...)); catch e; string("raises ", typeof(e)); end
show1("Union{X,S} == X, isa Type{X}, typeof", (U == T, U isa Type{T}, typeof(U)))
show1("Type{X} <: DataType", Type{X} <: DataType)
@noinline k(::DataType) = :DataType; @noinline k(::Union) = :Union; @noinline k(::UnionAll) = :UnionAll
isdt(x::Type{X}) = x isa DataType
dis(x::Type{X}) = k(x)
nm(x::Type{X}) = x.name.name
abs1(x::Type{X}) = isabstracttype(x)
box(x::Type{X}) = Base.inferencebarrier(k)(x)
for (pol, o) in (("plain", identity),), f in (isdt, dis, box, abs1, nm)
  show1(string(f, ": inferred ", Base.infer_return_type(f, (Type{X},)), "; called at Union{X,S}, at X"), (try1(f, U), try1(f, X)))
end
through(r) = (x = r[]; x isa Type{X} ? (x isa DataType, isdt(x), dis(x)) : :no)
show1("through an Any that is tested for Type{X}", (try1(through, Ref{Any}(U)), try1(through, Ref{Any}(X))))
# the answer before and after the membership
struct R end; const UR = Union{X,R}
m(::Type{X}) = :of_X; m(::Type) = :other
@noinline call(t) = m(t)
a = call(UR); @eval @implement X R
b = Base.invokelatest(call, UR); @eval delete_membership(X, R); c = Base.invokelatest(call, UR)
show1("m(Union{X,R}) before, with, after the membership", (a, b, c))
# an operation that a trait takes at its own type
g(::Type{T}, x) where T<:X = T
show1("g(Union{X,S}, S())", try1(g, U, S()))
# type values as members
@trait C begin; end
@implement C Type{Tuple{Int}}
const P = Tuple{Q} where Q<:Int
show1("Tuple{Int} isa C, (Tuple{Q} where Q<:Int) isa C, isa Type{Tuple{Int}}", (Tuple{Int} isa C, P isa C, P isa Type{Tuple{Int}}))
show1("Type{Tuple{Int}} <: C", Type{Tuple{Int}} <: C)
isc(x::Type{Tuple{Int}}) = x isa C
show1(string("isc: inferred ", Base.infer_return_type(isc, (Type{Tuple{Int}},)), "; called at P"), try1(isc, P))
@trait D2 begin; end
@implement D2 Type{X}
show1("X isa D2, Union{X,S} isa D2, Type{X} <: D2", (X isa D2, U isa D2, Type{X} <: D2))
isd(x::Type{X}) = x isa D2
show1("isd called at Union{X,S}", try1(isd, U))
