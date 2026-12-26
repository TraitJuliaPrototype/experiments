# a member that is a type's parameter, read from the type's parameters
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
struct Tag{V} end
@noinline tag(n::Int) = Tag{Pet(5)}()
first_(@nospecialize(x)) = loud((typeof(x)::DataType).parameters[1]::Animal)
const HOLD = Base.RefValue{Any}(nothing)
run_(n::Int) = (HOLD[] = tag(n); first_(HOLD[]))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
