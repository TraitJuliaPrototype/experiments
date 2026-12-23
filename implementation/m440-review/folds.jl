# m440-review (E-868): is an application whose type is known folded, by the number of types its fields ask?   folds.jl
using TraitWorld
@trait Q; struct HT; x::Int; end; struct Fi{T<:Q}; x::Union{Nothing,T}; end
@implement Q HT; @implement Q Vector{T} where {T}
struct L0{T}; x::Union{Nothing,Fi{T}}; end
for i in 1:32; Core.eval(Main, Meta.parse("struct L$i{T}; a::Union{Nothing,L$(i-1){T}}; b::Union{Nothing,L$(i-1){Vector{T}}}; end")); end
for i in 0:32; Core.eval(Main, Meta.parse("b$i(x::T) where {T} = L$i{T}")); end
ns(f, x) = (f(x); minimum((t = time_ns(); for _ in 1:200; f(x); end; (time_ns() - t) / 200) for _ in 1:5))
Base.invokelatest() do
    for i in (0, 1, 2, 3, 4, 6, 8, 12, 16, 24, 32)
        f = getglobal(Main, Symbol(:b, i)); ci, rt = only(code_typed(f, (HT,)))
        g = Ref{Any}(HT(1)); h = r -> f(r[])
        println("asked ", lpad((i + 1) * (i + 2) ÷ 2, 4), ": returns ", rt, ", last statement ", string(ci.code[end])[1:min(end, 60)], ", statements ", length(ci.code), "; a dynamic call ", round(Int, ns(h, g)), " ns"); flush(stdout)
    end
end
