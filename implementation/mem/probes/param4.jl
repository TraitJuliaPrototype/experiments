# a function that a method passes on and does not call: its code is compiled at `Function`, whatever was inferred; with a method's parameter not known, and known
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog; n::Int; end
legs(d::Dog)::Int = d.n
@implement Animal Dog
struct Quack{T} <: Function; x::T; end
legs(p::Quack{T}) where {T} = 40
@implement Animal Quack{T} where {T}
struct Honk{T} <: Function; x::T; end
legs(p::Honk{T}) where {T} = 60
@implement Animal Honk{T} where {T}
loud(d::Dog) = d.n; loud(d::Quack{T}) where {T} = 41 + sizeof(T); loud(d::Honk{T}) where {T} = 61 + sizeof(T)      # (a method without a parameter needs no count)
const HOLD = Base.RefValue{Any}(nothing)
@noinline deep(@nospecialize(g)) = g isa Animal ? loud(g) : 0
@noinline heard(x::T, f::Function) where {T} = deep(f)
@noinline known(x::Int, f::Function) = deep(f)
run_(n::Int) = (HOLD[] = n; heard(HOLD[], Quack(n)) + known(n, Honk(n)))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
