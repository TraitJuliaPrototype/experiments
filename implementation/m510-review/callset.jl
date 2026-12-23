# m510-review (E-895): the meet of a call's type and a signature, where the set is in the call's type: `y::Fi` is `Fi{T} where T<:Q`.
# The signature names no set, so no walk replays its method.     callset.jl
using TraitWorld
@trait Q; struct HT end; struct Fi{T<:Q}; x::Int; end; struct Fx{T<:Q}; x::T; end; struct Ab{T<:Q}; end; struct Ho; y::Fi; end; abstract type AF{T<:Q} end; struct Su{T<:Q} <: AF{T}; x::Int; end
const BOX = Ref{Any}(nothing)
g1(y::Fi{T}, ::Type{T}) where {T} = 1; g2(y::Fi{T}, x::T) where {T} = 2; g3(y::Fi{T}) where {T} = 3;
g6(y::AF{T}, ::Type{T}) where {T} = 6; g7(ys::Vector{<:Fi}, ::Type{T}) where {T} = 7; g8(y::Fi{T}, ::Type{T}) where {T} = 8; g8(y, z) = 0; g9(y::Tuple{Fi{T},T}) where {T} = 9
const SRC = ["g1(BOX[]::Fi, HT)", "g2(BOX[]::Fi, HT())", "g3(BOX[]::Fi)", "g6(BOX[]::AF, HT)", "g8(BOX[]::Fi, HT)", "g1(BOX[]::Union{Fi,Int}, HT)", "g9((BOX[]::Fi, HT()))", "g1(BOX[], HT)", "(BOX[]::Fi) isa Fi{<:HT}", "BOX[] isa Fi",
   "typeintersect(Tuple{Fi,Type{HT}}, Tuple{Fi{T},Type{T}} where {T}) === Union{}", "typeintersect(Fi, Fi{<:HT}) === Union{}", "h1(Ho2(BOX[]))"]
struct Ho2; y::Fi; Ho2(y) = y isa Fi ? new(y) : new(); end
h1(h) = g1(h.y, HT)
ask(f) = try Base.invokelatest(f) catch e; nameof(typeof(e)) end
fs = [eval(Meta.parse("() -> $s")) for s in SRC]
b0 = map(f -> (ask(f); ask(f)), fs)
@implement Q HT
let bad = 0
for (s, f, b) in zip(SRC, fs, b0)
    BOX[] = occursin("AF", s) ? Su{HT}(1) : Fi{HT}(1)
    o = ask(f); w = ask(eval(Meta.parse("() -> $s"))); bad += o !== w
    println(rpad(s, 84), "before ", rpad(b, 14), o === w ? "right: $o" : "WRONG after: $o, wanted $w")
end
println("wrong ", bad) end
