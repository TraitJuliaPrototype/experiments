# members in the elements of a vector that a function takes without its element type: read there, copied there, and stored there and read where the type is known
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
@noinline pick(@nospecialize(v::Vector)) = Core.memoryrefget(getfield(v, :ref), :not_atomic, false)
@noinline put(@nospecialize(v::Vector), @nospecialize(x)) = (Core.memoryrefset!(getfield(v, :ref), x, :not_atomic, false); nothing)
@noinline hear(@nospecialize(x)) = x isa Animal ? loud(x) : 0
const HOLD = Base.RefValue{Any}(nothing)
held(@nospecialize(x)) = (HOLD[] = x; HOLD[]::Vector)          # (its element type is not known)
function run_(n::Int)
    s = hear(pick(held([Pet(n)])))                             # (the vector's type alone names the member)
    put(held(Any[0]), Cat(n)); s += hear((HOLD[]::Vector{Any})[1])    # (stored where the type is not known)
    w = Any[0]; w[1] = Hen(n); s += hear(pick(held(w)))
    return s
end
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
