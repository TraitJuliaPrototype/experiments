include("lib.jl")
mod("U1", "export f\nfunction f(n::Int)::Int\n    for k in 1:n\n        q = k\n    end\n    return q\nend"); run("U1.f(3)"); 
mod("U2", "export g\nfunction g(v::Vector{T}, x::T)::Vector{T} where {T}\n    if length(v) > 1\n        return push!(v, zz)\n    end\n    return v\nend"); run("U2.g([1,2], 3)"); run("U2.g([1], 3)")
mod("U3", "export h\nh(n::Int)::Int = n > 3 ? undefined_helper(n) : n"); run("U3.h(4)")
mod("U4", "export h\nglobal later::Int\nh(n::Int)::Int = n > 3 ? later : n"); run("U4.h(4)")
isdefined(Main, :U1) && typed("U1.f(3)"); isdefined(Main, :U2) && typed("U2.g([1,2], 3)")
