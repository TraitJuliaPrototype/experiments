# a member found in the middle of a round, after one split at its set and before another: `make(::Cat)` is met first in round 3, its `Fish` is noted there
using TraitWorld
@trait Food begin
    kcal(::Self)::Int
end
struct Meat; n::Int; end
kcal(m::Meat)::Int = m.n
@implement Food Meat
struct Fish{T}; x::T; end
kcal(f::Fish{T}) where {T} = 50
@implement Food Fish{T} where {T}
@trait Animal begin
    make(::Self)::Food
end
struct Dog; n::Int; end
struct Pet{T}; x::T; end
struct Cat{T}; x::T; end
make(d::Dog)::Food = Meat(d.n)
make(p::Pet{T}) where {T} = (push!(ZOO, Cat(p.x)); Meat(2))
make(c::Cat{T}) where {T} = Fish(c.x)
@implement Animal Dog
@implement Animal Pet{T} where {T}
@implement Animal Cat{T} where {T}
const ZOO = Animal[Dog(1)]
const PLATE = Ref{Food}(Meat(0))
eat(m::Meat) = m.n; eat(f::Fish) = 51
@noinline first_(f::Food) = eat(f)
@noinline second_(f::Food) = eat(f) + 1000
function run_(n::Int)
    push!(ZOO, Pet(n)); s = 0
    for i in 1:4
        s += first_(PLATE[])
        f = make(ZOO[min(i, 3)])
        PLATE[] = f
        s += second_(f)
    end
    return s
end
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
