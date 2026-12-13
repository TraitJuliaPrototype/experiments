# FT-T1: the ODE program's 4 build errors, `convert(Union{Nothing, Interpolant}, interp)`: the closed build's reading
using TraitWorld
struct I1; a::Vector{Float64}; end
f(x::I1) = convert(Union{Nothing, I1}, x)
g(x::Int) = convert(Union{Nothing, Int}, x)
for (h, ts) in ((f, (I1,)), (g, (Int,)))
    r = fully_typed(h, ts)
    println(h, ": fully typed ", isfullytyped(r)); show(stdout, MIME"text/plain"(), r); println()
    println(code_typed(h, ts; optimize = true)[1])
    println("methods: ", Base._methods_by_ftype(Tuple{typeof(convert), Type{Union{Nothing, ts[1]}}, ts[1]}, -1, Base.get_world_counter()))
end
