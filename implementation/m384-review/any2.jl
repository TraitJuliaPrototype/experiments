using TraitWorld
@trait Foo2{} begin end
@implement Foo2 Any
f(x) = 0; f(x::Foo2) = 1
println("Any <: Foo2: ", Any <: Foo2, "; Int <: Foo2: ", Int <: Foo2, "; f(1) = ", f(1))
