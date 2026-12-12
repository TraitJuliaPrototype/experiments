# The review of FT-S2: probes of what the stage opens. One group per process.
#     julia --startup-file=no --project=<TraitWorld tree> probes.jl <group>
# Groups: B (a branch on `==` at an unbounded variable), L (declared signatures no method covers), Q (an operation's
# call outside its signature at a set whose members a check cannot list), R (a family's membership wider than its
# methods), K (no false refusal: declared calls at two variables, through closures, at the box), E (Equatable's
# families and a package's members), P (a plain module's `==` on two members).
using TraitWorld, Test
const G = ARGS[1]
inner(e) = (while e isa LoadError; e = e.error; end; e)
function try_def(name, code)
    try
        logs = Test.collect_test_logs() do
            include_string(Main, code)
        end[1]
        println("  $name: defines", isempty(logs) ? "" : string(" (", length(logs), " log messages)"))
        for l in logs
            println("      log: ", first(replace(string(l.message), r"\s+" => " "), 300))
        end
        return true
    catch e
        e = inner(e)
        s = sprint(showerror, e)
        lines = split(s, '\n')
        println("  $name: ", nameof(typeof(e)), ": ", first(replace(lines[1], r"\s+" => " "), 220))
        for l in lines[2:min(end, 16)]
            occursin(r"^\s*$", l) || println("      ", first(strip(l), 260))
        end
        return false
    end
end
function prog(P::Symbol)
    M = Base.invokelatest(getglobal, Main, P)
    main = Base.invokelatest(getglobal, M, :main)
    rp = try
        Base.invokelatest(fully_typed, main, (Vector{String},))
    catch e
        println("    program $P: fully_typed raised ", first(sprint(showerror, inner(e)), 200)); return
    end
    println("    program $P: fully typed ", isfullytyped(rp), ", refusals ", length(rp.refusals), ", no method refused ",
            length(rp.nomethods), ", elsewhere ", length(rp.nomethods_elsewhere), ", asserted ", hasproperty(rp, :asserted) ? length(rp.asserted) : "-")
    foreach(x -> println("      refusal ", first(replace(x, r"\s+" => " "), 260)), rp.refusals[1:min(end, 3)])
    foreach(s -> println("      no method ", s.call, " at ", basename(string(s.file)), ":", s.line, " owner ", s.owner), rp.nomethods[1:min(end, 3)])
    foreach(s -> println("      site ", s.call, " at ", basename(string(s.file)), ":", s.line, " ", first(join(s.cause, " | "), 240)), rp.sites[1:min(end, 3)])
    local r
    r = try
        v = Base.invokelatest(main, String[])
        string("returns ", repr(v))
    catch e
        e = inner(e)
        string("RAISES ", nameof(typeof(e)), ": ", first(replace(sprint(showerror, e), r"\s+" => " "), 200))
    end
    println("    run main(String[]): ", r)
end
pkg(name, body) = try_def(name, "module $name\nusing TraitWorld\n@enforce_fully_typed @trait_module\n$body\nend")

if G == "B"
    println("=== B: a branch on `==` at an unbounded variable (choice 2)")
    pkg("GenB", raw"""
export countsame7, pickeq, andeq
function countsame7(v::Vector{T}, x::T)::Int where {T}
    n = 0
    for y in v
        if y == x
            n += 1
        end
    end
    return n
end
function pickeq(x::T, y::T)::Int where {T}
    return ifelse(x == y, 1, 0)
end
function andeq(x::T, y::T)::Bool where {T}
    return x == y && true
end
""")
    pkg("GenBb", raw"""
export countsame8
function countsame8(v::Vector{T}, x::T)::Int where {T <: Base.Equatable}
    n = 0
    for y in v
        if y == x
            n += 1
        end
    end
    return n
end
""")
    try_def("ProgB1", "module ProgB1\nusing ..GenB\nmain(args::Vector{String}) = countsame7([missing, missing], missing)\nend"); prog(:ProgB1)
    try_def("ProgB2", "module ProgB2\nusing ..GenB\nmain(args::Vector{String}) = countsame7(Union{Int, Missing}[1, missing], 1)\nend"); prog(:ProgB2)
    try_def("ProgB3", raw"""
module ProgB3
using TraitWorld
using ..GenB
struct Num <: Real; ex::Symbol; end
@implement Base.BoolLike Num
Base.:(==)(a::Num, b::Num)::Num = Num(:eq)
Base.:!(a::Num)::Num = Num(:not)
Base.:&(a::Num, b::Num)::Num = Num(:and)
Base.:|(a::Num, b::Num)::Num = Num(:or)
main(args::Vector{String}) = countsame7([Num(:a), Num(:b)], Num(:a))
end"""); prog(:ProgB3)
    try_def("ProgB4", "module ProgB4\nusing ..GenB\nmain(args::Vector{String}) = pickeq(missing, missing)\nend"); prog(:ProgB4)
    try_def("ProgB5", "module ProgB5\nusing ..GenB\nmain(args::Vector{String}) = Int(andeq(missing, missing))\nend"); prog(:ProgB5)
    try_def("ProgB6", "module ProgB6\nusing ..GenB\nmain(args::Vector{String}) = countsame7([1, 2, 1], 1) + countsame7(args, \"x\")\nend"); prog(:ProgB6)
    try_def("ProgB7", "module ProgB7\nusing ..GenBb\nmain(args::Vector{String}) = countsame8([missing], missing)\nend"); prog(:ProgB7)
end

if G == "L"
    println("=== L: a declared signature with an untyped argument that no method covers")
    pkg("GenL", raw"""
export smaller, dims, shown
function smaller(x::T, y::T)::T where {T}
    return isless(y, x) ? y : x
end
function dims(v::Vector{T})::Int where {T}
    return ndims(v[1])
end
function shown(v::Vector{T})::String where {T}
    return sprint(v[1])
end
""")
    try_def("ProgL1", "module ProgL1\nusing ..GenL\nstruct P; a::Int; end\nmain(args::Vector{String}) = smaller(P(1), P(2)).a\nend"); prog(:ProgL1)
    try_def("ProgL2", "module ProgL2\nusing ..GenL\nstruct P; a::Int; end\nmain(args::Vector{String}) = dims([P(1)])\nend"); prog(:ProgL2)
    try_def("ProgL3", "module ProgL3\nusing ..GenL\nmain(args::Vector{String}) = length(shown([1]))\nend"); prog(:ProgL3)
    try_def("ProgL4", "module ProgL4\nusing ..GenL\nmain(args::Vector{String}) = smaller(3, 2) + dims([[1.0]]) + length(shown([x -> nothing]))\nend"); prog(:ProgL4)
    # a package's own declared signature that no method covers
    pkg("OwnT", raw"""
export tagp
@declare tagp(x)::String
tagp(x::Int) = "an int"
""")
    pkg("GenT", raw"""
export tagfirst
function tagfirst(v::Vector{T})::String where {T}
    return Main.OwnT.tagp(v[1])
end
""")
    try_def("ProgT1", "module ProgT1\nusing ..GenT\nmain(args::Vector{String}) = length(tagfirst([1]))\nend"); prog(:ProgT1)
    try_def("ProgT2", "module ProgT2\nusing ..GenT\nmain(args::Vector{String}) = length(tagfirst([\"a\"]))\nend"); prog(:ProgT2)
    # a declared result that names a variable, covered only where the argument has the variable's type
    pkg("OwnC", raw"""
export conv
@declare conv(::Type{T}, x)::T where {T}
conv(::Type{T}, x::T) where {T} = x
""")
    pkg("GenC", raw"""
export firstas
function firstas(::Type{T}, v::Vector{S})::T where {T, S}
    return Main.OwnC.conv(T, v[1])
end
""")
    try_def("ProgC1", "module ProgC1\nusing ..GenC\nmain(args::Vector{String}) = firstas(Int, [1])\nend"); prog(:ProgC1)
    try_def("ProgC2", "module ProgC2\nusing ..GenC\nmain(args::Vector{String}) = firstas(Int, [\"a\"])\nend"); prog(:ProgC2)
end

if G == "Q"
    println("=== Q: an operation's call outside its declared signature, at a set whose members a check cannot list")
    pkg("SetQ0", raw"""
export Q0, qn0, useq0
@trait Q0 begin
    qn0(q::Q0, n::Int)::Int
end
function useq0(q::Q0)::Int
    return qn0(unwrap(q), "a")
end
""")
    pkg("SetQ", raw"""
export Q, qn, useq, FB
@trait Q begin
    qn(q::Q, n::Int)::Int
end
struct FB{T}; x::T; end
qn(b::FB{T}, n::Int) where {T} = n
@implement Q FB{T} where {T}
function useq(q::Q)::Int
    return qn(unwrap(q), "a")
end
""")
    try_def("ProgQ", "module ProgQ\nusing ..SetQ\nmain(args::Vector{String}) = useq(FB(1))\nend"); prog(:ProgQ)
    # the same at Equatable (a family member, `Rational{S}`): `==` past its two-member signature is the general one
    pkg("SetQE", raw"""
export eqm
function eqm(x::T)::Bool where {T <: Base.Equatable}
    return x == missing
end
""")
end

if G == "R"
    println("=== R: a family's membership wider than its methods")
    pkg("SetR", raw"""
export R, rn, total, RB
@trait R begin
    rn(r::R)::Int
end
struct RB{T}; x::T; end
rn(b::RB{T}) where {T <: Real} = 1
@implement R RB{T} where {T}
function total(r::R)::Int
    return rn(r)
end
""")
    if isdefined(Main, :SetR)
        try_def("ProgR", "module ProgR\nusing ..SetR\nmain(args::Vector{String}) = total(RB(\"a\"))\nend"); prog(:ProgR)
        try_def("ProgR2", "module ProgR2\nusing ..SetR\nmain(args::Vector{String}) = total(RB(1.0))\nend"); prog(:ProgR2)
    end
end

if G == "K"
    println("=== K: no false refusal: declared calls at two variables, through closures, at the box")
    pkg("OwnK", raw"""
export keepk
@declare keepk(x::T)::T where {T}
keepk(x::T) where {T} = x
""")
    pkg("GenK", raw"""
export k1, k2, k3, k4, k5, k6, k7
function k1(v::Vector{T}, w::Vector{S})::UInt where {T, S}
    return hash(v[1], hash(w[1], UInt(0)))
end
function k2(v::Vector{T})::String where {T}
    f = x -> repr(x)
    return f(v[1])
end
function k3(v::Vector{T})::Vector{T} where {T}
    g = x -> Main.OwnK.keepk(x)
    v[1] = g(v[1])
    return v
end
function k4(x::T, y::T)::Bool where {T <: Base.Equatable}
    return x == y
end
function k5(x::T)::UInt where {T <: Base.Equatable}
    return hash(x, UInt(1))
end
function k6(x::T, y::S)::Bool where {T <: Base.Equatable, S}
    return isequal(x, y)
end
function k7(v::Vector{T}, x::T)::Vector{T} where {T}
    v[1] = Main.OwnK.keepk(x)
    return v
end
""")
    try_def("ProgK", raw"""
module ProgK
using ..GenK
function main(args::Vector{String})
    a = Int(k1([1], ["a"]) % 3) + length(k2([1.5])) + length(k3(["a"])) + Int(k4(1, 1)) + Int(k4("a", "b"))
    b = Int(k5(2) % 3) + Int(k6(1, "a")) + Int(k6(:a, :a)) + length(k7([1, 2], 3))
    return a + b
end
end"""); prog(:ProgK)
    # the box's hash and the object's: what the check reads at the box is not what the program runs
    println("    hash(Dynamic{Equatable}(2), UInt(1)) == hash(2, UInt(1)): ", hash(Dynamic{Base.Equatable}(2), UInt(1)) == hash(2, UInt(1)))
    println("    isequal(Dynamic{Equatable}(2), 2): ", isequal(Dynamic{Base.Equatable}(2), 2))
end

if G == "E"
    println("=== E: Equatable's families, a package's members")
    E = Base.Equatable
    for T in (Rational{BigInt}, Rational{UInt8}, Rational{Bool}, Complex{Bool}, Complex{Rational{BigInt}}, Complex{BigFloat},
              Complex{Float16}, SubString{String}, SubString{SubString{String}}, Irrational{:π}, VersionNumber, Base.UUID,
              Rational{Integer}, Complex{Real}, Union{Int, String}, Union{Int, Missing})
        println("  ", rpad(string(T), 36), T <: E)
    end
    for (a, b) in ((big(1)//3, big(1)//3), (Complex(true, false), 1), (SubString("ab", 1, 1), "a"), (big(1)//2, 0.5),
                   (1//2, Complex(0.5, 0.0)), ('a', 97), (:a, "a"), (nothing, 0))
        r = Dynamic{E}(a) == Dynamic{E}(b)
        println("  box(", repr(a), ") == box(", repr(b), "): ", repr(r), " (plain: ", repr(a == b), ")")
    end
    # a package's integer type joins; its `==` against another member breaks the declaration
    pkg("EqInt", raw"""
export MyInt
struct MyInt <: Integer; v::Int; end
Base.:(==)(a::MyInt, b::MyInt)::Bool = a.v == b.v
@implement Base.Equatable MyInt
""")
    if isdefined(Main, :EqInt)
        r = try Dynamic{E}(EqInt.MyInt(1)) == Dynamic{E}(1) catch e; nameof(typeof(inner(e))) end
        println("    box(MyInt(1)) == box(1): ", repr(r))
    end
    pkg("EqTri", raw"""
export Tri
struct Tri; v::Int; end
Base.:(==)(a::Tri, b::Tri)::Bool = a.v == b.v
Base.:(==)(a::Tri, b::Int) = missing
@implement Base.Equatable Tri
""")
    try_def("EqTriPlain", raw"""
module EqTriPlain
using TraitWorld
struct Tri; v::Int; end
Base.:(==)(a::Tri, b::Tri)::Bool = a.v == b.v
Base.:(==)(a::Tri, b::Int) = missing
@implement Base.Equatable Tri
end""")
    if isdefined(Main, :EqTriPlain)
        r = try Dynamic{E}(EqTriPlain.Tri(1)) == Dynamic{E}(1) catch e; string("raises ", nameof(typeof(inner(e)))) end
        println("    box(Tri(1)) == box(1): ", repr(r), "; plain Tri(1) == 1: ", repr(EqTriPlain.Tri(1) == 1))
    end
    # another package's type, not a pirate: (Tri2, Other) both its members, `==` a Missing
    pkg("EqTri2", raw"""
export Tri2
struct Tri2; v::Int; end
@implement Base.Equatable Tri2
""")
    pkg("EqOther", raw"""
export Other
struct Other; v::Int; end
@implement Base.Equatable Other
Base.:(==)(a::Main.EqTri2.Tri2, b::Other) = missing
""")
end

if G == "P"
    println("=== P: a plain module's `==` on two of Base's members (a pirate)")
    try_def("PirEq", "module PirEq\nBase.:(==)(a::Int, b::String) = missing\nend")
    E = Base.Equatable
    cmpb(a, b) = Dynamic{E}(a) == Dynamic{E}(b)
    r = try cmpb(1, "a") catch e; string("raises ", nameof(typeof(inner(e))), ": ", first(sprint(showerror, inner(e)), 160)) end
    println("    box(1) == box(\"a\"): ", repr(r), "; plain 1 == \"a\": ", repr(1 == "a"))
    println("    inferred: ", Base.return_types(cmpb, (Int, String)))
    pkg("GenP", raw"""
export countsame9
function countsame9(v::Vector{T}, x::T)::Int where {T <: Base.Equatable}
    n = 0
    for y in v
        y == x && (n += 1)
    end
    return n
end
""")
    try_def("ProgP", "module ProgP\nusing ..GenP\nmain(args::Vector{String}) = countsame9(Union{Int, String}[1, \"a\"], \"a\")\nend"); prog(:ProgP)
end

if G == "B2"
    println("=== B2: each entry of B alone")
    pkg("GenB1", raw"""
export countsame7
function countsame7(v::Vector{T}, x::T)::Int where {T}
    n = 0
    for y in v
        if y == x
            n += 1
        end
    end
    return n
end
""")
    pkg("GenB2", "export andeq\nfunction andeq(x::T, y::T)::Bool where {T}\n    return x == y && true\nend")
    pkg("GenB3", "export pickeq\nfunction pickeq(x::T, y::T)::Int where {T}\n    return ifelse(x == y, 1, 0)\nend")
    pkg("GenB4", "export noteq\nfunction noteq(x::T, y::T)::Base.BoolLike where {T}\n    return !(x == y)\nend")
    try_def("ProgB1", "module ProgB1\nusing ..GenB1\nmain(args::Vector{String}) = countsame7([missing, missing], missing)\nend"); prog(:ProgB1)
    try_def("ProgB2", "module ProgB2\nusing ..GenB1\nmain(args::Vector{String}) = countsame7(Union{Int, Missing}[1, missing], 1)\nend"); prog(:ProgB2)
    try_def("ProgB5", "module ProgB5\nusing ..GenB2\nmain(args::Vector{String}) = Int(andeq(missing, missing))\nend"); prog(:ProgB5)
    try_def("ProgB8", "module ProgB8\nusing ..GenB4\nmain(args::Vector{String}) = noteq(missing, 1) === missing ? 1 : 0\nend"); prog(:ProgB8)
end

if G == "E2"
    println("=== E2: a box's ==, isequal and hash against its object's")
    E = Base.Equatable
    for (a, b) in ((2, 2), (NaN, NaN), (-0.0, 0.0), (1, 1.0), ("a", SubString("ab", 1, 1)))
        A = Dynamic{E}(a); B = Dynamic{E}(b)
        println("  ", repr(a), " ", repr(b), ": == ", a == b, " / box ", A == B, "; isequal ", isequal(a, b), " / box ", isequal(A, B),
                " / box-object ", isequal(A, b), "; hash equal ", hash(a) == hash(b), " / box-object ", hash(A) == hash(a))
    end
    d = Dict{Any, Int}(Dynamic{E}(2) => 1)
    println("  Dict{Any,Int}(box(2) => 1)[2]: ", get(d, 2, "missing key"), "; haskey(d, box(2)): ", haskey(d, Dynamic{E}(2)))
end

if G == "P2"
    println("=== P2: rule 10 on a plain module's `==` at two members of Equatable")
    try_def("PirEq", "module PirEq\nBase.:(==)(a::Int, b::String) = missing\nend")
    rep = check_declared(PirEq)
    println("    check_declared(PirEq): ", length(rep.faults), " faults; ", join((string(f.kind) for f in rep.faults), ", "))
    try_def("OwnEq", raw"""
module OwnEq
using TraitWorld
struct Tri; v::Int; end
@implement Base.Equatable Tri
Base.:(==)(a::Tri, b::Int) = missing
end""")
    rep = check_declared(OwnEq)
    println("    check_declared(OwnEq): ", length(rep.faults), " faults; ", join((string(f.kind) for f in rep.faults), ", "))
    for f in rep.faults
        println("      ", first(replace(sprint(show, f), r"\s+" => " "), 300))
    end
end

if G == "E3"
    println("=== E3: the kept forms of Base's other sets: ==, isequal, hash against the object")
    for X in (Base.IntegerLike, Base.Equatable)
        for (a, b) in ((2, 2), (1, 1.0), (Int8(3), 3))
            (a isa X && b isa X) || (println("  ", X, ": ", typeof(a), " or ", typeof(b), " no member"); continue)
            A = try Dynamic{X}(a) catch e; println("  ", X, ": Dynamic raises ", nameof(typeof(e))); continue end
            B = Dynamic{X}(b)
            println("  ", rpad(string(X), 18), repr(a), " ", repr(b), ": == ", a == b, " / box ", (A == B), " / box-object ", (A == b),
                    "; isequal ", isequal(a, b), " / box ", isequal(A, B), "; hash(box) == hash(object) ", hash(A) == hash(a))
        end
    end
end
