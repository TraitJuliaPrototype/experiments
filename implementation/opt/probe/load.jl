using TraitWorld
for p in (:TraitTables, :TraitCSV, :TraitMakie)
    try @eval using $p; println("LOADED ", p) catch e; println("NOT LOADED ", p, ": ", first(sprint(showerror, e), 3000)) end
end
