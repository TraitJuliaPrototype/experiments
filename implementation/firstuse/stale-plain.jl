abstract type Grow end
struct FX{P} <: Grow; x::P; end
gsz(w::FX) = 1
viaset(x::Grow) = gsz(x)
s(n) = viaset(FX(n)); vec_(n) = (v = Vector{Grow}(undef, 1); v[1] = FX(n); gsz(v[1]))
a = (s(3), vec_(3)); @eval gsz(w::FX{Int}) = 3
println("plain types: before ", a, " after ", Base.invokelatest(s, 3), " ", Base.invokelatest(vec_, 3))
