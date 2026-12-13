# The probes' base package: a function with a fallback, a set X with no method, a phantom-parameter type.
module GD
using Traits
@trait X
f(x) = :any
struct Tag{Z} end                       # Tag{Union{}}() is a value
for k in 1:40
    @eval struct $(Symbol(:B, k)){Z} end  # B1..B40, phantom: B_k{Int}() is a value
end
end
