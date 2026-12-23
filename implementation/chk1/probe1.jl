# where the causes 7, 9, 10 are made: probes before the build
include("../arch2/controls-row.jl")
L = ("Int", "Bool", "Int8", "Int16", "Int32")
leaves(tr, xs = L) = join("@implement $tr $X begin end\n" for X in xs)
T = "@trait Va begin val(x::Va)::Int = nosuch(x); end\n"
A = "default body that raises, own trait"
row(A, "no call", T * leaves("Va", L[1:2]))
row(A, "2 members, called at the box", T * leaves("Va", L[1:2]) * "f(x::Va) = val(x)")
row(A, "2 members, called at a stand-in", T * leaves("Va", L[1:2]) * "f(x::X) where {X<:Va} = val(x)")
row(A, "in another module: that module", T * leaves("Va", L[1:2]) * "export Va, val")
row(A, "in another module", "using ..PreX\nf(x::Va) = val(x)"; pre="module PreX\nusing TraitWorld\n@warn_not_fully_typed @trait_module\nexport Va, val\n" * T * leaves("Va", L[1:2]) * "end")
for (n, ms) in (("good default", "1"),)
    row("7", n * " 5 members box", replace(T, "nosuch(x)" => ms) * leaves("Va") * "f(x::Va) = val(x)")
    row("7", n * " 5 members stand-in", replace(T, "nosuch(x)" => ms) * leaves("Va") * "f(x::X) where {X<:Va} = val(x)")
    row("7", n * " 2 members Vector of boxes", replace(T, "nosuch(x)" => ms) * leaves("Va") * "f(v::Vector{Dynamic{Va}}) = (n = 0; for i in 1:length(v); n += val(v[i]); end; n)")
end
M = getglobal(Main, DONE[end])
row("trait result", "from own fn", "h(x::Int)::IntegerLike = x\nf(x::Int) = Int(h(x))")
row("trait result", "length of a range", "f(r::AbstractRange{T}) where {T} = Int(length(r))")
