# m440-review (E-868): what an application costs at a type with a large graph of fields, and the declaration of a field whose
# type shares its parameters.      cost.jl
using TraitWorld
@trait Q; struct HT; x::Int; end; struct Fi{T<:Q}; x::Union{Nothing,T}; end
@implement Q HT; @implement Q Vector{T} where {T}
ns(f, T, n) = (f(T); minimum((t = time_ns(); for _ in 1:n; f(T); end; (time_ns() - t) / n) for _ in 1:5))
struct L0{T}; x::Union{Nothing,Fi{T}}; end
for i in 1:64; Core.eval(Main, Meta.parse("struct L$i{T}; a::Union{Nothing,L$(i-1){T}}; b::Union{Nothing,L$(i-1){Vector{T}}}; end")); end
@noinline ap(@nospecialize(F), @nospecialize(T)) = F{T}
for i in (0, 4, 8, 16, 32, 64)
    F = getglobal(Main, Symbol(:L, i)); t0 = @elapsed Base.invokelatest(ap, F, HT)
    println("fields' types ", lpad((i + 1) * (i + 2) ÷ 2, 5), ": first ", lpad(round(Int, t0 * 1e6), 8), " us, then ", lpad(round(Int, Base.invokelatest(ns, T -> ap(F, T), HT, i > 16 ? 20 : 500)), 9), " ns an application"); flush(stdout)
end
# a constructor called with a type inference does not know: what a program sees
struct Bx{T}; v::L16{T}; end; bx(x::T) where {T} = Bx{T}
v = Any[HT(1)]; g(v) = bx(v[1]); println("a dynamic call of an inferred constructor: ", round(Int, minimum((t = time_ns(); for _ in 1:1000; g(v); end; (time_ns() - t) / 1000) for _ in 1:5)), " ns")
struct P{A,B}; a::Ref{A}; b::Ref{B}; end; const PP{X} = P{X,X}
for d in (4, 12, 16, 20, 22, 24)
    s = foldl((a, _) -> "PP{$a}", 1:d; init = "Fi{T}")
    println("declaration, a parameter shared at depth ", d, ": ", round(@elapsed(Core.eval(Main, Meta.parse("struct S$d{T}; f::Union{Nothing,$s}; end"))) * 1e3; digits = 1), " ms"); flush(stdout)
    s = foldl((a, _) -> "PP{$a}", 1:d; init = "Ref{T}")
    println("   the same without a bound                 ", d, ": ", round(@elapsed(Core.eval(Main, Meta.parse("struct U$d{T}; f::Union{Nothing,$s}; end"))) * 1e3; digits = 1), " ms"); flush(stdout)
end
# many types that name the declared one: n fields
for n in (20, 100, 300)
    t = @elapsed Core.eval(Main, Meta.parse("struct M$n{T}; " * join(["f$i::Union{Nothing,Fi{Tuple{Val{$i},M$n{T}}}}" for i in 1:n], "; ") * "; end"))
    println("declaration, ", n, " fields that name the type: ", round(t * 1e3; digits = 1), " ms"); flush(stdout)
end
