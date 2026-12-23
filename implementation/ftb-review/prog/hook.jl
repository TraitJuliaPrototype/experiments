# What the library's check of a member answers in a session and while a build's output is inferred (question (b)). `Bx{T}` is
# a member of a pattern, checked at its first use. `pk`'s result is six types, none the declared one: Julia's join of them is
# the family `A`, which can hold the declared type; the build's join keeps the six, which cannot.
using TraitWorld
struct A{T}; x::T; end
@noinline f(i::Int) = i == 1 ? A(7) : i == 2 ? A(2.5) : i == 3 ? A(0x03) : i == 4 ? A('c') : i == 5 ? A(Int32(9)) : A(nothing)
@trait Pk begin
    pk(x::Pk)::A{String}
    nm(x::Pk)::Int
end
struct Bx{T}; v::T; end
pk(b::Bx{T}) where {T} = f(Int(b.v))
nm(b::Bx{T}) where {T} = sizeof(T)
@implement Pk Bx{T} where {T}
struct Ok; end
pk(::Ok) = A("ok"); nm(::Ok) = 1
@implement Pk Ok
struct Hold; xs::Vector{Pk}; end
@noinline sumnm(h::Hold) = (s = 0; for x in h.xs; s += nm(x); end; s)
@noinline few(h::Hold, n::Int) = n > 100 ? length(pk(h.xs[1]).x) : 0
function (@main)(args::Vector{String})::Cint
    n = length(args) + 1
    h = Hold(Pk[Ok(), Bx(n), Bx(0x02)])
    println(Core.stdout, "answer ", sumnm(h) + few(h, n))
    return 0
end
