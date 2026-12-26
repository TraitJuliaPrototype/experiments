# the same with sets that never have a member: calls at them are met, and what their methods would make reaches another set; the count of that set must hold what does run,
# and the program is right (README §16)
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
@trait Ghost begin
    boo(::Self)::Int
end
struct Dog; n::Int; end
legs(d::Dog) = d.n
@implement Animal Dog
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = sizeof(T)
@implement Animal Pet{T} where {T}
struct White{T}; x::T; end
boo(w::White) = 1
@implement Ghost White{T} where {T}
loud(d::Dog) = d.n; loud(d::Pet{T}) where {T} = 40 + sizeof(T)
mutable struct Held; a::Animal; end
const SEEN = Ghost[]
const KEEP = Held(Dog(1))
haunt(g::Ghost, n::Int) = (KEEP.a = Pet(Int8(boo(g))); KEEP)           # (never: no `White` is made)
function run_(n::Int)
    for g in SEEN; haunt(g, n); end
    s = loud(KEEP.a)
    KEEP.a = Pet((n, Int16(1)))
    return s + loud(KEEP.a) + legs(KEEP.a)
end
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
