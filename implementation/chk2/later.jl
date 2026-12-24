# later.jl <P> : does the verdict of the checked package P ask which members a trait has? P is checked; then a fully typed module brings six numbers and
# two collections of its own; then the kept verdicts of P that ended are counted, and P is checked again. (comp's typed environment: later.sh)
using TraitWorld
const B = TraitWorld.Bounds; const P = Base.require(Main, Symbol(ARGS[1]))
number(n) = """
struct $n <: Real; raw::Float64; end
$n(x::Int) = $n(Float64(x))
Base.promote_rule(::Type{$n}, ::Type{Float64}) = $n
Base.promote_rule(::Type{$n}, ::Type{Int}) = $n
Base.:+(a::$n, b::$n) = $n(a.raw + b.raw)
Base.:-(a::$n, b::$n) = $n(a.raw - b.raw)
Base.:-(a::$n) = $n(-a.raw)
Base.:*(a::$n, b::$n) = $n(a.raw * b.raw)
Base.:/(a::$n, b::$n) = $n(a.raw / b.raw)
Base.:<(a::$n, b::$n) = a.raw < b.raw
Base.:<=(a::$n, b::$n) = a.raw <= b.raw
Base.isless(a::$n, b::$n) = isless(a.raw, b.raw)
Base.zero(::Type{$n}) = $n(0.0)
Base.one(::Type{$n}) = $n(1.0)
Base.isequal(a::$n, b::$n) = isequal(a.raw, b.raw)
Base.:(==)(a::$n, b::$n) = a.raw == b.raw
Base.hash(a::$n, h::UInt) = hash(a.raw, h)
Base.abs(a::$n) = $n(abs(a.raw))
Base.isnan(a::$n) = isnan(a.raw)
Base.eps(a::$n) = $n(eps(a.raw))
Base.typemax(::Type{$n}) = $n(Inf)
Base.sqrt(a::$n) = $n(sqrt(a.raw))
@implement FloatLike $n
"""
coll(n) = """
struct $n{T}; items::Vector{T}; end
Base.iterate(b::$n{T}, i::Int) where {T} = i > length(b.items) ? nothing : (b.items[i], i + 1)
Base.iterate(b::$n{T}) where {T} = iterate(b, 1)
Base.length(b::$n{T}) where {T} = length(b.items)
Base.eltype(::Type{$n{T}}) where {T} = T
@implement Reiterable{T} $n{T} where {T}
@implement HasTLength{Int} $n{T} where {T}
"""
src = "module LaterSix\nusing TraitWorld\n$(get(ENV, "MODE", "@enforce_fully_typed")) @trait_module\n" * join(number.(["N$i" for i in 1:6])) * join(coll.(["C1", "C2"])) * "end\n"
one(s, n) = first(replace(string(s), r"\s+" => " ", "TraitWorld.StandIns." => ""), n)
function verdicts(l)
    r = Base.invokelatest(check_bounds, P)
    println("LATER\t", P, "\t", l, "\tpass ", count(v -> v.verdict === :pass, r.verdicts), " of ", length(r.verdicts), "\tresiduals ", sum(v -> length(v.residuals), r.verdicts; init = 0), "\t", round(r.seconds; digits = 1), " s")
    return Dict(v.method => v for v in r.verdicts)
end
function ended()
    K = B.kept_of(P); w = Base.get_world_counter()
    return Any[(e.method, [q for q in K.asks[e.rests] if !B.same_answer(q.answer, B.answer_of(q.kind, q.a, q.b, w))]) for e in B.ended_entries(K)]
end
B.take_kept!(P); e0 = Base.invokelatest(ended); a = verdicts("before")
include_string(Main, src)
B.take_kept!(P); e1 = filter(e -> !any(x -> x[1] === e[1], e0), Base.invokelatest(ended))
for (m, qs) in e0; println("  NOT HELD ", m.name, ":", m.line, isempty(qs) ? " (it rests on what no kept question names: checked again in each session)" : ""); foreach(q -> println("     ", q.kind, " ", one(q.a, 300)), first(qs, 4)); end
println("LATER\t", P, "\tkept verdicts of ", length(B.kept_of(P).entries), ": ended by the load of its dependencies ", length(e0), ", by the later module ", length(e1))
for (m, qs) in e1; println("  ENDED ", m.name, ":", m.line); foreach(q -> println("     ", q.kind, " ", one(q.a, 300)), first(qs, 4)); end
b = verdicts("after")
for (m, v) in b
    o = get(a, m, nothing)
    (o !== nothing && o.verdict === v.verdict && string(o.rt) == string(v.rt) && length(o.residuals) == length(v.residuals)) && continue
    println("  CHANGED ", m.name, ":", m.line, "\t", o === nothing ? "none" : o.verdict, " -> ", v.verdict, "\tresiduals ", o === nothing ? 0 : length(o.residuals), " -> ", length(v.residuals), "\t", one(v.rt, 80))
    for f in first(v.faults, 3); println("     ", one(f.what, 400)); end
end
