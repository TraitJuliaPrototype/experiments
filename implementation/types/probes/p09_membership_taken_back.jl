# P09: a set that shrinks. A membership taken back leaves values where they were stored (traits §5.13).
include("common.jl")
@trait Sh begin
    area(s::Sh)::Float64
end
struct C; r::Float64; end
area(c::C) = c.r
@implement Sh C
v = Sh[C(1.0)]
chk(v::Vector{Sh}) = v[1] isa Sh
tot(v::Vector{Sh}) = area(v[1])
tr(() -> (chk(v), tot(v)), "before: chk(v), tot(v)")
tr(() -> delete_membership(Sh, C), "delete_membership(Sh, C)")
tr(() -> (v[1] isa Sh, typeof(v[1]) <: eltype(v)), "v[1] isa Sh; typeof(v[1]) <: eltype(v)")
tr(() -> chk(v), "chk(v) compiled: v[1] isa Sh")
tr(() -> tot(v), "tot(v)")
tr(() -> push!(v, C(2.0)), "push!(v, C(2.0))")
tr(() -> (v[1]::Sh), "v[1]::Sh at the top level")
ta(v::Vector{Sh}) = (x = v[1]; x::Sh; true)
tr(() -> ta(v), "x::Sh in compiled code")
tr(() -> copy(v), "copy(v)")
tr(() -> Sh[x for x in v], "Sh[x for x in v]")
