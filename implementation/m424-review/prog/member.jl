# m424-review (E-821): an application whose bound asks a member not yet checked, one whose check fails, one under check, beside
# `isa` at the same pair; and a member checked while inference notes an application.   member.jl
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end; gsz(w::FW) = 1.5; @implement Grow FW{P} where {P}
struct GW{P}; x::P; end; gsz(w::GW) = 2; @implement Grow GW{P} where {P}
struct Foo{T<:Grow}; v::T; end
struct Col{E,V<:AbstractVector{<:E}}; v::V; end
op(f::Foo) = gsz(f.v); op(c::Col) = gsz(c.v[1])
mk(x) = Foo{typeof(x)}(x); mkc(x) = Col{Grow,Vector{typeof(x)}}([x]); is(x) = x isa Grow; use(x) = op(mk(x)); usec(x) = op(mkc(x))
const asked = Any[]
short(e) = "raised " * string(nameof(typeof(e))); r(f, x) = try string(nameof(typeof(Base.invokelatest(f, x)))) * (f in (is, use, usec) ? "=" * string(Base.invokelatest(f, x)) : "") catch e; short(e) end
bad = 0; chk(n, a, w) = (a == w || (global bad += 1); println(a == w ? "ok    " : "WRONG ", rpad(n, 40), a, a == w ? "" : "   expected $w"))
chk("unchecked member, isa", r(is, FW(1)), "Bool=true"); chk("unchecked member, application", r(mk, FW(1)), "Foo"); chk("  by a parameter", r(mkc, FW(1)), "Col")
chk("failing member used", r(use, FW(1)), "raised ImplementError"); chk("  again", r(use, FW(1)), "raised ImplementError"); chk("  by a parameter (names no trait)", r(usec, FW(1)), "Float64=1.5")
chk("failed member, isa", r(is, FW(1)), "Bool=true"); chk("failed member, application, old code", r(mk, FW(1)), "Foo"); chk("  new code", r(x -> Foo{typeof(x)}(x), FW(1)), "Foo")
chk("passing member", r(use, GW(1)), "Int64=2"); chk("  by a parameter", r(usec, GW(1)), "Int64=2")
# a block that applies, uses and folds, compiled as one thunk
chk("a compiled block", try string(Core.eval(Main, :(let s = 0; for i in 1:3; s += i; end; f = Foo{FW{Int8}}(FW(Int8(1))); op(f); end))) catch e; short(e) end, "raised ImplementError")
chk("reflection first", (g(n) = op(Foo{FW{Int16}}(FW(Int16(n)))); Base.return_types(g, (Int,)); r(g, 1)), "raised ImplementError")
# the membership declared while other tasks use it, with a failing and a passing member
for k in 1:40
    F = Symbol(:F, k); G = Symbol(:G, k); f = Symbol(:uf, k); g = Symbol(:ug, k)
    @eval begin
        struct $F{P}; x::P; end; gsz(w::$F) = 1.5; struct $G{P}; x::P; end; gsz(w::$G) = 2
        $f(x) = op(Foo{typeof(x)}(x)); $g(x) = op(Foo{typeof(x)}(x))
    end
end
stop = Ref(false); cur = Ref(1); wrong = Threads.Atomic{Int}(0)
ts = [Threads.@spawn while !stop[]
    k = cur[]
    for (f, T, okk) in ((:uf, :F, nothing), (:ug, :G, 2))
        x = Base.invokelatest(getglobal(Main, Symbol(T, k)), 1)
        v = try Base.invokelatest(getglobal(Main, Symbol(f, k)), x) catch e; e end
        v isa TypeError || (okk === nothing ? v isa ImplementError : v === okk) || (Threads.atomic_add!(wrong, 1); println("  task: ", f, k, " ", first(repr(v), 80)))
    end; yield()
end for _ in 1:3]
for k in 1:40; cur[] = k; sleep(0.004); Core.eval(Main, :(@implement Grow $(Symbol(:F, k)){P} where {P})); Core.eval(Main, :(@implement Grow $(Symbol(:G, k)){P} where {P})); sleep(0.004); end
stop[] = true; foreach(wait, ts); chk("tasks beside declarations", string(wrong[], " wrong"), "0 wrong")
for k in 1:40; v = try Base.invokelatest(getglobal(Main, Symbol(:uf, k)), Base.invokelatest(getglobal(Main, Symbol(:F, k)), 1)) catch e; e end; v isa ImplementError || (global bad += 1; println("WRONG uf$k after: ", v))
    v = try Base.invokelatest(getglobal(Main, Symbol(:ug, k)), Base.invokelatest(getglobal(Main, Symbol(:G, k)), 1)) catch e; e end; v === 2 || (global bad += 1; println("WRONG ug$k after: ", first(repr(v), 100))); end
println(bad == 0 ? "member: OK" : "member: $bad WRONG")
