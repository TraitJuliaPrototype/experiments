# w198 (W-198, E-640; open issue 314): the same rule at a package's own types. A set of Base's whose contract is the
# declared signatures that name it (`Base.Equatable`, traits §10.4), reached
# - by a family's member at its first use (`@implement Base.Equatable FamE{T} where T`, traits §5.10), and
# - through a supertrait (`@trait Key <: Base.Equatable`, traits §4.5),
# each with a member whose `==` is a `Bool` (it holds) and one whose `==` may be `missing` (a fault: `==` at two
# `Equatable`s is declared a `Bool`). Lines `supereq: <case>: <verdict>`.
using TraitWorld
module SE
using TraitWorld
@trait Key <: Base.Equatable
struct Exact; x::Int; end
Base.:(==)(a::Exact, b::Exact) = a.x == b.x
struct Fuzzy; x::Float64; end
Base.:(==)(a::Fuzzy, b::Fuzzy) = isnan(a.x) ? missing : a.x == b.x
struct FamE{T}; x::T; end
Base.:(==)(a::FamE, b::FamE) = a.x === b.x
struct FamF{T}; x::T; end
Base.:(==)(a::FamF, b::FamF) = a.x === b.x ? true : missing
struct KFam{T}; x::T; end
Base.:(==)(a::KFam, b::KFam) = a.x === b.x ? true : missing
eqself(x::Base.Equatable) = x == x
keyself(x::Key) = x == x
end
msg(e) = first(replace(sprint(showerror, e), '\n' => ' '), 260)
verdict(f) = try f(); "accepted" catch e; "refused: " * msg(e) end
use(f) = try "returned " * repr(f()) catch e; "raised: " * msg(e) end
println("supereq: @implement Key Exact (== a Bool): ", verdict(() -> Core.eval(SE, :(@implement Key Exact))))
println("supereq: @implement Key Fuzzy (== may be missing): ", verdict(() -> Core.eval(SE, :(@implement Key Fuzzy))))
println("supereq: Fuzzy <: Base.Equatable after it: ", SE.Fuzzy <: Base.Equatable)
println("supereq: @implement Base.Equatable FamE{T} where T: ", verdict(() -> Core.eval(SE, :(@implement Base.Equatable FamE{T} where T))))
println("supereq: @implement Base.Equatable FamF{T} where T: ", verdict(() -> Core.eval(SE, :(@implement Base.Equatable FamF{T} where T))))
println("supereq: @implement Key KFam{T} where T: ", verdict(() -> Core.eval(SE, :(@implement Key KFam{T} where T))))
println("supereq: eqself(FamE(1)) (== a Bool): ", use(() -> Base.invokelatest(SE.eqself, SE.FamE(1))))
println("supereq: eqself(FamF(1)) (== may be missing): ", use(() -> Base.invokelatest(SE.eqself, SE.FamF(1))))
println("supereq: keyself(KFam(1)) (== may be missing): ", use(() -> Base.invokelatest(SE.keyself, SE.KFam(1))))
