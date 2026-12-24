# The proxy: what the library alone could do. A trait of its own under Base's `FloatLike` that states the missing operations; each is a function of Base's, so its kept forms'
# methods are added when this package loads (GT-37).
module OpsMixed
using TraitWorld
@trait_module
export Floating
@trait Floating <: FloatLike begin
    Base.:/(a::Floating, n::Int)::Self
    Base.:/(n::Int, a::Floating)::Self
    Base.:*(a::Floating, n::Int)::Self
    Base.:*(n::Int, a::Floating)::Self
    Base.:+(a::Floating, n::Int)::Self
    Base.:+(n::Int, a::Floating)::Self
    Base.:-(a::Floating, n::Int)::Self
    Base.:-(n::Int, a::Floating)::Self
    Base.:<(a::Floating, n::Int)::Bool
    Base.:<(n::Int, a::Floating)::Bool
    Base.:<=(a::Floating, n::Int)::Bool
    Base.:<=(n::Int, a::Floating)::Bool
    Base.max(a::Floating, n::Int)::Self
    Base.min(a::Floating, n::Int)::Self
    Base.clamp(a::Floating, lo::Int, hi::Int)::Self
    Base.:-(a::Floating)::Self
    Base.iszero(a::Floating)::Bool
    Base.isfinite(a::Floating)::Bool
    Base.isinf(a::Floating)::Bool
    Base.inv(a::Floating)::Self
    Base.sign(a::Floating)::Self
end
for T in (Float16, Float32, Float64, BigFloat); @eval @implement Floating $T; end
end
