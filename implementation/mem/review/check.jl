# check.jl <programs>: the session's check of each program, twice over in one process: first from nothing (`_drop_kept_checks!`), then, in another order, over what
# the checks before it left. A line per program: accepted or refused, each time, and the first reason
using TraitWorld; const TW = TraitWorld
const mods = Dict{String,Module}(); names_ = String[]
for f in ARGS
    m = Module(Symbol(:P_, basename(f)[1:end-3])); Core.eval(m, :(using Base; include(x) = Base.include($m, x)))
    try; Base.include(m, f); mods[f] = m; push!(names_, f); catch e; println("NOT LOADED ", basename(f), " ", first(sprint(showerror, e), 100)); end
end
ask(f) = (r = Base.invokelatest(fully_typed, Base.invokelatest(getglobal, mods[f], :main), (Vector{String},)); (isfullytyped(r), first(replace(sprint(show, MIME("text/plain"), r), r"\s+" => " "), 300)))
a = Dict{String,Any}(); b = Dict{String,Any}()
for f in names_; TW._drop_kept_checks!(); a[f] = try; ask(f); catch e; (:ERROR, first(sprint(showerror, e), 300)); end; end
TW._drop_kept_checks!()
for f in reverse(names_); b[f] = try; ask(f); catch e; (:ERROR, first(sprint(showerror, e), 300)); end; end
for f in names_
    println("CHECK ", rpad(basename(f)[1:end-3], 14), a[f][1] === true ? "accepted" : a[f][1] === false ? "refused " : "ERROR", a[f][1] === b[f][1] ? "" : "  KEPT DIFFERS $(b[f])", a[f][1] === true ? "" : "  " * a[f][2])
end
