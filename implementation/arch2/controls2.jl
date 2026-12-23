# The causes that controls.jl did not reproduce, nearer to the ports' shape (6, 7, 9).    SETTING=on julia controls2.jl
include("controls-row.jl")
L = ("Int", "Bool", "Int8", "Int16", "Int32")
leaves(tr, xs = L) = join("@implement $tr $X begin val(x) = 1 end\n" for X in xs)
T = "@trait Va begin val(x::Va)::Int; end\n"
VEC = "@implement Va Vector{X} where {X <: Va} begin val(x) = (n = 0; for i in 1:length(x); n += val(x[i]); end; n) end\n"
TAB = "struct Tb{V <: Va}; xs::Vector{V}; end\n@implement Va Tb{V} where {V <: Va} begin val(x) = (n = 0; for i in 1:length(x.xs); n += val(x.xs[i]); end; n) end\n"
BOX = "struct Lb; xs::Vector{Dynamic{Va}}; end\n@implement Va Lb begin val(x) = (n = 0; for i in 1:length(x.xs); n += val(x.xs[i]); end; n) end\n"
F = "f(x::Va) = val(x)"
A = "6 a family as a member, read from an entry at the box"
row(A, "Int and the family", T * leaves("Va", ("Int",)) * VEC * F)
row(A, "Int and two families", T * leaves("Va", ("Int",)) * VEC * TAB * F)
row(A, "Int and a struct with boxes", T * leaves("Va", ("Int",)) * BOX * F)
row(A, "five leaves and the family", T * leaves("Va") * VEC * F)
row(A, "five leaves and a struct with boxes", T * leaves("Va") * BOX * F)
A = "7 the module's own trait at a box, by the number of members"
for n in 1:5; row(A, "$n leaves", T * leaves("Va", L[1:n]) * F); end
row(A, "five leaves, the trait and leaves in another module", "using ..PreV\nf(x::Va) = val(x)"; pre = "module PreV\nusing TraitWorld\n@warn_not_fully_typed @trait_module\nexport Va, val\n" * T * leaves("Va") * "end")
row(A, "that, and a recursive member here", "using ..PreV\nstruct Lb; xs::Vector{Dynamic{Va}}; end\nimport ..PreV: val\n@implement Va Lb begin val(x) = (n = 0; for i in 1:length(x.xs); n += val(x.xs[i]); end; n) end\nf(x::Va) = val(x)")
A = "9 two arguments tied by an associated type, members at three values of it"
P = "module PreD\nusing TraitWorld\n@warn_not_fully_typed @trait_module\nexport Dt, asf\n@trait Dt{F <: FloatLike} begin asf(x::Dt{F})::F; end\n@implement Dt{Float64} Int begin asf(x) = Float64(x) end\n@implement Dt{Float64} Float64 begin asf(x) = x end\n@implement Dt{Float32} Float32 begin asf(x) = x end\n@implement Dt{Float16} Float16 begin asf(x) = x end\nend"
row(A, "at a value", "using ..PreD\na(x::T, m::F) where {F <: FloatLike, T <: Dt{F}} = asf(x) - m\nb(x::T, m::F) where {F <: FloatLike, T <: Dt{F}} = a(x, m)"; pre = P)
row(A, "in a Vector", "using ..PreD\na(x::Vector{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = m\nb(x::Vector{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = a(x, m)")
row(A, "in a box of Iterable", "using ..PreD\na(x::Iterable{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = m\nb(x::Iterable{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = a(x, m)")
row(A, "in a box of Iterable, a second method at Vector", "using ..PreD\na(x::Iterable{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = m\na(x::Vector{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = m\nb(x::Iterable{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = a(x, m)")
row(A, "that, no tie", "using ..PreD\na(x::Iterable{T}, m::F) where {F <: FloatLike, T <: Dt} = m\na(x::Vector{T}, m::F) where {F <: FloatLike, T <: Dt} = m\nb(x::Iterable{T}, m::F) where {F <: FloatLike, T <: Dt} = a(x, m)")
row(A, "that, the tie, three methods as the port's", "using ..PreD\na(x::Iterable{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = m\na(x::Vector{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = m\na(x::AbstractRange{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = m\nb(x::Iterable{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = a(x, m)\nc(x::Vector{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = a(x, m)")
row(A, "in a box of Iterable, by keyword", "using ..PreD\na(x::Iterable{T}, m::F; k::Bool = true) where {F <: FloatLike, T <: Dt{F}} = m\nb(x::Iterable{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = a(x, m; k = false)")
row(A, "in a Vector, by keyword", "using ..PreD\na(x::Vector{T}, m::F; k::Bool = true) where {F <: FloatLike, T <: Dt{F}} = m\nb(x::Vector{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = a(x, m; k = false)")
