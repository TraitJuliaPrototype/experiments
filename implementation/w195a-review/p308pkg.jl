# W-195a review: p308's shape with `h` from a package (`pkgs/P308h`, loaded from JULIA_LOAD_PATH): the record oracle
# reads `ft2`'s code; `h`'s compileable instance is the image's (or, with --compiled-modules=no, the session's).
using P308h
eval(Base.pushmeta!(:(ft2(x::Vector{Float64}) = P308h.h(sin, x[1])), :fully_typed_warn))
ft2([1.0])
println("P308h from: ", something(Base.pkgorigins[Base.PkgId(P308h)].cachepath, "source"))
