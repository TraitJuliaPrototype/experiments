# late-cell2.jl: a cell type that joins after its column was refused once, in the reader's form: one function made the columns
module M
using TraitWorld
export Col, Cell, pc
@trait Cell begin
    Base.tryparse(::Type{Self}, cell::SubString{String})::Union{Nothing, Self}
end
@implement Cell Int
@trait Col begin
    pc(c::Col)::Int
end
@implement Col Vector{T} where {T <: Cell} begin
    pc(c) = 1
end
end
using .M, TraitWorld
struct Dose; mg::Float64; end
Base.tryparse(::Type{Dose}, s::AbstractString) = Dose(1.0)
@inline member(::Type{V}) where {V} = (c = V(); c isa Col ? c : refuse(V))
@noinline refuse(@nospecialize(V)) = throw(ArgumentError("no column"))
two() = Col[member(Vector{Int}), member(Vector{Dose})]
one_() = Col[member(Vector{Dose})]
pushed() = (v = Col[]; push!(v, member(Vector{Dose})); v)
twor() = Col[member(Vector{Dose}), member(Vector{Int})]
stored() = (v = Vector{Col}(undef, 1); v[1] = member(Vector{Dose}); v)
ask(f) = try; string(typeof(f()), " ", length(f())) catch e; string(nameof(typeof(e)), " ", sprint(showerror, e)[1:min(end, 90)]) end
fs = (two, twor, one_, pushed, stored)
get(ENV, "FIRST", "1") == "1" && for f in fs; println("before ", f, ": ", ask(f)); end
@implement Cell Dose
for f in fs; println("after  ", f, ": ", ask(f)); end
