# m510 (E-883): the review of m440's program (E-866, ../m440-review/rand.jl), extended. A random history of declarations, memberships and applications, in one process.
#      rand.jl <seed> <steps>
# Each step is one of: declare a type (its fields name earlier types and itself), declare a membership, take one back,
# apply a type. Every application made so far is asked again after each step that changes a membership, by a caller compiled
# at its first use, by one that takes the parameters as static parameters, by one inside a `try`, and by a fresh evaluation;
# at the end each caller again in every older world. The answers wanted are computed below from the text alone.
# New here: questions. A question asks whether a type is in a set, in one of the ways an answer is asked (`<:`, `isa`, a
# method match, the match of a method that applies a bound type to its variable, each direct, in a union, a tuple, a
# nested parameter), by an old caller and by one evaluated now; and by a caller first compiled in an older world at the end.
# Families are nested: bounded by sets whose members come from families bounded by sets, or by a set with a bounded
# parameter, or with two parameters of which one is bounded.
# Different from ../m440/fuzz.jl: the order of events is random (types are declared while memberships are in force or have
# ended, and applied before or after), and sets with a parameter, sets under sets, families of members, families bounded by a
# set, members that are the declared types themselves, bounds by another parameter and lower bounds are in it.
using TraitWorld, Random; Base.CoreLogging.disable_logging(Base.CoreLogging.Warn)
const SEED = parse(Int, ARGS[1]); const STEPS = parse(Int, ARGS[2]); const R = Xoshiro(SEED)
pick(v) = rand(R, v); chance(p) = rand(R) < p
@trait Q1; @trait Q2 <: Q1; @trait P{E}
struct H1; x::Int; end; struct H2; x::Int8; end; struct H3; end
@trait R1; @trait PB{E<:R1}; struct Two{A,B} end; struct Fi1{T<:Q1}; x::Int; end; struct Fi2{T<:Q2}; x::Int; end
const SETS = (:Q1, :Q2, :R1)
isset(t) = t in SETS || (t isa Tuple && t[1] === :P)
txt(t::Symbol) = string(t); txt(t::Tuple) = string(t[1], "{", join(map(txt, t[2:end]), ","), "}")
# -- the memberships in force: (set term, pattern); a pattern: an atom, (:fam, D) = D{…} where …, (:vecof, X) = Vector{T}
#    where T<:X, and (:pvec,) for P{T} Vector{T} where T
const M = Set{Any}()
function member(t, X, M)      # is the ground term t a member of the set X?
    t == X && return true
    t isa Tuple && t[1] === :Union && return all(c -> member(c, X, M), t[2:end])
    X === :Q1 && member(t, :Q2, M) && return true
    (X, t) in M && return true
    t isa Tuple || return false
    (X, (:fam, t[1])) in M && return true
    t[1] === :Vector && any(m -> m[1] == X && m[2] isa Tuple && m[2][1] === :vecof && member(t[2], m[2][2], M), M) && return true
    t[1] === :Two && any(m -> m[1] == X && m[2] isa Tuple && m[2][1] === :twoof && member(t[3], m[2][2], M), M) && return true
    t[1] === :Vector && X === :Q2 && (:Q2, (:pbvec,)) in M && member(t[2], :R1, M) && return true     # through PB{T}, T<:R1
    t[1] === :Vector && X isa Tuple && ((:P, :T), (:pvec,)) in M && X[2] == t[2]
end
could(t, X) = t isa Tuple && t[1] === :Union ? all(c -> could(c, X), t[2:end]) : true
struct D; name::Symbol; ps::Vector{Symbol}; bs::Vector{Any}; abs::Bool; sup::Any; fields::Vector{Any}; mut::Bool; end
const DS = Dict{Symbol,D}(); const ORDER = Symbol[]
sub(t::Symbol, e) = get(e, t, t); sub(t::Tuple, e) = (t[1], map(x -> sub(x, e), t[2:end])...)
env(d, a) = Dict{Symbol,Any}(zip(d.ps, a))
hasparam(t::Symbol) = t in (:T, :S); hasparam(t::Tuple) = any(hasparam, t[2:end])
function holds(t, b, e, in_)     # in_(t, X): the question asked of a set
    b === nothing && return true
    k = b[1]; X = sub(b[2], e)
    k === :set && return in_(t, X)
    k === :orreal && return t in (:Int, :Int8) || in_(t, X)
    k === :vec && return t isa Tuple && t[1] === :Vector && (isset(X) ? in_(t[2], X) : t[2] == X)
    k === :param && return isset(X) ? in_(t, X) : t == X || (X isa Tuple && X[1] === :Union && t in X)
    k === :real && return t in (:Int, :Int8)
    k === :lower && return t == X || isset(t) && in_(X, t) || (t isa Tuple && t[1] === :Union && any(c -> holds(c, b, e, in_), t[2:end]))
    error(k)
end
boundsok(d, a, in_) = (e = env(d, a); all(holds(x, b, e, in_) for (x, b) in zip(a, d.bs)))
function possible(t, seen = Set{Any}())
    (t isa Symbol || t in seen) && return true; push!(seen, t)
    all(x -> possible(x, seen), t[2:end]) || return false
    haskey(DS, t[1]) || return true; d = DS[t[1]]
    boundsok(d, t[2:end], could) && (d.sup === nothing || possible(sub(d.sup, env(d, t[2:end])), seen))
end
fields(t) = (d = DS[t[1]]; e = env(d, t[2:end]); Any[(s = sub(f, e); possible(s) ? s : :bottom) for f in d.fields])
function fails(t, M, seen = Set{Any}())
    (t isa Symbol || t in seen) && return false; push!(seen, t)
    any(x -> fails(x, M, seen), t[2:end]) && return true
    haskey(DS, t[1]) || return false; d = DS[t[1]]
    boundsok(d, t[2:end], (a, X) -> member(a, X, M)) || return true
    d.sup !== nothing && fails(sub(d.sup, env(d, t[2:end])), M, seen) && return true
    any(((f, g),) -> hasparam(f) && g !== :bottom && fails(g, M, seen), zip(d.fields, fields(t)))
end
whole(t, seen = Set{Any}()) = t isa Symbol || t in seen || (push!(seen, t); all(x -> whole(x, seen), t[2:end]) && (!haskey(DS, t[1]) || all(f -> f !== :bottom && whole(f, seen), fields(t))))
# -- the generator
const ATOMS = [:H1, :H1, :H2, :H3, :Int]
ground(n = 2) = n == 0 || chance(0.6) ? pick(ATOMS) : chance(0.5) ? (:Vector, ground(n - 1)) : (c = [k for k in ORDER if !DS[k].abs]; isempty(c) ? pick(ATOMS) : (k = pick(c); (k, [ground(n - 1) for _ in DS[k].ps]...)))
bound(j, ps) = pick(Any[nothing, nothing, nothing, nothing, nothing, nothing, nothing, (:set, :Q1), (:set, :Q1), (:set, :Q2), (:set, (:P, :Int)), (:set, (:P, :H1)), (:orreal, :Q1), (:vec, :Q1), (:vec, (:P, :Int)), (:real, :Real), (:lower, :H1), (:lower, :H2),
    (j > 1 ? Any[(:param, ps[1]), (:vec, ps[1]), (:set, (:P, ps[1]))] : Any[])...])
arg(b, ps, self, n) = b !== nothing && b[1] === :vec && chance(0.85) ? (:Vector, pick(ps)) : b !== nothing && b[1] === :lower && chance(0.5) ? pick([:Q1, :Q2, ps...]) : n > 0 && chance(0.25) ? field(ps, self, n - 1) : pick(ps)
decl(k, ps, self, n) = (k, [arg(b, ps, self, n) for b in DS[k].bs]...)
function field(ps, self, n)
    r = rand(R); c = [k for k in ORDER if !DS[k].abs]
    n <= 0 || r < 0.1 ? pick(ps) : r < 0.22 ? (:Vector, field(ps, self, n - 1)) : r < 0.32 ? (:Tuple, :Int8, field(ps, self, n - 1)) : r < 0.44 ? (:Union, :Nothing, field(ps, self, n - 1)) :
        r < 0.58 ? (:Vector, (self, (chance(0.7) ? ps : reverse(ps))...)) : isempty(c) ? pick(ps) : decl(pick(c), ps, self, n)
end
btxt(p, b) = b === nothing ? string(p) : b[1] === :lower ? "$p>:$(b[2])" : string(p, "<:", b[1] === :orreal ? "Union{Real,$(txt(b[2]))}" : b[1] === :vec ? "AbstractVector{<:$(txt(b[2]))}" : txt(b[2]))
text(d, bounds) = string(d.abs ? "abstract type " : d.mut ? "mutable struct " : "struct ", d.name, "{", join([bounds ? btxt(p, b) : p for (p, b) in zip(d.ps, d.bs)], ","), "}",
    d.sup === nothing ? "" : " <: " * txt(d.sup), join(["; f$i::" * txt(f) for (i, f) in enumerate(d.fields)]), " end")
const B = Module(:B); const U = Module(:U)      # with the bounds; without
for m in (B, U), s in (:H1, :H2, :H3, :Q1, :Q2, :P, :R1, :PB, :Two, :Fi1, :Fi2); Core.eval(m, :(const $s = $(getglobal(Main, s)))); end
ev(m, s) = Core.eval(m, Meta.parse(s))
nbad = 0; const n_ = Dict{String,Int}(); tick(k) = (n_[k] = get(n_, k, 0) + 1); const HIST = String[]
function wrong(what...)
    global nbad += 1; nbad > 5 && return
    println("  WRONG ", first(string(what...), 260)); nbad == 1 && foreach(h -> println("      ", h), HIST); flush(stdout)
end
kind(e) = (while e isa LoadError; e = e.error; end; e isa TypeError ? :raises : e isa ErrorException && occursin("circular", e.msg) ? :circular : (:error, sprint(showerror, e)))
ask(f) = try f() catch e; kind(e) end
function declare!()
    name = Symbol("D", length(DS) + 1); ps = [:T, :S][1:pick(1:2)]; bs = Any[bound(j, ps) for j in eachindex(ps)]; a = chance(0.15)
    abss = [k for k in ORDER if DS[k].abs]; sup = !isempty(abss) && chance(0.4) ? decl(pick(abss), ps, name, 0) : nothing
    d = D(name, ps, bs, a, sup, a ? [] : Any[field(ps, name, 2) for _ in 1:pick(1:3)], chance(0.25))
    r = ask(() -> (ev(B, text(d, true)); :ok)); push!(HIST, string(text(d, true), "   # ", r)); tick("declared")
    r isa Tuple && occursin("unhandled TypeVar", r[2]) && (tick("finding 498"); r = :raises)
    r === :ok || return (r isa Tuple && wrong("declaration ", text(d, true), ": ", r); DS[name] = d; delete!(DS, name); global skipped += 1; nothing)
    ev(U, text(d, false)); DS[name] = d; push!(ORDER, name)
end
skipped = 0
const MEMS = Any[(:Q1, :H1), (:Q1, :H2), (:Q2, :H1), (:Q2, :H2), (:Q1, :H3), ((:P, :Int), :H1), ((:P, :H1), :H1), ((:P, :Int), :H2), (:Q1, (:vecof, :Q2)), (:Q1, (:vecof, (:P, :Int))), ((:P, :T), (:pvec,)), (:Q2, :Int),
    (:R1, :H1), (:R1, :H3), (:R1, (:vecof, :R1)), (:Q2, (:vecof, :R1)), (:R1, (:vecof, (:P, :H1))), (:Q1, (:twoof, :R1)), (:R1, (:twoof, :Q2)), (:Q2, (:pbvec,))]
function memtext(X, p)
    p isa Symbol && return "$(txt(X)) $p"
    p[1] === :pvec && return "P{T} Vector{T} where {T}"
    p[1] === :pbvec && return "Q2 PB"
    p[1] === :twoof && return "$(txt(X)) Two{A,T} where {A,T<:$(txt(p[2]))}"
    p[1] === :vecof && return "$(txt(X)) Vector{T} where {T<:$(txt(p[2]))}"
    d = DS[p[2]]; w = join([btxt(q, b) for (q, b) in zip(d.ps, d.bs)], ",")
    "$(txt(X)) $(d.name){$(join(d.ps, ","))} where {$w}"
end
const PBDONE = Ref(false)
function implement!()
    c = [MEMS; Any[(pick([:Q1, :Q2]), (:fam, k)) for k in ORDER if !DS[k].abs && all(b -> b === nothing || b[1] === :set && b[2] isa Symbol, DS[k].bs)]]
    m = pick(c); m in M && return false
    m[2] == (:pbvec,) && !PBDONE[] && (Core.eval(B, :(using TraitWorld)); ev(B, "@implement PB{T} Vector{T} where {T}"); PBDONE[] = true)
    m[1] isa Tuple && any(o -> o[1] isa Tuple && o[2] == m[2], M) && return false      # one instance per member
    s = "@implement " * memtext(m...); r = ask(() -> (Core.eval(B, :(using TraitWorld)); ev(B, s); :ok)); push!(HIST, string(s, "   # ", r))
    r === :ok || return false
    push!(M, m); tick("memberships"); true
end
function end!()
    isempty(M) && return false; m = pick(sort!(collect(M), by = string)); X, p = m
    s = p isa Symbol ? "delete_membership($(txt(X)), $p)" : p[1] === :pvec ? "delete_membership(P, Vector{T} where {T})" : p[1] === :pbvec ? "delete_membership(Q2, PB)" : p[1] === :twoof ? "delete_membership($(txt(X)), Two{A,T} where {A,T<:$(txt(p[2]))})" : p[1] === :vecof ? "delete_membership($(txt(X)), Vector{T} where {T<:$(txt(p[2]))})" : (d = DS[p[2]]; "delete_membership($(txt(X)), $(d.name){$(join(d.ps, ","))} where {$(join([btxt(q, b) for (q, b) in zip(d.ps, d.bs)], ","))})")
    r = ask(() -> (ev(B, s); :ok)); push!(HIST, string(s, "   # ", r)); r === :ok || (wrong(s, " ", r); return false)
    delete!(M, m); tick("ended"); true
end
# -- the questions: (the source of the call at the type T and the set X, whether it takes a value made after the membership)
const MADE = Ref{Any}(2.0)
for (X, F) in ((:Q1, :Fi1), (:Q2, :Fi2)), (n, d) in (("m", "(x::X) = true; NAME(x) = false"), ("mu", "(x::Union{X,Int}) = true; NAME(x) = false"), ("mt", "(x::Tuple{X,Int}) = true; NAME(x) = false"),
        ("mv", "(x::Vector{<:X}) = true; NAME(x) = false"), ("h", "(::Type{T}, y::F{T}) where {T} = true"), ("hv", "(::Type{T}, y::Vector{F{T}}) where {T} = true"), ("hu", "(::Type{T}, y::Tuple{F{T},Int}) where {T} = true"))
    ev(B, replace(string("NAME", d), "NAME" => "$n$X", r"\bX\b" => X, r"\bF\b" => F))
end
Core.eval(B, :(const MADE = $MADE))
const QS = ["T <: X", "Union{T,Nothing} <: Union{X,Nothing}", "Tuple{T,Int} <: Tuple{X,Int}", "Vector{T} <: Vector{<:X}", "V isa X", "(V, 1) isa Tuple{X,Int}", "T[] isa Vector{<:X}",
    "(F{T}; true)", "(Vector{F{T}}; true)", "mX(V)", "muX(V)", "mtX((V, 1))", "mvX(T[])", "hX(T, MADE[])", "hvX(T, MADE[])", "huX(T, MADE[])"]
struct Ask; t::Any; X::Symbol; src::String; made::String; old::Any; late::Any; log::Vector{Any}; end
const ASKS = Ask[]
function ask!()
    t = pick(Any[:H1, :H2, :H3, (:Vector, :H1), (:Vector, :H3), (:Vector, (:Vector, :H1)), (:Vector, (:Vector, (:Vector, :H3))), (:Two, :Int, :H1), (:Two, :H2, (:Vector, :H1)), (:Vector, (:Two, :H3, :H2)), (:Vector, :Int)])
    X = pick([:Q1, :Q2]); k = pick(eachindex(QS)); F = X === :Q1 ? "Fi1" : "Fi2"; T = txt(t)
    V = "($(t === :H1 ? "H1(1)" : t === :H2 ? "H2(1)" : t === :H3 ? "H3()" : t[1] === :Vector ? "$T(undef, 0)" : "$T()"))"
    src = replace(QS[k], r"\b(mu|mt|mv|m|hv|hu|h)X\b" => SubstitutionString("\\1$X"), r"\bT\b" => T, r"\bV\b" => V, r"\bX\b" => X, r"\bF\b" => F)
    any(a -> a.src == src, ASKS) && return
    made = startswith(src, "hv") ? "$F{$T}[]" : startswith(src, "hu") ? "($F{$T}(1), 1)" : startswith(src, "h") ? "$F{$T}(1)" : ""
    push!(ASKS, Ask(t, X, src, made, ev(B, "() -> $src"), ev(B, "() -> $src"), Any[])); push!(HIST, "asked " * src); checkask(ASKS[end])
end
function checkask(a::Ask)
    TRACE && (while !isempty(HIST); println(popfirst!(HIST)); end; println("   ask ", a.src, " in force ", collect(M)); flush(stdout))
    held = member(a.t, a.X, M); tick(held ? "member" : "no member"); raises = a.made != "" || startswith(a.src, "(")
    held && a.made != "" && (MADE[] = ev(B, a.made))
    held || a.made == "" || (MADE[] = 2.0)
    want = held ? true : occursin("; true)", a.src) || a.made != "" ? :raises : false
    askm(f) = try f() catch e; e isa MethodError ? :raises : kind(e) end
    for (n, f) in (("old", a.old), ("new", ev(B, "() -> $(a.src)")))
        r = askm(() -> Base.invokelatest(f)); r === want || wrong(a.src, " ", n, ": ", r, ", wanted ", want, "; in force ", collect(M))
    end
    a.made == "" && push!(a.log, (Base.get_world_counter(), want))
end
struct App; t::Any; f::Any; g::Any; h::Any; log::Vector{Any}; end
const APPS = App[]
function apply!()
    k = [k for k in ORDER if !DS[k].abs]; isempty(k) && return; k = pick(k); d = DS[k]
    a = Any[b !== nothing && b[1] === :vec && chance(0.8) ? (:Vector, pick(ATOMS)) : b !== nothing && b[1] === :lower && chance(0.7) ? pick([:Q1, :Q2, :H1]) : j == 1 && length(d.bs) > 1 && d.bs[2] !== nothing && d.bs[2][1] in (:param, :vec) && chance(0.6) ? pick([:Q1, :Q2]) : ground(2) for (j, b) in enumerate(d.bs)]
    t = (k, a...); any(x -> x.t == t, APPS) && return
    n = length(APPS); ps = join(string.(d.ps), ",")
    f = ev(B, "() -> $(txt(t))"); g = ev(B, "f$n($(join(["::Type{$p}" for p in d.ps], ","))) where {$ps} = $k{$ps}"); args = map(x -> ask(() -> ev(B, txt(x))), a)
    any(x -> !(x isa Type), args) && (push!(HIST, "# parameters of $(txt(t)) refused"); return)
    push!(APPS, App(t, f, (() -> Base.invokelatest(g, args...)), ev(B, "() -> try $(txt(t)) catch e; e isa TypeError ? :raises : rethrow() end"), Any[])); push!(HIST, "applied " * txt(t)); check(APPS[end])
end
same(T, t) = t === :bottom ? T === Union{} : t isa Symbol ? T === getglobal(isset(t) || startswith(string(t), "H") ? Main : Base, t) :
    t[1] === :Union ? (us = Base.uniontypes(T); ts = parts(t); all(u -> any(x -> same(u, x), ts), us) && all(x -> any(u -> same(u, x), us), ts)) :
    T isa DataType && nameof(T) === (t[1] === :Vector ? :Array : t[1]) && all(same(T.parameters[i], t[i+1]) for i in 1:length(t)-1)
parts(t) = t isa Tuple && t[1] === :Union ? vcat(map(parts, collect(t[2:end]))...) : Any[t]
shape(T) = (sizeof(T), [fieldoffset(T, i) for i in 1:fieldcount(T)], isbitstype(T), Base.datatype_pointerfree(T), Base.allocatedinline(T), Base.ismutationfree(T), Base.isidentityfree(T), sizeof(Vector{T}(undef, 3)))
const TRACE = haskey(ENV, "TRACE")       # print the history as it goes, for a process that ends
function check(x::App)
    TRACE && (while !isempty(HIST); println(popfirst!(HIST)); end; println("   check ", txt(x.t), " in force ", collect(M)); flush(stdout))
    t = x.t; f = fails(t, M); want = f ? :raises : :made; T = nothing
    # a parameter given exists in its own right: it is asked only where the source text applies it
    fg = begin s = Set{Any}(); foreach(a -> s = union(s, reach(a)), t[2:end]); fails2(t, M, s) end
    for (n, c, w) in (("compiled", x.f, f), ("evaluated", () -> ev(B, txt(t)), f), ("in try", x.h, f), ("static parameters", x.g, fg))
        r = ask(() -> Base.invokelatest(c)); r === :circular && continue; tick(w ? "raises" : "made")
        (r === :raises) == w && (w || r isa Type) || (wrong(txt(t), " ", n, ": ", r, ", wanted ", w ? "raises" : "made", "; in force ", collect(M)); continue)
        w && continue; T === nothing && (T = r); r === T || wrong(txt(t), " ", n, ": another object")
    end
    push!(x.log, (Base.get_world_counter(), f)); T === nothing && return
    fs = fields(t); :bottom in fs && tick("with a field Union{}")
    for i in eachindex(fs); same(fieldtype(T, i), fs[i]) || wrong(txt(t), " field $i: ", fieldtype(T, i), ", wanted ", txt(fs[i])); end
    whole(t) && (tick("layouts"); s = Base.invokelatest(shape, T); u = Base.invokelatest(shape, ev(U, txt(t))); s == u || wrong(txt(t), " layout ", s, ", wanted ", u))
end
# the parameters given: they and what is inside them are not asked again
reach(t) = t isa Symbol ? Set{Any}() : union(Set{Any}([t]), map(reach, t[2:end])...)
fails2(t, M, given) = (s = Set{Any}(x for x in given); d = DS[t[1]]; a = t[2:end];
    # (only the parameter object itself is exempt, not what it holds)
    s = Set{Any}(a); boundsok(d, a, (p, X) -> member(p, X, M)) || return true;
    d.sup !== nothing && fails(sub(d.sup, env(d, a)), M, s) && return true;
    push!(s, t); any(((f, g),) -> hasparam(f) && g !== :bottom && fails(g, M, s), zip(d.fields, fields(t))))
recheck() = (foreach(x -> Base.invokelatest(check, x), APPS); foreach(a -> Base.invokelatest(checkask, a), ASKS))
for i in 1:STEPS
    r = rand(R)
    i > 2 && rand(R) < 0.35 ? Base.invokelatest(ask!) : i <= 2 || r < 0.15 ? Base.invokelatest(declare!) : r < 0.55 ? Base.invokelatest(implement!) && recheck() : r < 0.62 ? Base.invokelatest(end!) && recheck() : Base.invokelatest(apply!)
end
for x in APPS, (w, f) in x.log
    r = ask(() -> Base.invoke_in_world(w, x.f)); r === :circular && continue; tick("older world")
    (r === :raises) == f || wrong(txt(x.t), " in world $w: ", r, ", wanted ", f ? "raises" : "made")
end
for a in ASKS
    askm(f) = try f() catch e; e isa MethodError ? :raises : kind(e) end
    isempty(a.log) || (w = pick(a.log); r = askm(() -> Base.invoke_in_world(w[1], a.late)); r === w[2] || wrong(a.src, " first asked in world $(w[1]): ", r, ", wanted ", w[2]);
        r = askm(() -> Base.invokelatest(a.late)); want = a.log[end][2]; r === want || wrong(a.src, " then in the last world: ", r, ", wanted ", want))
    for (w, want) in a.log; r = askm(() -> Base.invoke_in_world(w, a.old)); tick("older world"); r === want || wrong(a.src, " in world $w: ", r, ", wanted ", want); end
end
println("seed ", SEED, ": ", join([string(k, " ", v) for (k, v) in sort!(collect(n_))], ", "), ", declarations refused ", skipped, "; wrong ", nbad, nbad == 0 ? "  right" : "  WRONG")
