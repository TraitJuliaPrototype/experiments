# gen.jl: random lookups that drop methods, as text (E-990). A lookup is a caller of a function at types that name sets; its methods have random signatures; an event is a
# membership declared later. Used by rand.jl (one session) and by randimg.jl (package images). What is drawn covers each way a drop is decided or narrowed: another callee
# (a constructor or functor with a bounded parameter), a bound, a nested bound, a declared supertype, a union, a vararg, an intersection, a kind, `Type{T}`, a variable shared between arguments.
using Random
const TYPES = """
abstract type AD end; abstract type AP{T} end
struct D1 <: AD end; struct D2 <: AD end; struct D3 end; struct N1 end
struct Ph{T} <: AP{T} end; struct Qh{A,B} <: AP{Vector{A}} end
@trait X; @trait Y; @trait Z; @trait X2 <: X; @trait P{A}; @trait R1 <: Y
struct Bd{T<:Y} <: AP{T} end; struct Bv{T<:Vector{<:Y}} end
struct W{T}; a::T; W{T}(a, b) where {T<:Y} = new{T}(a); end
struct Fn{T} end
const V = Vector
"""
const QTY = ["X", "X", "X", "Y", "P", "P{Int}", "P{<:Real}", "All{X,Y}", "All{X,Z}", "All{AD,X}", "All{V,X}", "Union{Nothing,X}", "Union{X,Y}", "Union{D2,X}", "Union{V{D1},X}", "V{<:X}", "V{<:Y}", "V{<:V{<:X}}", "Tuple{X,Int}", "Tuple{X,Y}", "Tuple{Int,X}",
    "Tuple{Vararg{X}}", "Tuple{X,Vararg{Y}}", "NTuple{2,X}", "Type{<:X}", "Type{<:Y}", "Type{<:V{<:X}}", "Ph{<:X}", "AP{<:X}", "Qh{<:X}", "Qh{<:X,<:Y}", "Bd", "Bv", "V{<:Union{X,D2}}", "Type{<:All{X,Y}}", "X2", "R1", "Tuple{V{<:X},Any}"]
const PLAINQ = ["D1", "D2", "AD", "Any", "Int", "V{D1}", "Nothing", "Type{D1}", "V"]
const MTY = ["D1", "D1", "D2", "AD", "D3", "Int", "Nothing", "Any", "X", "Y", "Z", "P{Int}", "X2", "V{D1}", "V{D2}", "V{<:AD}", "V", "V{<:Y}", "V{<:Z}", "V{V{D1}}", "V{<:V{<:Y}}", "V{<:V}", "Tuple{D1,Int}", "Tuple{D1,D2}", "Tuple{Y,Int}", "Tuple{Int,V{<:Y}}", "Tuple{Vararg{D1}}",
    "Tuple{D1,D1}", "Tuple{D1,Vararg{D2}}", "Tuple{D1}", "Tuple{}", "Type{D1}", "Type{<:AD}", "Type{<:Y}", "Type{V{D1}}", "Type{<:V{<:Y}}", "DataType", "UnionAll", "Type", "Ph{D1}", "Ph{<:Y}", "Ph{V{D1}}", "Qh{D1}", "Qh{D1,D2}", "Qh{<:Y}", "AP{D1}", "AP{V{D1}}", "AP{<:Z}", "Bd{D1}", "Bd", "Bv{V{D1}}",
    "Union{D1,Nothing}", "Union{D1,V{D2}}", "Union{V{<:Y},D3}", "All{AD,Y}", "All{Y,Z}", "Tuple{V{D1},Int}", "Tuple{V{<:Y},Int}", "Tuple{D1,Vararg{Y}}", "Tuple{Vararg{V{<:Y}}}"]
const SHARED = ["T", "T", "V{T}", "V{T}", "Type{T}", "Type{T}", "Ph{T}", "Tuple{T,Int}", "Tuple{T,T}", "Union{Nothing,T}", "V{V{T}}", "Type{V{T}}", "Bd{T}", "AP{T}", "Qh{T}", "Type{<:T}", "V{<:T}", "Tuple{Vararg{T}}"]
const BNDS = ["", "", "<:X", "<:Y", "<:AD", "<:Z", "<:V", "<:V{<:Y}", "<:Union{Y,D1}", "<:P{Int}"]
const CALLEES = ["g", "g", "g", "W{D1}", "W", "Fn", "Type"]                 # Type: a caller at `Type{<:X}` or `Type{<:W}`, so that constructors meet it
const EVENTS = ["X D1", "X D1", "X D2", "X D3", "X AD", "X V{D1}", "X V{T} where {T<:Y}", "X V{T} where {T<:Z}", "X V{T} where {T}", "X V{V{T}} where {T<:Y}", "X2 D1", "X2 V{T} where {T<:Y}", "Y D1", "Y D1", "Y D2", "Y D3", "Y AD", "Y V{D1}", "Y V{T} where {T<:Z}", "Z D1", "Z D2", "Z V{D1}", "Z V{T} where {T<:X}",
    "P{Int} D1", "P{Int} D2", "P{String} D1", "P{T} V{T} where {T}", "P{Float64} D3", "R1 D1", "R1 D2", "X Tuple{D1,Int}", "X Tuple{Y,Int}", "X Ph{T} where {T<:Y}", "X Ph{D1}", "X AP{D1}", "Y Ph{T} where {T<:X}", "X Type{D1}", "X Type{V{D1}}", "Y Type{D1}", "X Y", "X Bd", "X Int", "Y Int", "X Nothing"]
struct Lookup; name::String; pre::String; methods::Vector{String}; caller::String; types::Vector{String}; end
function lookup(rng, i)
    pick(v) = rand(rng, v); chance(p) = rand(rng) < p
    n = pick([1, 1, 2, 2, 3]); va = chance(0.15); g = "g$i"; ms = String[]; callee = pick(CALLEES)
    for k in 1:pick(2:4)
        b = ""
        if chance(0.35)
            as = [chance(0.75) ? pick(SHARED) : pick(MTY) for _ in 1:n]; any(a -> occursin(r"\bT\b", a), as) || (as[1] = "T"); b = "T" * pick(BNDS)
        else as = [pick(MTY) for _ in 1:n]; end
        if chance(0.3) && callee in ("W", "Fn", "W{D1}", "Type") && !occursin("T", b); b = isempty(b) ? "E" * pick(BNDS) : b * ", E" * pick(BNDS); f = callee == "Fn" ? "(::Fn$i{E})" : "W$i{E}"
        else f = callee == "Fn" ? "(::Fn$i{D1})" : callee in ("W", "Type") ? "W$i" : callee == "W{D1}" ? "W$i{D1}" : g; end
        push!(ms, string(f, "(", join(["x$j::$a" for (j, a) in enumerate(as)], ", "), va && chance(0.6) ? "..." : "", ")", isempty(b) ? "" : " where {$b}", " = $k"))
    end
    ts = [chance(0.8) ? pick(QTY) : pick(PLAINQ) for _ in 1:n]; all(in(PLAINQ), ts) && (ts[1] = "X")
    f = callee == "g" ? "typeof($g)" : callee == "W" ? "Type{W$i}" : callee == "W{D1}" ? "Type{W$i{D1}}" : callee == "Fn" ? pick(["Fn$i{D1}", "Fn$i{<:X}", "Fn$i{<:Y}"]) : pick(["Type{<:W$i}", "Type{<:W$i{<:Y}}", "Type{<:X}"])
    pre = "function $g end; struct W$i{T}; a::T; end; struct Fn$i{T} end; struct H$i; f::$f; $(join(["x$j::$t" for (j, t) in enumerate(ts)], "; ")); end"
    Lookup("$i", pre, ms, "c$i(h::H$i) = h.f($(join(["h.x$j" for j in 1:n], ", ")))$(va && chance(0.5) ? "" : "")", [f; ts])
end
# whether every recorded lookup of `c` finds the methods it recorded (compared as sets): the first that does not, or nothing
# With `why`: (signature, methods found now and not recorded, methods no longer found).
const C = Base.Compiler; const RU = C.ReinferUtils
holds(c) = c.max_world == typemax(UInt)
function changed(c)
    d = diff(c); d === nothing && return nothing
    string(d[1], ": +", [string(m.sig) for m in d[2]], " -", [string(m.sig) for m in d[3]])
end
function diff(c)
    isdefined(c, :edges) || return nothing
    es = c.edges; j = 1
    while j <= length(es)
        e = es[j]
        if e isa Int
            n = abs(e); s = es[j+1]; old = Any[RU.get_method_from_edge(es[j+1+k]) for k in 1:n]
            if !C.is_absence_sig(s)
                now = Base._methods_by_ftype(s, -1, Base.get_world_counter()); ms = now === nothing ? Any[] : Any[m.method for m in now]
                (isempty(setdiff(ms, old)) && isempty(setdiff(old, ms))) || return (s, setdiff(ms, old), setdiff(old, ms))
            end
            j += 2 + n
        elseif e isa Union{Core.CodeInstance,Core.MethodInstance,Core.Binding,Method}; j += 1
        else j += 2; end
    end
    nothing
end
# the wide records: "every membership of a set"
iswide(s) = (p = Base.unwrap_unionall(s).parameters[3].parameters[1]; p isa TypeVar && p.ub === Any)
wides(c) = isdefined(c, :edges) ? count(j -> c.edges[j] isa Int && C.is_absence_sig(c.edges[j+1]) && iswide(c.edges[j+1]), 1:length(c.edges)-1) : 0
pairs(c) = isdefined(c, :edges) ? count(j -> c.edges[j] isa Int && C.is_absence_sig(c.edges[j+1]) && !iswide(c.edges[j+1]), 1:length(c.edges)-1) : 0
codes(f) = (out = Core.CodeInstance[]; for m in methods(f), mi in Base.specializations(m); mi isa Core.MethodInstance && isdefined(mi, :cache) || continue; c = mi.cache; while true; push!(out, c); isdefined(c, :next) || break; c = c.next; end; end; out)
# A lookup may find a method that no value reaches (the meet of two types is an upper bound). A change is one that a program sees where a tuple of concrete types is under the call's types and
# under the new method's: such a tuple, or nothing. `ground`: the types tried, as text.
const GROUND = ["D1", "D2", "D3", "N1", "Int", "Nothing", "V{D1}", "V{D2}", "V{D3}", "V{V{D1}}", "V{V{D2}}", "V{V{V{D1}}}", "Ph{D1}", "Ph{D2}", "Ph{D3}", "Ph{V{D1}}", "Qh{D1,D2}", "Qh{D1,D1}", "Qh{D2,D1}", "Qh{V{D1},D1}", "Bd{D1}", "Bd{D2}", "Bd{V{D1}}", "Bv{V{D1}}", "V{Int}", "V{X}", "V{Union{D1,D2}}",
    "Tuple{D1,Int}", "Tuple{V{D1},Int}", "Tuple{D1,D2}", "Tuple{D1,D1}", "Tuple{D2,D2}", "Tuple{D1}", "Tuple{D3}", "Tuple{D2}", "Tuple{V{D1}}", "Tuple{}", "Tuple{Int,V{D1}}", "Tuple{Int,D1}", "Tuple{D1,D2,D2}", "Tuple{D1,D1,D1}", "Tuple{Int,Int}", "Tuple{V{D1},V{D1}}", "Tuple{V{D1},D1}", "Tuple{D3,Int}", "Tuple{D1,V{D1}}",
    "Type{D1}", "Type{D2}", "Type{AD}", "Type{V{D1}}", "Type{V}", "Type{V{V{D1}}}", "Type{Int}", "Type{Union{D1,D2}}", "Type{Ph{D1}}", "Type{X}"]
# The method must be the one called there, or make the call ambiguous.
function witness(sig, m, ground, callees)
    msig = m.sig
    ps = Base.unwrap_unionall(sig).parameters; n = length(ps)
    cand = Any[Any[t for t in (i == 1 ? callees : ground) if t <: Base.rewrap_unionall(ps[i], sig)] for i in 1:n]
    for x in Iterators.product(cand...); t = Tuple{x...}; t <: msig && t <: sig || continue; w = Base._which(t; raise = false); (w === nothing || w.method === m) && return t; end
    nothing
end
