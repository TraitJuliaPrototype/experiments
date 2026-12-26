# a member in an object that code makes at a type it holds as a value, put there at the member's own type, read where the type is known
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
struct Hen{T}; x::T; end
legs(p::Hen{T}) where {T} = 80
@implement Animal Hen{T} where {T}
loud(d::Dog) = d.n; loud(d::Pet{T}) where {T} = 41 + sizeof(T); loud(d::Cat{T}) where {T} = 61 + sizeof(T); loud(d::Hen{T}) where {T} = 81 + sizeof(T)
struct Bag{T}; t::T; y::Any; end
const HOLD = Base.RefValue{Any}(nothing)
const KIND = Base.RefValue{Any}(Bag{Int})
@eval @noinline bag(@nospecialize(B), @nospecialize(t), y::Bool) = (v = y ? Pet(1) : Cat(1); v isa Pet{Int} ? $(Expr(:new, :(B::Type{<:Bag}), :t, :(v::Pet{Int}))) : $(Expr(:new, :(B::Type{<:Bag}), :t, :(v::Cat{Int}))))
@noinline hear(b::Bag{Int}) = (y = b.y; y isa Animal ? loud(y) : 0)
function run_(n::Int)
    KIND[] = n > 90 ? Bag{Float64} : Bag{Int}
    HOLD[] = bag(KIND[], n, n >= 0); s = hear(HOLD[]::Bag{Int})
    HOLD[] = bag(KIND[], n, n < 0); return s + hear(HOLD[]::Bag{Int})
end
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
