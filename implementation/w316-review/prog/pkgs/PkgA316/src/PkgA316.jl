# w316-review (E-680): the trait and its members in one package; a box made here, called in PkgB316.
module PkgA316
using TraitWorld
export Grow, gsz, FW, GW, mk, mkgood
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
struct GW{P}; x::P; end
gsz(w::GW) = 2
@implement Grow GW{P} where {P}
mk(n) = Dynamic{Grow}(FW(n))          # the box made in this package
mkgood(n) = Dynamic{Grow}(GW(n))
precompile(mk, (Int,)); precompile(mkgood, (Int,))
end
