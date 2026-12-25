# at exit (after the library's own atexit has run, for these run last-in first-out: registered before it): what was left, and saved?
using TraitWorld
atexit() do
    TW = TraitWorld; d = TW._checks_dir()
    println(stderr, "LEFT ", length(TW._LEFT), " keeps ", TW._keeps_checks(), " loaded ", TW._LIST_LOADED[] === nothing ? "none" : TW._LIST_LOADED[][1], " dir ", isdir(d) ? join(readdir(d), " ") : "none")
    r, m = TW._left_roots(TW._LEFT); println(stderr, "ROOTS ", length(r), " mods ", m, " pkgs ", TW._Images.packages_of(m))
end
atexit() do
    S = TraitWorld._Images; r, m = TraitWorld._left_roots(TraitWorld._LEFT)
    for x in m
        S.julia_own(x) && continue; id = Base.PkgId(x)
        println(stderr, "ROOTS  ", x, " root ", Base.is_root_module(x), " image ", S.in_image(x), " id ", id, " primed ", get(S.EXT_PRIMED, id, nothing), " loaded ", haskey(Base.loaded_modules, id), " same ", get(Base.loaded_modules, id, nothing) === x)
    end
end
