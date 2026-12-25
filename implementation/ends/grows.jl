# grows.jl <1..8>: a method that matched a part of the call before, and a larger part after: the inferred result changes
using TraitWorld
@trait R; @trait P{A}
struct H1; x::Int; end; struct F2 end; struct F3 end; struct F4 end; struct F5 end; abstract type A0 end; struct K <: A0 end
q(::A0) = 1; q(::H1) = "s"; q(x) = 2.5
f(x::R) = q(x); t(::Type{T}, x::T) where T = q(x); g(x::R) = q(x); g(@nospecialize x) = 0; tf(::Type{T}, x::T) where T = q(x); tf(a, b) = 0
@implement R K
@implement P{Int} K
const C = Ref{Any}(K())
const SRC = ["f(C[]::Union{A0,H1,F2,F3,F4,F5})", "g(C[]::Union{A0,H1,F2,F3,F4,F5})", "t(R, C[]::Union{A0,H1,F2,F3,F4,F5})", "t(P, C[]::Union{A0,H1,F2,F3,F4,F5})", "tf(R, C[]::Union{A0,H1,F2,F3,F4,F5})", "tf(P, C[]::Union{A0,H1,F2,F3,F4,F5})", "f(C[]::Union{A0,H1})", "t(P, C[]::Union{A0,H1})"]
i = parse(Int, ARGS[1]); s = SRC[i]; f_ = eval(Meta.parse("() -> $s")); w = eval(Meta.parse("() -> (r = $s; typeof(r))"))
ask(f) = try string(Base.invokelatest(f)) catch e; string(nameof(typeof(e))) end
a = ask(f_); ask(w); rt = Base.return_types(f_, ()); C[] = H1(1); ask(f_)
@implement R H1
@implement P{Int} H1
print(rpad(s, 50), "inferred ", rt, " K ", a, "; H1 after: "); flush(stdout)
o = ask(f_); o2 = ask(w); n = ask(eval(Meta.parse("() -> $s"))); println(o, " typeof ", o2, ", new ", n, o == n ? "" : "   WRONG")
