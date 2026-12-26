# sets that have no member when the first round infers the code at them: each gains one only in the code of the set before it, so each round finds one more; the calls at the
# value are of every kind that a round without a member takes no answer of (README §16)
using TraitWorld
@trait One begin
    first_(::Self)::Int
end
@trait Two begin
    second_(::Self)::Int
end
@trait Three begin
    third_(::Self)::Int
end
mutable struct Held1; a::One; end
mutable struct Held2; a::Two; end
mutable struct Held3; a::Three; end
struct A1{T}; x::T; end
struct A2{T}; x::T; end
struct A3{T}; x::T; end
first_(a::A1{T}) where {T} = sizeof(T)
@implement One A1{T} where {T}
second_(a::A2{T}) where {T} = sizeof(T)
@implement Two A2{T} where {T}
third_(a::A3{T}) where {T} = sizeof(T)
@implement Three A3{T} where {T}
loud1(a::A1) = 11; loud2(a::A2) = 12; loud3(a::A3) = 13
# one method at the set itself, not split: what it makes is a member of the next set
next(a::One) = Held2(A2(Int8(first_(a))))
@noinline next2(a::Two, k::Int) = k > 0 ? Held3(A3((Int16(second_(a)), k))) : Held3(A3(1.0f0))
viafunction(f::F, a) where {F} = f(a)
splatted(xs...) = next2(xs...)
kw(a::Two; k::Int = 1) = next2(a, k)
function run_(n::Int)
    h1 = Held1(A1(n))
    s = loud1(h1.a)
    h2 = viafunction(next, h1.a)
    s += loud2(h2.a)
    for h3 in (splatted(h2.a, n + 1), kw(h2.a; k = n + 2), Base.invokelatest(next2, h2.a, n + 1)::Held3, invoke(next2, Tuple{Two,Int}, h2.a, n + 1), next2(h2.a, 3))
        s += loud3(h3.a) + third_(h3.a)
    end
    return s
end
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
