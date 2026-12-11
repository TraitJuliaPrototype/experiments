# the error of test/declared.jl:63 (`@implement Conv{Float64} CB`), printed
using TraitWorld
@trait Conv{To} begin
    @input To
    conv(c::Conv{To}, ::Type{To})::To
end
struct CB <: Conv{Int}; x::Int; end
conv(c::CB, ::Type{Int}) = Float64(c.x)
e = try @eval(@implement Conv{Float64} CB); nothing catch e; e end
while e isa LoadError; global e = e.error; end
println(typeof(e)); showerror(stdout, e); println()
