module RCol   # m424-review: a set, and a type whose bound is another parameter; it names no set
using TraitWorld
export Q, Col, Foo
@trait Q
struct Col{E,V<:AbstractVector{<:E}}; v::V; end
struct Foo{T<:Q}; v::T; end
end
