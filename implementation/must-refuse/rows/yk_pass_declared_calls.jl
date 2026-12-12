# YK (the review of FT-S2): no false refusal. Declared calls at two unbounded variables, through a closure, one whose
# result names the variable through a closure, `==` and `hash` at `Equatable`'s box, `isequal` at the box and an
# unbounded variable. A program at `Int`, `String`, `Float64` and `Symbol` passes.
(id = "YK", way = "no false refusal: declared calls at two variables, through closures, at the box", finding = "FT-S2 review", expect = :pass,
 package = raw"""
module MR_PYKa
using TraitWorld
@enforce_fully_typed @trait_module
export keepk
@declare keepk(x::T)::T where {T}
keepk(x::T) where {T} = x
end
module MR_PYK
using TraitWorld
@enforce_fully_typed @trait_module
export k1, k2, k3, k4, k5, k6
function k1(v::Vector{T}, w::Vector{S})::UInt where {T, S}
    return hash(v[1], hash(w[1], UInt(0)))
end
function k2(v::Vector{T})::String where {T}
    f = x -> repr(x)
    return f(v[1])
end
function k3(v::Vector{T})::Vector{T} where {T}
    g = x -> Main.MR_PYKa.keepk(x)
    v[1] = g(v[1])
    return v
end
function k4(x::T, y::T)::Bool where {T <: Base.Equatable}
    return x == y
end
function k5(x::T)::UInt where {T <: Base.Equatable}
    return hash(x, UInt(1))
end
function k6(x::T, y::S)::Bool where {T <: Base.Equatable, S}
    return isequal(x, y)
end
end
""",
 program = raw"""
module MR_ProgYK
using ..MR_PYK
function main(args::Vector{String})
    a = Int(k1([1], ["b"]) % 3) + length(k2([1.5])) + length(k3(["a"])) + Int(k4(1, 1)) + Int(k4("a", "b"))
    return a + Int(k5(2) % 3) + Int(k6(1, "a")) + Int(k6(:a, :a))
end
end
""",
 check = (:fully_typed, :MR_ProgYK))
