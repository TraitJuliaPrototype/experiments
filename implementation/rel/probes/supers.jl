# A type whose declared supertype names a set: `ShapeList <: AbstractVector{Shape}`. The questions name no set, and a membership decides them. Compiled before and after the membership comes and goes.
using TraitWorld
show1(w, xs...) = println(rpad(w, 64), join(xs, "  "))
@trait Shape; struct Circle end
abstract type Box{T} end; struct ShapeBox <: Box{Shape} end
isbox(x) = x isa (Box{T} where T>:Circle)
put(b::Box{T}, x::T) where T = :fits; put(b, x) = :other
both(b, x) = put(b, x)
bothr(r, s) = put(r[], s[])
tt(x, y) = (x, y) isa (Tuple{Box{T},T} where T)
row() = (isbox(ShapeBox()), both(ShapeBox(), Circle()), bothr(Ref{Any}(ShapeBox()), Ref{Any}(Circle())), tt(ShapeBox(), Circle()))
fresh() = (ShapeBox() isa (Box{T} where T>:Circle), put(ShapeBox(), Circle()), (ShapeBox(), Circle()) isa (Tuple{Box{T},T} where T))
show1("before", row(), Base.invokelatest(fresh))
@implement Shape Circle
show1("Circle in Shape: compiled, asked fresh", row(), @eval(fresh()), @eval((ShapeBox() isa (Box{T} where T>:Circle), (ShapeBox(), Circle()) isa (Tuple{Box{T},T} where T))))
U = Union{ShapeBox, Box{T} where T>:Circle}
show1("the union of ShapeBox and Box{>:Circle} is one type with it", Base.same_type(U, Box{T} where T>:Circle), U)
delete_membership(Shape, Circle)
show1("after the removal: compiled, asked fresh", row(), @eval((ShapeBox() isa (Box{T} where T>:Circle), (ShapeBox(), Circle()) isa (Tuple{Box{T},T} where T))))
