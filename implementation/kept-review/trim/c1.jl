# finding 953: no inference cache. `hears` is asked at a value whose field's type is known (it reads no set there) and is called as its general code, which splits over
# the set. The caller's edges name the first alone; the caller is inlined, so the build does not find it, and `main` holds a call of the general code of an earlier round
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
loud(d::Dog) = d.n; loud(d::Pet{Int}) = d.x + 40; loud(d::Pet{String}) = 1.5
struct Held; a::Animal; end
const LOG = Ref(0)        # (an effect: the call is inferred at its value, not interpreted)
Base.@constprop :aggressive @noinline hears(h::Held, k::Int) = (LOG[] += k; loud(h.a))
Base.@constprop :aggressive two(n::Int) = hears(Held(Pet(n)), 1)
function (@main)(args::Vector{String})
    n = length(args); v = Animal[Dog(1), Dog(2)]
    n > 5 && push!(v, Pet("a"))
    println(Core.stdout, hears(Held(v[1]), n) === 1)
    println(Core.stdout, two(n) + 1)
    return 0
end
