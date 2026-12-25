using TraitWorld
@trait Grow9 begin
    gsz(x::Grow9)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow9 FW{P} where {P}
t(f) = try repr(f()) catch e; first(sprint(showerror, e), 90) end
direct(n) = gsz(FW(n))
@noinline via(x::Grow9) = gsz(x)
known(n) = via(FW(n))
@noinline addone(x::Grow9)::Int = gsz(x) + 1
boxed(v) = gsz(v[1])
println("direct   ", t(() -> direct(3)), "   inferred ", Base.return_types(direct, (Int,)))
println("toplevel ", t(() -> gsz(FW(3.0))))
println("known    ", t(() -> known(3)))
println("sum      ", t(() -> addone(FW(3)) ))
println("boxed    ", t(() -> boxed(Grow9[FW(3)])), "   inferred ", Base.return_types(boxed, (Vector{Grow9},)))
