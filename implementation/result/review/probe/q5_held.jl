# Question 5: a tuple position that may hold a type. `Ty` has `Type{Int}` for a member, `Later` gets one after the code ran, `Never` has none. `nx` gives a pair, its first place declared at the trait.
using TraitWorld
module M
using TraitWorld
@trait_module
@trait Ty begin; nm(x::Ty)::String; end
struct S1; end; nm(::S1) = "S1"; @implement Ty S1
nm(::Type{Int}) = "Int"; @implement Ty Type{Int}
@trait Nx begin; nx(x::Nx)::Tuple{Ty,Int}; end
struct P; x::Any; end; nx(p::P) = (p.x, 1); @implement Nx P
struct Q; x::Any; end; nx(p::Q) = (p.x, 1); @implement Nx Q
known(p::P) = nx(p)
name1(p::P) = nm(nx(p)[1])
via(p::Nx) = nx(p)
boxed(v::Vector{Nx}) = nx(v[1])
@trait Later begin; lt(x::Later)::String; end
struct S2; end; lt(::S2) = "S2"; @implement Later S2
@trait Ly begin; ly(x::Ly)::Tuple{Later,Int}; end
struct R; x::Any; end; ly(p::R) = (p.x, 1); @implement Ly R
struct R2; x::Any; end; ly(p::R2) = (p.x, 1); @implement Ly R2
lknown(p::R) = ly(p)
lknown2(p::R, i) = ly(p)
lvia(p::Ly) = ly(p)
lboxed(v::Vector{Ly}) = ly(v[1])
# iterate over a vector of types, a NamedTuple, a Ref, a nested tuple, a type's own value kept in a field
@trait Nt begin; nt(x::Nt)::NamedTuple{(:a, :b), Tuple{Ty,Int}}; end
struct N; x::Any; end; nt(p::N) = (a = p.x, b = 1); @implement Nt N
ntk(p::N) = nt(p)
struct N2; x::Any; end; nt(p::N2) = NamedTuple{(:a, :b), Tuple{Ty,Int}}((p.x, 1)); @implement Nt N2
ntk(p::N2) = nt(p)
@trait Nn begin; nn(x::Nn)::Tuple{Tuple{Ty},Int}; end
struct O; x::Any; end; nn(p::O) = ((p.x,), 1); @implement Nn O
nnk(p::O) = nn(p)
@trait Pr{T} begin; pr(x::Pr{T})::Tuple{T,Int}; end
struct U; x::Any; end; pr(p::U) = (p.x, 1); @implement Pr{Type{Int}} U
prk(p::U) = pr(p)
@trait El{T} begin; el(x::El{T})::Vector{T}; end
end
using .M
t(f, a...) = try; repr(Base.invokelatest(f, a...)) catch e; first(replace(sprint(showerror, e), "\n" => " / "), 260) end
println("isa: (Int, 1) isa Tuple{Ty,Int} ", (Int, 1) isa Tuple{M.Ty,Int}, "; Int isa Ty ", Int isa M.Ty, "; (S1(), 1) isa Tuple{Ty,Int} ", (M.S1(), 1) isa Tuple{M.Ty,Int})
for (w, x) in ("a member" => M.S1(), "a type that is a member" => Int, "a type that is none" => Float64, "a value that is none" => 1.5)
    println(rpad(w, 26), "known: ", t(M.known, M.P(x)), "\n", " "^26, "then nm of it: ", t(M.name1, M.P(x)), "\n", " "^26, "via: ", t(M.via, M.P(x)), "\n", " "^26, "boxed: ", t(M.boxed, M.Nx[M.P(x), M.Q(x)]))
end
println("NamedTuple made by (a =, b =): ", t(M.ntk, M.N(Int)), "\n                 by its type: ", t(M.ntk, M.N2(Int)))
println("nested: ", t(M.nnk, M.O(Int)), "; a parameter that is Type{Int}: ", t(M.prk, M.U(Int)))
println("Later, no type a member: known(S2) ", t(M.lknown, M.R(M.S2())), "; known(Int) ", t(M.lknown, M.R(Int)))
@eval M begin; lt(::Type{Int}) = "Int"; @implement Later Type{Int}; end
println("Later, Type{Int} made one: the code that ran: ", t(M.lknown, M.R(Int)), "; code compiled now: ", t(M.lknown2, M.R(Int), 1), "; via ", t(M.lvia, M.R(Int)), "; boxed ", t(M.lboxed, M.Ly[M.R(Int), M.R2(1)]))
# the member's check: a result whose place inference knows as `DataType` only
for (n, s) in ("x::DataType" => "struct D1; x::DataType; end; nx(p::D1) = (p.x, 1); @implement Nx D1", "typeof(x)" => "struct D2; x::Any; end; nx(p::D2) = (typeof(p.x), 1); @implement Nx D2", "a constant" => "struct D3; end; nx(p::D3) = (Int, 1); @implement Nx D3",
               "another type, a constant" => "struct D4; end; nx(p::D4) = (Float64, 1); @implement Nx D4")
    r = try include_string(M, s); "accepted" catch e; while e isa LoadError; e = e.error; end; first(replace(sprint(showerror, e), "\n" => " / "), 260) end
    println("the check, a result whose first place is ", n, " (", Base.infer_return_type(M.nx, (getglobal(M, Symbol(:D, findfirst(==(n), ["x::DataType", "typeof(x)", "a constant", "another type, a constant"]))),)), "): ", r)
end
println("the meets: typeintersect(Tuple{DataType,Int}, Tuple{Ty,Int}) = ", typeintersect(Tuple{DataType,Int}, Tuple{M.Ty,Int}), "; typeintersect(DataType, Ty) = ", typeintersect(DataType, M.Ty))
