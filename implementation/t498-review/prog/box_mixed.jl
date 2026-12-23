# The differences left by erase.jl on the corrected library are calls that pass a box beside a plain member or to several methods.
# The same with no chain in the signatures, on the library before the stage.
using TraitWorld
module P
using TraitWorld
export Er, A, B, er
@trait Er begin; @default_dynamic; er(s::Self)::Int; end
struct A; end; struct B; end
er(::A) = 1; er(::B) = 2
@implement Er A; @implement Er B
end
using .P
f(x, y::Er) = 1
f(x::Er, y::Er) = 2
g(xs::Er...) = 1
g(x, y::Er) = 3
h(x::Union{S,Nothing}) where {S<:Er} = 1
h(x::Er, ys::Er...) = 3
b = Dynamic{Er}(A())
for (n, c) in ["f(B(), box)" => () -> f(B(), b), "f(B(), A())" => () -> f(B(), A()), "g(box, box)" => () -> g(b, b), "g(A(), A())" => () -> g(A(), A()), "h(box)" => () -> h(b), "h(A())" => () -> h(A())]
    println(rpad(n, 14), try c() catch e; string(nameof(typeof(e)), e isa MethodError && occursin("ambiguous", sprint(showerror, e)) ? " (ambiguous)" : "") end)
end
