# A second image on the first: the walk over every method after each load.
include("layout.jl")
Layout.walk("Julia")
using Pm384
Base.invokelatest(Layout.walk, "Pm384 loaded")
using Qm384
Base.invokelatest(Layout.walk, "Qm384 loaded")
println("u1 ", Base.invokelatest(Qm384.u1, Qm384.Q()), ", u2 ", Base.invokelatest(Qm384.u2, Qm384.Q[]), ", u3 ", Base.invokelatest(Qm384.u3, Union{Qm384.Q,Nothing}[]))
