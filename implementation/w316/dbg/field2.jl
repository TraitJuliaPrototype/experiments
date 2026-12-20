using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
struct Place; g::Grow; end
pl(n) = Place(FW(n))
code_typed(pl, (Int,))   # the check runs and fails
println("answer: ", get(TraitWorld._CHECKED, (FW{Int}, Grow), missing) isa ImplementError)
ccall(:jl_dispatch_profile_reset, Cvoid, ())
pl2(n) = Place(FW(n))
r = try repr(pl2(3)) catch e; "raised " * first(sprint(showerror, e), 120) end
println("pl2(3): ", r)
r = try repr(Place(FW(4))) catch e; "raised " * first(sprint(showerror, e), 120) end
println("Place(FW(4)) top: ", r)
