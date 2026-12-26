include("lib.jl")
mod("P0", "export Q\nstruct Q; a::Int; end"; mode = "@enforce_fully_typed @trait_module")
Core.eval(Main, :(using Main.P0))
for (i, (r, b)) in enumerate([("Vector{Int}", "sortperm(v)"), ("Vector{T}", "sort(v)"), ("Vector{T}", "sort!(v)"), ("T", "maximum(v)"), ("Bool", "issorted(v)"), ("Int", "searchsortedfirst(v, x)"), ("Vector{Int}", "sortperm(v; rev = true)"), ("Vector{T}", "sort(v; rev = true)"), ("Vector{T}", "partialsort!(copy(v), 1:2)"), ("Int", "argmax(v)"), ("Tuple{T,T}", "extrema(v)"), ("Bool", "isless(x, x)"), ("Vector{Int}", "sortperm(v; by = identity)"), ("Vector{Int}", "partialsortperm(v, 1:1)[1:1]"), ("Vector{T}", "sort(v; alg = InsertionSort)"), ("Bool", "isless((x, 1), (x, 2))"), ("Bool", "(x, 1) < (x, 2)"), ("Bool", "v < v"), ("Bool", "isless(v, v)"), ("Int", "cmp(v, v)"), ("Int", "cmp((x, 1), (x, 2))")])
    println("-- ", b)
    mod("S$i", "export g\nfunction g(v::Vector{T}, x::T)::$r where {T}\n    return $b\nend"; n = 400) || continue
    run("S$i.g([Q(3), Q(2)], Q(1))"; n = 200)
    typed("S$i.g([Q(3), Q(2)], Q(1))"; n = 250)
end
