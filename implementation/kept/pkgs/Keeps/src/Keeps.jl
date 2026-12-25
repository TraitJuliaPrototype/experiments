"What a check of a program keeps for every other: code that names no member (`total`, `label`), code that asks whether a type is a member and meets none (`tell`), code that a replacement reaches (`shown`), and code that reads the program's members (`paint`), which no other program may see."
module Keeps
using TraitWorld
@trait Colour begin
    hue(::Self)::Int
end
export Colour, hue
untyped(x) = Base.inferencebarrier(x)                      # what makes a build refuse the code that uses it
struct Plain; n::Int; end
hue(p::Plain)::Int = p.n
weigh(x::Float64) = 2x                                     # EDIT
function total(v::Vector{Float64})
    s = 0.0
    for x in v; s += weigh(x); end
    return s
end
label(n::Int) = string("n = ", n)
tell(x::T) where {T} = T <: Colour ? string(untyped(1) + 1) : label(2)
shown(x) = string("a value")
show_one(x::Float64) = shown(x)
nearest(v::Vector{Float64}) = searchsortedfirst(v, 1.0)    # (a method the build replaces)
# (a loop whose variable a fault in `step` widens for good: the call then has more methods than inference reads)
step(x::Int) = x + 1
step(x::Float64) = x; step(x::String) = x; step(x::Symbol) = x; step(x::Char) = x
function steps(n::Int)
    x = 1
    for _ in 1:n; x = step(x); end
    return string(x)
end
# (code that a check decides by the type of an argument)
mutable struct Handle; n::Int; end
@noinline watch(h::Handle) = (finalizer(h -> (h.n = 0; nothing), h); h.n)
@noinline watched(n::Int, hs::Handle...) = (finalizer(h -> (h.n = 0; nothing), hs[1]); n)
paint(xs::Vector{Colour}) = (n = 0; for x in xs; n += hue(x); end; n)
# a recursion whose types grow: inference limits it where it begins at a short tuple, and not where it begins near its end
grow(t::Tuple) = length(t) == 4 ? t : again((t..., 1.0))
again(t) = grow(t)
grown(t) = ends(Val(length(grow(t))))
ends(::Val{1}) = 1; ends(::Val{2}) = "a"; ends(::Val{3}) = :s; ends(::Val{4}) = 4.0; ends(::Val{5}) = 'c'; ends(::Val{6}) = nothing; ends(::Val{7}) = 1//2
both(t, u) = (again(t); grown(u); 0)
# a program of the package's own, with a call that can only raise (finding 752): what a check says of it, it says of kept code too
field(p) = p.missing_field
positive(x::Int) = x > 0 ? x : error("not positive: $x")
function start(args::Vector{String})
    println(label(length(args)), total([1.0]), positive(length(args)))
    length(args) > 3 && println(positive(-1))
    length(args) > 4 && println(field(Plain(1)))
    return 0
end
end
