# Probe P8 (rule 8a): an older set X8 with a method of an older function at it, an older type M8, and a struct H8 whose
# bottom instance H8{Union{}} holds no value (its field is of type Union{}).
module Q8D
using Traits
@trait X8
k(x) = :any
k(::X8) = :x8
struct M8 end
struct H8{Z}
    x::Z
end
end
