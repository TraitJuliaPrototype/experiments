# a call that no answer resolves, in a callback's code, gives a member that nothing else makes: refused
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog; n::Int; end
legs(d::Dog)::Int = d.n
@implement Animal Dog
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; end
legs(p::Cat{T}) where {T} = 60
@implement Animal Cat{T} where {T}
loud(d::Dog) = d.n; loud(d::Pet) = 41; loud(d::Cat) = 61
make(n::Int) = Pet(n)
const F = Base.RefValue{Any}(make)
const OUT = Base.RefValue{Any}(Dog(1))
back(n::Cint)::Cint = (OUT[] = F[](Int(n)); Cint(0))
run_(n::Int) = (ccall(@cfunction(back, Cint, (Cint,)), Cint, (Cint,), n); loud(OUT[]::Animal))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
