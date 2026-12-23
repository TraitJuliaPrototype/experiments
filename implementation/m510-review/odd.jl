# m510-review (E-894): shapes at the edges of the stage's rules, each a statement and the answer wanted.    odd.jl
using TraitWorld
ans(f) = try Base.invokelatest(f) catch e; e isa TypeError ? :raises : e isa StackOverflowError ? :overflow : nameof(typeof(e)) end
const T0 = time(); bad = 0
show1(n, r, w) = (isequal(r, w) || (global bad += 1); println(rpad(n, 78), isequal(r, w) ? "right" : "WRONG: $r, wanted $w"); flush(stdout))
macro at(n, e, w); :(show1($n, ans(() -> $(esc(e))), $w)); end
# 1. an instance whose bound names a variable the match does not pin
@trait Q; @trait R; @trait PB{E<:R}; struct HT end; struct HU end; struct Fi{T<:Q}; x::Int; end; struct Node{T}; v::Union{Nothing,Fi{T}}; end
@implement PB{T} Vector{T} where {T}
@at "Vector{HT} <: PB, HT not in R" Vector{HT} <: PB false
@at "Vector <: PB, where Vector{HT} is not" Vector <: PB false
@at "Vector{T} where T<:HT <: PB" (Vector{T} where {T<:HT}) <: PB false
@at "Vector{HT} meets PB" typeintersect(Vector{HT}, PB) Union{}
@at "Union{Vector{HT},Int} <: Union{PB,Int}" Union{Vector{HT},Int} <: Union{PB,Int} false
# 2. a positive answer that rests on a field's bound, taken back
@trait Co{E}; struct W{T} end
@implement Co{Node{T}} W{T} where {T}
neg() = W{HT} <: Co; negi() = W{HT}() isa Co
@at "a field's bound in an instance, before" neg() false
@at "the same, isa" negi() false
@implement Q HT
pos() = W{HT} <: Co; posi() = W{HT}() isa Co; late() = W{HT} <: Co
@at "after Q HT, the code before it" neg() true
@at "the same, isa" negi() true
@at "after Q HT" pos() true
@at "the same, isa" posi() true
w = Base.get_world_counter(); delete_membership(Q, HT)
@at "Q HT taken back: code that folded true" pos() false
@at "the same, isa" posi() false
@at "code that folded false, then true" neg() false
# 3. an application without a cached type that asks itself through an entry
@trait S1; @trait S2{E<:S1}; struct Wr{T} end
@implement S1 Wr{T} where {T<:S2}
@implement S2{Wr{Wr{T}}} Wr{T} where {T}
@at "a bound that asks itself, wider each time" Wr{HT} <: S2 :overflow
@at "and again" Wr{HT} <: S2 :overflow
@at "the state after it: a bound that fails" Fi{HU} :raises
@trait C1; @trait C2{E<:C1}; struct Wc{T} end
@implement C1 Wc{T} where {T<:C2}
@implement C2{Wc{T}} Wc{T} where {T}
@at "a bound that asks itself, the same" Wc{HT} <: C2 false
@at "the state after it: a bound that fails" Fi{HU} :raises
# 4. a type made in a meet reaches no one as if applied
h1(::Type{T}, y::Fi{T}) where {T} = y.x
@at "the meet at a type that is in no set" string(typeintersect(Tuple{Type{HU},Any}, Tuple{Type{T},Fi{T}} where {T})) == "Tuple{Type{HU}, Fi{HU}}" true
@at "Fi{HU} still raises" Fi{HU} :raises
@at "Vector{Fi{HU}} still raises" Vector{Fi{HU}} :raises
@at "Node{HU} still raises" Node{HU} :raises
@at "Base.return_types through the meet" Base.return_types(h1, (Type{HU}, Any)) == Any[Int] true
k1(::Type{T}, y::Fi{T}) where {T} = (z = Vector{Fi{T}}(undef, 2); length(z))
const BOX = Ref{Any}(1)
@at "a body that applies the type of the meet" k1(HU, BOX[]) :MethodError
@at "Base.return_types of it, no internal error" (Base.return_types(k1, (Type{HU}, Any)); 1) 1
@at "the type out of a match" (m = Base._methods_by_ftype(Tuple{typeof(k1),Type{HU},Any}, -1, Base.get_world_counter())[1]; string(m.spec_types)) "Tuple{typeof(k1), Type{HU}, Fi{HU}}"
@at "code_typed at it" (length(code_typed(k1, (Type{HU}, Any)))) 1
println("wrong ", bad)
