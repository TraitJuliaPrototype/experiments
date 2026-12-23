module TBCore
using TraitWorld
@enforce_fully_typed @trait_module
export Mat, entry, mul, gram
@trait Mat begin
    entry(m::Mat)::Float64
end
@declare mul(a, b)::Float64
mul(a::Mat, b::Mat) = entry(a) * entry(b)
gram(a::Mat, b::Mat)::Float64 = mul(a, b) + 1.0
end
