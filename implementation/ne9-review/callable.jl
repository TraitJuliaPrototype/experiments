# finding 488: a checked module with a method of a callable struct
using TraitWorld
println("engine compiled in: ", isdefined(TraitWorld, :Bounds))
for (n, b) in ((1, "struct V; end\nexport V, e\n(v::V)(i::Int)::Int = 1\ne(x::Int)::Int = x"), (2, "struct V; end\nexport e\n(v::V)(i::Int)::Int = 1\ne(x::Int)::Int = V()(x)"), (3, "struct V; end\nexport V, e\n(v::V)(i::Int) = 1\ne(x::Int)::Int = x"))
    try include_string(Main, "module W$n\nusing TraitWorld\n@enforce_fully_typed @trait_module\n$b\nend"); println(n, " loads")
    catch err; err isa LoadError && (err = err.error); println(n, " ", first(sprint(showerror, err, catch_backtrace()), 1800)); end
end
