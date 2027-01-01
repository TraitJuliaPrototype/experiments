using TraitWorld
const CC = Base.Compiler
@trait Marked begin; end
struct M end; @implement Marked M
struct D <: Marked end; @implement Marked D
struct W{P, X<:Marked}; p::P; x::X; end
struct V{P, X}; p::P; x::X; end
abstract type AW{X<:Marked} end
struct C1{X<:Marked} <: AW{X} end; struct C2{X<:Marked} <: AW{X} end
sd(a, b) = Base.subtype_declared(a, b); L = CC.fallback_lattice
row(n, a, b) = println(rpad(n, 46), "<: ", rpad(a <: b, 6), "declared ", rpad(sd(a, b), 6), "typejoin ", rpad(string(Base.typejoin(a, b)), 30), " tmerge ", CC.tmerge(L, a, b))
row("W{Int,M}, W", W{Int,M}, W)
row("W{Int,M}, W{Float64,M}", W{Int,M}, W{Float64,M})
row("W{Int,D}, W{Float64,D}  (declared member)", W{Int,D}, W{Float64,D})
row("W{Int,M}, W{Int,X} where X<:Marked", W{Int,M}, W{Int,X} where X<:Marked)
row("W{Int,M}, W{Int,D}", W{Int,M}, W{Int,D})
row("V{Int,M}, V{Float64,M}", V{Int,M}, V{Float64,M})
row("V{Int,M}, V{P,X} where {P,X<:Marked}", V{Int,M}, V{P,X} where {P,X<:Marked})
row("C1{M}, C2{M}", C1{M}, C2{M})
row("C1{M}, AW", C1{M}, AW)
row("Vector{W{Int,M}}, Vector{<:W}", Vector{W{Int,M}}, Vector{<:W})
row("Tuple{W{Int,M}}, Tuple{W}", Tuple{W{Int,M}}, Tuple{W})
pick(b) = b ? W(1, M()) : W(1.0, M()); println("inferred of pick: ", Base.infer_return_type(pick, (Bool,)))
loop(n) = (x = W(1, M()); for i in 1:n; x = W(1.0, M()); end; x); println("inferred of loop: ", Base.infer_return_type(loop, (Int,)))
four(n) = n == 1 ? W(1, M()) : n == 2 ? W(1.0, M()) : n == 3 ? W("a", M()) : n == 4 ? W('a', M()) : W(0x1, M()); println("inferred of five kinds: ", Base.infer_return_type(four, (Int,)))
fourv(n) = n == 1 ? V(1, M()) : n == 2 ? V(1.0, M()) : n == 3 ? V("a", M()) : n == 4 ? V('a', M()) : V(0x1, M()); println("  the same with no bound: ", Base.infer_return_type(fourv, (Int,)))
# the join by the chain alone: the source of typejoin with the one question taken out
src = read(joinpath(Sys.BINDIR, "..", "..", "base", "promotion.jl"), String)
i = findfirst("function typejoin(@nospecialize(a), @nospecialize(b))", src).start; j = findnext("\nend\n", src, i).stop
t = replace(src[i:j], " && invoke(subtype_declared, Tuple{Any, Any}, a, getfield(bname, :wrapper))" => ""; count = 1); @assert t != src[i:j]
t = replace(t, "invoke(typejoin," => "invoke(tj,", "function typejoin(" => "function tj(")
N = Module(:N); Core.eval(N, :(using Base; using Base: _growbeg!, unwrapva, tailjoin, full_va_len, subtype_declared, Bottom, compilerbarrier, @_foldable_meta, @_nothrow_meta, @_nospecializeinfer_meta; using Core: compilerbarrier)); Base.include_string(N, t)
tj = N.tj
for (a, b) in ((W{Int,M}, W{Float64,M}), (C1{M}, C2{M}), (W{Int,M}, W{Int,D}), (W{Int,M}, W)); println("by the chain: ", a, ", ", b, " -> ", Base.invokelatest(tj, a, b)); end
ts = Any[]; for n in names(Base; all=true); isdefined(Base, n) || continue; x = getglobal(Base, n); x isa Type && push!(ts, x); end; unique!(ts)
bad = 0; n = 0; for a in ts, b in ts; global n += 1; x = try Base.typejoin(a, b) catch; :raises end; y = try Base.invokelatest(tj, a, b) catch; :raises end; x === y || (x isa Type && y isa Type && x == y) || (global bad += 1; bad <= 5 && println("differs: ", a, ", ", b, ": ", x, " | ", y)); end
println("pairs of Base's types: ", n, ", differing: ", bad)
