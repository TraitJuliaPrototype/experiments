# finalobj
module G1
using TraitWorld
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
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(@nospecialize(x), n::Int) = (s = Slot(x, 1); finalizer(q -> (HOLD[] = q.a; nothing), s); finalize(s); HOLD[])
@noinline sink(@nospecialize(x), n::Int)::Int = (s = 0; for a in Animal[x::Animal, Dog(n)]; s += loud(a) + legs(a); end; s)
run_(n::Int)::Int = (x = Cat(n, 1.0); x = r1(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
function (@main)(args::Vector{String})
    println(Core.stdout, "G1"); try; G1.run(args); catch; println(Core.stdout, "RAISED"); end
    return 0
end
