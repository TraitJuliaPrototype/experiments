# The probes' base package: a function with a fallback, a set X with no method, a phantom-parameter type.
module GD
using Traits
@trait X
f(x) = :any
struct Tag{Z} end                       # Tag{Union{}}() is a value
struct Holder{Z}; x::Z; end            # Holder{Union{}} holds no value (FT-L: its pattern stays left out)
@trait X4                               # FT-L P4: a set of an earlier image, which GP4's set joins
struct V4 end
struct W4 end
@trait X6                               # FT-L P6: a set with a method of GD's at it
h(x) = :any
h(::X6) = :x6
for k in 1:40
    @eval struct $(Symbol(:B, k)){Z} end  # B1..B40, phantom: B_k{Int}() is a value
end
end
