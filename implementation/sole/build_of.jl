# What a build says of one call, by its signature: `state` (`:builds`, `:unbacked`, `:fails`), `why`, `none` (../../../TraitWorld/src/bounds_builds.jl).
build_of(@nospecialize(sig)) = Base.invokelatest(TraitWorld.Bounds, sig) do B, sig
    A = B.Asking(Base.get_world_counter(), TraitWorld._build_base())
    try B.ask_build(A, sig) finally B.end_asking!(A) end
end
