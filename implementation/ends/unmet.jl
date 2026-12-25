# unmet.jl: a call over a union with an abstract type that holds no member: the match before was dropped by the lookup, its meet held no type
using TraitWorld
@trait R; @trait P{A}
struct H1; x::Int; end; struct F2 end; struct F3 end; struct F4 end; struct F5 end; abstract type AS{T} end; abstract type A0 end
f(::R) = 1; g(::P) = 1; g(@nospecialize x) = 0; h(::R, ::Int) = 1; k(::Vector{<:R}) = 1; t(::Type{T}, ::T) where T = 1; t(a, b) = 0
const C = Ref{Any}(H1(1))
const SRC = ["f(C[]::Union{AS,H1})", "f(C[]::Union{AS,H1,F2,F3,F4,F5})", "g(C[]::Union{A0,H1,F2,F3,F4,F5})", "g(C[]::Union{AS,H1,F2,F3,F4,F5})", "h(C[]::Union{A0,H1,F2,F3,F4,F5}, 1)", "t(R, C[]::Union{A0,H1,F2,F3,F4,F5})", "t(P, C[]::Union{AS,H1,F2,F3,F4,F5})", "convert(R, C[]::Union{A0,H1,F2,F3,F4,F5})", "(v = Vector{P}(undef, 1); v[1] = C[]::Union{A0,H1,F2,F3,F4,F5}; 1)"]
fs = [eval(Meta.parse("() -> $s")) for s in SRC]
ask(f) = try (r = Base.invokelatest(f); r isa H1 ? 1 : r) catch e; nameof(typeof(e)) end
b = map(ask, fs); foreach(ask, fs)
@implement R H1
@implement P{Int} H1
for (i, f) in enumerate(fs); a = ask(f); n = ask(eval(Meta.parse("() -> $(SRC[i])"))); println(rpad(SRC[i], 70), b[i], " -> ", a, ", new ", n, a === n ? "" : "   WRONG"); end
