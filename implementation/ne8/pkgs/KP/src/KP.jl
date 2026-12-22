# ne8: a checked package that passes both checks. Its entries rest on: a function of its own at an open value
# (`pick`, `kind`), Julia's code at concrete types (`inc`, `perm`), Julia's declared function at an open value (`hashed`),
# an undeclared one (`ident`, rule 14's residual), an operation of a trait (`same`). a constant of its own (`stepped`).
# `hidden`: a method no entry reaches.
module KP
using TraitWorld
@enforce_fully_typed @trait_module
export pick, kind, inc, perm, hashed, ident, same, stepped
classify(x) = 1
function kind(x::T)::Int where {T}
    return classify(x)
end
helper(x) = x
function pick(x::T)::T where {T}
    return helper(x)
end
inc(x::Int)::Int = x + 1
perm(v::Vector{Int})::Bool = isperm(v)
function hashed(x::T)::UInt where {T}
    return hash(x)
end
function ident(x::T)::UInt where {T}
    return objectid(x)
end
function same(x::T, y::T)::Bool where {T <: Base.Equatable}
    return x == y
end
const STEP = 1
stepped(x::Int)::Int = x > 1000 ? x + STEP : x
hidden(x::Int) = x
end
