# t527 (E-911): every place found where a type is narrowed by an empty meet with a set. Each program is compiled before
# the memberships (`@implement Q B` and the others below), run again after them, and compared with a copy defined after.
#     narrow.jl [trial]      `trial`: with the fix of the review made in the session (trial527.jl's)
using TraitWorld
@trait Q; @trait R0; @trait P{T}; @trait Late
struct A; v::Int; end; struct B; v::Float64; end; struct C; v::Int; end; struct D; v::Int; end; struct E; v::Int; end; struct F; v::Int; end
abstract type Ab end; struct A2 <: Ab; v::Int; end; struct B2 <: Ab; v::Float64; end; abstract type Ab2 end; struct C2 <: Ab2; v::Float64; end
struct W{T}; v::T; end
@implement Q A
@implement Q A2
@implement P{Int} A
@implement P{Float64} B
mutable struct Hold; q::Q; end; struct HoldI; q::Q; end; struct HU; u::Union{A,B}; end; struct HAb; u::Ab; end; struct HC; u::Union{A,Ab2}; end
struct H5; u::Union{A,B,C,D,E,F}; end; struct HW; u::Union{A,W{Float64}}; end; struct HT; t::Union{Type{A},Type{B}}; end
mutable struct Tup; t::Tuple{Union{A,B},Int}; end; mutable struct Tup2; t::Tuple{Union{A,B},Union{A,B}}; end; mutable struct TupU; t::Union{Tuple{A,Int},Tuple{B,Int}}; end
mutable struct TupV; t::Tuple{Vararg{Union{A,B}}}; end; mutable struct TupN; t::Tuple{Tuple{Union{A,B},Int},Int}; end; mutable struct TupS; t::Union{Tuple{A,Int},Tuple{B,String}}; end
mutable struct HV; t::Vector{<:Union{A,B}}; end; mutable struct HVU; t::Union{Vector{A},Vector{B}}; end; mutable struct NT; t::@NamedTuple{a::Union{A,B}, b::Int}; end
val(x::Q) = x.v; sink(@nospecialize(x::Q)) = nothing; isq(@nospecialize(x::Q)) = true; isq(@nospecialize(x)) = false
wval(x::T) where {T<:Q} = x.v; vval(xs::Q...) = xs[1].v
@noinline semi(x, k) = (y = x::Q; k > 3 ? y.v : y)
@noinline semi2(x, k) = (y = (x::Q)::Union{A,B,C,D,E,F}; k > 3 ? y.v : nothing)
Base.@nospecializeinfer @inline late(@nospecialize(x)) = (x::Q).v
Base.@nospecializeinfer @inline asq(@nospecialize(x)) = x::Q
@eval mk(x) = $(Expr(:new, :HoldI, :x))
@eval mkm(x) = $(Expr(:new, :Hold, :x))
global gq::Q = A(1)
@trait Src begin; pick(::Self)::Q; end
struct S1; u::Union{A,B}; end
@implement Src S1 begin; pick(s::S1) = s.u::Q; end
second(a, b) = b
const O = "HU(B(2.5))"
const SRC = [
 "one type, typeassert" => ("(x) -> (x::Q).v", "B(2.5)"),
 "one type, declared result" => ("function NAME(x)::Q; x; end", "B(2.5)"),
 "one type, a field" => ("(x) -> HoldI(x).q.v", "B(2.5)"),
 "one type, a call" => ("(x) -> val(x)", "B(2.5)"),
 "one type, new" => ("(x) -> mk(x).q.v", "B(2.5)"),
 "typeassert" => ("(h) -> (h.u::Q).v", O),
 "typeassert, only its test" => ("(h) -> (h.u::Q; 7)", O),
 "typeassert, then the value" => ("(h) -> (y = h.u; y::Q; y.v)", O),
 "declared result" => ("function NAME(h)::Q; h.u; end", O),
 "typed local" => ("function NAME(h); local y::Q = h.u; y.v; end", O),
 "typed local, captured" => ("function NAME(h); local y::Q = A(1); g = () -> (y = h.u); g(); y.v; end", O),
 "convert" => ("(h) -> convert(Q, h.u).v", O),
 "convert, or nothing" => ("(h) -> convert(Union{Nothing,Q}, h.u).v", O),
 "stored in a field" => ("(h) -> HoldI(h.u).q.v", O),
 "stored by new" => ("(h) -> mk(h.u).q.v", O),
 "stored by new, mutable" => ("(h) -> mkm(h.u).q.v", O),
 "stored by setfield" => ("(h) -> (k = Hold(A(1)); k.q = h.u; k.q.v)", O),
 "setfield! itself" => ("(h) -> setfield!(Hold(A(1)), :q, h.u).v", O),
 "swapfield!" => ("(h) -> (k = Hold(A(1)); swapfield!(k, :q, h.u); k.q.v)", O),
 "modifyfield!" => ("(h) -> modifyfield!(Hold(A(1)), :q, second, h.u)[2].v", O),
 "replacefield!" => ("(h) -> (k = Hold(A(1)); replacefield!(k, :q, A(1), h.u); k.q.v)", O),
 "a global" => ("(h) -> (global gq = h.u; gq.v)", O),
 "a global, the assignment's value" => ("(h) -> (global gq = h.u).v", O),
 "setglobal!" => ("(h) -> setglobal!(Main, :gq, h.u).v", O),
 "a vector's element" => ("(h) -> (v = Q[A(1)]; v[1] = h.u; v[1].v)", O),
 "push!" => ("(h) -> (v = Q[]; push!(v, h.u); v[1].v)", O),
 "a comprehension" => ("(v) -> Q[x for x in v][1].v", "Union{A,B}[B(2.5)]"),
 "a call" => ("(h) -> val(h.u)", O),
 "a call, then the value" => ("(h) -> (y = h.u; sink(y); y.v)", O),
 "a predicate, then the value" => ("(h) -> (y = h.u; isq(y) ? y.v : -1)", O),
 "a predicate, its else" => ("(h) -> (y = h.u; isq(y) ? -1 : y.v)", O),
 "a call, where T<:Q" => ("(h) -> wval(h.u)", O),
 "a call, Q..." => ("(h) -> vval(h.u, h.u)", O),
 "invoke" => ("(h) -> invoke(val, Tuple{Q}, h.u)", O),
 "invoke, where T<:Q" => ("(h) -> invoke(wval, Tuple{Q}, h.u)", O),
 "an opaque closure" => ("(h) -> (Base.Experimental.@opaque (x::Q) -> x.v)(h.u)", O),
 "isa" => ("(h) -> (y = h.u; y isa Q ? y.v : -1)", O),
 "isa, its else" => ("(h) -> (y = h.u; y isa Q ? -1 : y.v)", O),
 "not isa, return" => ("(h) -> (y = h.u; y isa Q || return -1; y.v)", O),
 "isa, or nothing" => ("(h) -> (y = h.u; y isa Union{Nothing,Q} ? y.v : -1)", O),
 "isa of both" => ("(h) -> (y = h.u; (y isa Q && y isa Union{A,B}) ? y.v : -1)", O),
 "typeof under" => ("(h) -> (y = h.u; typeof(y) <: Q ? y.v : -1)", O),
 "a branch" => ("(b) -> (y = b ? A(1) : B(2.5); (y::Q).v)", "false"),
 "ifelse" => ("(b) -> (Core.ifelse(b, A(1), B(2.5))::Q).v", "false"),
 "a branch, an inlined assert" => ("(b) -> late(b ? A(1) : B(2.5))", "false"),
 "a branch, an inlined assert, the field outside" => ("(b) -> asq(b ? A(1) : B(2.5)).v", "false"),
 "a branch of stores, an inlined assert" => ("(b) -> asq(b ? W(A(1)) : B(2.5)) isa B", "false"),
 "many types, typeassert" => ("(h) -> (h.u::Q).v", "H5(B(2.5))"),
 "many types, a constant argument" => ("(h) -> semi(h.u, 5)", "H5(B(2.5))"),
 "many types, a constant argument, asserted twice" => ("(h) -> semi2(h.u, 5)", "H5(B(2.5))"),
 "many types, inlined" => ("(h) -> late(h.u)", "H5(B(2.5))"),
 "a tuple" => ("(r) -> (r.t::Tuple{Q,Int})[1].v", "Tup((B(2.5), 1))"),
 "a tuple, converted" => ("(r) -> convert(Tuple{Q,Int}, r.t)[1].v", "Tup((B(2.5), 1))"),
 "a tuple made here" => ("(h) -> ((h.u, 1)::Tuple{Q,Int})[1].v", O),
 "a tuple of two" => ("(r) -> (t = r.t::Tuple{Q,Q}; t[1].v + t[2].v)", "Tup2((B(2.5), A(1)))"),
 "a tuple in a tuple" => ("(r) -> (r.t::Tuple{Tuple{Q,Int},Int})[1][1].v", "TupN(((B(2.5), 1), 1))"),
 "a union of tuples" => ("(r) -> (r.t::Tuple{Q,Int})[1].v", "TupU((B(2.5), 1))"),
 "a union of tuples, disjoint too" => ("(r) -> (r.t::Tuple{Q,Union{Int,String}})[1].v", "TupS((B(2.5), \"\"))"),
 "a tuple with a tail" => ("(r) -> (r.t::Tuple{Vararg{Q}})[1].v", "TupV((B(2.5), A(1)))"),
 "a tuple with a tail, at a length" => ("(r) -> (r.t::Tuple{Q,Q})[1].v", "TupV((B(2.5), A(1)))"),
 "a tuple, isa" => ("(r) -> (t = r.t; t isa Tuple{Q,Int} ? t[1].v : -1)", "Tup((B(2.5), 1))"),
 "a tuple, isa, its else" => ("(r) -> (t = r.t; t isa Tuple{Q,Int} ? -1 : t[1].v)", "Tup((B(2.5), 1))"),
 "a named tuple" => ("(r) -> (r.t::NamedTuple{(:a,:b),<:Tuple{Q,Int}}).a.v", "NT((a = B(2.5), b = 1))"),
 "vectors, an abstract element" => ("(r) -> (r.t::Vector{<:Q})[1].v", "HV(B[B(2.5)])"),
 "a union of vectors" => ("(r) -> (r.t::Vector{<:Q})[1].v", "HVU(B[B(2.5)])"),
 "a union of vectors, isa" => ("(r) -> (t = r.t; t isa Vector{<:Q} ? t[1].v : -1)", "HVU(B[B(2.5)])"),
 "type values" => ("(h) -> (h.t::Type{<:Q}) === B", "HT(B)"),
 "type values, where" => ("(h) -> (h.t::(Type{T} where T<:Q)) === A", "HT(B)"),
 "a set with a parameter" => ("(h) -> (h.u::P{Int}).v", O),
 "a set with a parameter, any" => ("(h) -> (h.u::(P{T} where T<:Integer)).v", O),
 "a family" => ("(h) -> (h.u::Q).v", "HW(W(2.5))"),
 "an abstract part" => ("(h) -> (h.u::Q).v", "HC(C2(2.5))"),
 "abstract field, typeassert" => ("(h) -> (h.u::Q).v", "HAb(B2(2.5))"),
 "abstract field, isa" => ("(h) -> (y = h.u; y isa Q ? y.v : -1)", "HAb(B2(2.5))"),
 "set argument, a union asserted" => ("(r) -> ((r[]::Q)::Union{A,B}).v", "Ref{Any}(B(2.5))"),
 "a union asserted, then the set" => ("(r) -> ((r[]::Union{A,B})::Q).v", "Ref{Any}(B(2.5))"),
 "two sets" => ("(h) -> ((h.u::R0)::Q).v", O),
 "an intersection" => ("(h) -> (h.u::Core.All{Q,R0}).v", O),
 "a Dict's value" => ("(d) -> (d[1]::Q).v", "Dict{Int,Union{A,B}}(1 => B(2.5))"),
 "get with a default" => ("(d) -> (get(d, 1, nothing)::Union{Nothing,Q}).v", "Dict{Int,Union{A,B}}(1 => B(2.5))"),
 "Union with nothing" => ("(r) -> (x = r[]; x === nothing ? 0 : (x::Q).v)", "Ref{Union{Nothing,A,B}}(B(2.5))"),
 "an operation's result" => ("(s) -> pick(s).v", "S1(B(2.5))"),
 "a constant" => ("() -> (CB::Q).v", ""),
 "caught" => ("(h) -> try (h.u::Q).v catch; -1 end", O),
]
filter!(x -> x[1] != get(ENV, "SKIP", ""), SRC)      # (a program that crashes the base)
const CB = B(2.5)
ask(f, a) = try Base.invokelatest(f, a...) catch e; nameof(typeof(e)) end
const N = Ref(0); def(s) = (N[] += 1; eval(Meta.parse(replace(s, "NAME" => "f$(N[])"))))
args() = Any[a == "" ? () : (eval(Meta.parse(a)),) for (_, (_, a)) in SRC]
fs = [try def(s) catch e; println("NOT DEFINED ", n, ": ", sprint(showerror, e)[1:min(end, 200)]); nothing end for (n, (s, _)) in SRC]; as = args()
before = [(ask(f, a); global gq = A(1); ask(f, a)) for (f, a) in zip(fs, as)]
global gq = A(1)
@implement Q B
@implement Q B2
@implement Q C2
@implement R0 B
@implement Q W{T} where {T}
delete_membership(P, B); @implement P{Int} B
let bad = 0
    for (i, (n, (s, _))) in enumerate(SRC)
        fs[i] === nothing && continue
        o = ask(fs[i], as[i]); global gq = A(1); w = ask(def(s), as[i]); global gq = A(1); bad += o !== w
        println(rpad(n, 50), rpad("before: $(before[i])", 28), o === w ? "right: $o" : "WRONG after: $o, wanted $w"); flush(stdout)
    end
    println("wrong ", bad, " of ", count(!isnothing, fs))
end
