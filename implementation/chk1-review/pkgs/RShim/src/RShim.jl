# chk1-review: assumptions in every place code may stand, in a package with an image. Which of them `assumptions` lists: assumed.jl.
module RShim
using TraitWorld
import RPlain
@enforce_fully_typed @trait_module
export inbody, inclosure, inkw, indefault, Dt, ingen, inmacro, insplat, inshort, handed, small, inner
function inbody(x::T)::T where {T}; return @assume RPlain.h(x)::T
end
function inclosure(x::T)::T where {T}; return (() -> @assume RPlain.h(x)::T)()
end
function inkw(x::T; k::Int = 1)::T where {T}; return @assume RPlain.h(x)::T
end
inner(x::Int, y::Int = (@assume RPlain.h(x)::Int))::Int = x + y
@trait Dt begin
    indefault(x::Dt)::Int = @assume RPlain.h(1)::Int
end
@generated function ingen(x::Int)::Int
    return :(@assume RPlain.h(x)::Int)
end
macro hh(x, T)
    return esc(:(@assume $(GlobalRef(RPlain, :h))($x)::$T))
end
function inmacro(x::T)::T where {T}; return @hh(x, T)
end
function insplat(x::Tuple{T, T})::T where {T}; return @assume RPlain.two(x...)::T
end
function inshort(v::Vector{T})::Vector{T} where {T}; return @assume sort(v)::Vector{T}
end
function handed(x::T)::Int where {T}; return @assume RPlain.two(y -> "a" + 1, x)::Int
end
@inline small(x::Int)::Int = @assume RPlain.un(x)::Int
end
