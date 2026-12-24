using RingBuffers, Uncertain
for M in (Measurement{Float64}, Float64, String)
    R = RingBuffer{M}
    println(M, "\t", Base.return_types(iterate, Tuple{R}), "\t", Base.return_types(iterate, Tuple{R}), "\t", Base.return_types(eachindex, Tuple{R}), "\t", Base.return_types(getindex, Tuple{R,Int}))
end
