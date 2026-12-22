# The library as users get it: Lm384 loaded, a user's function calls the constructor `Padded` with a tuple that may hold `nothing`,
# then the constructor `Padded` is defined again.
include("layout.jl")
using TraitWorld, Lm384
Layout.walk("Lm384 loaded")
lists() = [string(m.name) => string(m.specializations isa Core.SimpleVector ? join(x === nothing ? '.' : Layout.hashof(x) == 0 ? 'n' : 'H' for x in m.specializations) : "single", " ", join(Layout.faults(m), "; ")) for m in methods(Lm384.Padded) if m.nargs == 3]
println("the lists as loaded: ", lists())
println("total([1,2]) = ", total([1, 2]))
user(c, v) = Lm384.Padded(c, v[1])
user([1], Tuple{Union{Int,Nothing},Int}[(nothing, 1)])
println("the lists after the user's call: ", lists())
@eval Lm384 Padded(c::C, pad::Tuple) where {C<:Col} = Padded{C}(c, 100)
v = Base.invokelatest(total, [1, 2])
println("the constructor defined again: total([1,2]) = ", v, v == 100 ? "  right" : "  WRONG (100 expected)")
