# Gate (finding 512, review of m440; compiler §4.8): a parameter given is not asked, whichever object it is: a union built
# again, a UnionAll with another variable, a component of a union given. So inference's own `Type{X}` asks nothing of `X`.
# It fails on m440 1730ae0a5e and on its merge with m368, with internal errors of inference.
#     julia --project=<TraitWorld> n216_given_equal_type.jl
# project: TraitWorld
using TraitWorld; @trait Q; struct HT; x::Int; end; struct Never; end; struct Fi{T<:Q}; x::T; end
struct Node{T}; v::Union{Nothing,Fi{T}}; end; struct AK{T}; u::Union{Missing,T}; end
struct Mx{S,T}; s::S; w::Fi{T}; end
fails = 0; row(n, ok) = (println(ok ? "PASS " : "FAIL ", n); ok || (global fails += 1); nothing)
ok(f) = try Base.invokelatest(f); true catch e; e isa TypeError ? false : rethrow() end
row("never a member, promote_type", ok(() -> Base.return_types(x -> Base.promote_type(typeof(x.w), Nothing), (Mx{<:Any,Never},))))
row("never a member, a union", ok(() -> Base.return_types(x -> Union{Nothing,typeof(x.w)}, (Mx{<:Any,Never},))))
@implement Q HT
const F2 = Union{Nothing,Fi{HT}}; const NN = Node{HT}
delete_membership(Q, HT)
row("a union made as a member, given after the end", ok(() -> AK{F2}))
row("a union built again, given after the end", ok(() -> Core.apply_type(AK, Union{Nothing,NN})))
row("still asked: Node{HT}", !ok(() -> Core.apply_type(Node, HT)))
row("still asked inside a parameter: Vector{Node{HT}}", !ok(() -> Vector{Core.apply_type(Node, HT)}))
fails == 0 || (println("n216_given_equal_type: FAILED"); exit(1))
println("n216_given_equal_type: OK")
