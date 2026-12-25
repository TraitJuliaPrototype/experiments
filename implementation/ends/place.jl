# place.jl: 6000 definitions of a plain method, no package (place.sh)
ex = [Meta.parse("pf$i(x::Int, y::Vector{T}) where {T} = x") for i in 1:6000]
t = [@elapsed(Core.eval(Main, e)) for e in ex]; println("median us ", round(1e6*sort(t)[3000], digits=1))
