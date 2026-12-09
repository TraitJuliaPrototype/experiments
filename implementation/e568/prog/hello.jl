# E-568: a plain `println` in a trimmed program; built by juliac
function hello(args::Vector{String})
    println("x")
    println(stderr, "e")
    return 0
end
(@main)(args::Vector{String})::Cint = Cint(hello(args))
