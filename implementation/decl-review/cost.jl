# what the Union result costs where the type is known: 0.5 * x + y in a loop, typed module against plain
module A
using TraitWorld
@enforce_fully_typed @trait_module
export ax!, ax2!
function ax!(a::Float64, x::Vector{T}, y::Vector{T})::Nothing where {T <: FloatLike}
    for i in 1:length(x)
        y[i] = a * x[i] + y[i]
    end
    return nothing
end
end
plain!(a, x, y) = (for i in 1:length(x); y[i] = a * x[i] + y[i]; end; nothing)
for T in (Float32, Float64)
    x = rand(T, 10^5); y = zeros(T, 10^5)
    for (n, f) in (("typed", A.ax!), ("plain", plain!), ("typed", A.ax!), ("plain", plain!)); f(0.5, x, y); t = minimum(@elapsed(f(0.5, x, y)) for _ in 1:200); println("COST ", T, " ", n, " ", round(t * 1e6; digits = 1), " us, ", @allocated(f(0.5, x, y)), " bytes, ", Base.return_types(f, Tuple{Float64, Vector{T}, Vector{T}})); end
end
