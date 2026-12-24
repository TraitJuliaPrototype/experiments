using TraitWorld
ARGS[1] == "warm" && (@eval Main abstract type Dummy659 end; try Base.invokelatest(TraitWorld._open_set!, Main.Dummy659) catch end)
include_string(Main, "@trait Va begin end\n@trait Vb begin end")
for T in (:Va, :Vb)
    N = Base.invokelatest(getglobal, Main, T)
    println(ARGS[1], " ", T, " bit of the type: ", ccall(:jl_has_open_set, Cint, (Any,), N), ", of Type{}: ", ccall(:jl_has_open_set, Cint, (Any,), Type{N}))
end
