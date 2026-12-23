# m424 (E-793, finding 442): a method that asks a membership through its diagonal variable, `k(::Type{T}, x::T) where T`
# at (Q, HT(1)), and names no set: what dispatch answers before a membership, with it, and once it has ended.
using TraitWorld
@trait Q
struct HT; x::Int; end
t(f) = try repr(Base.invokelatest(f)) catch e; string(nameof(typeof(e))) end
k(::Any, ::Any) = 0
k(::Type{T}, x::T) where {T} = 1
only1(::Type{T}, x::T) where {T} = 1
b(x) = Base.inferencebarrier(x)
row(p) = println(rpad(p, 8), "compiled ", t(() -> k(Q, HT(1))), "  dynamic ", t(() -> k(b(Q), b(HT(1)))), "  one method ", t(() -> only1(b(Q), b(HT(1)))), "  convert ", t(() -> convert(b(Q), b(HT(1)))), "  isa ", t(() -> HT(1) isa Q))
row("none"); @implement Q HT
row("member"); delete_membership(Q, HT)
row("ended"); @implement Q HT
row("again")
