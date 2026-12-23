# A type made or returned at a type parameter that is a union with a set, asked first at another member (candidate finding 497).
using TraitWorld
@trait PP; struct A1 end; struct A2 end; struct A4 end; @implement PP A1; @implement PP A2; @implement PP A4
struct F{T<:PP} end
struct G{T} end
ty(::Type{T}) where {T} = F{T}
tg(::Type{T}) where {T} = G{T}
id(::Type{T}) where {T} = T
ide(::Vector{T}) where {T} = T
nospec(@nospecialize(t)) = t
for (n, f) in (("F{T}", ty), ("G{T}", tg), ("T", id))
    a = Base.invokelatest(f, Union{A1,PP}); b = Base.invokelatest(f, Union{A2,PP}); c = Base.invokelatest(f, PP)
    println(n, ": ", a, " | ", b, " | ", c)
end
println("Vector: ", ide(Union{A1,PP}[]), " | ", ide(Union{A2,PP}[]), " | ", ide(PP[]))
for m in methods(id), s in Base.specializations(m); println("  instance ", s.specTypes); end
println("types equal: ", Union{A1,PP} == Union{A2,PP}, "; Type equal: ", Type{Union{A1,PP}} == Type{Union{A2,PP}}, "; isa ", Union{A2,PP} isa Type{Union{A1,PP}}, "; <: ", Type{Union{A2,PP}} <: Type{Union{A1,PP}})
