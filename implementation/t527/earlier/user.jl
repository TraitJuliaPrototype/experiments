# m510-review (E-893): the programs in which a user meets finding 527 (a type test that inference narrowed, then a type joins the set)
# and its neighbours. Each function runs before the membership (`@implement Q B`), as in a session where the declaration was forgotten,
# and again after it. The answer wanted after is that of a function defined after.
using TraitWorld
@trait Q; struct A; v::Int; end; struct B; v::Float64; end; abstract type Ab end; struct A2 <: Ab; v::Int; end; struct B2 <: Ab; v::Float64; end
@implement Q A
@implement Q A2
mutable struct Hold; q::Q; end; struct HoldI; q::Q; end; struct HU; u::Union{A,B}; end; struct HAb; u::Ab; end
val(x::Q) = x.v
const SRC = [
 "one type, typeassert" => ("(x) -> (x::Q).v", "B(2.5)"),
 "one type, declared result" => ("function NAME(x)::Q; x; end", "B(2.5)"),
 "one type, typed local" => ("function NAME(x); local y::Q = x; y.v; end", "B(2.5)"),
 "one type, a field" => ("(x) -> HoldI(x).q.v", "B(2.5)"),
 "one type, a field set" => ("(x) -> (h = Hold(A(1)); h.q = x; h.q.v)", "B(2.5)"),
 "one type, a call" => ("(x) -> val(x)", "B(2.5)"),
 "union field, typeassert" => ("(h) -> (h.u::Q).v", "HU(B(2.5))"),
 "union field, declared result" => ("function NAME(h)::Q; h.u; end", "HU(B(2.5))"),
 "union field, typed local" => ("function NAME(h); local y::Q = h.u; y.v; end", "HU(B(2.5))"),
 "union field, stored in a field" => ("(h) -> HoldI(h.u).q.v", "HU(B(2.5))"),
 "union field, stored by setfield" => ("(h) -> (k = Hold(A(1)); k.q = h.u; k.q.v)", "HU(B(2.5))"),
 "union field, a call" => ("(h) -> val(h.u)", "HU(B(2.5))"),
 "union field, isa" => ("(h) -> (y = h.u; y isa Q ? y.v : -1)", "HU(B(2.5))"),
 "union field, not isa" => ("(h) -> (y = h.u; y isa Q || return -1; y.v)", "HU(B(2.5))"),
 "union by a branch" => ("(b) -> (y = b ? A(1) : B(2.5); (y::Q).v)", "false"),
 "union element" => ("(v) -> (v[1]::Q).v", "Union{A,B}[B(2.5)]"),
 "a push to a vector of the set" => ("(h) -> (v = Q[]; push!(v, h.u); v[1].v)", "HU(B(2.5))"),
 "a comprehension" => ("(v) -> Q[x for x in v][1].v", "Union{A,B}[B(2.5)]"),
 "convert" => ("(h) -> convert(Q, h.u).v", "HU(B(2.5))"),
 "abstract field, typeassert" => ("(h) -> (h.u::Q).v", "HAb(B2(2.5))"),
 "abstract field, declared result" => ("function NAME(h)::Q; h.u; end", "HAb(B2(2.5))"),
 "abstract field, isa" => ("(h) -> (y = h.u; y isa Q ? y.v : -1)", "HAb(B2(2.5))"),
 "set argument, a union asserted" => ("(r) -> ((r[]::Q)::Union{A,B}).v", "Ref{Any}(B(2.5))"),
 "Any, typeassert" => ("(r) -> (r[]::Q).v", "Ref{Any}(B(2.5))"),
 "Dict value of a union" => ("(d) -> (d[1]::Q).v", "Dict{Int,Union{A,B}}(1 => B(2.5))"),
 "Union with nothing" => ("(r) -> (x = r[]; x === nothing ? 0 : (x::Q).v)", "Ref{Union{Nothing,A,B}}(B(2.5))"),
 "get with a default" => ("(d) -> (get(d, 1, nothing)::Union{Nothing,Q}).v", "Dict{Int,Union{A,B}}(1 => B(2.5))"),
]
ask(f, a) = try Base.invokelatest(f, a) catch e; nameof(typeof(e)) end
const N = Ref(0); def(s) = (N[] += 1; eval(Meta.parse(replace(s, "NAME" => "f$(N[])"))))
fs = [def(s) for (_, (s, _)) in SRC]; as = [eval(Meta.parse(a)) for (_, (_, a)) in SRC]
before = [(ask(f, a); ask(f, a)) for (f, a) in zip(fs, as)]
@implement Q B
@implement Q B2
let bad = 0
    for (i, (n, (s, _))) in enumerate(SRC)
        o = ask(fs[i], as[i]); w = ask(def(s), as[i]); bad += o !== w
        println(rpad(n, 36), rpad("before: $(before[i])", 24), o === w ? "right" : "WRONG after: $o, wanted $w")
    end
    println("wrong ", bad, " of ", length(SRC))
end
