# E-568 probe: a plain println in a binary built with TRIM=unsafe-warn (what the stream left in the image does)
function probe(args::Vector{String})
    println("x")
    println(stderr, "e")
    return 0
end
(@main)(args::Vector{String})::Cint = Cint(probe(args))
