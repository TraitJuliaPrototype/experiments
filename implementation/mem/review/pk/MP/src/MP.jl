# a package that holds the set, its members, constants, tables and a cache filled when it was precompiled; its code comes from an image
module MP
using TraitWorld
export Animal, Dog, Pet, Cat, legs, loud, both
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + sizeof(T); loud(d::Pet{T}) where {T} = 41 + sizeof(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x))::Int = (a = x::Animal; 1000 * loud(a) + legs(a))
struct Conf; best::Animal; k::Int; end
const TABLE = Dict{Symbol,Any}(:a => Pet(Int8(1)), :b => Cat(1, 2.0))
const CONF = Conf(Pet(Int16(1)), 1)
const CACHE = IdDict{Any,Any}(); CACHE[:first] = Pet(Int32(1))
global current::Any = Pet(UInt8(1))
mutable struct Slot; a::Any; end
@noinline stored(x, n::Int) = (s = Slot(n); s.a = x; s.a)
@noinline defaults(n::Int)::Conf = Conf(Cat(Int8(n), 1.0), n)
@noinline warm() = both(stored(Dog(1), 1)) + both(TABLE[:a]) + loud(CONF.best) + both(CACHE[:first]) + both(current) + loud(defaults(1).best)
const WARM = warm()
precompile(warm, ()); precompile(stored, (Pet{Int},Int)); precompile(both, (Any,))
global registry::Vector{Any} = Any[]
__init__() = (push!(registry, Cat(Int16(length(ARGS)), 4.0)); nothing)
end
