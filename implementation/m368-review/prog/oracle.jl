# The review of m368 (E-850): an oracle for signatures at sets that asks Julia nothing. A signature is a small tree; the
# answer to "is this value's type under it, and what are its static parameters" is computed from the declared supertypes
# and a table of the memberships in force, kept beside Julia's.
#   (:n, name)  (:u, a, b)  (:app, head, (:eq|:sub, t)...)  (:tup, t...)  (:v, :T)
module Oracle
using Random
export N, U, App, Eq, Sub, Tup, V, src, World, matches_, wsub, deq, dsub, gen, sample_, Sig, sigsrc, apply_sig, vsrc
N(s) = (:n, Symbol(s)); U(a, b) = (:u, a, b); App(h, ps...) = (:app, Symbol(h), ps...); Eq(t) = (:eq, t); Sub(t) = (:sub, t); Tup(ts...) = (:tup, ts...); V(s) = (:v, Symbol(s))
struct World
    super::Dict{Symbol,Symbol}               # declared supertypes of the closed names (transitive by walking)
    sets::Set{Symbol}
    mem::Dict{Symbol,Set{Symbol}}            # name => the sets it is declared a member of (names or sets)
end
declsup(w, a) = (r = Symbol[]; while haskey(w.super, a); a = w.super[a]; push!(r, a); end; r)
function insets(w, a)                        # every set `a` is in: by its own entries, its declared supertypes', and the sets' own
    seen = Set{Symbol}(); q = [a; declsup(w, a)]
    while !isempty(q)
        for x in get(w.mem, pop!(q), ()); x in seen || (push!(seen, x); push!(q, x)); end
    end
    seen
end
src(t) = t[1] == :n ? string(t[2]) : t[1] == :v ? string(t[2]) : t[1] == :u ? "Union{$(src(t[2])),$(src(t[3]))}" :
    t[1] == :tup ? "Tuple{" * join(src.(t[2:end]), ",") * "}" : string(t[2]) * "{" * join([(p[1] == :sub ? "<:" : "") * src(p[2]) for p in t[3:end]], ",") * "}"
# a <: b for closed trees; `mem`: with the memberships
function sub_(w, a, b, mem)
    b == (:n, :Any) && return true
    a[1] == :u && return sub_(w, a[2], b, mem) && sub_(w, a[3], b, mem)
    b[1] == :u && return sub_(w, a, b[2], mem) || sub_(w, a, b[3], mem)
    if a[1] == :n
        b[1] == :n || return false
        return a[2] == b[2] || b[2] in declsup(w, a[2]) || (mem && b[2] in insets(w, a[2]))
    end
    a[1] == b[1] || return false
    if a[1] == :tup
        length(a) == length(b) || return false
        return all(sub_(w, a[i], b[i], mem) for i in 2:length(a))
    end
    a[2] == b[2] && length(a) == length(b) || return false
    all(3:length(a)) do i
        p, q = a[i], b[i]
        q[1] == :sub ? sub_(w, p[2], q[2], mem) : (p[1] == :eq && deq(w, p[2], q[2]))
    end
end
dsub(w, a, b) = sub_(w, a, b, false); wsub(w, a, b) = sub_(w, a, b, true)
deq(w, a, b) = dsub(w, a, b) && dsub(w, b, a)  # inside an invariant parameter: by the declared types (compiler §4.5, §4.9)
# the ways a value's type v is under the pattern p: each a list of constraints (var, :eq | :ge, type)
const Cs = Vector{Any}
both(xs, ys) = Cs[vcat(x, y) for x in xs for y in ys]
function cov(w, v, p)::Vector{Cs}
    p[1] == :v && return [Cs([(p[2], :ge, v)])]
    p == (:n, :Any) && return [Cs()]
    p[1] == :u && return vcat(cov(w, v, p[2]), cov(w, v, p[3]))
    if p[1] == :n
        return wsub(w, v, p) ? [Cs()] : Cs[]
    end
    v[1] == p[1] || return Cs[]
    if p[1] == :tup
        length(v) == length(p) || return Cs[]
        r = [Cs()]; for i in 2:length(p); r = both(r, cov(w, v[i], p[i])); end; return r
    end
    v[2] == p[2] && length(v) == length(p) || return Cs[]
    r = [Cs()]
    for i in 3:length(p); r = both(r, p[i][1] == :sub ? under(w, v[i][2], p[i][2]) : inv_(w, v[i][2], p[i][2])); end
    r
end
under(w, e, t) = t[1] == :v ? [Cs([(t[2], :low, e)])] : wsub(w, e, t) ? [Cs()] : Cs[]  # (`<:t` with t closed or a variable)
hasvar(t) = t[1] == :v || (t[1] == :u && (hasvar(t[2]) || hasvar(t[3]))) || (t[1] == :tup && any(hasvar, t[2:end])) || (t[1] == :app && any(p -> hasvar(p[2]), t[3:end]))
function inv_(w, e, t)::Vector{Cs}
    t[1] == :v && return [Cs([(t[2], :eq, e)])]
    hasvar(t) || return deq(w, e, t) ? [Cs()] : Cs[]
    t[1] == :app && e[1] == :app && e[2] == t[2] && length(e) == length(t) || return Cs[]
    r = [Cs()]; for i in 3:length(t); (t[i][1] == :eq && e[i][1] == :eq) || return Cs[]; r = both(r, inv_(w, e[i][2], t[i][2])); end; r
end
struct Sig; ps::Vector{Any}; va::Any; vars::Vector{Any}; nosp::Vector{Bool}; end      # vars: (name, bound), a bound may name an earlier variable
# whether the argument types vs are under the signature, and the static parameters (nothing: not determined here)
function apply_sig(w, s::Sig, vs)
    n = length(s.ps); (length(vs) == n || (s.va !== nothing && length(vs) >= n)) || return (false, nothing)
    r = [Cs()]
    for i in eachindex(vs); r = both(r, cov(w, vs[i], i <= n ? s.ps[i] : s.va)); isempty(r) && return (false, nothing); end
    sols = Any[]
    for cs in r; x = solve(w, s.vars, cs); x === nothing || push!(sols, x); end
    isempty(sols) && return (false, nothing)
    vals = Any[all(x -> x[i] == sols[1][i], sols) ? sols[1][i] : nothing for i in eachindex(s.vars)]
    (true, vals)
end
function solve(w, vars, cs)
    val = Dict{Symbol,Any}(); vals = Any[]
    lows = Dict(v[1] => Any[] for v in vars)
    for (name, bound) in vars
        eqs = Any[c[3] for c in cs if c[1] == name && c[2] == :eq]; ges = Any[c[3] for c in cs if c[1] == name && c[2] == :ge]
        lws = Any[c[3] for c in cs if c[1] == name && c[2] == :low]      # `<:T` inside a parameter: a lower bound, no value
        t = nothing
        if !isempty(eqs)
            t = eqs[1]
            all(e -> deq(w, e, t), eqs) && all(g -> wsub(w, g, t), ges) && all(g -> wsub(w, g, t), lws) || return nothing
        elseif !isempty(ges)
            t = ges[1]
            all(==(t), ges) || return nothing     # the diagonal rule (each value's type is concrete)
            all(g -> wsub(w, g, t), lws) || (length(ges) == 1 ? push!(lws, t) : return nothing)
            length(lws) > 0 && lws[end] == t && (t = nothing)
        end
        for t in (t === nothing ? lws : Any[t])
            b = bound
            if b[1] == :v
                # (a bound met once at an argument, and by no parameter, may be wider than that argument's type)
                fixed = any(c -> c[1] == b[2] && c[2] == :eq, cs) || count(c -> c[1] == b[2] && c[2] == :ge, cs) > 1
                fixed && val[b[2]] !== nothing ? (wsub(w, t, val[b[2]]) || return nothing) :
                    (b = only(v[2] for v in vars if v[1] == b[2]); wsub(w, t, b) || return nothing)
            else
                wsub(w, t, b) || return nothing
            end
        end
        val[name] = t; push!(vals, t)
    end
    vals
end
sigsrc(s::Sig; name = "F", body = "") = begin
    a = [(s.nosp[i] ? "@nospecialize(x$i::$(src(s.ps[i])))" : "x$i::$(src(s.ps[i]))") for i in eachindex(s.ps)]
    s.va === nothing || push!(a, "xs::$(src(s.va))...")
    "$name(" * join(a, ", ") * ")" * (isempty(s.vars) ? "" : " where {" * join(["$(v[1])<:$(src(v[2]))" for v in s.vars], ", ") * "}")
end
sigtype(s::Sig) = "Tuple{" * join([[src(p) for p in s.ps]; s.va === nothing ? String[] : ["Vararg{$(src(s.va))}"]], ",") * "}" *
    (isempty(s.vars) ? "" : " where {" * join(["$(v[1])<:$(src(v[2]))" for v in s.vars], ", ") * "}")
export sigtype, U_all
# --- random signatures and values. names: the world's names by kind -------------------------------------------------
rnd(r, xs) = xs[rand(r, 1:length(xs))]
function closed(r, nm, d = 1)     # a closed type for a parameter
    x = rand(r); x < 0.35 ? N(rnd(r, nm.sets)) : x < 0.7 ? N(rnd(r, nm.conc)) : x < 0.78 ? N(rnd(r, nm.abs)) : x < 0.84 ? N(:Any) :
        d > 0 ? U(closed(r, nm, 0), closed(r, nm, 0)) : N(rnd(r, nm.conc))
end
const HEADS = [(:Vector, 1), (:Bx, 1), (:Pr, 2), (:Type, 1)]
function gen(r, nm, vars; d = 2)
    x = rand(r)
    x < 0.17 && return N(rnd(r, nm.sets)); x < 0.25 && return N(rnd(r, nm.conc)); x < 0.31 && return N(rnd(r, nm.abs)); x < 0.38 && return N(:Any)
    x < 0.56 && return U(d > 0 ? gen(r, nm, (); d = d - 1) : N(rnd(r, nm.sets)), N(rnd(r, rand(r) < 0.5 ? nm.sets : nm.conc)))
    !isempty(vars) && x < 0.74 && return V(rnd(r, vars))
    d == 0 && return N(rnd(r, nm.sets))
    x < 0.95 && return (h = rnd(r, HEADS); App(h[1], [par(r, nm, vars) for _ in 1:h[2]]...))
    Tup([gen(r, nm, vars; d = 0) for _ in 1:rand(r, 1:2)]...)
end
par(r, nm, vars) = (x = rand(r); !isempty(vars) && x < 0.5 ? (rand(r) < 0.8 ? Eq(V(rnd(r, vars))) : Sub(V(rnd(r, vars)))) :
    x < 0.75 ? Sub(rand(r) < 0.7 ? N(rnd(r, nm.sets)) : closed(r, nm)) : Eq(closed(r, nm)))
function genvars(r, nm, p = 0.45)
    rand(r) < p || return Any[]
    b() = rand(r) < 0.3 ? N(:Any) : rand(r) < 0.6 ? N(rnd(r, nm.sets)) : U(N(rnd(r, nm.sets)), N(rnd(r, [nm.sets; nm.conc])))
    vs = Any[(:T, b())]; rand(r) < 0.35 && push!(vs, (:S, rand(r) < 0.5 ? V(:T) : b())); vs
end
export genvars, gensig
occ(t, n) = t[1] == :v ? t[2] == n : t[1] == :n ? false : t[1] == :app ? any(p -> occ(p[2], n), t[3:end]) : any(q -> occ(q, n), t[2:end])
function gensig(r, nm, n)
    vs = genvars(r, nm); ps = Any[gen(r, nm, first.(vs)) for _ in 1:n]; va = rand(r) < 0.1 ? gen(r, nm, first.(vs); d = 0) : nothing
    used(x) = any(p -> occ(p, x), ps) || (va !== nothing && occ(va, x))
    vs = filter(v -> used(v[1]) || any(u -> u[1] != v[1] && occ(u[2], v[1]) && used(u[1]), vs), vs)   # (Julia drops a variable that does not occur)
    Sig(ps, va, vs, [rand(r) < 0.6 for _ in 1:n])
end
# a value's type: a concrete name, an application at closed parameters, a tuple; `sample_` instantiates a pattern
anyval(r, nm, d = 1) = (x = rand(r); x < 0.7 || d == 0 ? N(rnd(r, nm.conc)) : x < 0.93 ? (h = rnd(r, HEADS); App(h[1], [Eq(closed(r, nm)) for _ in 1:h[2]]...)) : Tup(anyval(r, nm, 0)))
function sample_(r, w, nm, p, asg, vars)
    p[1] == :v && return get!(() -> sample_(r, w, nm, bnd(vars, p[2]), asg, vars), asg, (p[2], :c))
    p[1] == :u && return sample_(r, w, nm, p[rand(r, 2:3)], asg, vars)
    p == (:n, :Any) && return anyval(r, nm)
    p[1] == :n && return p[2] in nm.conc ? p : (c = [x for x in nm.conc if wsub(w, N(x), p)]; isempty(c) ? N(rnd(r, nm.conc)) : N(rnd(r, c)))
    p[1] == :tup && return Tup([sample_(r, w, nm, q, asg, vars) for q in p[2:end]]...)
    App(p[2], [Eq(sampar(r, w, nm, q, asg, vars)) for q in p[3:end]]...)
end
bnd(vars, n) = (b = only(v[2] for v in vars if v[1] == n); b[1] == :v ? bnd(vars, b[2]) : b)
function sampar(r, w, nm, q, asg, vars)
    t = q[2]
    if t[1] == :v
        return get!(asg, (t[2], :i)) do; b = bnd(vars, t[2]); rand(r) < 0.5 && b != (:n, :Any) ? b : (rand(r) < 0.5 ? N(rnd(r, nm.sets)) : sample_(r, w, nm, b == (:n, :Any) ? N(rnd(r, nm.conc)) : b, Dict(), vars)); end
    end
    t[1] == :app && return App(t[2], [Eq(sampar(r, w, nm, z, asg, vars)) for z in t[3:end]]...)
    q[1] == :eq ? t : rand(r) < 0.4 ? t : t == (:n, :Any) ? closed(r, nm) : sample_(r, w, nm, t, asg, vars)
end
argtypes(r, w, nm, s::Sig, n) = (asg = Dict(); Any[rand(r) < 0.15 ? anyval(r, nm) : sample_(r, w, nm, i <= length(s.ps) ? s.ps[i] : s.va === nothing ? N(:Any) : s.va, asg, s.vars) for i in 1:n])
export argtypes, anyval, closed, rnd
end
