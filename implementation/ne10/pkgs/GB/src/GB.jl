# ne10, gate n231: a checked package that calls GA's keyword function, gives GA's function to `map`, and reaches GA's `==` by a type
module GB
using TraitWorld, GA
@enforce_fully_typed @trait_module
export viakw, viamap, viain, opt
viakw(x::Int)::Int = kf(x; k = 2)
viamap(x::Int)::Int = length(map(inc, [x]))
viain(x::Int)::Int = K(x) in [K(x)] ? 1 : 0
opt(x::Int; k::Union{Nothing,Int} = nothing)::Int = k === nothing ? x : up(k)
up(k) = k + 1
end
