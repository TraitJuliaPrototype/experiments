# a member in the last arguments of a varargs method, of one type and any number, read where the tuple's type is forgotten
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
@noinline last_(@nospecialize(t)) = loud((t::Tuple)[end]::Animal)
@noinline many(n::Int, xs::Pet{Int}...) = last_(xs)
run_(n::Int) = many(n, Pet(n), Pet(n), Pet(n), Pet(n), Pet(n), Pet(n))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
