# m424-review (E-819): the error of an application that asks again against a first application's.   errors.jl
using TraitWorld
@trait Q
struct HT; x::Int; end
struct Foo{T<:Q} end
abstract type AF{T<:Q} end
struct Su{T} <: AF{T} end
struct Se{A,B<:Q,C<:Union{B,Int}} end
struct Bar{T<:Vector{<:Q}} end
struct L{T>:HT} end
const Al{T} = Vector{Foo{T}}
const Pa = Se{Int}
const cases = (() -> Foo{HT}, () -> Su{HT}, () -> Se{Int,HT,HT}, () -> Bar{Vector{HT}}, () -> L{Q}, () -> Al{HT}, () -> Pa{HT,HT}, () -> Vector{Foo{T}} where T<:HT, () -> Dict{HT,Su{HT}})
m(c) = try string(Base.invokelatest(c)) catch e; sprint(showerror, e) end
a = m.(cases); @implement Q HT; made = m.(cases); delete_membership(Q, HT); z = m.(cases); n = 0
for k in eachindex(cases); a[k] == z[k] || (global n += 1; println("DIFFERS\n  first: ", a[k], "\n  again: ", z[k])); println("  ", made[k], " | ", a[k]); end
println("errors: ", n, " differ")
