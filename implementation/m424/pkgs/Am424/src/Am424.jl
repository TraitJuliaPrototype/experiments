module Am424   # m424: the set, a type bounded by it, a member, and an abstract type that may join
using TraitWorld
export Q, AT, Foo, Mem
@trait Q
abstract type AT end
struct Foo{T<:Q}; v::T; end
struct Mem; x::Int; end
@implement Q Mem
end
