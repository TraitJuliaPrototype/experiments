# P1: an image's set S, a method at S, and patterns bounded by S as members of S (the rule leaves them out at
# activation). Each pattern also covers its bottom instance (the bounded variable at Union{}), a type that existed
# before the image. (FT-L: GD.Holder{Z}, whose bottom instance holds no value, added.)
module GP1
using Traits, GD
@trait S
GD.f(::S) = :s
const DECLARED = Any[]
for p in (Vector{Z} where Z<:S, GD.Tag{Z} where Z<:S, Type{Z} where Z<:S, Core.Dynamic{Z} where Z<:S, GD.Holder{Z} where Z<:S)
    try
        Traits.declare_membership(p, S, @__MODULE__)
        push!(DECLARED, p)
    catch e
        println(stderr, "GP1: refused ", p, ": ", sprint(showerror, e))
    end
end
end
