# 520: an argument typed by a variable that bounds another argument's (`x::X`, `v::Vector{S}` with `S<:X`), at an erasing trait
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
say(n, f) = println(rpad(n, 78), try string(Base.invokelatest(f)) catch e; string(nameof(typeof(e))) end)
val(src) = say(src, () -> Core.eval(Module(), :(using Main.P, Main.TraitWorld; $(Meta.parse("begin $src end")))))
val("put!(v::Vector{S}, x::X) where {X<:Er, S<:X} = er(x); put!([A()], B())")
val("put2(x::X, v::Vector{S}) where {X<:Er, S<:X} = er(x); put2(A(), [A()])")
val("three(x::S, y::X, z::S) where {X<:Er, S<:X} = er(y); three(A(), B(), A())")
val("two(x::Union{S,Nothing}, y::X) where {X<:Er, S<:X} = er(y); two(A(), B())")
val("kw(v::Vector{S}, x::X; k = 1) where {X<:Er, S<:X} = er(x) + k; kw([A()], B(); k = 3)")
val("plain(v::Vector{S}, x::Er) where {S<:Er} = er(x); plain([A()], B())")
val("struct W{X<:Er,S<:X}; a::X; b::S; end; W(A(), A())")
val("struct W1{X<:Er}; a::X; end; W1(A())")
val("struct W2{X<:Er,S<:X}; a::X; b::Vector{S}; end; W2(A(), [A()])")
val("struct W3{X<:Er,S<:X}; a::X; b::S; c::S; end; W3(A(), B(), B())")
val("struct W4{X<:Er,S<:Er}; a::X; b::S; end; W4(A(), A())")
