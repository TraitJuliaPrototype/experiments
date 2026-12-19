# m305 review: in a trimmed build's process, is the library's member hook installed? The program's top level runs in
# the build's process: it prints whether TraitWorld's `__init__` ran there (its load callback is registered by it) and
# where TraitWorld was loaded from (an image or its source).
using TraitWorld
let id = Base.PkgId(TraitWorld)
    Core.println(Core.stderr, "build process: TraitWorld's __init__ ran: ",
                 any(f -> f === TraitWorld._check_at_load!, Base.package_callbacks),
                 "; loaded from: ", something(Base.pkgorigins[id].cachepath, "source"),
                 "; generating output: ", ccall(:jl_generating_output, Cint, ()), "; trim: ", Base.JLOptions().trim)
end
function @main(args::Vector{String})::Cint
    println(Core.stdout, length(args))
    return Cint(0)
end
