module ImgT
using TraitWorld
@trait PP; @trait QQ; @trait RR; abstract type AA end
struct A1 end; struct A2 end; struct A3 end; struct A4 <: AA end; struct Bx{T} end
@implement PP A1; @implement QQ A2; @implement PP A3; @implement QQ A3
f(::Any) = 0; f(::PP) = 1; f(::QQ) = 2; f(::AA) = 3; f(::Int) = 4
g(::Bx) = 0; g(::Bx{<:PP}) = 1; g(::Bx{<:Union{QQ,Int}}) = 2; g(::Bx{PP}) = 3; g(::Bx{Union{PP,A2}}) = 4
h(::Vector{T}, ::T) where {T} = T; h(::Any, ::Any) = nothing
k(::Vector{<:PP}, ::Any) = 1; k(::Vector, ::PP) = 2; k(::Any, ::Any) = 0
@noinline try_(f, a...) = try f(a...) catch e; nameof(typeof(e)) end
cf(x) = try_(f, x); cg(x) = try_(g, x); ck(x, y) = try_(k, x, y); wide(v) = [try_(f, x) for x in v]
warm() = (for x in Any[A1(), A2(), A3(), A4(), 1, "a"]; cf(x); end; for b in Any[Bx{A1}(), Bx{A2}(), Bx{A3}(), Bx{A4}(), Bx{PP}(), Bx{QQ}(), Bx{Union{PP,A1}}(), Bx{Union{PP,A2}}(), Bx{Int}()]; cg(b); end;
    for v in Any[A1[], A2[], PP[], Union{PP,A1}[]], x in Any[A1(), A2(), 1]; ck(v, x); end; wide(Any[A1(), A2(), 1]))
precompile(cf, (PP,)); precompile(cf, (Union{PP,Int},)); precompile(cg, (Bx{<:PP},)); precompile(wide, (Vector{Any},)); precompile(wide, (Vector{PP},))
warm()
end
