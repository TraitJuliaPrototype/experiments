# m440 (E-857): random declarations whose fields name bound types, applied in every state of two memberships. What each
# application must give is computed here, from the declarations and the memberships alone (`verdict`): it raises where a
# bound of its own, of its supertype or of a field fails, a field's bound that no membership can meet makes that field
# `Union{}`, and otherwise the fields are as declared. The layout is that of the same declarations without a bound.
#      fuzz.jl <seed> <families>
using TraitWorld, Random
const SEED = parse(Int, ARGS[1]); const NF = parse(Int, ARGS[2])
const R = Xoshiro(SEED); pick(v) = rand(R, v)
@trait Q1; @trait Q2
struct H1; x::Int; end; struct H2; x::Int8; end; struct H3 end
# terms: an atom or a parameter is a Symbol, an application (head, args...); a bound: nothing, :Real, (:set, q), (:or, q),
# (:vec, q), (:in, p) (an earlier parameter's: `AbstractVector{<:p}`)
struct Decl; name::Symbol; ps::Vector{Symbol}; bs::Vector{Any}; abs::Bool; sup::Any; fields::Vector{Any}; mut::Bool; end
app(h, a...) = (h, a...)
function term(ds, self, ps, depth)   # a field's type; an application of a declared type names a parameter
    r = rand(R); s = [d for d in ds if !d.abs]
    depth == 0 && return pick(ps)
    r < 0.12 ? pick([:Int8, :H1, ps...]) : r < 0.24 ? app(:Vector, term(ds, self, ps, depth - 1)) : r < 0.36 ? app(:Tuple, :Int8, term(ds, self, ps, depth - 1)) :
        r < 0.50 ? app(:Union, :Nothing, term(ds, self, ps, depth - 1)) : r < 0.60 || isempty(s) ? app(:Vector, app(self, ps...)) : declared(pick(s), ps, depth, ds, self)
end
function declared(d, ps, depth, ds, self)
    a = Any[]
    for b in d.bs; push!(a, b isa Tuple && b[1] in (:vec, :in) && rand(R) < 0.9 ? app(:Vector, pick(ps)) : b isa Tuple && b[1] !== :set && rand(R) < 0.2 ? app(self, ps...) : pick(ps)); end
    app(d.name, a...)
end
function family(k)
    ds = Decl[]
    for i in 1:rand(R, 3:7)
        n = rand(R, 1:2); ps = [:T, :S][1:n]; name = Symbol("D", k, "_", i); bs = Any[]
        for j in 1:n; push!(bs, pick(Any[nothing, nothing, nothing, :Real, (:set, :Q1), (:set, :Q1), (:set, :Q2), (:or, :Q1), (:vec, :Q1), (:vec, :Q2), (j > 1 ? ((:in, :T), (:in, :T)) : ())...])); end
        ab = [d for d in ds if d.abs]; a = rand(R) < 0.2
        sup = !isempty(ab) && rand(R) < 0.4 ? declared(pick(ab), ps, 1, ds, name) : nothing
        push!(ds, Decl(name, ps, bs, a, sup, a ? [] : [term(ds, name, ps, 2) for _ in 1:rand(R, 1:3)], rand(R) < 0.2))
    end
    ds
end
txt(t::Symbol) = string(t); txt(t::Tuple) = string(t[1], "{", join(map(txt, t[2:end]), ","), "}")
btxt(b) = b === nothing ? "" : b === :Real ? "<:Real" : b[1] === :set ? "<:$(b[2])" : b[1] === :or ? "<:Union{Real,$(b[2])}" : "<:AbstractVector{<:$(b[2])}"
text(d, bounds) = string(d.abs ? "abstract type " : d.mut ? "mutable struct " : "struct ", d.name, "{", join([string(p, bounds ? btxt(b) : "") for (p, b) in zip(d.ps, d.bs)], ","), "}",
    d.sup === nothing ? "" : " <: " * txt(d.sup), join(["; f$i::" * txt(f) for (i, f) in enumerate(d.fields)]), " end")
# -- the model -----------------------------------------------------------------------------------------------------
sub(t::Symbol, e) = get(e, t, t); sub(t::Tuple, e) = (t[1], map(x -> sub(x, e), t[2:end])...)
isset(t) = t === :Q1 || t === :Q2
function holds(t, b, env, M)          # M: the pairs that hold, or `:could`: each that can be declared
    b === nothing && return true
    real = t === :Int || t === :Int8
    b === :Real && return real
    q = b[2]; joined(x, q) = x === q || M === :could || (x, q) in M   # (a trait can join a trait)
    b[1] === :set && return joined(t, q); b[1] === :or && return real || joined(t, q)
    t isa Tuple && t[1] === :Vector || return false
    e = b[1] === :in ? sub(q, env) : q
    return isset(e) ? joined(t[2], e) : t[2] == e
end
struct Bottom <: Exception end; struct Raise <: Exception end
const DS = Dict{Symbol,Decl}()
bounds_ok(d, a, M) = (e = Dict{Symbol,Any}(zip(d.ps, a)); all(holds(t, b, e, M) for (t, b) in zip(a, d.bs)))
function possible(t, seen = Set{Any}())       # every bound outside a field met with each membership that can be declared
    (!(t isa Tuple) || t in seen) && return true; push!(seen, t)
    all(x -> possible(x, seen), t[2:end]) || return false
    d = get(DS, t[1], nothing); d === nothing && return true
    bounds_ok(d, t[2:end], :could) && (d.sup === nothing || possible(sub(d.sup, Dict{Symbol,Any}(zip(d.ps, t[2:end]))), seen))
end
fieldterms(t) = (d = DS[t[1]]; e = Dict{Symbol,Any}(zip(d.ps, t[2:end])); [(s = sub(f, e); possible(s) ? s : :bottom) for f in d.fields])
function asks!(t, M, seen)      # raises where a bound in `t` fails in `M`
    t isa Tuple || return
    t in seen && return; push!(seen, t); foreach(x -> asks!(x, M, seen), t[2:end])
    d = get(DS, t[1], nothing); d === nothing && return
    bounds_ok(d, t[2:end], M) || throw(Raise())
    d.sup === nothing || asks!(sub(d.sup, Dict{Symbol,Any}(zip(d.ps, t[2:end]))), M, seen)
    for f in fieldterms(t); f === :bottom || asks!(f, M, seen); end
end
whole(t, seen = Set{Any}()) = !(t isa Tuple) || t in seen || (push!(seen, t); all(x -> whole(x, seen), t[2:end]) && (!haskey(DS, t[1]) || all(f -> f !== :bottom && whole(f, seen), fieldterms(t))))   # no field `Union{}` in reach
verdict(t, M) = try asks!(t, M, Set{Any}()); true catch e; e isa Raise || rethrow(); false end
# -- against Julia --------------------------------------------------------------------------------------------------
function same(T, t)
    t === :bottom && return T === Union{}
    t isa Symbol && return T === getglobal(Main, t)
    t[1] === :Union && return (us = Base.uniontypes(T); ts = parts(t); length(us) == length(ts) && all(u -> any(x -> same(u, x), ts), us))
    t[1] === :Vector && return T isa DataType && T.name === Array.body.body.name && same(T.parameters[1], t[2])
    T isa DataType && nameof(T) === t[1] && length(T.parameters) == length(t) - 1 && all(same(T.parameters[i], t[i+1]) for i in 1:length(t)-1)
end
parts(t) = t isa Tuple && t[1] === :Union ? unique(vcat(map(parts, collect(t[2:end]))...)) : Any[t]
shape(T) = (sizeof(T), [fieldoffset(T, i) for i in 1:fieldcount(T)], isbitstype(T), Base.datatype_pointerfree(T), Base.allocatedinline(T))
# (plain Julia refuses some types named in their own supertype, "circular type parameter constraint": those are left out)
ask(f) = try f() catch e; e isa TypeError ? :raises : e isa ErrorException && occursin("circular", e.msg) ? :circular : rethrow() end
ground() = pick([:H1, :H1, :H1, :H2, :H2, :H3, :Int, :Int8, app(:Vector, :H1), app(:Vector, :H2), app(:Vector, :Int)])
const work = Any[]; nbad = 0; const count_ = Dict{Symbol,Int}()
function build(k)
    ds = family(k); M = Module(gensym(:m)); P = Module(gensym(:p)); ok = Decl[]
    for m in (M, P), s in (:Q1, :Q2, :H1, :H2, :H3); Core.eval(m, :(const $s = $(getglobal(Main, s)))); end
    for d in ds
        r = try Core.eval(M, Meta.parse(text(d, true))); true catch e; e isa Union{TypeError,UndefVarError} || rethrow(); false end
        Core.eval(P, Meta.parse(text(d, false))); DS[d.name] = d; r && push!(ok, d)
    end
    any(d -> any(x -> occursin(string(x.name, "{"), text(d, true)), setdiff(ds, ok)), ok) && return
    ts = unique([app(d.name, [b isa Tuple && b[1] === :in && rand(R) < 0.7 ? app(:Vector, pick([:H1, :H2])) : p === :T && length(d.bs) > 1 && d.bs[2] isa Tuple && d.bs[2][1] === :in && rand(R) < 0.7 ? pick([:Q1, :Q2]) : ground() for (p, b) in zip(d.ps, d.bs)]...) for d in ok if !d.abs for _ in 1:12])
    # those the memberships change first, then some others
    flips = [t for t in ts if verdict(t, Set()) != verdict(t, Set([(:H1, :Q1), (:H2, :Q2)]))]
    ts = [first(flips, 16); first(setdiff(ts, flips), 6)]
    push!(work, (ds, M, P, [(t, Core.eval(M, Meta.parse("() -> " * txt(t)))) for t in ts]))
end
foreach(build, 1:NF)
function check(state, S)
    global nbad
    for (ds, M, P, ts) in work, (i, (t, f)) in enumerate(ts)
        state == "none" && i % 3 == 0 && continue          # first applied once a membership is there
        want = verdict(t, S); old = ask(() -> Base.invokelatest(f)); new = ask(() -> Core.eval(M, Meta.parse(txt(t))))
        :circular in (old, new) && continue
        why = (old !== :raises) != want ? "old caller" : (new !== :raises) != want ? "applied" : !want ? "" : old !== new ? "two objects" : begin
            fs = fieldterms(t); T = new
            !all(same(fieldtype(T, j), fs[j]) for j in eachindex(fs)) ? "fields" : whole(t) && shape(T) != shape(Core.eval(P, Meta.parse(txt(t)))) ? "layout" : ""
        end
        count_[want ? :made : :raises] = get(count_, want ? :made : :raises, 0) + 1
        want && :bottom in fieldterms(t) && (count_[:bottom] = get(count_, :bottom, 0) + 1)
        isempty(why) && continue
        nbad += 1; nbad > 8 && continue
        println("  WRONG ", state, " ", txt(t), " (", why, "): want ", want ? join(map(x -> txt(x), fieldterms(t)), " ") : "raises", ", old ", old, ", new ", new, new isa Type ? fieldtypes(new) : ""); foreach(d -> println("      ", text(d, true)), ds); flush(stdout)
    end
end
Base.invokelatest(check, "none", Set())
@implement Q1 H1; Base.invokelatest(check, "H1", Set([(:H1, :Q1)]))
@implement Q2 H2; Base.invokelatest(check, "H1 H2", Set([(:H1, :Q1), (:H2, :Q2)]))
delete_membership(Q1, H1); Base.invokelatest(check, "H2", Set([(:H2, :Q2)]))
@implement Q1 H1; Base.invokelatest(check, "again", Set([(:H1, :Q1), (:H2, :Q2)]))
println("seed ", SEED, ": ", length(work), " families, ", sum(length(w[4]) for w in work; init = 0), " applications; answers: ", get(count_, :made, 0), " made (", get(count_, :bottom, 0), " with a field Union{}), ", get(count_, :raises, 0), " raise; wrong ", nbad, nbad == 0 ? "  right" : "  WRONG")
