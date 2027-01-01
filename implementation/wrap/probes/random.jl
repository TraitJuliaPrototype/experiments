# project: TraitWorld
# Random types and signatures over wrappers whose bounds ask a trait; `random.jl <seed> <number of programs>`. Each program has the members M, N by `@implement` and D by its definition.
#   1. The model: a type under a signature by the declared types. Where every bound is a wrapper's own, M's answer is D's; `declared` implies `<:` in every world.
#   2. The code: callers compiled at the types, wholly known and known in part, against the dispatch of a fresh call, while M and N are members, after M is taken back, and after it is declared again. A difference is a stale answer.
#   3. The meets: what is under both is under the meet of two signatures, in each of these worlds.
using TraitWorld, Random
seed, count_ = parse.(Int, ARGS[1:2])
const TW = TraitWorld
function program(rng, k)
    m = Module(Symbol(:P, k)); ev(x) = Core.eval(m, x)
    ev(:(using TraitWorld)); ev(:(@trait Marked begin; end)); ev(:(@trait Other begin; end))
    ev(quote struct M end; struct N end; struct D <: Marked end; struct Q end end); foreach(x -> ev(:(@implement Marked $x)), (:M, :N, :D)); ev(:(@implement Other M)); ev(:(@implement Other D))
    for x in (:(struct W{P, X<:Marked}; p::P; x::X; end), :(struct V{P, X}; p::P; x::X; end), :(abstract type AW{X<:Marked} end), :(struct C1{X<:Marked} <: AW{X}; x::X; end), :(struct C2{X<:Marked, Y} <: AW{X}; x::X; y::Y; end), :(struct R{X<:Marked, Y<:Marked}; x::X; y::Y; end)); ev(x); end
    mem(s) = s ∈ (:M, :N, :D)
    val(d) = (r = rand(rng, 1:(d > 0 ? 8 : 3)); a = rand(rng, (:M, :M, :N, :D)); p = d > 0 && rand(rng) < 0.3 ? val(d - 1) : rand(rng, (:(1), :(1.0)));
        r == 1 ? :(W($p, $a())) : r == 2 ? :(V($p, $a())) : r == 3 ? :(C1($a())) : r == 4 ? :(C2($a(), $p)) : r == 5 ? :(R($a(), $(rand(rng, (:M, :N, :D)))())) : r == 6 ? :($a()) : r == 7 ? :([$(val(d - 1))]) : :(($(val(d - 1)),)))
    # a signature's type with the variables X, Y (<: a trait, or nothing) and P
    st(d) = (r = rand(rng, 1:(d > 0 ? 13 : 9)); x = rand(rng, (:X, :X, :Y, :M, :D)); p = rand(rng, (:P, :Int, :P));
        r == 1 ? :W : r == 2 ? :(W{$p,$x}) : r == 3 ? :(V{$p,$x}) : r == 4 ? :AW : r == 5 ? :(AW{$x}) : r == 6 ? :(R{$x,$(rand(rng, (:X, :Y)))}) : r == 7 ? :(C2{$x,$p}) : r == 8 ? x : r == 9 ? :(W{$p}) : r == 10 ? :(Union{$(st(0)),$(st(0))}) : r == 11 ? :(Vector{<:$(st(0))}) : r == 12 ? :(Tuple{$(st(d - 1))}) : :Any)
    vs = Any[]; while length(vs) < 6; v = try ev(val(2)) catch; continue; end; push!(vs, v); end
    ubs = (:Marked, :Marked, :Any, :Other)
    wrap(t) = :($t where {P, X<:$(rand(rng, ubs)), Y<:$(rand(rng, ubs))})
    sigs = Any[]; while length(sigs) < 6; s = try ev(wrap(:(Tuple{$(st(1)),$(st(1))}))) catch; continue; end; push!(sigs, s); end
    # 1. the model, by substitution of D for M and N in the value's type
    bad = String[]; say(x...) = push!(bad, string("program ", k, ": ", x...))
    M, N, D = ev(:M), ev(:N), ev(:D)
    todecl(t) = t === M || t === N ? D : t isa DataType && !isempty(t.parameters) ? (t <: Tuple ? Tuple{map(todecl, t.parameters)...} : t.name.wrapper{map(todecl, t.parameters)...}) : t
    for v in vs, s in (ev(:W), ev(:(W{Int})), ev(:AW), ev(:C2), ev(:R), ev(:(Vector{<:W})), ev(:(Tuple{W})), ev(:(Tuple{AW})), ev(:(V{<:W})), ev(:(W{<:W})))
        a = Base.subtype_declared(typeof(v), s); b = Base.subtype_declared(todecl(typeof(v)), s); a == b || say("declared ", typeof(v), " <: ", s, ": ", a, ", with D: ", b)
    end
    # 2. one function of methods at the signatures, callers, and the question asked afresh
    ev(:(function f end)); ev(:(f(a, b) = 0)); for (i, s) in enumerate(sigs); try ev(Expr(:(=), foldl((c, v) -> Expr(:where, c, v), reverse([Expr(:comparison, tv.lb, :(<:), tv.name, :(<:), tv.ub) for tv in tvs(s)]); init = :(f(a::$(body(s)[1]), b::$(body(s)[2])))), i)) catch e; end; end
    f = ev(:f); ps = [(a, b) for a in vs for b in vs]
    ev(:(call(a, b) = try f(a, b) catch e; e isa MethodError ? -1 : rethrow() end)); ev(:(part(r, s) = try f(r[], s[]) catch e; e isa MethodError ? -1 : rethrow() end)); ev(:(is(a, ::Val{S}) where S = a isa S))
    call, part, is = ev(:call), ev(:part), ev(:is); i8 = ev(:(Base.RefValue)); n = 0
    us = [Ref{Union{typeof(a),Int}}(a) for a in vs]; singles = [body1(s) for s in sigs]; vals = [s === nothing ? nothing : Base.invokelatest(Val, s) for s in singles] # (applied while M is a member)
    afresh(a, b) = (T = Tuple{typeof(f), typeof(a), typeof(b)}; r = Base._methods_by_ftype(T, nothing, -1, Base.get_world_counter()); ms = [x for x in r if x.fully_covers]; top = [x for x in ms if all(y -> y === x || Base.morespecific(x.method, y.method), ms)]; length(top) == 1 ? top[1].method : nothing)
    function ask(where_)
        for (a, b) in ps
            m0 = afresh(a, b); want = Base.invokelatest() do; m0 === nothing ? -1 : invoke(f, m0, a, b); end
            x = Base.invokelatest(call, a, b); y = Base.invokelatest(part, us[findfirst(z -> z === a, vs)], us[findfirst(z -> z === b, vs)]); n += 2
            x == want == y || say(where_, ": f(", typeof(a), ", ", typeof(b), "): compiled ", x, ", known in part ", y, ", asked afresh ", want)
            for s in sigs # monotone: declared implies now, and the walk agrees with itself about the pair and its meet
                T = Tuple{typeof(a), typeof(b)}; now = T <: s; Base.subtype_declared(T, s) && !now && say(where_, ": declared and not now: ", T, " <: ", s)
                now && typeintersect(T, s) === Union{} && say(where_, ": under it, and no meet: ", T, ", ", s)
                now && (typeintersect(Tuple{typeof(a),Any}, s) === Union{} || typeintersect(Tuple{Any,typeof(b)}, s) === Union{}) && say(where_, ": under it, and no meet where one place is open: ", T, ", ", s)
            end
        end
        for a in vs, (s, vl) in zip(singles, vals); s === nothing && continue; x = Base.invokelatest(is, a, vl); n += 1; x == (typeof(a) <: s) == Base.invokelatest(isa, a, s) || say(where_, ": ", typeof(a), " isa ", s, " (", tvs(s), "): compiled ", x, ", <: ", typeof(a) <: s, ", isa ", Base.invokelatest(isa, a, s)); end
        for s in sigs, t in sigs, (a, b) in ps # 3
            T = Tuple{typeof(a), typeof(b)}; T <: s && T <: t && !(T <: typeintersect(s, t)) && !(hasmeet(s, t)) && say(where_, ": under both, and the two do not meet: ", T, ": ", s, ", ", t)
        end
    end
    rel() = [Base.subtype_declared(Tuple{typeof(a), typeof(b)}, s) for (a, b) in ps for s in sigs]
    r0 = rel(); Base.invokelatest(ask, "members"); TW.delete_membership(ev(:Marked), M); Base.invokelatest(ask, "M taken back"); rel() == r0 || say("a declared answer changed with the membership"); ev(:(@implement Marked M)); Base.invokelatest(ask, "M declared again"); rel() == r0 || say("a declared answer changed with the membership")
    return bad, n, count(r0)
end
tvs(s) = s isa UnionAll ? [s.var; tvs(s.body)] : TypeVar[]
body(s) = Base.unwrap_unionall(s).parameters
body1(s) = (p = body(s)[1]; r = foldl((t, v) -> UnionAll(v, t), reverse(tvs(s)); init = p); r isa Type ? r : nothing)
hasmeet(s, t) = typeintersect(s, t) !== Union{}
function main()
    tot = 0; nb = 0; ny = 0
    for k in 1:count_
        bad, n, y = try program(Xoshiro(seed * 10_000 + k), k) catch e; (["program $k raises " * first(sprint(showerror, e), 300)], 0, 0) end
        tot += n; ny += y; nb += length(bad); foreach(x -> println(replace(x, r"Main\.P\d+\.|P\d+\." => "")), first(bad, 4))
    end
    println("seed $seed: $count_ programs, $tot answers of compiled code, $ny declared answers that hold, $nb wrong")
end
main()
