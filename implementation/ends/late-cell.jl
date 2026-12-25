# late-cell.jl: a cell type that joins after its column was refused once: which compiled answers follow the membership?
# A membership that reaches a type through a family's bound (`Vector{T} where {T <: Cell}`, then `@implement Cell Dose`), against a direct one.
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
struct Dir; mg::Float64; end
Base.tryparse(::Type{Dose}, s::AbstractString) = Dose(1.0)
at(c::Col) = 1
at(c) = 2
only1(c::Col) = 1
isa_(c) = c isa Col
sub(::Type{T}) where {T} = T <: Col
disp(c) = at(c)
nomethod(c) = try; only1(c) catch e; e isa MethodError ? 0 : -1 end
push_(c) = try; v = Col[]; push!(v, c); length(v) catch e; e isa MethodError ? 0 : -1 end
lit_(c) = try; length(Col[c, c]) catch e; e isa MethodError ? 0 : -1 end
set_(c) = try; v = Vector{Col}(undef, 1); v[1] = c; 1 catch e; e isa MethodError ? 0 : -1 end
all_(c) = (isa_(c), sub(typeof(c)), disp(c), nomethod(c), push_(c), lit_(c), set_(c))
println("before: ", all_(Dose[]), " ", all_(Dir(1.0)))
@implement Cell Dose
M.pc(c::Dir) = 2
@implement Col Dir
println("after, through the family's bound: ", all_(Dose[]))
println("after, declared directly:          ", all_(Dir(1.0)))
println("invokelatest, bound:               ", Base.invokelatest(all_, Dose[]))
