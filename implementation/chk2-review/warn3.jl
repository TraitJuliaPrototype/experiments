# rule 6, two cases of warn2.jl looked at closer: a struct's undeclared parameter through a barrier; the text at a plain function in a `Callable` box
using TraitWorld
module P
using TraitWorld
@enforce_fully_typed @trait_module
export S, sval, keep, keep2, kw
struct S{T}; x::T; end
sval(s::S{T}) where {T} = isequal(s.x, s.x)
function keep(f::Callable{Tuple{Int}, Int}, x::Int)::Int; f(x); end
keep2(f::Dynamic{Callable{Tuple{Int}, Int}}, x::Int)::Int = f(x)
end
module Plain
leaves(x::Int) = (r = Ref{Any}(x); r[] + 1)
end
one(x) = first(replace(string(x), r"\s+" => " "), 900)
const K = Ref{Any}(P.S{Any}(1)); const F = Ref{Any}(Plain.leaves)
run1(f) = try repr(Base.invokelatest(f)) catch e; "RAISES " * one(sprint(showerror, e)) end
println("S{Any} through a barrier\t", run1(() -> P.sval(K[])))
println("keep(plain)\t", run1(() -> P.keep(F[], 1)))
println("keep2(box of plain)\t", run1(() -> P.keep2(Dynamic{Callable{Tuple{Int}, Int}}(F[]), 1)))
