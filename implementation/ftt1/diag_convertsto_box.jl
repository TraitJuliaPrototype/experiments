# FT-T1 (T-198): what `ConvertsTo{T}` without kept forms does at a box, at run time and in the package check
using TraitWorld
b = try Core.Dynamic{ConvertsTo{Float64}}(Int8(3)) catch e; e end
println("the box: ", typeof(b), "; a member: ", b isa ConvertsTo{Float64})
b isa Exception || println("convert(Float64, box): ", try convert(Float64, b) catch e; sprint(showerror, e)[1:min(end, 120)] end)
f(x::X) where {X <: ConvertsTo{Float64}} = convert(Float64, x)
println("at a member: ", f(Int8(3)), "; check signature: ", TraitWorld.check_signature(which(f, (Int8,))).sig)
