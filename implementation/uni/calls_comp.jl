# E-1012: the entries of RingBuffers, SortedMaps, TextTables, Uncertain and Numerics that pass both readings, called at unions. The same calls run in
# the packages' plain versions on Julia 1.13.2 (calls.sh); a row per call: entry, union, what it gives.      julia calls_comp.jl
using RingBuffers, SortedMaps, TextTables, Uncertain, Numerics
const RB = RingBuffers; const SM = SortedMaps; const TT = TextTables; const UC = Uncertain; const NU = Numerics
line(s) = replace(s, r"\s+" => " ", "RingBuffers." => "", "SortedMaps." => "", "Uncertain." => "", "Numerics." => "", "TextTables." => "")
function c(name, U, f)
    r = try string(typeof(Base.invokelatest(f)), " ", repr(Base.invokelatest(f))) catch e; e = e isa CapturedException ? e.ex : e; string("RAISES ", typeof(e), " ", e isa MethodError ? string(e.f) : first(sprint(showerror, e), 80)) end
    println("CALL\t", name, "\t", U, "\t", first(line(r), 400)); flush(stdout)
end
const MF = Union{Missing,Float64}; const IS = Union{Int,String}; const FF = Union{Float64,Float32}
for (U, a, b, d) in ((MF, 1.5, missing, 2.5), (IS, 1, "x", 2))
    v = U[a, b, d]; rb() = RB.RingBuffer(v; capacity = 2); n(name, f) = c("RingBuffers.$name", U, f)
    n("RingBuffer{T}(n)", () -> RB.RingBuffer{U}(3)); n("RingBuffer(items)", () -> RB.RingBuffer(v)); n("RingBuffer(items; capacity)", rb)
    n("capacity", () -> RB.capacity(rb())); n("isfull", () -> isfull(rb())); n("size", () -> size(rb())); n("IndexStyle", () -> IndexStyle(typeof(rb()))); n("getindex", () -> (rb()[1], rb()[2]))
    n("setindex!", () -> (r = rb(); r[1] = a; r[2] = b; collect(r))); n("push!", () -> collect(push!(rb(), a))); n("pushfirst!", () -> collect(pushfirst!(rb(), b))); n("append!", () -> collect(append!(rb(), v)))
    n("pop!", () -> pop!(rb())); n("popfirst!", () -> popfirst!(rb())); n("empty!", () -> length(empty!(rb()))); n("copy", () -> collect(copy(rb())))
    n("foreach", () -> (o = Any[]; foreach(x -> push!(o, x), rb()); o)); n("show", () -> sprint(show, rb())); n("show text/plain", () -> sprint(show, MIME"text/plain"(), rb()))
end
# SortedMap: V at the union, then K (its keys are compared: only a union whose parts have an order works in plain code too)
const Cx = Complex{Int}                 # (one type without an order: what raises at it raises for want of a bound, not of the union)
for (what, K, V, ks, vs) in (("V=$MF", Int, MF, (1, 3, 2), (1.5, missing, 2.5)), ("V=$IS", Int, IS, (1, 3, 2), (1, "x", 2)), ("K=Union{Missing,Float64}", MF, Int, (1.5, missing, 0.5), (1, 2, 3)),
                              ("K=Union{Int,String}", IS, Int, (1, "x", 2), (1, 2, 3)), ("K=Complex{Int}", Cx, Int, (1im, 2im, 3im), (1, 2, 3)))
    ps = Pair{K,V}[k => v for (k, v) in zip(ks, vs)]; m() = SM.SortedMap{K,V}(ps); n(name, f) = c("SortedMaps.$name", what, f); show_(x) = (collect(keys(x)), collect(values(x)))
    n("SortedMap{K,V}()", () -> show_(SM.SortedMap{K,V}())); n("SortedMap{K,V}(pairs)", () -> show_(m())); n("SortedMap(pairs)", () -> show_(SM.SortedMap(ps))); n("SortedMap(p...)", () -> show_(SM.SortedMap(ps...)))
    n("length", () -> length(m())); n("haskey", () -> haskey(m(), ks[2])); n("iterate", () -> [x.first for x in m()]); n("getindex", () -> m()[ks[2]]); n("get", () -> get(m(), ks[1], 0))
    n("get!(f, …)", () -> get!(() -> vs[2], m(), ks[2])); n("setindex!", () -> (x = m(); x[ks[1]] = vs[2]; show_(x))); n("delete!", () -> show_(delete!(m(), ks[2]))); n("pop!", () -> pop!(m(), ks[2])); n("empty!", () -> show_(empty!(m())))
    n("empty", () -> typeof(empty(m(), K, V))); n("copy", () -> show_(copy(m()))); n("first", () -> first(m())); n("last", () -> last(m())); n("floorkey", () -> SM.floorkey(m(), ks[1])); n("ceilkey", () -> SM.ceilkey(m(), ks[1]))
    n("between", () -> show_(SM.between(m(), ks[1], ks[1]))); n("filter!", () -> show_(filter!(kv -> isequal(kv.first, ks[1]), m()))); n("mergewith!", () -> show_(mergewith!((o, w) -> w, m(), m()))); n("merge!", () -> show_(merge!(m(), m())))
    n("countmap", () -> show_(SM.countmap(K[ks..., ks[1]]))); n("show text/plain", () -> sprint(show, MIME"text/plain"(), m()))
end
for (U, a, b, d) in ((MF, 1.5, missing, 2.5), (IS, 1, "x", 2))
    v = U[a, b, d]; n(name, f) = c("TextTables.$name", U, f); s(t) = sprint(show, t)
    n("cell(vector)", () -> TT.cell(v, 3)); n("addcolumn!", () -> s(TT.addcolumn!(TT.Table(), "a", v))); n("addcolumn!(; align)", () -> s(TT.addcolumn!(TT.Table(), "a", v; align = :left)))
    n("table(vector)", () -> s(TT.table(v))); n("table(vector; title)", () -> s(TT.table(v; title = "t"))); n("table(dict)", () -> s(TT.table(Dict{Int,U}(1 => b)))); n("table(dict; title)", () -> s(TT.table(Dict{U,U}(a => b); title = "t")))
end
# (the constructor raises at a union, `zero(T)`, and the reading refuses it: the values are made without it)
made(M, a, b) = eval(Expr(:new, M, a, b))
let U = FF, n(name, f) = c("Uncertain.$name", U, f), M = UC.Measurement{FF}, x = made(M, 1.5, 0.5f0), y = made(M, 2.5f0, 0.25)
    n("the constructor (refused by the reading)", () -> UC.value(M(1.5, 0.5f0)))
    n("value", () -> UC.value(x)); n("uncertainty", () -> UC.uncertainty(x)); n("float", () -> UC.value(float(x))); n("isfinite", () -> isfinite(x)); n("isnan", () -> isnan(x)); n("max", () -> UC.value(max(x, y))); n("min", () -> UC.value(min(x, y)))
    n("isequal", () -> isequal(x, x)); n("isless", () -> isless(x, y)); n("==", () -> x == y); n("Measurement{T}(m)", () -> UC.value(M(x))); n("Measurement(m)", () -> UC.value(UC.Measurement(x))); n("hash", () -> hash(x) == hash(made(M, 1.5, 0.5f0)))
    n("promote_rule", () -> promote_rule(M, FF)); n("promote_rule Int", () -> promote_rule(M, Int))
end
for (U, a, b) in ((MF, 1.5, missing), (IS, 1, "x"))
    tr() = NU.Trajectory(U[a, b], U[b, a]); n(name, f) = c("Numerics.$name", U, f)
    n("Trajectory", () -> (tr().t, tr().u)); n("length", () -> length(tr())); n("iterate", () -> [x[1] for x in tr()]); n("last", () -> last(tr())); n("eltype", () -> eltype(typeof(tr())))
end
let n(name, f) = c("Numerics.$name", FF, f)
    n("Interpolant(vectors)", () -> (i = NU.Interpolant([0.0, 1.0], FF[1.5, 2.5f0]); i.ys)); n("show LineFit", () -> sprint(show, NU.LineFit{FF}(1.5, 2.5f0, 0.5)))
end
