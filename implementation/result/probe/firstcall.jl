# The time of a first call at a new member of a pattern, with the check of that member at its first use and without (`result-nocheck`): 40 members, in this session.
#     a trait of 6 operations and a field; `use` calls them all at the member's type
using TraitWorld
@trait P{T} begin; @const v::T; a1(x::P{T})::T; a2(x::P)::Int; a3(x::P)::Bool; a4(x::P{T}, y::T)::T; a5(x::P)::String; a6(x::P)::Float64; end
struct B{T,N}; v::T; end; a1(b::B) = b.v; a2(b::B) = 2; a3(b::B) = true; a4(b::B{T}, y::T) where {T} = y; a5(b::B) = "s"; a6(b::B) = 1.0
@implement P{T} B{T,N} where {T,N}
use1(x::P) = a2(x)
useall(x::P) = (a4(x, a1(x)), a2(x) + a6(x), a3(x), a5(x), x.v)
run1(f, xs) = (ts = Float64[]; for x in xs; push!(ts, 1e3 * @elapsed(Base.invokelatest(f, x))); end; ts)
med(v) = (s = sort(v); s[(end + 1) ÷ 2])
xs = Any[B{T,N}(one(T)) for N in 1:10 for T in (Int, Float64, Float32, Int8)]; ys = Any[B{T,N}(one(T)) for N in 11:20 for T in (Int, Float64, Float32, Int8)]
run1(use1, xs[1:2]); run1(useall, ys[1:2])
println("CASE\tfirst call, one operation, ms\t", round(med(run1(use1, xs[3:end])); sigdigits = 3)); println("CASE\tfirst call, all six and the field, ms\t", round(med(run1(useall, ys[3:end])); sigdigits = 3))
