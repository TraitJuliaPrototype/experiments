# t527 (E-911): the predicate's probe table. For `r.x::T` at a declared type V: the type inferred and the pairs whose absence the code records, against
# what the rule says: what no membership can bring is left out with no edge; what one could is left out with its pair's edge; what cannot be recorded stays.
using TraitWorld
@trait Q; @trait P{T}; @trait R
struct A; v::Int; end; struct B; v::Int; end; struct C; v::Int; end; struct W{T}; v::T; end; struct U; v::Int; end
@implement Q A; @implement P{Int} A; @implement P{Char} C
mutable struct Hx{V}; x::V; end
const ROWS = [ # V, T, the type, the pairs
 (Union{A,B}, Q, A, [(B, Q)], "a part that could join: recorded"),
 (Union{Nothing,A}, Q, A, [(Nothing, Q)], "nothing, which may join too: recorded"),
 (Union{A,B}, Union{Q,B}, Union{A,B}, [], "nothing left out"),
 (Union{A,B}, A, A, [], "no set"),
 (Any, Q, Q, [], "the meet is the set"),
 (Union{A,B}, Union{Q,R}, A, [(B, Q), (B, R)], "two sets: both pairs"),
 (Union{A,C}, P{Int}, Union{A,C}, [], "in the set at another parameter: not final, stays"),
 (Union{A,B}, P{Int}, A, [(B, P)], "in the set at no parameter: recorded"),
 (Tuple{Union{A,B},Int}, Tuple{Q,Int}, Tuple{A,Int}, [(B, Q)], "a tuple's element: recorded"),
 (Union{Tuple{A,Int},Tuple{B,Int}}, Tuple{Q,Int}, Tuple{A,Int}, [(B, Q)], "a tuple left out by a set: recorded"),
 (Union{Tuple{A,Int},Tuple{B,Char}}, Tuple{Q,Int}, Tuple{A,Int}, [], "a tuple left out by another element: no edge"),
 (Union{Tuple{A},Tuple{B,B}}, Tuple{Q}, Tuple{A}, [], "a tuple left out by its length: no edge"),
 (Union{Tuple{A,A},Tuple{C,B}}, Tuple{P{Int},Q}, Tuple{A,A}, [(B, Q)], "one element not final, the other recorded: left out"),
 (Union{Tuple{A,Int},Tuple{C,Int}}, Tuple{P{Int},Int}, Union{Tuple{A,Int},Tuple{C,Int}}, [], "its element not final: stays"),
 (Tuple{Vararg{Union{A,B}}}, Tuple{Vararg{Q}}, Tuple{Vararg{A}}, [(B, Q)], "a tail: recorded"),
 (Tuple{Vararg{Union{A,B}}}, Tuple{Q,Q}, Tuple{A,A}, [(B, Q)], "a tail at a length: recorded"),
 (Union{Nothing,Vector{A}}, Vector{<:Q}, Vector{A}, [], "a container that no membership reaches"),
 (Union{Vector{A},Vector{B}}, Vector{<:Q}, Union{Vector{A},Vector{B}}, [], "a container's parameter: not recorded, stays"),
 (Vector{<:Union{A,B}}, Vector{<:Q}, Vector{<:Union{A,B}}, [], "a bound that grows: stays"),
 (Union{Type{A},Type{B}}, Type{<:Q}, Union{Type{A},Type{B}}, [], "type values: stays"),
 (Union{W{Int},A}, Q, A, [(W{Int}, Q)], "a parametric type: recorded")]
function pairs_of(ci)
    out = Set{Any}(); e = ci.edges
    for i in 1:length(e)-1
        s = e[i+1]; (e[i] === 0 && s isa Type) || continue; u = Base.unwrap_unionall(s)
        u isa DataType && u.parameters[1] === typeof(Core.implements) && push!(out, string(s))
    end
    return out
end
let bad = 0
    for (V, T, rt, ps, what) in ROWS
        f = Core.eval(Main, :(r -> r.x::$T)); precompile(f, (Hx{V},))
        ci = only(Base.specializations(only(methods(f)))).cache; got = ci.rettype; e = pairs_of(ci)
        ok = got == rt && length(e) == length(ps) && all(p -> any(s -> occursin("$(p[1])", s) && occursin(string(Base.unwrap_unionall(p[2]).name.name), s), e), ps)
        bad += !ok; println(rpad(what, 62), ok ? "right" : "WRONG: $got $(collect(e)), wanted $rt $ps")
    end
    println("wrong ", bad, " of ", length(ROWS))
end
