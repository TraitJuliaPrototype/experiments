# FT-4's probes of its pieces (README.md): a stand-in type with no binding; `Core.declared_fieldtype` and its fold at a
# box's field read; a serving method's check signature at its operation's declared signature.
#     julia --project=<library tree> probe_basics.jl
using TraitWorld
const TW = TraitWorld
S = TW.opaque_under(Real, 990_001)
println("unbound stand-in: ", S, " <: ", supertype(S), ", mutable ", ismutabletype(S), ", bound in StandIns ",
        isdefined(TW.StandIns, nameof(S)), ", standin ", TW.is_standin(S))
module F
using TraitWorld
@trait HasU begin
    u::Vector{Float64}
    @const k::Int
    val(x::HasU)::Float64
end
mutable struct Thing; u::Vector{Float64}; k::Int; end
@implement HasU Thing begin
    val(x) = x.u[1]
end
readu(d::Dynamic{HasU}) = d.u
readk(d::Dynamic{HasU}) = d.k
end
println("declared_fieldtype(HasU, :u) = ", Core.declared_fieldtype(F.HasU, :u), "; :k const ",
        Core.declared_fieldtype(F.HasU, :k, :const), "; :u const ", Core.declared_fieldtype(F.HasU, :u, :const),
        "; :nope ", Core.declared_fieldtype(F.HasU, :nope))
ct = Base.code_typed(F.readu, (Dynamic{F.HasU},))[1]
println("a box's field read at a constant name: ", ct.second, "; statements ", length(ct.first.code), "; calls ",
        count(st -> Meta.isexpr(st, :call) || Meta.isexpr(st, :invoke), ct.first.code))
println(ct.first)
println("readu works: ", F.readu(Dynamic{F.HasU}(F.Thing([2.0], 3))), "; readk ", F.readk(Dynamic{F.HasU}(F.Thing([2.0], 3))))
module G
using TraitWorld
@trait Col{T} begin
    T = eltype(Self)
    cput!(c::Col{T}, x::T)::Nothing
end
@implement Col{T} Vector{T} where {T} begin
    cput!(c, x) = (push!(c, x); nothing)
end
end
m = only(filter(m -> m.module === G && !(Base.unwrap_unionall(m.sig).parameters[2] isa TypeVar) &&
                     Base.unwrap_unionall(m.sig).parameters[2] <: Vector, collect(methods(G.cput!))))
println("cput! at ", m.sig, "; served at ", TW._served_signature(m), "; check signature ", check_signature(m).sig)
c = check_method(m)
println("its check: fully typed ", isfullytyped(c), " ", [f.what for f in c.faults])
es = Any[]; Base.Compiler.operation_entries!(es, typeof(G.cput!), G.Col, 0)
S = es[1][2]; println("entry: ", S, "; rewrapped ", Base.has_free_typevars(S) ? Base.rewrap_unionall(S, G.Col) : S)
println("meet: ", typeintersect(m.sig, Base.has_free_typevars(S) ? Base.rewrap_unionall(S, G.Col) : S))
println("Vector{Int} <: Col{Int}: ", Vector{Int} <: G.Col{Int}, "; meet of Vector{T} where T and Col{Int}: ", typeintersect(Vector, G.Col{Int}))
