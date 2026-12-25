# which packages the library takes the ports, and a package that lists Dates, to depend on, and Dates' place (finding 982)
using TraitWorld, TraitTables, TraitCSV, TraitMakie, Dated
for M in (TraitCSV, TraitTables, TraitMakie, Dated); println("DEPS ", M, " ", sort!(string.(nameof.(TraitWorld._read_package_deps(M))))); end
println("DATES registered ", any(k -> k.name == "Dates", keys(Base.loaded_modules)), ", in the list of all ", any(m -> nameof(m) === :Dates, Base.loaded_modules_order))
