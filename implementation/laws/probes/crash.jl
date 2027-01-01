# 1253: code that could not make W{Type{Type{X}}} is kept when X gets that member. The last line ends the session.
using TraitWorld
@trait X; struct W{T<:X} end
r(f) = try f() catch e; nameof(typeof(e)) end
f() = W{Type{Type{X}}}
g() = Type{X} isa X
println("before: ", (r(f), r(g)), ", the edges of f's code: ", Base.method_instance(f, ()).cache.edges)
@implement X Type{Type{X}}
println("after:  g ", r(g), ", asked fresh ", Type{X} isa X); flush(stdout)
println("        f ", r(f))
