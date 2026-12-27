using TraitWorld
module T1010
using TraitWorld
@trait_module
export Grow, gsz, FW, via, direct, addone, boxed
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
direct(n::Int) = gsz(FW(n))
@noinline via(x::Grow) = gsz(x)
known(n::Int) = via(FW(n))
@noinline addone(x::Grow)::Int = gsz(x) + 1
boxed(v::Vector{Grow}) = gsz(v[1])
end
using .T1010
t(f) = try repr(Base.invokelatest(f)) catch e; string(typeof(e).name.name, ": ", first(replace(sprint(showerror, e), "\n" => " | "), 700)) end
println("plain direct   ", t(() -> gsz(FW(3))))
println("direct   ", t(() -> direct(3)))
println("known    ", t(() -> T1010.known(3)))
println("sum      ", t(() -> addone(FW(3)) ))
println("boxed    ", t(() -> boxed(Grow[FW(3)])))
