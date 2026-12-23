# t527 (E-914): the time to infer plain assertions (no set in sight), and assertions at a set over a union: instructions of the process for n functions more.    cost.jl plain|sets <n>
using TraitWorld
@trait Q; struct A; v::Int; end; struct N; v::Int; end; @implement Q A
function mk(k, body)
    M = Module(gensym(:M)); Core.eval(M, :(using Base; import Main: Q, A, N))
    fs = [Core.eval(M, body(i)) for i in 1:k]; return fs
end
plain(i) = :(function $(Symbol(:f, i))(x::Union{Nothing,Int,String}, y::Union{Nothing,Float64}, v::Vector{Any})
    a = x::Int; b = y::Float64; c = v[$i]::Union{Int,Float64}; d = v[2]::Vector{Int}; e = (v[3]::Tuple{Union{Int,String},Int})[1]::Int; g = v[4]::AbstractVector; h = (x === nothing ? 1.0 : x)::Union{Int,Float64}
    return a + b + c + length(d) + e + length(g) + h end)
sets(i) = :(function $(Symbol(:s, i))(x::Union{Nothing,A}, y::Union{A,N}, v::Vector{Any})
    a = x::Q; b = y::Q; c = v[$i]::Q; d = v[2]::Union{Nothing,Q}; return a.v + b.v end)
const body, ts = ARGS[1] == "plain" ? (plain, (Union{Nothing,Int,String}, Union{Nothing,Float64}, Vector{Any})) : (sets, (Union{Nothing,A}, Union{A,N}, Vector{Any}))
foreach(f -> code_typed(f, ts), mk(50, body))
foreach(f -> Base.return_types(f, ts), mk(parse(Int, ARGS[2]), body))
