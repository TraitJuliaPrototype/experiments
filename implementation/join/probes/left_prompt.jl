# n318's session: a program that uses Dated, a package that uses Dates, which Julia loads at a prompt for its own REPL and does not register, and Unnamed, a package without an image.
# Printed: the verdict, whether an earlier session's image was loaded, how many instances the check made anew, and whether Dates is a registered package
using TraitWorld, Keeps, Dated, Unnamed
main(args::Vector{String}) = (println(Core.stdout, Keeps.label(length(args)), Dated.leap(length(args)), Unnamed.one_more(length(args))); 0)
verdict = Base.invokelatest(fully_typed, main, (Vector{String},))
println("SAID ", isfullytyped(verdict) ? "accepted" : "refused", " loaded ", TraitWorld._LIST_LOADED[] === nothing ? "none" : join(sort!([p.name for p in TraitWorld._LIST_LOADED[][2]]), "+"),
    " made ", length(TraitWorld._LEFT), " registered ", any(k -> k.name == "Dates", keys(Base.loaded_modules)))
