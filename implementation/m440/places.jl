# m440 (E-856): the places that make a type without `Core.apply_type` and must not throw, while `HT` is no member; then the
# types they made, after the membership, against the same declarations used for the first time then.     places.jl
using TraitWorld
@trait Q
struct HT; x::Int; end
decls(n) = Meta.parseall("struct Fi$n{T<:Q}; x::T; end; struct Node$n{T}; v::Fi$n{T}; end; struct Mix$n{S,T}; s::S; v::Union{Nothing,Fi$n{T}}; end; mutable struct Hold$n{T}; k::Vector{Hold$n{T}}; n::Node$n{T}; end
  d1$n(x::T, y::Union{Nothing,Node$n{T}}) where T = 1; d2$n(x::T, ys::Node$n{T}...) where T = length(ys); d3$n(x::T, @nospecialize(y::Union{Nothing,Hold$n{T}})) where T = 3
  @noinline d4$n(x::T, y::Vector{<:Node$n{T}}) where T = 4; d4$n(x, y) = 5; d6$n(x::Mix$n) = x.v; d7$n(x::T, y) where T = y isa Node$n && y isa Node$n{<:Any} ? 1 : 7")
Core.eval(Main, decls("a")); Core.eval(Main, decls("b"))
bad = 0; const made = Dict{String,Any}()
function row(name, f, want)
    global bad; v = try f() catch e; e end; made[name] = v
    ok = want isa Function ? want(v) : v == want; ok || (bad += 1); println(rpad(name, 26), rpad(first(sprint(show, v), 90), 92), ok ? "right" : "WRONG"); flush(stdout)
end
nothrow(v) = !(v isa Exception)
println("no member")
row("dispatch union", () -> d1a(HT(1), nothing), 1)
row("dispatch vararg", () -> d2a(HT(1)), 0)
row("dispatch nospecialize", () -> d3a(HT(1), nothing), 3)
row("dispatch other", () -> d4a(HT(1), Int[]), 5)
row("abstract", () -> d7a(HT(1), 2), 7)
row("meet, covariant", () -> typeintersect(Tuple{T,Nodea{T}} where T, Tuple{HT,Any}), nothrow)
row("meet", () -> typeintersect(Tuple{Type{T},Nodea{T}} where T, Tuple{Type{HT},Any}), nothrow)
row("meet recursive", () -> typeintersect(Tuple{Type{T},Holda{T}} where T, Tuple{Type{HT},Any}), nothrow)
row("meet in vector", () -> typeintersect(Tuple{Type{T},Vector{Nodea{T}}} where T, Tuple{Type{HT},Any}), nothrow)
row("subtype", () -> (Mixa{Int,Int} where Int) <: Mixa, nothrow)
row("join", () -> typejoin(Mixa{S,HT} where S, Nodea{T} where T), nothrow)
row("free, fieldtypes", () -> fieldtypes(Mixa{S,HT} where S), v -> occursin("Fia{HT}", string(v[2])))
row("free, printed", () -> string(Mixa{S,HT} where S), "Mixa{S, HT} where S")
row("return type, free", () -> Base.infer_return_type(d6a, Tuple{Mixa{<:Any,HT}}), nothrow)
row("return type, dispatch", () -> Base.infer_return_type(d1a, Tuple{HT,Any}), Int)
row("return type, vararg", () -> Base.infer_return_type(d2a, Tuple{HT,Vararg{Any}}), Int)
row("methods", () -> length(methods(d1a, Tuple{HT,Any})), 1)
row("precompile", () -> precompile(d1a, (HT, Nothing)), true)
row("apply", () -> Nodea{HT}, v -> v isa TypeError)
row("apply recursive", () -> Holda{HT}, v -> v isa TypeError)
row("apply free, then Int", () -> (Mixa{S,HT} where S){Int}, v -> v isa TypeError)
@implement Q HT
println("a member: the types made before (a), against types made now (b)")
twin(v) = replace(string(v), r"(Fi|Node|Mix|Hold)[ab]" => s"\1"); shape(T) = (twin(T), twin(fieldtypes(T)), [fieldoffset(T, i) for i in 1:fieldcount(T)], sizeof(T), isbitstype(T), Base.allocatedinline(T), Base.datatype_alignment(T), Base.ismutationfree(T), Base.datatype_pointerfree(T))
for (n, Ta, Tb) in (("Node", Nodea{HT}, Nodeb{HT}), ("Hold", Holda{HT}, Holdb{HT}), ("Mix", Mixa{Int,HT}, Mixb{Int,HT}), ("Mix free", (Mixa{S,HT} where S){Int8}, (Mixb{S,HT} where S){Int8}))
    row("shape " * n, () -> shape(Ta), shape(Tb)); row("memory " * n, () -> (sizeof(Vector{Ta}(undef, 3)), Base.elsize(Vector{Ta})), (sizeof(Vector{Tb}(undef, 3)), Base.elsize(Vector{Tb})))
end
one(k, T) = (t = made[k]; t === Union{} || t.parameters[2] === T)
row("one object, meet", () -> one("meet", Nodea{HT}), true)
row("one object, recursive", () -> one("meet recursive", Holda{HT}), true)
row("one object, vector", () -> one("meet in vector", Vector{Nodea{HT}}), true)
row("one object, inner", () -> fieldtype(Holda{HT}, :k) === Vector{Holda{HT}} && fieldtype(Holda{HT}, :n) === Nodea{HT}, true)
row("dispatch, value", () -> (d1a(HT(1), Nodea{HT}(Fia{HT}(HT(1)))), d2a(HT(1), Nodea{HT}(Fia{HT}(HT(1)))), d4a(HT(1), [Nodea{HT}(Fia{HT}(HT(1)))])), (1, 1, 4))
row("free, value", () -> d6a(Mixa{Int,HT}(1, Fia{HT}(HT(5)))).x.x, 5)
println("wrong ", bad, bad == 0 ? "  OK" : "  FAILED"); exit(bad == 0 ? 0 : 1)
