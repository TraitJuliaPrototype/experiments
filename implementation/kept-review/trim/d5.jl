# as d4 with an element of a vector? No: a vector is not taken apart. The place is there, the member is counted, the binary is right (a control)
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
loud(d::Dog) = d.n; loud(d::Pet) = 41
hears(v::Vector{Animal}) = loud(v[1])
function (@main)(args::Vector{String})
    println(Core.stdout, hears(Animal[Pet(length(args))]))
    return 0
end
