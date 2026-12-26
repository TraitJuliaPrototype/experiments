# The steps of the session at a table with an empty cell, a function each, as a program would call them (the program `main` drops the empty rows first).
using TraitWorld, TraitCSV, TraitTables, TraitMakie, Statistics
struct Visit
    group::String
    hour::Int
    conc::Union{Missing, Float64}
end
step_read(path::String) = length(TraitCSV.read(path, Visit))
step_look(path::String) = length(TraitCSV.read(path))
step_show(path::String) = (show(Core.stdout, MIME"text/plain"(), TraitCSV.read(path, Visit)); 0)
step_describe(path::String) = length(describe(TraitCSV.read(path, Visit)))
step_summary(path::String) = summary_text(TraitCSV.read(path, Visit))
step_dropmissing(path::String) = length(dropmissing(TraitCSV.read(path, Visit), :conc))
step_filter(path::String) = (t = TraitCSV.read(path, Visit); length(t[t.group .== "low", :]))
step_sortby(path::String) = length(sortby(TraitCSV.read(path, Visit), :conc))
step_select(path::String) = length(select(TraitCSV.read(path, Visit), :conc, :hour))
step_head(path::String) = length(head(TraitCSV.read(path, Visit), 2))
step_floats(path::String) = floats(TraitCSV.read(path, Visit), :conc; skipmissing = true)
step_hist(path::String) = (save("h.png", hist(skipmissing(TraitCSV.read(path, Visit).conc))); 0)
step_rows(path::String) = count(r -> !ismissing(r.conc), TraitCSV.read(path, Visit))
step_mean(path::String) = mean(skipmissing(TraitCSV.read(path, Visit).conc))
