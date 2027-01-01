# project: TraitWorld
# Gate (traits §5.5, compiler §4.10; E-1032, finding 1250): a type, as a value, is in `All{X,Y}` where it is in X and in Y, by `isa` asked and compiled, for dispatch,
# and in the meet with a kind.
using TraitWorld
@trait X begin; end
@trait Y <: X begin; end
@trait Z begin; end
@trait Late begin; end
@implement Y Type{Int}
@implement Z Type{Int}
@implement X Type{String}
@implement Z Type{Vector}                                           # a type value that is a `UnionAll`
@implement Y Type{Vector}
const both = Any[All{X,Y}, All{Y,Z}, All{X,Z}, All{X,DataType}, All{Y,Type}, All{X,Late}, All{Z,UnionAll}]
const parts = Dict{Any,Any}(All{X,Y} => (X, Y), All{Y,Z} => (Y, Z), All{X,Z} => (X, Z), All{X,DataType} => (X, DataType), All{Y,Type} => (Y, Type), All{X,Late} => (X, Late), All{Z,UnionAll} => (Z, UnionAll))
const vals = Any[Int, String, Vector, Float64, Union{Int,String}, Union{}, X, 1, "a"]
isin(v, t) = v isa t
for t in both                                                       # compiled for the type
    @eval $(Symbol(:in_, hash(t)))(v) = v isa $t
end
meth(::All{X,Y}) = :xy; meth(::Any) = :other
late(::All{X,Late}) = :member; late(::Any) = :other
dyn(r) = meth(r[])
known() = (Int isa All{X,Y}, meth(Int), late(Int))
table(n) = for t in both, v in vals
    want = v isa parts[t][1] && v isa parts[t][2]
    c = getfield(@__MODULE__, Symbol(:in_, hash(t)))
    @assert isin(v, t) === want && c(v) === want && isa(v, t) === want "$n: $v in $t should be $want; asked $(isin(v, t)), compiled $(c(v))"
    want && @assert v isa typeintersect(parts[t]...) && typeof(v) !== Union{} && Core.Typeof(v) <: t "$n: $v, $t"
    for K in (DataType, UnionAll, Type, Any, Tuple)                # the meet with a kind
        want && v isa K && @assert v isa typeintersect(K, t) && v isa typeintersect(t, K) && (v,) isa typeintersect(Tuple{K}, Tuple{t}) "$n: $v is in $K and in $t, not in $(typeintersect(K, t))"
    end
end
table("first")
@assert known() === (true, :xy, :other) && dyn(Ref{Any}(Int)) === :xy && dyn(Ref{Any}(String)) === :other && dyn(Ref{Any}(Vector)) === :xy
@implement Late Type{Int}
Base.invokelatest(table, "a member more"); @assert @invokelatest(known()) === (true, :xy, :member)
delete_membership(Late, Type{Int}); delete_membership(Y, Type{Int})
Base.invokelatest(table, "two taken back"); @assert @invokelatest(known()) === (false, :other, :other) && @invokelatest(dyn(Ref{Any}(Int))) === :other
println("n441_a_type_value_is_in_an_intersection: OK")
