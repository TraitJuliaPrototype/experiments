# A right result that holds a type in a tuple, declared at a trait with a type for a member: known and at the trait it is taken, from a boxed receiver it raises (README, limits).   $J --project=$ROOT/TraitWorld <this>
using TraitWorld
module M
using TraitWorld
@trait_module
@trait Ty begin; nm(x::Ty)::String; end
nm(::Type{Int}) = "Int"
@implement Ty Type{Int}
@trait Nx begin; nx(x::Nx)::Tuple{Ty,Int}; end
struct P2; end; nx(::P2) = (Int, 1)
@implement Nx P2
struct P3; end; nx(::P3) = (Int, 1)
@implement Nx P3
via(x::Nx) = nx(x)
known(x::P2) = nx(x)
boxed(v::Vector{Nx}) = nx(v[1])
end
t(f, a...) = try; Base.invokelatest(f, a...) catch e; first(sprint(showerror, e), 400) end
println("known: ", t(M.known, M.P2())); println("via: ", t(M.via, M.P2())); println("boxed: ", t(M.boxed, M.Nx[M.P2(), M.P3()]))
