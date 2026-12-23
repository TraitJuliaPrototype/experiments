# seed 5807: a caller compiled as a MethodError after a membership that makes the method apply; the method names the sets the
# member joins at two places. Z is in P, M in Z and P; J joins Z (or P)
using TraitWorld
at(f, x...) = try Base.invokelatest(f, x...) catch e; e isa MethodError ? (occursin("ambiguous", sprint(showerror, e)) ? :A : :M) : nameof(typeof(e)) end
ev(s) = Core.eval(Main, Meta.parse(s))
struct A3 end; const bad = Ref(0)
R = ["(::Z, ::P)" => ["M(),J()", "J(),M()", "J(),J()"], "(::P, ::P)" => ["M(),J()", "J(),M()", "J(),J()"], "(::Z, ::Z)" => ["M(),J()"], "(::P, ::Int, ::P)" => ["M(),1,J()"], "(::P, ::P, ::P)" => ["M(),J(),M()"],
  "(::Z, ::Union{P,Int})" => ["M(),J()"], "(::Union{Z,Int}, ::Union{P,Int})" => ["M(),J()", "1,J()"], "(::Z, ::Vector{<:P})" => ["M(),J[]", "J(),M[]"], "(::T, ::S) where {T<:Z,S<:P}" => ["M(),J()"], "(::T, ::T) where {T<:P}" => ["J(),J()"],
  "(::Vector{<:P}, ::Vector{<:P})" => ["M[],J[]"], "(::Tuple{P,P})" => ["(M(),J())"], "(::P...)" => ["M(),J()"], "(::Z, ::P...)" => ["M(),J()", "J(),M()"], "(::Type{<:Z}, ::P)" => ["M,J()", "J,M()"], "(::T, ::Vector{T}) where {T<:P}" => ["J(),J[]"]]
n = 0
for how in ("Z", "P"), (sig, as) in R, a in as
    global n += 1; k = string(n); r(s) = replace(s, r"\b(Z|P|M|J)\b" => x -> x * k)
    for t in ("P", "Z"); ev("@trait $t$k"); end; ev("struct M$k end"); ev("struct J$k end"); ev("@implement P$k Z$k"); ev("@implement Z$k M$k"); ev("F$k" * r(sig) * " = 1")
    v = ev("(" * r(a) * ",)"); xs = join(["x$i" for i in eachindex(v)], ","); S = ev("S$k($xs) = F$k($xs)"); F = ev("F$k"); before = at(S, v...)
    ev("@implement $how$k J$k"); C = ev("C$k($xs) = F$k($xs)"); g = (at(F, v...), at(C, v...), at(S, v...)); ok = allequal(g); ok || (bad[] += 1)
    ev("delete_membership($how$k, J$k)"); h = (at(F, v...), at(C, v...), at(S, v...)); allequal(h) || (bad[] += 1)
    println("J in ", how, "  ", rpad(sig, 36), rpad(a, 14), before, "  ", g, ok ? "" : " STALE", "  out ", h, allequal(h) ? "" : " STALE")
end
println("stale: ", bad[])
