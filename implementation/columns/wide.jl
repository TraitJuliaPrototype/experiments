# Is a member asked for what a wide operation says?   one.sh wide.jl
using TraitWorld
function t(name, src)
    o = redirect_stderr(devnull) do; try include_string(Main, "module $name\nusing TraitWorld\n@enforce_fully_typed @trait_module\n$src\nend", "$name.jl"); "loads, enforced" catch e; first(replace(sprint(showerror, e), r"\s+" => " "), 260) end; end
    println(name, "  ", replace(src, "\n" => "; "), "\n      ", o)
end
t("W1", "export P, less, f\n@trait P begin less(a::P, b::Any)::Bool end\nless(a::Int, b::Int)::Bool = a < b\n@implement P Int\nfunction f(x::P)::Bool; less(x, \"a\"); end")
Base.invokelatest(() -> println("      f(1): ", try Main.W1.f(1) catch e; first(sprint(showerror, e), 60) end))
t("W3", "export P\n@trait P begin Base.isless(a::P, b::P)::Bool end\n@implement P Int")
t("W6", "export P, less\n@trait P begin less(a::P, b::P)::Bool end\nless(a::Int, b::Int)::Bool = a < b\n@implement P Int")
t("W7", "export P, less\n@trait P begin less(a::P, b::Real)::Bool end\nless(a::Int, b::Int)::Bool = a < b\n@implement P Int")
