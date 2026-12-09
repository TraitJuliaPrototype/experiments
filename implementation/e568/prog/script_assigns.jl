# E-568: the build's script assigns Base.stdout itself (the build warns)
@eval Base stdout = stderr
function hello(args::Vector{String})
    println("x")
    println(stderr, "e")
    return 0
end
(@main)(args::Vector{String})::Cint = Cint(hello(args))
