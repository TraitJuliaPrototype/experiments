# project: TraitWorld
# Gate (compiler §7.1; E-1020, findings 1219 and 1258): a tuple that holds a type is a `Tuple{DataType}`, of no `Tuple{Ty,Int}` at a trait `Ty` with `Type{Int}` for a
# member. A declared result is asked place by place: `(Int, 1)` passes and `(Float64, 1)` is refused, at a known receiver, at the trait, from a box, at a declared function and
# after a union's test. The value keeps its places' declared types, and the declared result stays what the bounds check reads.
using TraitWorld
fails = 0; ok(c, what) = (c || (global fails += 1; println("WRONG ", what)); c)
module M
using TraitWorld
@trait_module
export nm, nx, nu, P, Q, V, mk, Ty, Nx, df
@trait Ty begin; nm(x::Ty)::String; end
struct S1; end; nm(::S1) = "S1"; @implement Ty S1
nm(::Type{Int})::String = "Int"; @implement Ty Type{Int}
@trait Nx begin
    nx(x::Nx)::Tuple{Ty,Int}
    nu(x::Nx)::Union{Nothing,Tuple{Ty,Int}}
    nn(x::Nx)::Tuple{Tuple{Ty},Int}
    nv(x::Nx)::Tuple{Vararg{Ty}}
end
struct P; x::Any; end; nx(p::P) = (p.x, 1); nu(p::P) = p.x === nothing ? nothing : (p.x, 1); nn(p::P) = ((p.x,), 1); nv(p::P) = (p.x, p.x); @implement Nx P
struct Q; x::Any; end; nx(p::Q) = (p.x, 1); nu(p::Q) = (p.x, 1); nn(p::Q) = ((p.x,), 1); nv(p::Q) = (); @implement Nx Q
struct C; end; nx(::C) = (Int, 1); nu(::C) = (Int, 1); nn(::C) = ((Int,), 1); nv(::C) = (Int,); @implement Nx C
struct W; end; nx(::W) = (Float64, 1); nu(::W) = nothing; nn(::W) = ((Int,), 1); nv(::W) = (); @implement Nx W     # never right, and accepted: inference says `Tuple{DataType,Int}`
mk()::Vector{Nx} = Nx[C(), P(Int), Q(Int)]
@declare df(x::Nx)::Tuple{Ty,Int}
const GIVES = Ref{Any}(Int); df(x::Nx) = (GIVES[], 1)
const OPS = (nx = nx, nu = nu, nn = nn, nv = nv)
for o in (:nx, :nu, :nn, :nv)
    @eval begin
        $(Symbol(:known_, o))(p::P) = $o(p)
        $(Symbol(:via_, o))(p::Nx) = $o(p)
        $(Symbol(:boxed_, o))(v::Vector{Nx}) = $o(v[1])
    end
end
name1(p::P) = nm(nx(p)[1])
name2(v::Vector{Nx}) = ((t, n) = nx(v[1]); nm(t))
name3(v::Vector{Nx}) = (r = nu(v[1]); r === nothing ? "" : nm(r[1]))
pair(v::Vector{Nx}) = nx(v[1]) isa Tuple{Ty,Int}      # Julia's own question keeps Julia's answer
const1() = nx(C())
const2() = nx(W())
const3() = (nx(W()); 1)
@trait Later begin; lt(x::Later)::String; end
struct S2; end; lt(::S2) = "S2"; @implement Later S2
@trait Ly begin; ly(x::Ly)::Tuple{Later,Int}; end
struct R; x::Any; end; ly(p::R) = (p.x, 1); @implement Ly R
struct R2; x::Any; end; ly(p::R2) = (p.x, 1); @implement Ly R2
lknown(p::R) = ly(p)
lvia(p::Ly) = ly(p)
lboxed(v::Vector{Ly}) = ly(v[1])
end
ans(f, a...) = try; Base.invokelatest(f, a...) catch e; e end
bad(r) = r isa TypeError && r.func === :declared && occursin("ran the method", sprint(showerror, r))
box(x) = M.Nx[M.P(x), M.Q(1)]
for (o, mk) in ((:nx, x -> (x, 1)), (:nu, x -> (x, 1)), (:nn, x -> ((x,), 1)), (:nv, x -> (x, x)))
    k, v, b = (getglobal(M, Symbol(w, o)) for w in (:known_, :via_, :boxed_))
    for x in (Int, M.S1()); for (w, r) in (("known", ans(k, M.P(x))), ("at the trait", ans(v, M.P(x))), ("boxed", ans(b, box(x)))); ok(r === mk(x), "$o $w at $x: $(r isa Exception ? first(sprint(showerror, r), 200) : r)"); end; end
    for x in (Float64, 1.5, Integer); for (w, r) in (("known", ans(k, M.P(x))), ("at the trait", ans(v, M.P(x))), ("boxed", ans(b, box(x)))); ok(bad(r), "$o $w at $x is refused: $r"); end; end
end
ok(ans(M.known_nu, M.P(nothing)) === nothing && ans(M.boxed_nu, box(nothing)) === nothing, "a union's other part")
ok(ans(M.name1, M.P(Int)) == "Int" && ans(M.name2, box(Int)) == "Int" && ans(M.name3, box(Int)) == "Int" && ans(M.name2, box(M.S1())) == "S1", "the places read after the test")
ok(ans(M.const1) === (Int, 1) && ans(M.boxed_nx, M.Nx[M.C()]) === (Int, 1), "a constant")
ok(bad(ans(M.const2)) && bad(ans(M.boxed_nx, M.Nx[M.W()])) && ans(M.const3) === 1, "a wrong constant: $(ans(M.const2)), $(ans(M.const3))")
ok(ans(M.pair, box(Int)) === false && ans(M.pair, box(M.S1())) === true, "`isa` is Julia's")
# a trait that gets such a member after the code ran
ok(bad(ans(M.lknown, M.R(Int))) && bad(ans(M.lvia, M.R(Int))) && bad(ans(M.lboxed, M.Ly[M.R(Int), M.R2(1)])) && ans(M.lboxed, M.Ly[M.R(M.S2()), M.R2(1)]) === (M.S2(), 1), "before the membership")
@eval M begin; lt(::Type{Int}) = "Int"; @implement Later Type{Int}; end
ok(all(r -> r === (Int, 1), (ans(M.lknown, M.R(Int)), ans(M.lvia, M.R(Int)), ans(M.lboxed, M.Ly[M.R(Int), M.R2(1)]))), "after it, the code that ran: $(ans(M.lboxed, M.Ly[M.R(Int), M.R2(1)]))")
# a right loop over a vector of types, whose element type inference can not follow through the tuple
module V; using TraitWorld; using TraitWorld.BaseTraits: Iterable; @trait_module; const CT = Union{Type{Int},Type{String}}; names_(v::Vector{CT}) = (s = ""; for t in v; s *= string(t); end; s); at(c::Iterable) = (s = ""; for t in c; s *= string(t); end; s); end
ok(ans(V.names_, V.CT[Int, String]) == "Int64String" && ans(V.at, V.CT[Int, String]) == "Int64String", "a vector of types: $(ans(V.names_, V.CT[Int, String]))")
# in fully typed code the bounds check reads the declared result as it is written, and what passes runs
load(s) = try Base.with_logger(() -> include_string(Main, s), Base.CoreLogging.NullLogger()); "passes" catch e; while e isa LoadError; e = e.error; end; "refused: " * first(sprint(showerror, e), 500) end
const HEAD = "using TraitWorld\n@enforce_fully_typed @trait_module\nusing ..M: nm, nx, df, Nx, Ty\n"
for (m, s, f, a) in (("U2", "name(v::Vector{Nx})::String = (s = \"\"; for p in v; (t, n) = nx(p); s = string(s, nm(t)); end; s)", "IntIntInt", () -> M.mk()),
                     ("U3", "using TraitWorld.BaseTraits: Iterable\nname(c::Iterable{Ty})::Int = (n = 0; for t in c; n += ncodeunits(nm(t)); end; n)", 8, () -> M.Ty[Int, Int, M.S1()]),
                     ("U4", "name(v::Vector{Nx})::String = ((t, n) = df(v[1]); nm(t))", "Int", () -> box(Int)))
    r = load("module $m\n$(HEAD)public name\n$s\nend"); ok(r == "passes", "$m: $r") || continue
    x = Base.invokelatest(() -> ans(getglobal(Main, Symbol(m)).name, a())); ok(x == f, "$m runs: $(x isa Exception ? first(sprint(showerror, x), 300) : x)")
end
# a declared function's call, in fully typed code
M.GIVES[] = Float64; ok(bad(ans(U4.name, box(Int))), "a declared function's wrong value: $(ans(U4.name, box(Int)))"); M.GIVES[] = M.S1(); ok(ans(U4.name, box(Int)) == "S1", "its right value")
# a part of a union that has a `where` of its own (finding 1284: inference ended with an error at each of these)
module H
using TraitWorld
@trait_module
@trait Ty begin; nm(t::Ty)::String; end
nm(::Type{Int}) = "Int"; @implement Ty Type{Int}
@trait Src begin
    got(x::Src)::Union{Nothing,Tuple{T,Int} where T<:Ty}
    both(x::Src)::(Tuple{T,Union{Nothing,Tuple{S,T} where S<:Ty}} where T<:Ty)
    vec_(x::Src)::(Vector{T} where T<:Real)
    with(x::Src, y::S)::(Tuple{T,S} where T<:Real) where S
end
struct A; v::Any; end; got(x::A) = x.v; both(x::A) = x.v; vec_(x::A) = x.v; with(x::A, y) = x.v; @implement Src A
f(x::A) = got(x); g(x::A) = both(x); vf(x::Src) = got(x); vg(x::Src) = both(x)
bf(r) = vf(r[]); bg(r) = vg(r[])
h(x::A) = vec_(x); k(x::A) = with(x, 1); bh(r) = vec_(r[]::Src); bk(r) = with(r[]::Src, 1)
end
for (known, boxed, v, right) in ((H.f, H.bf, nothing, true), (H.f, H.bf, (Int, 1), true), (H.f, H.bf, (Float64, 1), false), (H.g, H.bg, (Int, (Int, Int)), true),
                                 (H.g, H.bg, (Int, nothing), true), (H.g, H.bg, (Int, (Float64, Int)), false), (H.g, H.bg, (Int, (Int, Float64)), false),
                                 (H.h, H.bh, [1.0], true), (H.h, H.bh, ["a"], false), (H.k, H.bk, (1.0, 2), true), (H.k, H.bk, (1.0, 2.0), false))
    for (w, x) in (("known", ans(known, H.A(v))), ("from a box", ans(boxed, Ref{Any}(H.A(v)))))
        ok(right ? x === v : bad(x), "a union with a `where` inside, $w, at $v: $x")
    end
end
# the variable of such a result is its own: no entry of a trait holds a loose one
loose(t, vs = ()) = t isa TypeVar ? !any(v -> v === t, vs) : t isa UnionAll ? loose(t.body, (vs..., t.var)) : t isa Union ? loose(t.a, vs) || loose(t.b, vs) : t isa DataType && any(p -> loose(p, vs), t.parameters)
bound(t, vs = ()) = t isa UnionAll ? bound(t.body, (vs..., t.var)) : vs
ok(all(e -> !loose(e[3], bound(e[2])), Base.unwrap_unionall(H.Src).name.operations), "a loose variable in a declared result")
println(fails == 0 ? "n430_a_place_that_holds_a_type: OK" : "n430_a_place_that_holds_a_type: FAILED: $fails"); fails == 0 || exit(1)
