# The proxy, second part: the elementary functions, each of one argument (`hypot` of two).
module OpsElementary
using TraitWorld
@trait_module
export Elementary
@trait Elementary <: FloatLike begin
    Base.exp(a::Elementary)::Self
    Base.expm1(a::Elementary)::Self
    Base.log(a::Elementary)::Self
    Base.log1p(a::Elementary)::Self
    Base.log2(a::Elementary)::Self
    Base.log10(a::Elementary)::Self
    Base.sin(a::Elementary)::Self
    Base.cos(a::Elementary)::Self
    Base.tan(a::Elementary)::Self
    Base.atan(a::Elementary)::Self
    Base.sinh(a::Elementary)::Self
    Base.cosh(a::Elementary)::Self
    Base.tanh(a::Elementary)::Self
    Base.hypot(a::Elementary, b::Self)::Self
end
for T in (Float16, Float32, Float64, BigFloat); @eval @implement Elementary $T; end
end
