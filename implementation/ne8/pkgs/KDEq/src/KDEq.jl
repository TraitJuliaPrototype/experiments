# ne8: a dependent, as a package, whose type joins a trait and is given to KP's entry at it.
module KDEq
using TraitWorld, KP
@enforce_fully_typed @trait_module
export viasame
struct DE; x::Int; end
Base.:(==)(a::DE, b::DE)::Bool = a.x == b.x
Base.hash(a::DE, h::UInt)::UInt = hash(a.x, h)
@implement Base.Equatable DE
viasame(x::Int, y::Int)::Bool = same(DE(x), DE(y))
end
