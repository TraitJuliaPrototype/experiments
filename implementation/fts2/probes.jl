# FT-S2 probes: finding 6's cases (V1 to V7), Equatable's members and box, a `Num <: Real`, generic code at Any.
#     julia --startup-file=no --project=<TraitWorld tree> probes.jl [names…]
using TraitWorld, Test
want = Set(ARGS)
run(n) = isempty(want) || n in want
inner(e) = (while e isa LoadError; e = e.error; end; e)
function try_def(name, code)
    try
        include_string(Main, code); println("  $name: defines")
        return true
    catch e
        e = inner(e)
        s = sprint(showerror, e)
        lines = split(s, '\n')
        println("  $name: ", nameof(typeof(e)), ": ", first(replace(lines[1], r"\s+" => " "), 200))
        for l in lines[2:min(end, 12)]
            occursin(r"fault|refusal|rule|unresolved|no method|wider|disjoint|vacuous", l) && println("      ", first(strip(l), 240))
        end
        return false
    end
end
prog(P) = (rp = fully_typed(Base.invokelatest(getglobal, P, :main), (Vector{String},));
           println("    program $(nameof(P)): fully typed ", isfullytyped(rp), ", refusals ", length(rp.refusals),
                   ", no method refused ", length(rp.nomethods), ", reported ", length(rp.nomethods_reported), ", elsewhere ", length(rp.nomethods_elsewhere));
           foreach(x -> println("      refusal ", first(replace(x, r"\s+" => " "), 260)), rp.refusals[1:min(end, 4)]);
           foreach(s -> println("      no method ", s.call, " at ", basename(string(s.file)), ":", s.line, " owner ", s.owner), rp.nomethods);
           foreach(s -> println("      site ", s.call, " at ", basename(string(s.file)), ":", s.line), rp.sites[1:min(end, 4)]);
           rp)

if run("V")
println("=== V: finding 6, a declared function at an unbounded variable")
try_def("OwnV", raw"""
module OwnV
using TraitWorld
@enforce_fully_typed @trait_module
export tag, keepv
@declare tag(x)::String
tag(x) = "a"
@declare keepv(x::T)::T where {T}
keepv(x::T) where {T} = x
end""")
for (n, body) in (
    ("V1", "function tagfirst(v::Vector{T})::String where {T}; return Main.OwnV.tag(v[1]); end"),
    ("V2", "@declare tag2(x)::String\ntag2(x) = \"a\"\nfunction tagfirst2(v::Vector{T})::String where {T}; return tag2(v[1]); end"),
    ("V3h", "function hashfirst(v::Vector{T})::UInt where {T}; return hash(v[1], UInt(0)); end"),
    ("V3r", "function reprfirst(v::Vector{T})::String where {T}; return repr(v[1]); end"),
    ("V4", "function renew4!(v::Vector{T})::Vector{T} where {T}; v[1] = Main.OwnV.keepv(v[1]); return v; end"),
    ("V5", "function counteq(v::Vector{T}, x::T)::Int where {T <: Base.Equatable}\n n = 0; for y in v; y == x && (n += 1); end; return n\nend"),
    ("V6", "function countis(v::Vector{T}, x::T)::Int where {T}\n n = 0; for y in v; isequal(y, x) && (n += 1); end; return n\nend"),
    ("V7", "function counteq7(v::Vector{T}, x::T)::Int where {T}\n n = 0; for y in v; y == x && (n += 1); end; return n\nend"),
    ("V8", "function showfirst(io::IO, v::Vector{T})::Nothing where {T}; show(io, v[1]); print(io, v[1]); println(io, v[1]); return nothing; end"),
    )
    try_def(n, "module M$n\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport *\n$body\nend")
end
end

if run("EQ")
println("=== EQ: Equatable's members and its box")
E = Base.Equatable
for T in (Bool, Int8, Int, UInt128, BigInt, Float16, Float64, BigFloat, Rational{Int}, Rational{BigInt}, Complex{Float64},
          Complex{Bool}, Complex{Rational{Int}}, Char, String, SubString{String}, Symbol, Nothing,
          Number, Real, Integer, AbstractString, AbstractChar, Missing, Vector{Int}, Irrational{:π}, Core.Dynamic{E})
    println("  ", rpad(string(T), 28), T <: E)
end
b1 = Core.Dynamic{E}(1); b2 = Core.Dynamic{E}(1.0); b3 = Core.Dynamic{E}("a")
println("  box == box: ", b1 == b2, " ", b1 == b3, "; 1 == box: ", 1 == b1, "; box == 1: ", b1 == 1, "; box == missing: ", b1 == missing)
cs = TraitWorld.check_signature(which(Main.MV5.counteq, (Vector{Int}, Int)))
println("  V5's check signature: ", cs.sig, " ", cs.unhandled)
end

if run("NUM")
println("=== NUM: finding 7, a `Num <: Real` whose == returns an expression")
try_def("Sym", raw"""
module Sym
using TraitWorld
@enforce_fully_typed @trait_module
export Num
struct Num <: Real; ex::Symbol; end
@implement Base.BoolLike Num
Base.:(==)(a::Num, b::Num)::Num = Num(:eq)
Base.:!(a::Num)::Num = Num(:not)
Base.:&(a::Num, b::Num)::Num = Num(:and)
Base.:|(a::Num, b::Num)::Num = Num(:or)
end""")
isdefined(Main, :Sym) && Base.invokelatest() do; println("  Num <: Equatable: ", Main.Sym.Num <: Base.Equatable, "; Num <: BoolLike: ", Main.Sym.Num <: Base.BoolLike); end
try_def("SymBad", raw"""
module SymBad
using TraitWorld
@enforce_fully_typed @trait_module
export Num
struct Num <: Real; ex::Symbol; end
Base.:(==)(a::Num, b::Num) = Num(:eq)
end""")
try_def("MoneyEq", raw"""
module MoneyEq
using TraitWorld
@enforce_fully_typed @trait_module
export Money
struct Money; c::Int; end
Base.:(==)(a::Money, b::Money) = a.c == b.c
@implement Base.Equatable Money
end""")
isdefined(Main, :MoneyEq) && Base.invokelatest() do; println("  Money <: Equatable: ", Main.MoneyEq.Money <: Base.Equatable); end
end

if run("PROG")
println("=== PROG: a generic package that compares, hashes and prints, used at Int, at String and at Any")
try_def("GenP", raw"""
module GenP
using TraitWorld
@enforce_fully_typed @trait_module
export countsame, digest, describe
function countsame(v::Vector{T}, x::T)::Int where {T <: Base.Equatable}
    n = 0
    for y in v
        y == x && (n += 1)
    end
    return n
end
function digest(v::Vector{T})::UInt where {T}
    h = UInt(0)
    for y in v
        h = hash(y, h)
    end
    return h
end
function describe(v::Vector{T})::String where {T}
    return string(length(v), " items, first ", repr(v[1]), isequal(v[1], v[end]) ? ", ends alike" : "")
end
end""")
include_string(Main, raw"""
module ProgI; using ..GenP; main(args::Vector{String}) = countsame([1, 2, 1], length(args)) + Int(digest([1, 2]) % 7) + length(describe([3, 4])); end
module ProgS; using ..GenP; main(args::Vector{String}) = countsame(args, "x") + Int(digest(args) % 7) + length(describe(args)); end
module ProgA; using ..GenP; main(args::Vector{String}) = Int(digest(Any[1, args]) % 7) + length(describe(Any[1, "x"])); end
""")
for P in (:ProgI, :ProgS, :ProgA)
    rp = Base.invokelatest(prog, Base.invokelatest(getglobal, Main, P))
    P === :ProgA && show(stdout, MIME"text/plain"(), rp); println()
end
end
