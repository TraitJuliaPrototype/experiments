# The library as users get it: a package whose constructor has only instances with no hash is written, and loaded.
include("layout.jl")
using TraitWorld, Tm384
println("total = ", total([1, 2], Tm384.Tag[(nothing, 1)]))
for m in methods(Tm384.Tagged)
    s = m.specializations; s isa Core.SimpleVector || continue
    println("Tagged/", m.nargs - 1, ": ", join(x === nothing ? '.' : Layout.hashof(x) == 0 ? 'n' : 'H' for x in s), " ", join(Layout.faults(m), "; "))
end
