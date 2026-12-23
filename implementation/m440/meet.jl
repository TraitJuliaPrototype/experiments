# m440, finding 501: a method whose signature applies a bound type to its variable, `f(::Type{T}, ::Fi{T}) where T`, called
# with a value inference does not know, compiled while `HT` is no member of `Q`.      meet.jl [apply]
using TraitWorld
@trait Q
struct HT; x::Int; end; struct Fi{T<:Q}; x::T; end; struct Node{T}; v::Fi{T}; end
h(::Type{T}, y::Fi{T}) where {T} = 1
const B = Ref{Any}(2)
g(x::HT) = h(HT, B[])
m() = typeintersect(Tuple{Type{T},Fi{T}} where T, Tuple{Type{HT},Any})
"apply" in ARGS && try Node{HT} catch; end
println("meet with no member:      ", m()); println("inferred: ", Base.infer_return_type(g, Tuple{HT})); flush(stdout)
println("call: ", try g(HT(1)) catch e; typeof(e) end); flush(stdout)
@implement Q HT
println("meet with a member:       ", m()); flush(stdout)
B[] = Fi{HT}(HT(1)); println("call: ", try g(HT(1)) catch e; typeof(e) end)
g2(x::HT) = h(HT, B[]); println("a new caller: ", try g2(HT(1)) catch e; typeof(e) end)
