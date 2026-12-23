# m424: the case of finding 424 as a user writes it: a constructor of a type bounded by a trait, called before the
# argument's type implements the trait, after it does, and after the membership has ended.
using TraitWorld
struct HT; x::Int; end
struct Foo{T<:Base.Equatable}; v::T; end
make(x::HT) = Foo{HT}(x)
tried(x::HT) = try; Foo{HT}(x); "made"; catch; "raises"; end
row(p) = println(p, ": make ", try Base.invokelatest(make, HT(1)).v catch e; nameof(typeof(e)) end, ", tried ", Base.invokelatest(tried, HT(1)))
row("none"); flush(stdout)
Base.:(==)(a::HT, b::HT)::Bool = a.x == b.x
Base.hash(a::HT, h::UInt)::UInt = hash(a.x, h)
@implement Base.Equatable HT
row("member"); flush(stdout)
Base.invokelatest(delete_membership, Base.Equatable, HT)
row("ended")
