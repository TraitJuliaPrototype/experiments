include(joinpath(@__DIR__, "p3_judge_defs.jl"))
struct S1; x::Int; end
const DEFAULT1 = S1(0)
tag1(x) = 1
combine1(a::Int, b::Int) = a + b
combine1(a::Float64, b::Float64) = 2
combine1(a, b) = "mixed"
sz1(s::S1) = combine1(tag1(DEFAULT1), tag1(s))
Base.infer_return_type(sz1, Tuple{S1})
w1 = Base.get_world_counter()
tag1(s::S1) = s.x + 0.5
m1 = which(tag1, Tuple{S1})
println("judge, unoptimized:")
display(Base.code_typed(sz1, Tuple{S1}; world = w1, interp = Judge(w1, m1), optimize = false))
println()
println("Julia after, unoptimized:")
display(Base.code_typed(sz1, Tuple{S1}; optimize = false))
println()
println("effects of tag1(::S1) after: ", Base.infer_effects(tag1, Tuple{S1}))
println("before (world w1), unoptimized:")
display(Base.code_typed(sz1, Tuple{S1}; world = w1, optimize = false))
println()
