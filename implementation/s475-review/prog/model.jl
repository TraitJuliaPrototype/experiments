# The rule's one sentence as a set model, computed without Julia's subtyping, against `Base.morespecific`:
#   every closed type but `Any` is a member of every trait (X); the order is that of subsets; ties go by the declared
#   types and the supertraits (O). Random signatures of `NA` arguments with unions, intersections, variables with upper and
#   lower bounds that bound one another, diagonal variables, Vector{..}, Type{..}, tuples, a Vararg at the end.
#     model.jl <seed> <signatures> <arguments> [novars|nova]
using TraitWorld, Random
const SEED, NS, NA = parse.(Int, ARGS[1:3]); const OPT = ARGS[4:end]
abstract type AV end; struct V1 <: AV end; struct V2 <: AV end; struct HT end
@trait Q; @trait R; @trait Sub; @implement Q Sub; @implement Q HT; @implement R V1
struct SD <: Q end
# ---- base values: closed ones (a phantom subtype of each abstract type), and set phantoms
const CL = [:Int, :F64, :numx, :V1, :V2, :avx, :HT, :SD]
const PH = [(:Q,), (:R,), (:Sub, :Q), (:Q, :R), (:Sub, :Q, :R)]           # up-closed for the order
const PHD = [(:Q,), (:R,), (:Sub,), (:Q, :R), (:Sub, :Q), (:Sub, :R), (:Sub, :Q, :R)]   # for identity, no supertrait
const BASE = Any[CL; PH; :none]
const BASED = Any[CL; PHD; :none]
closedin(v::Symbol, n) = v === n || (n === :AV && v in (:V1, :V2, :avx)) || (n === :Number && v in (:Int, :F64, :numx))
isset(n) = n in (:Q, :R, :Sub)
# ---- type expressions: Symbol | (:U,a,b) | (:A,a,b) | (:V,x) Vector{x} | (:VU,x) Vector{<:x} | (:T,x) Type{x} | (:TU,x) | (:P,a,b) Tuple{a,b} | (:var,i)
jl(e::Symbol, tv) = e === :F64 ? Float64 : e === :Any ? Any : e === :Number ? Number : e === :Int ? Int : getglobal(Main, e)
function jl(e, tv)
    k = e[1]; k === :var && return tv[e[2]]
    k === :U && return Union{jl(e[2], tv), jl(e[3], tv)}
    k === :A && return Base.invokelatest(Core.apply_type, Core.All, jl(e[2], tv), jl(e[3], tv))
    k === :V && return Vector{jl(e[2], tv)}
    k === :T && return Type{jl(e[2], tv)}
    if k === :VU || k === :TU
        t = TypeVar(:S, jl(e[2], tv)); return UnionAll(t, k === :VU ? Vector{t} : Type{t})
    end
    Tuple{jl(e[2], tv), jl(e[3], tv)}
end
# a type inside a parameter: (identity, O, X) as sets of base values
struct ET; d::Set{Any}; o::Set{Any}; x::Set{Any}; conc::Bool; co::Bool; cx::Bool; end   # (co, cx: whether it holds the closed composite types)
comp(e::Symbol, m) = e === :Any || (isset(e) && m === :x)
comp(e, m) = e[1] === :U ? comp(e[2], m) || comp(e[3], m) : comp(e[2], m) && comp(e[3], m)
inbase(v, e::Symbol, m) = e === :Any ? true : v === :none ? false :
    v isa Tuple ? (isset(e) && e in v) : isset(e) ? (m === :x || (v === :SD && (e === :Q))) : closedin(v, e)
inbase(v, e, m) = e[1] === :U ? inbase(v, e[2], m) || inbase(v, e[3], m) : e[1] === :A ? inbase(v, e[2], m) && inbase(v, e[3], m) : false
mk(e; conc = false) = ET(Set{Any}(v for v in BASED if inbase(v, e, :o)), Set{Any}(v for v in BASE if inbase(v, e, :o)), Set{Any}(v for v in BASE if inbase(v, e, :x)), conc, comp(e, :o), comp(e, :x))
const INNER = filter(e -> !("nosd" in OPT && e === :SD), Any[:Int, :F64, :V1, :V2, :HT, :SD, :AV, :Number, :Q, :R, :Sub, :Any, (:U, :Int, :Q), (:U, :V1, :R), (:U, :Number, :Q), (:U, :Q, :R), (:U, :Int, :V1), (:A, :Q, :R), (:A, :AV, :Q), (:U, :AV, :Sub), (:U, :Int, :F64)])
single(v) = (s = Set{Any}([v]); ET(Set{Any}([v]), s, s, true, false, false))
const ETS = ET[[mk(e; conc = e in (:Int, :F64, :V1, :V2, :HT, :SD)) for e in INNER]; [single(v) for v in BASE if v isa Tuple || v in (:numx, :avx, :none)]]
const MK = Dict{Any,ET}(); mkc(e) = get!(() -> mk(e), MK, e)
ety(e, env) = e isa Tuple && e[1] === :var ? env[e[2]] : mkc(e)
sub(a::ET, b::ET, m) = m === :x ? issubset(a.x, b.x) : issubset(a.o, b.o)
# ---- values
struct VV; k::Symbol; e::Any; end     # :b base value | :V ET index | :T ET index | :P (value, value)
const PV = (:Int, :numx, :V1, :V2, :avx, :SD, (:Q,), (:R,), (:Sub, :Q), (:Q, :R), (:Sub, :Q, :R))
const VALS = VV[[VV(:b, v) for v in BASE]; [VV(:V, i) for i in eachindex(ETS)]; [VV(:T, i) for i in eachindex(ETS)]; [VV(:P, (a, b)) for a in PV, b in PV][:]]
function isin(v::VV, e, env, m)
    if e isa Symbol
        v.k === :b && return inbase(v.e, e, m)
        return e === :Any || (isset(e) && m === :x)
    end
    k = e[1]
    k === :U && return isin(v, e[2], env, m) || isin(v, e[3], env, m)
    k === :A && return isin(v, e[2], env, m) && isin(v, e[3], env, m)
    k === :var && return v.k === :b ? v.e in (m === :x ? env[e[2]].x : env[e[2]].o) : m === :x ? env[e[2]].cx : env[e[2]].co
    (k === :V || k === :VU) && (v.k === :V || return false; E = ETS[v.e]; B = ety(e[2], env); return k === :V ? E.d == B.d : sub(E, B, m))
    (k === :T || k === :TU) && (v.k === :T || return false; E = ETS[v.e]; B = ety(e[2], env); return k === :T ? E.d == B.d : sub(E, B, m))
    v.k === :P && isin(VV(:b, v.e[1]), e[2], env, m) && isin(VV(:b, v.e[2]), e[3], env, m)
end
# ---- signatures: args, vars [(lb, ub)] (bounds are inner expressions, or (:var, j) with j < i)
struct Sig; args::Vector{Any}; vars::Vector{Any}; va::Bool; end
hasvar(e, i) = e isa Tuple && (e[1] === :var ? e[2] == i : any(x -> hasvar(x, i), e[2:end]))
inv(e, i) = e isa Tuple && (e[1] in (:V, :T, :VU, :TU) ? hasvar(e[2], i) : e[1] !== :var && any(x -> inv(x, i), e[2:end]))
cov(e, i) = e isa Tuple ? (e[1] === :var ? Int(e[2] == i) : e[1] in (:V, :T, :VU, :TU) ? 0 : e[1] === :P ? cov(e[2], i) + cov(e[3], i) : max(cov(e[2], i), cov(e[3], i))) : 0
function build(s::Sig)
    tv = TypeVar[]
    for (i, (l, u)) in enumerate(s.vars)
        push!(tv, TypeVar(Symbol(:T, i), l === nothing ? Union{} : jl(l, tv), u === nothing ? Any : jl(u, tv)))
    end
    as = Any[jl(a, tv) for a in s.args]; s.va && (as[end] = Vararg{as[end]})
    t = Tuple{as...}; for v in reverse(tv); t = UnionAll(v, t); end; t
end
const N = length(VALS)
function denote(s::Sig, m)
    n = length(s.args); out = falses(ntuple(_ -> N, n)); env = Vector{ET}(undef, length(s.vars))
    diag = [!any(a -> inv(a, i), s.args) && sum(a -> cov(a, i), s.args; init = 0) + (s.va && cov(s.args[end], i) > 0 ? 1 : 0) > 1 for i in eachindex(s.vars)]
    function go(i)
        if i > length(s.vars)
            cols = [BitVector(isin(v, a, env, m) for v in VALS) for a in s.args]
            all(any, cols) || return
            n == 1 ? (out .|= cols[1]) : n == 2 ? (out .|= cols[1] .& reshape(cols[2], 1, :)) : (out .|= cols[1] .& reshape(cols[2], 1, :) .& reshape(cols[3], 1, 1, :))
            return
        end
        l, u = s.vars[i]
        for T in ETS
            diag[i] && !T.conc && continue
            l === nothing || sub(ety(l, env), T, m) || continue
            u === nothing || sub(T, ety(u, env), m) || continue
            env[i] = T; go(i + 1)
        end
    end
    go(1); out
end
# (options: nosd, no type declared under a trait; nodiag, no variable at two covariant places; nolb, no lower bounds)
const rng = Xoshiro(SEED)
const BASIC = filter(e -> !("nosd" in OPT && e === :SD), Any[:Int, :V1, :AV, :Number, :Q, :R, :Sub, :Any, :HT, :SD])
function gen(nv, d = 0)
    r = rand(rng)
    nv > 0 && r < 0.35 && return (:var, rand(rng, 1:nv))
    r < 0.62 && return rand(rng, BASIC)
    r < 0.78 && return rand(rng, INNER)
    d > 0 && return rand(rng, INNER)
    x = nv > 0 && rand(rng) < 0.5 ? (:var, rand(rng, 1:nv)) : rand(rng, INNER)
    r < 0.86 && return (rand(rng, (:V, :VU)), x)
    r < 0.93 && return (rand(rng, (:T, :TU)), x)
    r < 0.97 && return (:U, gen(0, 1), (rand(rng, (:VU, :V)), rand(rng, INNER)))
    (:P, rand(rng, INNER), rand(rng, INNER))
end
function gensig()
    nv = "novars" in OPT ? 0 : rand(rng, (0, 0, 1, 1, 2)); vars = Any[]
    for i in 1:nv
        l = "nolb" in OPT ? nothing : rand(rng) < 0.15 ? rand(rng, INNER) : i > 1 && rand(rng) < 0.15 ? (:var, 1) : nothing
        u = i > 1 && l === nothing && rand(rng) < 0.4 ? (:var, 1) : rand(rng) < 0.75 && l === nothing ? rand(rng, INNER) : nothing
        push!(vars, (l, u))
    end
    Sig(Any[gen(nv) for _ in 1:NA], vars, nv == 0 && !("nova" in OPT) && rand(rng) < 0.15)
end
# a union's comparison with no trait at the top of either side is plain Julia's (its second test for a union), not transitive
topset(e, vars) = e isa Symbol ? isset(e) : e[1] === :A ? true : e[1] === :U ? topset(e[2], vars) || topset(e[3], vars) : e[1] === :var ? (u = vars[e[2]][2]; u !== nothing && topset(u, vars)) : false
hasun(e, vars) = e isa Tuple && (e[1] === :U || (e[1] === :var && (u = vars[e[2]][2]; u !== nothing && hasun(u, vars))))
inner(e, vars) = e isa Tuple ? (e[1] in (:VU, :TU, :P) ? Any[e[2:end]...] : e[1] in (:U, :A) ? Any[x for y in e[2:end] for x in inner(y, vars)] : Any[]) : Any[]
plainun(a, va, b, vb) = (!topset(a, va) && !topset(b, vb) && (hasun(a, va) || hasun(b, vb))) || any(plainun(x, va, y, vb) for x in inner(a, va), y in inner(b, vb))
plainpair(s, t) = any(i -> plainun(s.args[i], s.vars, t.args[i], t.vars), eachindex(s.args))
usesset(e) = e isa Tuple ? any(usesset, e[2:end]) : e isa Symbol && isset(e)
function main()
    sigs = Any[]; seen = Set{Any}(); tries = 0
    while length(sigs) < NS && (tries += 1) < 50NS
        s = gensig(); all(i -> any(a -> hasvar(a, i), s.args), eachindex(s.vars)) || continue
        "nodiag" in OPT && any(i -> sum(a -> cov(a, i), s.args) > 1, eachindex(s.vars)) && continue
        t = try build(s) catch; continue end
        t in seen && continue; push!(seen, t)
        x = denote(s, :x); any(x) || continue
        push!(sigs, (; s, t, x, o = denote(s, :o), set = any(usesset, s.args) || any(b -> any(usesset, b), s.vars)))
    end
    n = length(sigs); M = falses(n, n); cnt = Dict{String,Int}(); ex = Dict{String,Vector{String}}()
    hit(k, msg) = (cnt[k] = get(cnt, k, 0) + 1; v = get!(Vector{String}, ex, k); length(v) < 12 && (m = msg(); isempty(m) || push!(v, m)))
    none() = ""
    for i in 1:n, j in 1:n
        i == j && continue
        M[i, j] = try Base.morespecific(sigs[i].t, sigs[j].t) catch e; hit("RAISED", () -> string(sigs[i].t, "  |  ", sigs[j].t, "  ", first(sprint(showerror, e), 100))); false end
    end
    subs(a, b) = !any(a .& .!b)
    for i in 1:n, j in 1:n
        a, b = sigs[i], sigs[j]; (i == j || !(a.set || b.set) || a.s.va != b.s.va) && continue
        hit("pairs", none); s() = string(a.t, "  |  ", b.t)
        i < j && M[i, j] && M[j, i] && hit("both ways", s)
        ab, ba = subs(a.x, b.x), subs(b.x, a.x)
        if ab && !ba
            hit("subset", none); M[i, j] || hit(M[j, i] ? "subset, the other way" : "subset, not ordered", s)
        elseif ab && ba
            oab, oba = subs(a.o, b.o), subs(b.o, a.o)
            oab && !oba && (hit("tie", none); M[i, j] || hit(M[j, i] ? "tie, the other way" : "tie, not ordered", s))
            !oab && !oba && M[i, j] && hit("tie, neither narrower, ordered", s)
        elseif !ba && M[i, j] && any(a.x .& b.x)
            hit("neither a subset, ordered", s)
        end
    end
    for i in 1:n, j in 1:n, k in 1:n      # chains, where the three meet (by the model)
        (M[i, j] && k != i && M[j, k] && !M[i, k]) || continue
        a, b, c = sigs[i], sigs[j], sigs[k]
        (a.set || b.set || c.set) && a.s.va == b.s.va == c.s.va && any(a.o .& b.o .& c.o) || continue
        pl = plainpair(a.s, b.s) || plainpair(b.s, c.s) || plainpair(a.s, c.s)
        hit(string("chain ", M[k, i] ? "CIRCLE" : "not transitive", pl ? ", plain Julia's union rule in it" : ""), () -> string(a.t, "  |  ", b.t, "  |  ", c.t))
    end
    println("model seed $SEED, $n signatures of $NA arguments $(join(OPT, " ")): ", join(("$k $(cnt[k])" for k in sort!(collect(keys(cnt)))), "; "))
    for k in sort!(collect(keys(ex))); isempty(ex[k]) && continue; println("== ", k); foreach(l -> println("   ", l), ex[k]); end
end
main()
