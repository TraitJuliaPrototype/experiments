# 754: an operation at the type whose result holds `Self` (`tryparse(::Type{Self}, s)::Union{Nothing, Self}`): what the contract
# states, and what each side is held to.   julia --project=<TraitWorld> attype.jl
using TraitWorld
# (an error by its type and first line, without the parts that a run makes)
said(e) = first(replace(join(split(sprint(showerror, e), '\n')[1:min(end, 2)], " | "), r"##arg#\d+" => "_", r" @ .*" => "", r"\s+" => " "), 200)
T(n, f) = println(rpad(n, 44), try string(f()) catch e; said(e) end)
module M
using TraitWorld
@trait_module
export Cell, Cells, rd, rdv, V2, Tu, Bes, Lt, Nm
@trait Cell begin Base.tryparse(::Type{Self}, s::String)::Union{Nothing,Self} end
@implement Cell Int
@implement Cell Float64
rd(::Type{T}, s::String) where {T<:Cell} = tryparse(T, s)
function rdv(v::Vector{T}, s::String)::Vector{T} where {T<:Cell}
    x = tryparse(T, s); x === nothing || push!(v, x); return v
end
@trait V2 begin mk(::Type{Self}, n::Int)::Vector{Self} end
@trait Tu begin tu(::Type{Self})::Tuple{Self,Int} end
@trait Bes begin bes(::Type{Self}, x::Self)::Union{Nothing,Self} end
@trait Lt begin lt(::Type{Self})::Type{<:Self} end
@trait Nm begin nm(::Type{Self})::String end
gm(::Type{T}) where {T<:V2} = mk(T, 2)
gt(::Type{T}) where {T<:Tu} = tu(T)
gb(x::T) where {T<:Bes} = bes(T, x)
gl(::Type{T}) where {T<:Lt} = lt(T)
gn(::Type{T}) where {T<:Nm} = nm(T)
end
using .M
show_entries(X) = (es = Any[]; TraitWorld.CC.operation_entries!(es, Any, X, 0); [(e[2], e[3], e[5]) for e in es])
for X in (Cell, V2, Tu, Bes, Lt, Nm); println(nameof(X), "  ", show_entries(X), "  at a stand-in: ", TraitWorld._same_type_trait(X)); end
rt(f, ts...) = Base.return_types(f, ts)
println("typed: ", rt(M.rd, Type{Int}, String), rt(M.rd, Type{Float64}, String), " at Type{<:Cell} ", rt(M.rd, Type{<:Cell}, String))
T("Int", () -> rd(Int, "1")); T("Int, no", () -> rd(Int, "x"))
T("Cell", () -> rd(Cell, "1")); T("the box", () -> rd(Dynamic{Cell}, "1")); T("Union{Int,Float64}", () -> rd(Union{Int,Float64}, "1"))
T("Cell[]", () -> rdv(Cell[], "1")); T("Union vector", () -> rdv(Union{Int,Float64}[], "1"))
# a member whose tryparse returns something else
struct A1 end; Base.tryparse(::Type{A1}, s::String) = 1
T("a member returning an Int", () -> @eval @implement Cell A1)
struct A2 end
T("a member with none yet", () -> @eval @implement Cell A2)
struct A3; x::Int; end; Base.tryparse(::Type{A3}, s::String) = A3(1)
@implement Cell A3
T("a good member", () -> rd(A3, "1"))
T("redefined to an Int", () -> @eval Base.tryparse(::Type{A3}, s::String) = 5)
T("after", () -> Base.invokelatest(rd, A3, "1"))
T("redefined to nothing", () -> @eval Base.tryparse(::Type{A3}, s::String) = nothing)
T("after", () -> Base.invokelatest(rd, A3, "1"))
module Other; import ..A3; end
T("redefined by another module", () -> Core.eval(Other, :(Base.tryparse(::Type{A3}, s::String) = "no")))
T("after", () -> Base.invokelatest(rd, A3, "1"))
struct Bx{T}; x::T; end
Base.tryparse(::Type{Bx{T}}, s::String) where {T} = (x = tryparse(T, s); x === nothing ? nothing : Bx{T}(x))
T("a family", () -> @eval @implement Cell Bx{T} where {T<:Cell})
T("Bx{Int}", () -> rd(Bx{Int}, "1"))
struct Bw{T}; x::T; end
Base.tryparse(::Type{Bw{T}}, s::String) where {T} = T === Float64 ? 1 : (x = tryparse(T, s); x === nothing ? nothing : Bw{T}(x))
T("a family wrong at Float64", () -> @eval @implement Cell Bw{T} where {T<:Cell})
T("Bw{Int}", () -> rd(Bw{Int}, "1")); T("Bw{Float64}", () -> rd(Bw{Float64}, "1.5"))
plain(::Type{T}, s) where {T} = tryparse(T, s)
println("plain code's own inference: ", Base.return_types(plain, (Type{Int}, String)), Base.return_types(plain, (Type{A3}, String)))
# the trait itself, its box and a union of members, where somebody gives them a method that returns something else
Base.tryparse(::Type{Cell}, s::String) = "the trait's"
Base.tryparse(::Type{Dynamic{Cell}}, s::String) = "the box's"
Base.tryparse(::Type{Union{Int,Float64}}, s::String) = "the union's"
module N; using TraitWorld, ..M; @trait_module
seen(x::Union{Nothing,Int,Float64}) = "a cell or nothing"
seen(x) = string("another value, a ", typeof(x))
at(::Type{T}, s::String) where {T<:Cell} = seen(tryparse(T, s))
el(v::Vector{T}, s::String) where {T<:Cell} = seen(tryparse(T, s))
end
module Pl; using TraitWorld, ..M
seen(x::Union{Nothing,Int,Float64}) = "a cell or nothing"
seen(x) = string("another value, a ", typeof(x))
at(::Type{T}, s::String) where {T<:Cell} = seen(tryparse(T, s))
el(v::Vector{T}, s::String) where {T<:Cell} = seen(tryparse(T, s))
end
for (n, W) in (("trait module", N), ("plain module", Pl))
    println("-- ", n)
    for t in (Int, Cell, Dynamic{Cell}, Union{Int,Float64}); T(string("at ", t), () -> W.at(t, "1")); T(string("an array of ", t), () -> W.el(t[], "1")); end
end
