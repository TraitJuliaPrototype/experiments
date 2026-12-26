# a function whose code a build infers a second time, for its source: then the exception it catches is known at its type alone, where the first time its field was known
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
struct Err <: Exception; x::Any; end
@noinline hide(@nospecialize(x))::Animal = x
@noinline raise(@nospecialize(t)) = throw(Err(t))
@noinline read_(@nospecialize(t)) = loud((t::Tuple)[1]::Animal)
run_(n::Int) = read_(try; raise((hide(Pet(n)), n)); catch e; (e::Err).x; end)
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
