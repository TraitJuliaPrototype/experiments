# FT-T2: ODECore's package check report in a session (warn reading, every entry), with the fault kinds counted.
#     julia --project=<env-odecore-*> odereport.jl
using TraitWorld, ODECore
r = TraitWorld.check_fully_typed(ODECore; own = true)
println("julia ", Base.GIT_VERSION_INFO.commit_short, "; TraitWorld ", readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`),
        "; ODECore ", readchomp(`git -C $(pkgdir(ODECore)) rev-parse --short HEAD`), "; fully typed ", isfullytyped(r))
show(stdout, MIME"text/plain"(), r)
println()
