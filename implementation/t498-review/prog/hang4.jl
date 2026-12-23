# The hanging definition of seed 3: at an abstract type with the library loaded (`abstract`), or at a trait (`trait`)
using TraitWorld
module P
using TraitWorld
export Sh, A, Ab
@trait Sh begin; ar(s::Self)::Int; end
abstract type Ab end; struct A <: Ab end
ar(::A) = 1
@implement Sh A
end
using .P
t = ARGS[1] == "abstract" ? "Ab" : "Sh"
println(t); flush(stdout)
if length(ARGS) > 1      # the type operation alone, with no method
    a = Core.eval(Main, Meta.parse("Tuple{V1,V1,V1} where {V1<:$t}")); b = Core.eval(Main, Meta.parse("Tuple{V4,V1,Type{V4}} where {V1<:$t, V2<:V1, A<:V3<:V1, A<:V4<:V3}"))
    println("typeintersect ", typeintersect(a, b)); exit()
end
Core.eval(Main, Meta.parse("f(x1::V1, x2::V1, x3::V1) where {V1<:$t} = 1"))
Core.eval(Main, Meta.parse("f(x1::V4, x2::V1, x3::Type{V4}) where {V1<:$t, V2<:V1, A<:V3<:V1, A<:V4<:V3} = 1"))
println("defined")
