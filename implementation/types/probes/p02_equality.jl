# P02: a membership adds subtype answers and no type equalities (compiler §4.5). What follows for the order of types.
include("common.jl")
@trait X begin end
struct S end                 # joins by @implement alone
@implement X S
struct D <: X end            # joins by its definition
@implement X D
const U = Union{X, S}
println("--- a union with a member")
tr(() -> (U <: X, X <: U), "Union{X,S} <: X, X <: Union{X,S}")
tr(() -> (U == X, U === X), "Union{X,S} == X, === X")
tr(() -> (Union{X, D} == X, Union{X, D} === X), "Union{X,D} == X, === X")
tr(() -> (Vector{U} <: Vector{X}, Vector{U} == Vector{X}), "Vector{Union{X,S}} <: , == Vector{X}")
tr(() -> (Tuple{U} <: Tuple{X}, Tuple{X} <: Tuple{U}, Tuple{U} == Tuple{X}), "Tuple{Union{X,S}} vs Tuple{X}")
println("--- transitivity through a variable with both bounds")
const A = Vector{T} where {X <: T <: X}
tr(() -> (Vector{X} <: A, A <: Vector{X}, A == Vector{X}), "A = Vector{T} where X<:T<:X ; vs Vector{X}")
tr(() -> (Vector{U} <: A, Vector{U} <: Vector{X}), "Vector{U} <: A ; Vector{U} <: Vector{X}")
f(::Vector{X}) = :exact
g(::A) = :bounds
tr(() -> g(U[]), "g(::A) at Vector{U}")
tr(() -> f(U[]), "f(::Vector{X}) at Vector{U}")
tr(() -> (Ref{U} <: Ref{T} where {T >: X}, Ref{U} <: Ref{T} where {T <: X}), "Ref{U} <: Ref{>:X}, Ref{<:X}")
println("--- joins")
println("typeof([S(), D()])                             => (never returns: P22, step g)")
tr(() -> typeof([D(), D()]), "typeof([D(), D()])")
struct D2 <: X end
@implement X D2
tr(() -> typeof([D(), D2()]), "typeof([D(), D2()])")
println("typejoin(S, D)                                 => (never returns: P22, step c)")
tr(() -> typejoin(D, D2), "typejoin(D, D2)")
tr(() -> typeintersect(U, X), "typeintersect(Union{X,S}, X)")
tr(() -> typeintersect(Vector{U}, Vector{X}), "typeintersect(Vector{U}, Vector{X})")
tr(() -> typeintersect(Vector{<:X}, Vector{S}), "typeintersect(Vector{<:X}, Vector{S})")
println("--- what inference joins")
h(c) = c ? S() : D()
tr(() -> Base.return_types(h, (Bool,)), "return_types(c ? S() : D())")
k(c) = c ? D() : D2()
tr(() -> Base.return_types(k, (Bool,)), "return_types(c ? D() : D2())")
println("--- type identity in a Dict")
tr(() -> (d = Dict{Any, Int}(Tuple{U} => 1); haskey(d, Tuple{X})), "Dict key Tuple{U}, asked Tuple{X}")
tr(() -> (hash(Tuple{U}) == hash(Tuple{X})), "hash(Tuple{U}) == hash(Tuple{X})")
println("--- All")
@trait Y begin end
@implement Y S
tr(() -> (S <: All{X, Y}, All{X, Y} <: X, All{X, Y} == All{Y, X}), "S <: All{X,Y}; All{X,Y} <: X; order")
@trait Z <: X begin end
tr(() -> (All{X, Z} === Z, All{X, Z} == Z), "All{X,Z} with Z a subtrait")
@trait W begin end
@implement X W
tr(() -> (W <: X, All{X, W} === W, All{X, W} == W, All{X, W} <: W, W <: All{X, W}), "All{X,W} with W a member trait")
tr(() -> (Vector{All{X, W}} <: Vector{W}), "Vector{All{X,W}} <: Vector{W}")
