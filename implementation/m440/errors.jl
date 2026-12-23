# m440 (E-856): the message of a field's failed bound names the type, the field and the trait.      errors.jl
using TraitWorld
@trait Q
struct HT end; struct Fi{T<:Q} end; struct Node{T}; v::Union{Nothing,Fi{T}}; end; struct W{T}; i::Int; n::Vector{Node{T}}; end
abstract type AF{T<:Q} end; struct Fs{T} <: AF{T} end; struct NS{T}; s::Fs{T}; end; struct D{T<:Q} end
msg(f) = try f(); "no error" catch e; sprint(showerror, e) end
mk(T) = Node{T}(nothing)
bad = 0
for (n, f, want) in (("direct", () -> D{HT}, "TypeError: in D, in T, expected T<:Q, got Type{HT}"),
        ("field", () -> Node{HT}, "TypeError: in Node, in field v, in Fi, in T, expected T<:Q, got Type{HT}"),
        ("constructor", () -> mk(HT), "TypeError: in Node, in field v, in Fi, in T, expected T<:Q, got Type{HT}"),
        ("in a vector", () -> Vector{Node{HT}}, "TypeError: in Node, in field v, in Fi, in T, expected T<:Q, got Type{HT}"),
        ("field's field", () -> W{HT}, "TypeError: in W, in field n, in Node, in field v, in Fi, in T, expected T<:Q, got Type{HT}"),
        ("supertype's bound", () -> NS{HT}, "TypeError: in NS, in field s, in AF, in T, expected T<:Q, got Type{HT}"))
    m = replace(msg(f), "Main." => ""); global bad += m != want; println(rpad(n, 20), m, m == want ? "  right" : "  WRONG")
end
exit(bad == 0 ? 0 : 1)
