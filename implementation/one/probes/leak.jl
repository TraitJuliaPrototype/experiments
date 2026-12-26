# Two questions on the rule's reach. (1) A value whose type holds a union enters a place typed by a trait: no variable is bound at
# the caller's line, and the member's methods run at it. (2) A constructor called with its type's parameters in braces.
include("../../types/probes/common.jl")
include("../bindings.jl")
const U = Union{Int,Float64}
mod("the package", :(module Pk
using TraitWorld
@enforce_fully_typed @trait_module
export Col, two, usetwo, Pair2, Own
@trait Col begin two(c::Col)::Bool end
same1(a::T, b::T) where {T} = true
two(v::Vector{T}) where {T} = same1(v[1], v[2])::Bool
@implement Col Vector{T} where {T}
function usetwo(c::Col)::Bool; two(c); end                       # no variable: a value known by its trait
struct Pair2{T}; a::T; b::T; end                                  # the constructor Julia writes
struct Own{T}; v::Vector{T}; Own{T}() where {T} = new{T}(T[]); end   # the package's own
end))
using .Pk
mod("its callers, checked", :(module Ca
using TraitWorld, ..Pk
@enforce_fully_typed @trait_module
export direct, entered, boxed, stored, braces, own
struct Holder; c::Col; end
function direct(v::Vector{Union{Int,Float64}})::Bool; two(v); end            # names T: the rule's case
function entered(v::Vector{Union{Int,Float64}})::Bool; usetwo(v); end        # the value enters a place typed `Col`
function boxed(v::Vector{Union{Int,Float64}})::Bool; usetwo(Dynamic{Col}(v)); end
function stored(v::Vector{Union{Int,Float64}})::Bool; usetwo(Holder(v).c); end
function braces(x::Int, y::Float64)::Pair2{Union{Int,Float64}}; Pair2{Union{Int,Float64}}(x, y); end
function own()::Own{Union{Int,Float64}}; Own{Union{Int,Float64}}(); end
end))
push!(Bindings.EXTRA, Pk, Ca)
const Bo = TW.Bounds
Base.invokelatest() do
    Bo.reset!(); Bo.SEEN[] = Set{Any}(); r = Bo.check_bounds(Ca); seen = Bo.SEEN[]; Bo.SEEN[] = nothing
    for v in r.verdicts; println("   ", rpad(string(v.method.name), 10), v.verdict, "  rt=", v.rt); foreach(f -> println("        fault ", f.kind, ": ", first(string(f.what), 250)), v.faults); end
    rows = Any[]
    for (mi, pc, sig) in seen
        println("SEEN\t", mi.def.name, "\t", Bindings.txt(sig), "\t", [string(m.name, " ", Bindings.whose(m), " ", sps) for (m, sps) in Bindings.matches(sig, Base.get_world_counter())])
        for (m, sps) in Bindings.matches(sig, Base.get_world_counter()); Bindings.rows!(rows, mi, "line $(Bo.line_of(mi.def, pc))", m, sps, sig); end
    end
    Bindings.print_rows("CALL", rows)
end
println("--- run")
for f in (:direct, :entered, :boxed, :stored); tr(() -> getglobal(Ca, f)(U[1, 2.0]), "$f(U[1, 2.0])"); end
tr(() -> Ca.entered(U[1, 2]), "entered(U[1, 2])"); tr(() -> Ca.braces(1, 2.0), "braces(1, 2.0)"); tr(() -> Ca.own(), "own()")
