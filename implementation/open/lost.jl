# The one program of the 547 that the stage no longer passes (436), and the wrong ones it was lost for: each at members the check as shipped must think of.
using TraitWorld
l = readlines(joinpath(@__DIR__, "..", "noread", "programs.txt"))[436]
println("program 436: ", l)
r = try include_string(Main, "module P\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport f\n$(unescape_string(l))\nend"); "passes the check" catch e; while e isa LoadError; e = e.error; end; "refused: " * first(replace(sprint(showerror, e), '\n' => " | "), 400) end
println(r)
# the same method in a module with no check, at two members of its trait
include_string(Main, "module Q\nusing TraitWorld\n@trait_module bounded = false\nexport f, Shape, area\n$(unescape_string(l))\nend")
include_string(Main, "module In\nusing TraitWorld\nimport ..Q: Shape, area\nstruct Sq end\nstruct Ci end\narea(x::Sq)::Float64 = 1.0\narea(x::Ci)::Float64 = 2.0\n@implement Shape Sq\n@implement Shape Ci\nend")
for (a, b) in ((In.Sq(), In.Sq()), (In.Sq(), In.Ci()))
    println("f($a, $b): ", try repr(Base.invokelatest(Q.f, a, b)) catch e; "raises " * first(replace(sprint(showerror, e), '\n' => " | "), 200) end)
end
