# w352 (finding 352): PkgW352 loaded from its image; its __init__ made the first use of FW (and GW, the control).
using TraitWorld, PkgW352
const P = PkgW352
println("p352: init: loaded from ", basename(something(Base.pkgorigins[Base.PkgId(P)].cachepath, "source")), "; at __init__ ",
        P.AT_INIT[1], "; again ", P.AT_INIT[2], "; GW ", P.AT_INIT[3], "; a block at __init__ ", P.AT_INIT[4], "; then ", P.func(), "; dynamic ", Base.invokelatest(P.func))
