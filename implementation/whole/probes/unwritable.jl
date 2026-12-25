# finding 913: a picture saved where nothing can be written
using TraitMakie
r = try save("/nonexistent/dir/a.png", lines([1.0, 2.0], [1.0, 2.0])) catch e; "raises " * first(sprint(showerror, e), 100) end
println("save to a directory that does not exist: ", r)
