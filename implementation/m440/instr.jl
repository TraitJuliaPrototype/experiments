# m440 (E-859): instructions of `n` new plain parametric types (instr.sh).      instr.jl <n>
struct P3{T,N}; a::Vector{T}; b::Union{Nothing,Tuple{T,Int}}; c::Dict{Int,T}; end
@noinline app(@nospecialize(F), @nospecialize(T), @nospecialize(S)) = F{T,S}
new_types(n) = for i in 1:n; app(P3, Int, i); end
GC.enable(false); new_types(parse(Int, ARGS[1]))
