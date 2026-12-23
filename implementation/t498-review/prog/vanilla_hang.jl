# A MethodError's message at chained signatures, with no trait and no TraitWorld: does Julia's own typeintersect end?
abstract type Er end; struct A <: Er end; struct B <: Er end
f(x1::V5, x2::V5; k = 0) where {V1, V1<:V2<:Real, V3<:Er, V4<:V3, V5<:V2} = 1
f(x1::Union{V4,Nothing}, x2::V1, x3::V4) where {V1<:Er, V2<:V1, V3<:V1, V4<:V3} = 2
f(x1::Union{V3,Nothing}) where {A<:V1<:Er, V2<:V1, V3<:Er} = 3
for args in Any[([A()], B(), [B()]), (1, 2, 3)]
    println(args); flush(stdout)
    try f(args...) catch e; println("  ", length(sprint(showerror, e))); flush(stdout) end
end
