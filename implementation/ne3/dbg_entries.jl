using TraitWorld
const TW = TraitWorld
W = TW.BoundsWorkload
println("public: ", collect(keys(TW._public_items(W))))
for (m, k) in TW._package_methods(W)
    println("  ", m.name, " ", k, " ", m.sig)
end
println("entries: ", length(TW.package_entries(W)))
println("compiler options: ", Base.Experimental.get_compiler_options(W) )
