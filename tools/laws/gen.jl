# The universe: small worlds of declarations, types and values, drawn at random from a seed. Everything is an `Expr`, so that a case can be
# printed as a program, respelled and made smaller. Nothing here asks the build under test.
using Random
const T_ = Union{Expr,Symbol,Int,QuoteNode}

"A type variable with its bounds (`nothing`: none)."
struct Par; name::Symbol; lb::Any; ub::Any; end
Par(n) = Par(n, nothing, nothing)
"A trait, an abstract type or a struct. `impl`: declared under a trait, so its `@implement` follows."
struct Dec; kind::Symbol; name::Symbol; pars::Vector{Par}; super::Any; impl::Bool; end
"A membership by `@implement X S where {…}`."
struct Mem; trait::Any; member::Any; pars::Vector{Par}; end
struct World; decs::Vector{Dec}; mems::Vector{Mem}; end

# -- text
curly(n, args...) = Expr(:curly, n, args...)
parx(p::Par) = p.lb === nothing ? (p.ub === nothing ? p.name : Expr(:<:, p.name, p.ub)) :
               p.ub === nothing ? Expr(:>:, p.name, p.lb) : Expr(:comparison, p.lb, :<:, p.name, :<:, p.ub)
whr(body, ps::Vector{Par}) = isempty(ps) ? body : Expr(:where, body, map(parx, ps)...)
head(n, ps) = isempty(ps) ? string(n) : string(curly(n, map(parx, ps)...))
function text(d::Dec)
    h = head(d.name, d.pars) * (d.super === nothing ? "" : " <: " * string(d.super))
    s = d.kind === :trait ? "@trait $h" : d.kind === :abstract ? "abstract type $h end" : "struct $h end"
    d.impl ? [s, text(Mem(d.super, isempty(d.pars) ? d.name : curly(d.name, (p.name for p in d.pars)...), d.pars))] : [s]
end
text(m::Mem) = string("@implement ", m.trait, " ", m.member, isempty(m.pars) ? "" : string(" where {", join(map(p -> string(parx(p)), m.pars), ", "), "}"))
bare(x) = x isa Expr && x.head === :curly ? x.args[1] : x
deltext(m::Mem) = string("delete_membership(", bare(m.trait), ", ", whr(m.member, m.pars), ")")

# -- random pieces
pick(r, v) = v[rand(r, 1:length(v))]
chance(r, p) = rand(r) < p
fresh(vars) = (for n in (:T, :Q, :R, :P1, :P2, :P3, :P4, :P5, :P6, :P7, :P8, :P9); n in vars || return n; end; gensym(:T))
const PLAIN = Any[:Int, :Int, :Int, :Float64, :Nothing, :Real, :Any, :Any, :DataType, :UnionAll]
const SUPER = Dict{Any,Vector{Any}}(:Int => [:Real, :Signed, :Integer, :Any], :Float64 => [:Real, :AbstractFloat, :Any], :Nothing => [:Any], :DataType => [:Type, :Any], :UnionAll => [:Type, :Any], :Real => [:Number, :Any], :Signed => [:Integer, :Any], :Integer => [:Real, :Any])
traits(w) = filter(d -> d.kind === :trait, w.decs)
find(w, n) = (i = findfirst(d -> d.name === n, w.decs); i === nothing ? nothing : w.decs[i])
atomdecs(w) = Any[d.name for d in w.decs if isempty(d.pars)]
withpars(w) = filter(d -> !isempty(d.pars), w.decs)

"A type of depth at most `d`; `vars` are the variables in scope."
function gent(r, w::World, d::Int, vars::Vector{Symbol} = Symbol[])
    atoms = atomdecs(w); x = rand(r)
    if d <= 0 || x < 0.15
        !isempty(vars) && chance(r, 0.5) && return pick(r, vars)
        return isempty(atoms) || chance(r, 0.3) ? pick(r, PLAIN) : pick(r, atoms)
    end
    if x < 0.40 && !isempty(withpars(w)); return app(r, w, pick(r, withpars(w)), d, vars); end
    if x < 0.50; return curly(:Union, (gent(r, w, d - 1, vars) for _ in 1:rand(r, 2:3))...); end
    if x < 0.64
        es = Any[gent(r, w, d - 1, vars) for _ in 1:rand(r, 1:2)]
        chance(r, 0.25) && push!(es, chance(r, 0.7) ? curly(:Vararg, gent(r, w, d - 1, vars)) : curly(:Vararg, gent(r, w, d - 1, vars), rand(r, 1:2)))
        return curly(:Tuple, es...)
    end
    if x < 0.74; return curly(:Vector, chance(r, 0.35) ? Expr(:<:, gent(r, w, d - 1, vars)) : gent(r, w, d - 1, vars)); end
    if x < 0.82; return curly(:Type, chance(r, 0.25) ? Expr(:<:, gent(r, w, d - 1, vars)) : gent(r, w, d - 1, vars)); end
    ts = traits(w)
    if x < 0.87 && length(ts) > 1; a, b = shuffle(r, ts)[1:2]; return curly(:All, inst(r, w, a, d - 1, vars), inst(r, w, b, d - 1, vars)); end
    v = fresh(vars); b = chance(r, 0.75) ? gent(r, w, max(d - 2, 0), vars) : nothing; lb = nothing
    b !== nothing && chance(r, 0.2) && ((lb, b) = (b, chance(r, 0.5) ? nothing : b))
    b === :Any && (b = nothing)
    body = gent(r, w, d - 1, vcat(vars, v, v))
    uses(body, v) && body !== v ? whr(body, [Par(v, lb, b)]) : body
end
uses(x, v) = x === v || (x isa Expr && any(a -> uses(a, v), x.args))
inst(r, w, d::Dec, n, vars) = isempty(d.pars) || chance(r, 0.3) ? d.name : curly(d.name, (gent(r, w, 0, vars) for _ in d.pars)...)
"An application of `d`, mostly with arguments that meet the bounds."
function app(r, w, d::Dec, n, vars)
    isempty(d.pars) && return d.name
    k = chance(r, 0.15) ? 0 : chance(r, 0.15) ? rand(r, 1:length(d.pars)) : length(d.pars); k == 0 && return d.name
    args = Any[]; sub = Dict{Symbol,Any}()
    for p in d.pars[1:k]
        b = p.ub === nothing ? innerbound(w, d, p.name) : subst(p.ub, sub)
        a = b !== nothing && chance(r, 0.75) ? under(r, w, b, n - 1) : gent(r, w, n - 1, vars)
        chance(r, 0.12) && (a = Expr(:<:, a))
        push!(args, a); sub[p.name] = a isa Expr && a.head === :<: ? a.args[end] : a
    end
    curly(d.name, args...)
end
"The bound that a parameter `v` of `d` has to meet inside another parameter's bound, as `T` in `Q <: V{T}`."
function innerbound(w, d, v)
    f(x) = (x isa Expr || return nothing; if x.head === :curly && (e = find(w, x.args[1])) !== nothing; for (a, q) in zip(x.args[2:end], e.pars); a === v && q.ub !== nothing && isempty(allvars(q.ub)) && return q.ub; end; end; for a in x.args; y = f(a); y === nothing || return y; end; nothing)
    for q in d.pars; y = f(q.ub); y === nothing || return y; end; nothing
end
subst(x, sub) = x isa Symbol ? get(sub, x, x) : x isa Expr ? Expr(x.head, (subst(a, sub) for a in x.args)...) : x
"A type that should lie under `t`, by the declarations and memberships."
function under(r, w, t, n)
    c = Any[t]
    for d in w.decs; d.super !== nothing && bare(d.super) == bare(t) && push!(c, isempty(d.pars) ? d.name : n <= 0 ? d.name : app(r, w, d, n - 1, Symbol[])); end
    for m in w.mems; bare(m.trait) == bare(t) && isempty(m.pars) && (push!(c, m.member); push!(c, m.member)); end
    for (k, v) in SUPER; t !== :Any && t in v && push!(c, k); end
    t isa Expr && t.head === :curly && t.args[1] === :Union && append!(c, t.args[2:end])
    x = pick(r, c); x !== t && n > 0 && chance(r, 0.4) ? under(r, w, x, n - 1) : x
end

arg0(r, w, d) = d.pars[1].ub === nothing ? gent(r, w, 0) : under(r, w, d.pars[1].ub, 0)
"A world: traits (or, where `traits` is false, abstract types in their place), abstract types, structs, wrappers, memberships."
function genworld(r, usetraits::Bool)
    w = World(Dec[], Mem[]); tk = usetraits ? :trait : :abstract
    dec!(k, n, ps, s) = (sd = s === nothing ? nothing : find(w, bare(s)); push!(w.decs, Dec(k, n, ps, s, k !== :trait && sd !== nothing && sd.kind === :trait)))
    dec!(tk, :X, Par[], nothing)
    chance(r, 0.6) && dec!(tk, :Y, Par[], chance(r, 0.4) ? :X : nothing)
    chance(r, 0.4) && dec!(tk, :Z, [Par(:T, nothing, chance(r, 0.2) ? :X : nothing)], chance(r, 0.3) ? :X : nothing)
    supers() = (s = pick(r, vcat(Any[nothing, nothing], Any[d for d in w.decs if d.kind !== :struct])); s === nothing ? nothing : isempty(s.pars) ? s.name : curly(s.name, arg0(r, w, s)))
    chance(r, 0.6) && dec!(:abstract, :A, Par[], chance(r, 0.4) ? supers() : nothing)
    chance(r, 0.5) && dec!(:abstract, :B, [Par(:T, nothing, chance(r, 0.3) ? gent(r, w, 0) : nothing)], chance(r, 0.25) ? :X : nothing)
    for n in (:S, :D, :E)[1:rand(r, 2:3)]; dec!(:struct, n, Par[], n === :S || chance(r, 0.4) ? nothing : supers()); end
    for n in (:W, :V, :G)[1:rand(r, 1:3)]
        ps = Par[]; names = Symbol[]
        for v in (:T, :Q)[1:rand(r, 1:2)]
            b = chance(r, 0.25) ? nothing : bound(r, w, names); push!(ps, Par(v, nothing, b)); push!(names, v)
        end
        s = nothing
        if chance(r, 0.4)
            c = filter(d -> d.kind !== :struct, w.decs); x = pick(r, c)
            s = isempty(x.pars) ? x.name : curly(x.name, x.pars[1].ub === nothing && chance(r, 0.8) ? pick(r, names) : arg0(r, w, x))
        end
        dec!(:struct, n, ps, s)
    end
    usetraits && for _ in 1:rand(r, 1:4); m = genmem(r, w); m === nothing || any(x -> string(x.member) == string(m.member) && bare(x.trait) == bare(m.trait), w.mems) || push!(w.mems, m); end
    w
end
"The bound of a wrapper's variable: a type, an earlier variable, or an application to one."
function bound(r, w, names)
    if !isempty(names) && chance(r, 0.45)
        v = pick(r, names); ps = withpars(w)
        y = chance(r, 0.4) || isempty(ps) ? v : (d = pick(r, ps); curly(d.name, (v for _ in d.pars)...))
        return chance(r, 0.3) ? curly(:Union, :Nothing, y) : chance(r, 0.15) ? curly(:Vector, y) : y
    end
    ts = Any[d.name for d in w.decs if d.kind !== :struct && isempty(d.pars)]
    b = isempty(ts) || chance(r, 0.15) ? :Real : pick(r, ts); chance(r, 0.15) ? gent(r, w, 1) : b
end
function genmem(r, w)
    t = pick(r, traits(w)); x = rand(r)
    if x < 0.5; s = pick(r, Any[:S, :S, :D, :Int, atomdecs(w)...]); ps = Par[]
    elseif x < 0.7 && !isempty(withpars(w)); d = pick(r, withpars(w)); s = curly(d.name, (p.name for p in d.pars)...); ps = d.pars
    elseif x < 0.85; ps = [Par(:T, nothing, chance(r, 0.6) ? pick(r, traits(w)).name : nothing)]; s = curly(:Vector, :T)
    elseif x < 0.95; s = curly(:Type, gent(r, w, 1)); ps = Par[]
    else; s = curly(:Tuple, gent(r, w, 0)); ps = Par[]; end
    s == t.name && return nothing
    d = find(w, bare(s)); d !== nothing && d.kind !== :trait && bare(d.super) === t.name && return nothing      # (declared with its definition)
    a = isempty(t.pars) ? t.name : curly(t.name, !isempty(ps) && chance(r, 0.6) ? ps[1].name : arg0(r, w, t))
    Mem(a, s, ps)
end

# -- places in an expression: paths of argument indices, the head of a `curly` and the names bound by a `where` left out
function paths(x, p = Int[], out = Vector{Int}[])
    push!(out, p); x isa Expr || return out
    if x.head === :where; paths(x.args[1], vcat(p, 1), out); for i in 2:length(x.args); b = x.args[i]; b isa Expr && for j in eachindex(b.args); b.head in (:<:, :>:) && j == 1 && continue; b.head === :comparison && !(j in (1, 5)) && continue; paths(b.args[j], vcat(p, i, j), out); end; end
    elseif x.head === :curly; for i in 2:length(x.args); a = x.args[i]; a isa Expr && a.head in (:<:, :>:) && length(a.args) == 1 ? paths(a.args[1], vcat(p, i, 1), out) : paths(a, vcat(p, i), out); end
    elseif x.head === :tuple; for i in eachindex(x.args); paths(x.args[i], vcat(p, i), out); end
    elseif x.head === :call; paths(x.args[1], vcat(p, 1), out)
    elseif x.head === :(::); paths(x.args[1], vcat(p, 1), out); paths(x.args[2], vcat(p, 2), out); end
    out
end
at(x, p) = isempty(p) ? x : at(x.args[p[1]], p[2:end])
put(x, p, y) = isempty(p) ? y : (e = Expr(x.head, x.args...); e.args[p[1]] = put(e.args[p[1]], p[2:end], y); e)
"The variables bound around the place `p`."
scope(x, p) = isempty(p) || !(x isa Expr) ? Symbol[] : vcat(x.head === :where && p[1] == 1 ? Symbol[parname(b) for b in x.args[2:end]] : x.head === :where ? Symbol[parname(b) for b in x.args[2:p[1]-1]] : Symbol[], scope(x.args[p[1]], p[2:end]))
parname(b) = b isa Symbol ? b : b.head === :comparison ? b.args[3] : b.args[1]
topar(b) = b isa Symbol ? Par(b) : b.head === :comparison ? Par(b.args[3], b.args[1], b.args[5]) : b.head === :<: ? Par(b.args[1], nothing, b.args[2]) : Par(b.args[1], b.args[2], nothing)
freevars(x, known) = x isa Symbol ? (x in known ? Symbol[x] : Symbol[]) : x isa Expr ? unique(reduce(vcat, Any[freevars(a, known) for a in x.args]; init = Symbol[])) : Symbol[]
const VARS = (:T, :Q, :R, :P1, :P2, :P3, :P4, :P5, :P6, :P7, :P8, :P9)
closed(x, p) = isempty(intersect(freevars(at(x, p), VARS), scope(x, p)))
allvars(x) = freevars(x, VARS)

# -- wider types, and other spellings of one type
function ups(r, w, t)
    t isa Symbol || (t isa Expr && t.head === :curly) || return Any[]
    c = copy(get(SUPER, t, Any[])); d = find(w, bare(t))
    if d !== nothing && d.super !== nothing && (t isa Symbol) == isempty(d.pars)
        s = isempty(d.pars) ? d.super : length(t.args) - 1 == length(d.pars) ? subst(d.super, Dict{Symbol,Any}(p.name => a for (p, a) in zip(d.pars, t.args[2:end]))) : nothing
        s === nothing || push!(c, s, s)
    end
    for m in w.mems; isempty(m.pars) && string(m.member) == string(t) && push!(c, m.trait, m.trait); end
    c
end
"A type that should lie above `t`."
function widen(r, w, t)
    p = pick(r, paths(t)); s = at(t, p); x = rand(r); u = ups(r, w, s)
    if x < 0.45 && !isempty(u); return put(t, p, pick(r, u)); end
    if x < 0.60; return put(t, p, curly(:Union, s, gent(r, w, 0))); end
    if s isa Expr && s.head === :curly && find(w, s.args[1]) !== nothing && x < 0.75; return put(t, p, length(s.args) > 2 && chance(r, 0.5) ? curly(s.args[1:2]...) : s.args[1]); end
    isempty(p) || !closed(t, p) && return t
    v = fresh(allvars(t)); ub = isempty(u) || chance(r, 0.3) ? (chance(r, 0.5) ? s : nothing) : pick(r, u); lb = chance(r, 0.2) ? s : nothing
    b = put(t, p, v); chance(r, 0.5) && (b = replaceall(b, s, v)); whr(b, [Par(v, lb, ub === :Any ? nothing : ub)])
end
replaceall(x, a, b) = x == a ? b : x isa Expr ? Expr(x.head, (x.head === :curly && i == 1 ? y : replaceall(y, a, b) for (i, y) in enumerate(x.args))...) : x
"Every spelling of `t` one step away. Each step keeps the type: by the declared relation, in every world of memberships."
function respellings(w, t)
    out = Any[]
    for p in paths(t)
        s = at(t, p); s isa Expr || continue
        add(y) = push!(out, put(t, p, y)); v = fresh(allvars(t))
        if s.head === :where
            length(s.args) == 2 && (o = parname(s.args[2]); add(Expr(:where, replaceall(s.args[1], o, v), (b = topar(s.args[2]); parx(Par(v, b.lb, b.ub))))))
        elseif s.head === :curly && s.args[1] === :Union && length(s.args) > 2
            add(curly(:Union, reverse(s.args[2:end])...)); add(curly(:Union, s.args[2:end]..., s.args[2])); length(s.args) > 3 && add(curly(:Union, curly(:Union, s.args[3:end]...), s.args[2]))
        elseif s.head === :curly && s.args[1] === :Tuple
            for i in 2:length(s.args); a = s.args[i]; b = s.args
                if a isa Expr && a.head === :curly && a.args[1] === :Vararg
                    length(a.args) == 3 && a.args[3] isa Int && add(curly(b[1:i-1]..., (a.args[2] for _ in 1:a.args[3])...))
                    continue
                end
                isempty(intersect(allvars(a), scope(t, p))) && add(whr(curly(b[1:i-1]..., v, b[i+1:end]...), [Par(v, nothing, a === :Any ? nothing : a)]))
                a isa Expr && a.head === :curly && a.args[1] === :Union && length(a.args) == 3 && add(curly(:Union, curly(b[1:i-1]..., a.args[2], b[i+1:end]...), curly(b[1:i-1]..., a.args[3], b[i+1:end]...)))
            end
        elseif s.head === :curly && length(s.args) == 2 && s.args[1] === :Vector && !(s.args[2] isa Expr && s.args[2].head in (:<:, :>:)) && closed(t, p)
            add(whr(curly(:Vector, v), [Par(v, s.args[2], s.args[2])]))
        end
    end
    for p in paths(t); s = at(t, p); d = s isa Symbol ? find(w, s) : nothing
        d !== nothing && !isempty(d.pars) && d.kind !== :trait && push!(out, put(t, p, whr(curly(d.name, (q.name for q in d.pars)...), d.pars)))
    end
    unique(out)
end
"The wrapper of an application and each of its partial applications."
function partials(w, t)
    t isa Expr && t.head === :curly || return Any[]
    d = find(w, t.args[1]); d === nothing && return Any[]; n = length(d.pars); a = t.args[2:end]
    any(x -> x isa Expr && x.head in (:<:, :>:), a) && return Any[]
    out = Any[d.name]; length(a) == n || return out
    for k in 1:n-1; push!(out, curly(d.name, a[1:k]...)); end
    n == 2 && !uses(d.pars[2].ub, d.pars[1].name) && push!(out, whr(curly(d.name, d.pars[1].name, a[2]), d.pars[1:1]))
    out
end

# -- values: `S()`, `W{Int,S}()`, `Vector{T}()`, a tuple, a number
function genval(r, w, n = 1)
    x = rand(r); ds = filter(d -> d.kind === :struct, w.decs)
    if n > 0 && x < 0.15; return Expr(:tuple, (genval(r, w, n - 1) for _ in 1:rand(r, 1:2))...); end
    if n > 0 && x < 0.35; return Expr(:call, curly(:Vector, gent(r, w, 1))); end
    if x < 0.45 || isempty(ds); return chance(r, 0.6) ? 1 : :nothing; end
    d = pick(r, ds); t = app(r, w, d, 1, Symbol[]); Expr(:call, t isa Symbol || any(a -> a isa Expr && a.head === :<:, t.args) || length(t.args) - 1 < length(d.pars) ? (isempty(d.pars) ? d.name : curly(d.name, (p.ub === nothing ? :Int : :S for p in d.pars)...)) : t)
end
isvalue(x) = x isa Int || x === :nothing || x isa Expr && x.head in (:call, :tuple, :(::))
"The type of a value, as written; of a type, `Type{T}`."
tyof(v) = v === 1 ? :Int : v === :nothing ? :Nothing : isvalue(v) ? (v.head === :tuple ? curly(:Tuple, map(tyof, v.args)...) : v.args[1]) : curly(:Type, v)
"The value behind an assertion of a wider type: what code knows of it. Of a type, `Type` of another spelling of it."
function known(r, w, v)
    t = tyof(v); isvalue(v) || (s = respellings(w, v); isempty(s) || (t = curly(:Type, pick(r, s))))
    for _ in 1:(isvalue(v) ? rand(r, 1:3) : rand(r, 0:1)); t = widen(r, w, t); end; Expr(:(::), v, t)
end
