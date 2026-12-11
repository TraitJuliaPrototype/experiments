# Gate (W-192 FT-4; the design of fully typed packages, rule 18, its §6 gate in a first form; traits §14.3, §16):
# a toy fully typed package, its package check passed at its module's end, and programs that call its whole API at its
# declared signatures and at member types defined only in the program:
# - a concrete cell type of the program's (`Cents`) in the package's family member `Vector{T}`;
# - a family at an abstract parameter (`Vector{Real}`, `Vector{Any}`);
# - a type of the program's in two of the package's traits;
# - a box of each trait, and a place typed by the trait (`Vector{Weighted}`).
# Each program is fully typed when closed (`fully_typed(main, (Vector{String},))`, the build's own check run in the
# session, compiler §2.7: its refusals are a trimmed build's) and meets no refused "no method"; or it is refused at the
# program's line that passes a value outside the declared bounds.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n84_package_composes.jl
using Test, TraitWorld

module Toy
using TraitWorld
@enforce_fully_typed @trait_module
export Col, clen, cget, cput!, copy1!, firstcell, swap!, mymap, Weighted, weight, totalweight, Named, label, tag,
       Tab, ncells, heaviest
@trait Col{T} begin
    T = eltype(Self)
    clen(c::Col)::Int
    cget(c::Col{T}, i::Int)::T
    cput!(c::Col{T}, x::T)::Nothing
end
@implement Col{T} Vector{T} where {T} begin
    clen(c) = length(c)
    cget(c, i) = c[i]
    cput!(c, x) = (push!(c, x); nothing)
end
@trait Weighted begin
    weight(x::Weighted)::Float64
end
@trait Named begin
    label(x::Named)::String
end
function copy1!(c::Col{T})::Nothing where {T}; cput!(c, cget(c, 1)); end
function firstcell(c::Col{T})::T where {T}; cget(c, 1); end
function swap!(v::Vector{T}, i::Int, j::Int)::Vector{T} where {T}
    v[i], v[j] = v[j], v[i]
    return v
end
function mymap(f::Dynamic{Callable{Tuple{T}, S}}, v::Vector{T})::Vector{S} where {T, S}   # S bound by the box at a stated signature (traits §9)
    out = Vector{S}(undef, length(v))
    for i in eachindex(v)
        out[i] = f(v[i])
    end
    return out
end
function totalweight(v::Vector{W})::Float64 where {W <: Weighted}
    s = 0.0
    for x in v
        s += weight(x)
    end
    return s
end
function heaviest(v::Vector{Weighted})::Float64
    m = 0.0
    for x in v
        m = max(m, weight(x))
    end
    return m
end
tag(x::All{Weighted, Named})::String = string(label(x), ":", weight(x))
struct Tab
    cols::Vector{Col}
    n::Int
end
function ncells(t::Tab)::Int
    k = 0
    for c in t.cols
        k += clen(c)
    end
    return k
end
end
using .Toy
r = check_fully_typed(Toy; own = true)
println("Toy's package check: ", isfullytyped(r) ? "fully typed" : sprint(show, MIME"text/plain"(), r), "; ", length(r.methods), " entries")
@test isfullytyped(r)

# the programs: each a module of its own, as a program is
module ProgA      # a concrete cell type of the program's, in the package's family member
using ..Toy, TraitWorld
struct Cents; v::Int; end
function main(args::Vector{String})
    c = Cents[Cents(length(args)), Cents(2)]
    copy1!(c)
    t = Tab(Col[c, Float64[1.0]], 2)
    s = swap!(c, 1, 2)
    m = mymap(Dynamic{Callable{Tuple{Cents}, Int}}(x -> x.v + 1), s)
    return ncells(t) + firstcell(c).v + clen(c) + sum(m)
end
end
module ProgB      # a family at an abstract parameter
using ..Toy, TraitWorld
function main(args::Vector{String})
    r = Real[1, 2.5]
    a = Any[1, "x"]
    copy1!(r); copy1!(a)
    t = Tab(Col[r, a], 2)
    return ncells(t) + clen(swap!(r, 1, 2)) + length(firstcell(a) isa Int ? "i" : "o")
end
end
module ProgC      # a type of the program's in two of the package's traits; a box; a place typed by the trait
using ..Toy, TraitWorld
struct Item; w::Float64; name::String; end
@implement Weighted Item begin
    weight(x) = x.w
end
@implement Named Item begin
    label(x) = x.name
end
struct Other; w::Float64; end
@implement Weighted Other begin
    weight(x) = 2 * x.w
end
function main(args::Vector{String})
    it = Item(1.5, "a")
    v = Weighted[it, Other(2.0), Dynamic{Weighted}(Item(3.0, "b"))]
    w = totalweight(Item[it, Item(length(args), "c")])
    return length(tag(it)) + round(Int, w + heaviest(v))
end
end
module ProgD      # outside the declared bounds: an `Int` where a `Weighted` is declared
using ..Toy, TraitWorld
function main(args::Vector{String})
    v = [length(args), 2]
    return round(Int, totalweight(v))      # line of the refusal
end
end

for (P, ok) in ((ProgA, true), (ProgB, true), (ProgC, true), (ProgD, false))
    t = @elapsed rp = fully_typed(P.main, (Vector{String},))
    println(rpad(string(nameof(P)), 6), " fully typed: ", isfullytyped(rp), ", refusals ", length(rp.refusals),
            ", no method refused ", length(rp.nomethods), ", elsewhere ", length(rp.nomethods_elsewhere), " (", round(t; digits = 1), " s)")
    for s in rp.sites; println("    site ", s.call, " at ", s.file, ":", s.line); end
    for s in rp.nomethods; println("    no method ", s.call, " at ", basename(string(s.file)), ":", s.line, " owner ", s.owner); end
    if ok
        @test isfullytyped(rp) && isempty(rp.refusals)
        @test P.main(["x"]) isa Integer           # and it runs
    else
        @test !isfullytyped(rp)
        @test any(s -> s.owner === P && occursin("n84_package_composes", string(s.file)), rp.nomethods)
    end
end
println("n84_package_composes: OK")
