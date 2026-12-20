using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
struct Place; g::Grow; end
println("methods(Place): ", join(string.(methods(Place)), " | "))
println("which: ", which(Place, (FW{Int},)))
pl(n) = Place(FW(n))
println("pl typed: ", replace(string(code_typed(pl, (Int,))[1]), '\n' => ' '))
r = try repr(pl(3)) catch e; "raised " * first(sprint(showerror, e), 200) end
println("pl(3): ", r)
println("answer: ", get(TraitWorld._CHECKED, (FW{Int}, Grow), missing))
r = try repr(pl(3)) catch e; "raised " * first(sprint(showerror, e), 200) end
println("pl(3) again: ", r)
r = try repr(Place(FW(3))) catch e; "raised " * first(sprint(showerror, e), 200) end
println("Place(FW(3)) top: ", r)
println("pl typed after: ", replace(string(code_typed(pl, (Int,))[1]), '\n' => ' '))
