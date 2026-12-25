# noset.jl: calls that name no set: the set is in the method alone, by a type's declaration (`struct Fi{T<:Q}`); the fuzz's seeds 125 and 3, reduced
using TraitWorld
@trait Q; @trait R; @trait PB{E<:R}
struct H1; x::Int; end; struct H2; x::Int; end; struct Fi{T<:Q}; x::Int; end; struct Fr{T<:R}; x::Int; end; const V = Vector
@implement R H1
@implement R H2
@implement Q PB
@implement PB{T} V{T} where {T}
g(::Fi{<:T}, ::T, ::Fr{T}) where T = 1; h(::Fi{<:T}, ::T) where T = 1; h(a, b) = 0; k(::Vector{<:Fi{<:T}}, ::Type{T}) where T = 1; k(a, b) = 0
p(::Type{Fi{T}}, ::PB{T}) where {T<:Q} = 1; q(::Type{T}, ::PB{T}) where {T} = 1; q(a, b) = 0
const B = Ref{Any}(0); const C = Ref{Any}(0)
ask(f) = try Base.invokelatest(f) catch e; nameof(typeof(e)) end
const SRC = ["g(B[], H1(1), C[]::Fr)" => "Fr{H1}(1)", "h(B[], H1(1))" => "0", "h(B[], C[]::H1)" => "H1(1)", "k(B[], H1)" => "0", "p(C[]::Type, V{V{H1}}(undef, 0))" => "Fi{V{H1}}", "p(C[]::Union{Type,Tuple}, B[]::Union{Fi,Vector})" => "Fi{V{H1}}", "q(V{H1}, V{V{H1}}(undef, 0))" => "0"]
val(s) = try eval(Meta.parse(s)) catch; nothing end
fs = [eval(Meta.parse("() -> $s")) for (s, _) in SRC]; bv(i) = startswith(SRC[i][1], "k") ? "[Fi{H1}(1)]" : startswith(SRC[i][1], "p") ? "V{V{H1}}(undef, 0)" : "Fi{H1}(1)"
before = map(eachindex(fs)) do i; B[] = val(bv(i)); C[] = val(SRC[i][2]); ask(fs[i]); ask(fs[i]) end
@implement Q H1
@implement R V{T} where {T<:Q}
bad = 0
for i in eachindex(fs)
    B[] = val(bv(i)); C[] = val(SRC[i][2]); o = ask(fs[i]); n = ask(eval(Meta.parse("() -> $(SRC[i][1])"))); global bad += o !== n
    println(rpad(SRC[i][1], 60), before[i], " -> ", o, ", new ", n, o === n ? "" : "   WRONG")
end
println("wrong ", bad)
