# the inferred result of `iterate` at a RingBuffer of measurements, with the packages named loaded before
for p in split(ARGS[1], ","); Core.eval(Main, :(using $(Symbol(p)))); end
println(Base.return_types(iterate, Tuple{RingBuffer{Measurement{Float64}}}))
println(Base.return_types(iterate, Tuple{RingBuffer{Measurement{Float64}}, Int}))
println(Base.return_types(iterate, Tuple{RingBuffer{Float64}}))
