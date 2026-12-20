# w336b-review (E-704): cache entries made while a package's image is written, at a set's method with a
# `@nospecialize` argument and a vararg: a passing member's calls, a failed member's call caught, reflection at the
# failed member. A session that loads the image then calls at the failed member.
module PkgD336
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
struct GW{P}; x::P; end
gsz(w::GW) = 2
@implement Grow GW{P} where {P}
nsp(@nospecialize(x::Grow)) = gsz(x)
va(xs::Grow...) = gsz(xs[1])
# the workload, run while the image is written
nsp(GW(1)); va(GW(1), GW(1)); Base.invokelatest(nsp, GW(2))
try nsp(FW(1)) catch end
precompile(nsp, (FW{Int},)); precompile(va, (FW{Int}, GW{Int}))
end
