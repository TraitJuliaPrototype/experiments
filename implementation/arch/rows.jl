# E-936: the rows. `ok`: texts of the lines at which a sensible repair can be made (each found once in the row's text); `fix`: one repair, text => text, applied everywhere.
# Corpus rows (`file`) take their package, later edit and program from ../must-refuse/rows; `main`: the program's expression where the corpus has none or uses a module of its own.
const ROWS = Any[
(file = "a1_dispatch_int", ok = ["helper(x::Int) = \"an int\"", "return helper(x)"], fix = ["helper(x::Int) = \"an int\"" => "helper(x::Int) = x + 1"]),
(file = "a2_dispatch_abstract", ok = ["norm1(x::AbstractString) = length(x)", "push!(v, norm1(v[1]))"], fix = ["= length(x)" => "= x"]),
(file = "a3_dispatch_type", ok = ["g(::Type{Int}) = \"an int\"", "return g(T)"], fix = ["= \"an int\"" => "= 8"]),
(file = "a4_dispatch_callee", ok = ["conv(x::Float64) = \"a float\"", "step(acc::Int, x)"], fix = ["= \"a float\"" => "= 1"]),
(file = "b2_abstract_bound", ok = ["tom(x::Feet) =", "MR_OwnB2.keep(x::T)"], fix = ["tom(x::Feet) = Meters(x.v / 3.28)" => "tom(x::Feet) = Feet(abs(x.v))"],
 main = "MR_OwnB2.keep(MR_UnitsB2.Feet(1.0 * length(args))) isa MR_UnitsB2.Unit ? 0 : 1"),
(file = "d1_narrowed_field", ok = ["MR_OwnD1.keepd(x::T)"], fix = ["= x isa Wrap ? x.inner : x" => "= x"],
 main = "MR_OwnD1.keepd(MR_UnitsD1.Wrap(MR_UnitsD1.M(1.0 * length(args)))) isa MR_UnitsD1.U ? 0 : 1"),
(file = "e5a1_open_callee_own_bound", ok = ["(::Cb5a)(n::Int) = 1", "return f(x)", "function e5a1("], fix = ["(n::Int) = 1" => "(n::Float64) = 1"]),
(file = "e5a3_typeobj_argument", ok = ["    T(n)", "function e5a3(", "main(args"], fix = ["where {T}" => "where {T <: Base.Arithmetic}", "    T(n)" => "    zero(T)", "e5a3(String," => "e5a3(Int,"]),
(file = "e5e1_settled_any_field", ok = ["    r\n", "g5e(x) =", "e5e1(w::W5)", "main(args"], fix = ["struct W5\n    r\n" => "struct N5; num::Int; end\nstruct W5\n    r::N5\n", "W5(1.5 * length(args))" => "W5(N5_PE5E1.N5(length(args)))"]),
(file = "e6b1_obligation_setindex", ok = ["(v[1] = \"one\")"], fix = ["(v[1] = \"one\")" => "(v[1] = 1)"]),
(file = "e7a1_split_convert_field", ok = ["y = x > 0", "b = BoxA1(y)"], fix = ["? \"one\" : x" => "? 1 : x"]),
(file = "e7a2_split_dict_setindex", ok = ["y = x > 0", "d[\"a\"] = y"], fix = ["? \"one\" : x" => "? 1 : x"]),
(file = "e7a6_split_declared_field", ok = ["y::Union{Int, String}", "push!(v, h.y)"], fix = ["y::Union{Int, String}" => "y::Int", "HoldA6(string(length(args)))" => "HoldA6(length(args))"]),
(file = "e7a7_split_loop_phi", ok = ["(y = \"one\")", "push!(v, y)"], fix = ["(y = \"one\")" => "(y = 1)"]),
(file = "f7b_num_equatable", ok = ["@implement Base.Equatable Num", "Base.:(==)(a::Num"], fix = ["@implement Base.Equatable Num" => ""],
 main = "(MR_PF7B.Num(:a) == MR_PF7B.Num(:b)) isa MR_PF7B.Num ? 0 : 1"),
(file = "g1_generated", ok = ["@generated gsel(x)", "return gsel(x)"], fix = ["= x <: Int ? :(\"an int\") : :(x)" => "= :(x)"]),
(file = "h1_applicable", ok = ["helper(x::Int) = \"an int\"", "return applicable("], fix = ["= \"an int\"" => "= x + 1"]),
(file = "k11_keyword", ok = ["put(r; field = :n"], fix = ["value = \"one\"" => "value = 2"]),
(file = "k13_loop_widens", ok = ["t = (x, \"a\")", "push!(v, t[i])"], fix = ["t = (x, \"a\")" => "t = (x, 2)"]),
(file = "k37_declared_tuple", ok = ["isless((string(x),), (x,))"], fix = ["(string(x),)" => "(x + 1,)"]),
(file = "k43_count_nomethod", ok = ["o(t::Tuple{Int})::Int = t[1]", "k43(t::Tuple"], fix = ["o(t::Tuple{Int})::Int = t[1]" => "o(t::Tuple{Vararg{Int}})::Int = isempty(t) ? 0 : t[1]"], main = "N9_K43.k43((1, length(args)))"),
(file = "k47_count_empty", ok = ["k47(a::Int...)"], fix = ["push!(Int[], \"x\")[1]" => "0"], main = "N9_K47.k47()"),
(file = "k5_no_such_field", ok = ["r.nofield"], fix = ["r.nofield" => "r.s"]),
(file = "m03_refuse", ok = ["some(x) ="], fix = ["Base.inferencebarrier(x > 0 ? \"a\" : 1) + 1" => "x + 1"], main = "N10_M3.e(length(args))"),
(file = "m05_refuse", ok = ["some(x) =", "Base.:(==)(a::QK"], fix = ["Base.inferencebarrier(x > 0 ? \"a\" : 1) + 1" => "x + 1"], main = "N10_M5.e([N10_M5P.QK(1)], N10_M5P.QK(length(args)))"),
(file = "m07_refuse", ok = ["bad(x::Int) =", "(::Cl)(y::Int)"], fix = ["bad(x::Int) = push!(Int[], \"x\")[1]" => "bad(x::Int) = x + 2"], main = "N10_M7.e(length(args))"),
(file = "m08_refuse", ok = ["some(x) ="], fix = ["Base.inferencebarrier(x > 0 ? \"a\" : 1) + 1" => "x + 1"], main = "N10_M8.e(length(args))"),
(file = "m14_refuse", ok = ["struct Bx;", "mk() = Bx(", "e(b::Bx)::Int"], fix = ["f::Function;" => "f::Callable{Tuple{Int}, Int};", "b -> push!(Int[], \"x\")" => "b -> b + 1"], main = "N10_M14.e(N10_M14.mk())"),
(file = "m16_refuse", ok = ["bad(x::Int) =", "__init__()"], fix = ["bad(x::Int) = push!(Int[], \"x\")[1]" => "bad(x::Int) = x + 2"], main = "N10_M16.e(length(args))"),
(file = "m17_refuse", ok = ["bad(x::Int) =", "ccf_M17(x::Int)"], fix = ["bad(x::Int) = push!(Int[], \"x\")[1]" => "bad(x::Int) = x + 2"], main = "N10_M17.e(length(args))"),
(file = "m24_refuse", ok = ["o(s::String)::Int = 1", "e(x::Int; k::Union"], fix = ["o(s::String)" => "o(s::Union{Int,String})"], main = "N10_M24.e(1; k = length(args))"),
(file = "m30_refuse", ok = ["dk(x; q = 2)"], fix = ["dk(x; q = 2)" => "dk(x; k = 2)"], main = "N10_M30.e(length(args))"),
(file = "n10_box_ordered_two_members", ok = ["main(args"], fix = ["B(Ver(1))" => "B(1)"]),
(file = "n12_two_existentials", ok = ["function ex2(", "return x + y", "main(args"], fix = ["function ex2(x::IntegerLike, y::IntegerLike)::Additive" => "function ex2(x::T, y::T)::T where {T <: IntegerLike}", "Int8(length(args))" => "J(length(args))"]),
(file = "n3_two_variables", ok = ["function twovars(", "return a + b", "main(args"], fix = ["(a::T, b::S)::T where {T <: IntegerLike, S <: IntegerLike}" => "(a::T, b::T)::T where {T <: IntegerLike}", "Int8(1)" => "big(1)"]),
(file = "q01_open_callee", ok = ["function q1(", "return f(n) + 1", "main(args"], fix = ["(f::F, n::Int)::Int where {F}" => "(f::Callable{Tuple{Int}, Int}, n::Int)::Int", "q1(string," => "q1(abs,"]),
(file = "q10_settled_abstract_field", ok = ["r::Real", "gq10(x::Real)", "main(args"], fix = ["r::Real" => "r::Rational{Int}", "W10(1.5 * length(args))" => "W10(length(args) // 1)"]),
(file = "q27_direct_field", ok = ["gq27(y) =", "function q27(", "return gq27(x)", "main(args"], fix = ["(x::T, k::Int)::Int where {T}" => "(x::Rational{Int}, k::Int)::Int", "q27(1.5," => "q27(1 // 2,"]),
(file = "r1_reflection_fieldcount", ok = ["return fieldcount(T)", "only_int(a::Int)"], fix = ["return fieldcount(T) == 0 ? 0 : only_int(getfield(x, 1))" => "return x isa Tuple{Int} ? x[1] : 0"]),
(file = "rg1_own_at_any", ok = ["v = Any[string(x)]", "return g9(v[1])"], fix = ["v = Any[string(x)]" => "v = Int[x]"]),
(file = "rs1_s1_typeobj_egal", ok = ["return T === Int"], fix = ["? \"an int\" : 1" => "? 2 : 1"]),
(file = "rv7_finalizer_unread", ok = ["fin7(c::Cell7)"], fix = ["c.n = \"unset\"" => "c.n = 0"]),
(file = "t3_convert_outside", ok = ["function tofloat(", "return convert(", "main(args"], fix = ["where {T}" => "where {T <: ConvertsTo{Float64}}", "tofloat(args)" => "tofloat(1.0 * length(args))"]),
(file = "t5_hastlength_unknown", ok = ["Base.IteratorSize(", "@implement HasTLength"], fix = ["= Base.SizeUnknown()" => "= Base.HasLength()"], main = "length(MR_PT5.Lines(length(args)))"),
(file = "u2_iteratorsize_plain", ok = ["Base.IteratorSize("], fix = ["= Base.HasLength" => "= Base.SizeUnknown()"], main = "length(collect(MR_PU2P.WU2()))"),
(file = "u6_iterstate_wrong", ok = ["TraitWorld.iterstate("], fix = ["TraitWorld.iterstate(::Type{ItU6}) = Float64" => "TraitWorld.iterstate(::Type{ItU6}) = Int"],
 main = "(y = iterate(MR_PU6.ItU6()); y === nothing ? 0 : y[2])"),
(file = "u7_getproperty_later", ok = ["Base.getproperty(p::PtU7"], fix = ["s === :x ? \"x\" :" => "s === :x ? 1 :"]),
(file = "v2_vacuous_function", ok = ["MR_OwnV2.conv(::Type{T}, y::Yours)"], fix = ["MR_OwnV2.conv(::Type{T}, y::Yours) where {T} = convert(T, y)" => "MR_OwnV2.conv(::Type{Int}, y::Yours) = y.v"], main = "MR_OwnV2.conv(Int, MR_PkV2.Yours(length(args)))"),
(file = "x12_isa_tuple", ok = ["return x isa Tuple", "only_str(s::String)"], fix = ["? only_str(x) : 0" => "? length(x) : 0"]),
(file = "x14_something", ok = ["function unsome(", "return something(x)"], fix = ["return something(x)" => "return x"]),
(file = "x16_other_owner_only", ok = ["MR_PX16.helper(x::Int)"], fix = ["= \"an int\"" => "= x + 1"]),
(file = "x17_other_constructor", ok = ["(::Type{MR_PX17.Box17{Int}})"], fix = ["(::Type{MR_PX17.Box17{Int}})(x::Int) = \"an int\"" => "nothing"]),
(file = "x18_ambiguity", ok = ["helper(x, y::Int) = 1", "helper(x::Int, y) = 2", "return helper(x, 1)"], fix = ["helper(x::Int, y) = 2" => "helper(x::Int, y) = 2; helper(x::Int, y::Int) = 3"]),
(file = "y1_branch_boollike", ok = ["function countsame7(", "if y == x"], fix = ["if y == x" => "if isequal(y, x)"]),
(file = "y3_partial_base", ok = ["function smaller(", "return isless(", "main(args"], fix = ["where {T}" => "where {T <: Comparable}", "smaller(P(1), P(length(args))).a" => "smaller(1, length(args))"]),
(file = "y4_partial_own", ok = ["@declare tagp(x)::String", "tagp(x::Int) =", "function tagfirst(", "return Main.MR_PY4a", "main(args"], fix = ["(v::Vector{T})::String where {T}" => "(v::Vector{Int})::String", "[\"a\", args...]" => "[1, length(args)]"]),
(file = "z2_residual_carried", ok = ["Base.something(s::S2)", "return something(x)"], fix = ["Base.something(s::S2) = s.a" => "Base.something(s::S2) = s"]),
(file = "z3_uncovered_concrete", ok = ["smaller3(x::P3", "struct P3;"], fix = ["smaller3(x::P3, y::P3)::P3" => "Base.isless(a::P3, b::P3) = isless(a.a, b.a); smaller3(x::P3, y::P3)::P3"]),
(file = "z4_plain_breaks_declared", ok = ["Base.hash(t::T4"], fix = ["= \"not a hash\"" => "= hash(t.a, h)"], main = "Int(MR_PZ4.digest4(MR_PZ4P.T4(length(args))) % 2)"),
(file = "z5_sprint_callback", ok = ["show_s5(io::IO", "describe5(x::Int)"], fix = ["s::String) = print" => "s::Int) = print"], main = "length(MR_PZ5.describe5(length(args)))"),
# ------------------------------------------------------------------ open issue 273's patterns (C1 to C5) and further ways of the review of 2026-12-09 (C6 to C9)
(id = "C1", way = "pattern 1: a package's `show` for its type, never compiled by it, has an error; another package's generic code compiles it", pkg = raw"""
module C1Gen
using TraitWorld
@enforce_fully_typed @trait_module
export describe
function describe(x::T)::String where {T}
    return repr(x)
end
end
module C1Own
using TraitWorld
@enforce_fully_typed @trait_module
export Temp
struct Temp; celsius::Float64; end
Base.show(io::IO, t::Temp)::Nothing = (print(io, t.celcius, " C"); nothing)
end
""", ok = ["Base.show(io::IO, t::Temp)"], fix = ["t.celcius" => "t.celsius"], main = "length(C1Gen.describe(C1Own.Temp(1.0 * length(args))))"),
(id = "C2", way = "pattern 2: a function without a run-time call returns `Any`; its caller in another package has one", pkg = raw"""
module C2Settings
using TraitWorld
@enforce_fully_typed @trait_module
export setting
const SETTINGS = Dict{String, Any}("scale" => 2.0)
setting(name::String) = SETTINGS[name]
end
module C2Use
using TraitWorld, ..C2Settings
@enforce_fully_typed @trait_module
export scaled
scaled(x::Float64)::Float64 = x * setting("scale")
end
""", ok = ["const SETTINGS", "setting(name::String)", "scaled(x::Float64)"], fix = ["Dict{String, Any}" => "Dict{String, Float64}"], main = "round(Int, C2Use.scaled(1.0 * length(args)))"),
(id = "C3", way = "pattern 3: a chain of layers, precise at the author's three, past inference's limits at the program's twenty", pkg = raw"""
module C3Chain
using TraitWorld
@enforce_fully_typed @trait_module
export chain, Scale, Wrapped
struct Wrapped{T}; x::T; n::Int; end
struct Scale; k::Int; end
(s::Scale)(x) = Wrapped(x, s.k)
depth(w::Wrapped) = 1 + depth(w.x)
depth(x::Int) = 0
apply(::Tuple{}, x) = x
apply(ls::Tuple, x) = apply(Base.tail(ls), first(ls)(x))
chain(ls::Tuple, x::Int)::Int = depth(apply(ls, x))
end
""", ok = ["(s::Scale)(x)", "apply(ls::Tuple", "chain(ls::Tuple", "depth(w::Wrapped)", "main(args"], fix = ["(s::Scale)(x) = Wrapped(x, s.k)" => "(s::Scale)(x::Int) = x + s.k"],
 main = "(s = C3Chain.Scale(length(args)); C3Chain.chain((s, s, s, s, s, s, s, s, s, s, s, s, s, s, s, s, s, s, s, s), 1))"),
(id = "C4", way = "pattern 4: a column of `Any` cells given to generic column code", pkg = raw"""
module C4Cols
using TraitWorld
@enforce_fully_typed @trait_module
export Col4, cget, clen, total
@trait Col4{T} begin
    T = eltype(Self)
    clen(c::Col4)::Int
    cget(c::Col4{T}, i::Int)::T
end
@implement Col4{T} Vector{T} where {T} begin
    clen(c) = length(c)
    cget(c, i) = c[i]
end
function total(c::Col4{T})::T where {T <: Base.Additive}
    s = zero(cget(c, 1))
    for i in 1:clen(c)
        s = s + cget(c, i)
    end
    return s
end
end
""", ok = ["main(args"], fix = ["Any[1.0, 2.0]" => "Float64[1.0, 2.0]"], main = "C4Cols.total(Any[1.0, 2.0]) == 3.0 ? 0 : 1"),
(id = "C5", way = "pattern 5: two packages each add a method at their own trait; a type joins both", pkg = raw"""
module C5A
using TraitWorld
@enforce_fully_typed @trait_module
export XA, va, ga, usea
@trait XA begin
    va(x::XA)::Float64
end
@declare ga(x)::Float64
ga(x::XA) = va(x)
usea(x::XA)::Float64 = ga(x) + 1.0
end
module C5B
using TraitWorld
import ..C5A
@enforce_fully_typed @trait_module
export YB, wb
@trait YB begin
    wb(y::YB)::Float64
end
C5A.ga(y::YB) = wb(y) * 2
end
module C5User
using TraitWorld
import ..C5A, ..C5B
@enforce_fully_typed @trait_module
export M5
struct M5; v::Float64; end
@implement C5A.XA M5 begin
    va(m) = m.v
end
@implement C5B.YB M5 begin
    wb(m) = m.v
end
end
""", ok = ["ga(x::XA) = va(x)", "C5A.ga(y::YB)", "@implement C5A.XA M5", "@implement C5B.YB M5"], fix = ["export M5\nstruct M5; v::Float64; end" => "export M5\nstruct M5; v::Float64; end; C5A.ga(m::M5) = m.v"],
 main = "round(Int, C5A.usea(C5User.M5(1.0 * length(args))))"),
(id = "C6", way = "the member's owner specializes a function outside the contract, with another result", pkg = raw"""
module C6A
using TraitWorld
@enforce_fully_typed @trait_module
export X6, val6, describe6, use6
@trait X6 begin
    val6(x::X6)::Float64
end
describe6(x::X6) = val6(x)
use6(x::X6)::Float64 = describe6(x) + 1.0
end
module C6User
using TraitWorld
import ..C6A
@enforce_fully_typed @trait_module
export M6
struct M6; v::Float64; end
@implement C6A.X6 M6 begin
    val6(m) = m.v
end
C6A.describe6(m::M6) = "m6"
end
""", ok = ["C6A.describe6(m::M6)", "describe6(x::X6)"], fix = ["C6A.describe6(m::M6) = \"m6\"" => "C6A.describe6(m::M6) = 6.0"], main = "round(Int, C6A.use6(C6User.M6(1.0 * length(args))))"),
(id = "C7", way = "a family's implementation reads its parameter, open in the membership", pkg = raw"""
module C7Shapes
using TraitWorld
@enforce_fully_typed @trait_module
export Shp7, area7, Sq7, total7
@trait Shp7 begin
    area7(s::Shp7)::Float64
end
struct Sq7{T}; x::T; end
@implement Shp7 Sq7{T} where {T} begin
    area7(s) = convert(Float64, s.x)
end
total7(v::Vector{Shp7})::Float64 = area7(v[1])
end
""", ok = ["@implement Shp7 Sq7{T}", "area7(s) =", "main(args"], fix = ["Sq7{T} where {T}" => "Sq7{T} where {T <: ConvertsTo{Float64}}", "Sq7(args)" => "Sq7(1.0 * length(args))"], main = "round(Int, C7Shapes.total7(C7Shapes.Shp7[C7Shapes.Sq7(args)]))"),
(id = "C8", way = "a caught exception is typed `Any`; a field of it is read", pkg = raw"""
module C8Parse
using TraitWorld
@enforce_fully_typed @trait_module
export readint
function readint(s::String)::String
    try
        return string(parse(Int, s))
    catch e
        return e.msg
    end
end
end
""", ok = ["return e.msg"], fix = ["return e.msg" => "return e isa ArgumentError ? \"no number\" : \"failed\""], main = "length(C8Parse.readint(string(length(args))))"),
(id = "C9", way = "a task's result is typed `Any`", pkg = raw"""
module C9Task
using TraitWorld
@enforce_fully_typed @trait_module
export both
function both(x::Int)::Int
    t = Threads.@spawn x + 1
    return fetch(t) + 1
end
end
""", ok = ["return fetch(t) + 1"], fix = ["return fetch(t) + 1" => "return (fetch(t)::Int) + 1"], main = "C9Task.both(length(args))"),
# ------------------------------------------------------------------ composing failures of a kind Julia's ecosystem has had (O1 to O12)
(id = "O1", way = "OffsetArrays: a loop over 1:length(v) at a vector whose indices start at -1", pkg = raw"""
module O1Sum
using TraitWorld
@enforce_fully_typed @trait_module
export total
function total(v::AbstractVector{Float64})::Float64
    s = 0.0
    for i in 1:length(v)
        s += v[i]
    end
    return s
end
end
module O1Offset
export Off
struct Off <: AbstractVector{Float64}; v::Vector{Float64}; end
Base.size(o::Off) = size(o.v)
Base.axes(o::Off) = (Base.IdentityUnitRange(-1:length(o.v)-2),)
Base.getindex(o::Off, i::Int) = o.v[i+2]
end
""", ok = ["for i in 1:length(v)"], fix = ["1:length(v)" => "eachindex(v)"], main = "round(Int, O1Sum.total(O1Offset.Off([1.0, 2.0, 3.0])))"),
(id = "O2", way = "ForwardDiff: a buffer of Float64 in code generic over its number type", pkg = raw"""
module O2Dual
using TraitWorld
export Dual
struct Dual; v::Float64; d::Float64; end
Base.:+(a::Dual, b::Dual) = Dual(a.v + b.v, a.d + b.d)
Base.:-(a::Dual, b::Dual) = Dual(a.v - b.v, a.d - b.d)
Base.:*(a::Dual, b::Dual) = Dual(a.v * b.v, a.v * b.d + a.d * b.v)
Base.zero(::Dual) = Dual(0.0, 0.0)
Base.zero(::Type{Dual}) = Dual(0.0, 0.0)
Base.one(::Dual) = Dual(1.0, 0.0)
Base.oftype(::Dual, n::Int) = Dual(n, 0.0)
@implement Base.Arithmetic Dual
end
module O2Model
using TraitWorld
@enforce_fully_typed @trait_module
export squares!
function squares!(out::Vector{T}, x::Vector{T})::Int where {T <: Base.Arithmetic}
    tmp = zeros(Float64, length(x))
    for i in eachindex(x)
        tmp[i] = x[i] * x[i]
    end
    return length(tmp)
end
end
""", ok = ["tmp = zeros(Float64", "tmp[i] = x[i]"], fix = ["tmp = zeros(Float64, length(x))" => "tmp = out"], main = "(x = [O2Dual.Dual(1.0, 1.0)]; O2Model.squares!(x, x))"),
(id = "O3", way = "Unitful: a sum of squares started at zero(x), whose square has another unit", pkg = raw"""
module O3Units
using TraitWorld
export Len, Area
struct Len; v::Float64; end
struct Area; v::Float64; end
Base.:+(a::Len, b::Len) = Len(a.v + b.v)
Base.:-(a::Len, b::Len) = Len(a.v - b.v)
Base.:*(a::Len, b::Len) = Area(a.v * b.v)
Base.zero(::Len) = Len(0.0)
Base.zero(::Type{Len}) = Len(0.0)
@implement Base.Additive Len
end
module O3Stats
using TraitWorld
@enforce_fully_typed @trait_module
export sumsq
function sumsq(x::Vector{T})::T where {T <: Base.Additive}
    s = zero(x[1])
    for xi in x
        s = s + xi * xi
    end
    return s
end
end
""", ok = ["function sumsq(", "s = zero(x[1])", "s = s + xi * xi", "main(args"], fix = ["where {T <: Base.Additive}" => "where {T <: Base.Arithmetic}", "[O3Units.Len(1.0), O3Units.Len(2.0)]" => "[1.0, 2.0]"], main = "O3Stats.sumsq([O3Units.Len(1.0), O3Units.Len(2.0)]) isa Float64 ? 0 : 1"),
(id = "O4", way = "DataFrames: `if x > 0` over a column with missing values", pkg = raw"""
module O4Count
using TraitWorld
@enforce_fully_typed @trait_module
export npos
function npos(v::Vector{T})::Int where {T}
    n = 0
    for x in v
        if x > 0
            n += 1
        end
    end
    return n
end
end
""", ok = ["function npos(", "if x > 0", "main(args"], fix = ["where {T}" => "where {T <: FloatLike}", "if x > 0" => "if x > zero(x)", "Union{Missing, Float64}[1.0, missing]" => "[1.0, 2.0]"], main = "O4Count.npos(Union{Missing, Float64}[1.0, missing])"),
(id = "O5", way = "StaticArrays: `y = copy(v); y[1] = 0` at an immutable vector", pkg = raw"""
module O5Shift
using TraitWorld
@enforce_fully_typed @trait_module
export firstzero
function firstzero(v::V)::Float64 where {V <: AbstractVector{Float64}}
    y = copy(v)
    y[1] = 0.0
    return y[2]
end
end
module O5Static
export SV2
struct SV2 <: AbstractVector{Float64}; a::Float64; b::Float64; end
Base.size(::SV2) = (2,)
Base.getindex(v::SV2, i::Int) = i == 1 ? v.a : v.b
Base.copy(v::SV2) = v
end
""", ok = ["y = copy(v)", "y[1] = 0.0", "function firstzero("], fix = ["y = copy(v)" => "y = Float64[x for x in v]"], main = "round(Int, O5Shift.firstzero(O5Static.SV2(1.0, 2.0)))"),
(id = "O6", way = "ColorTypes: a sum started at the literal 0, at a type without `0 + x`", pkg = raw"""
module O6Color
using TraitWorld
export RGB
struct RGB; r::Float64; g::Float64; b::Float64; end
Base.:+(a::RGB, b::RGB) = RGB(a.r + b.r, a.g + b.g, a.b + b.b)
Base.:-(a::RGB, b::RGB) = RGB(a.r - b.r, a.g - b.g, a.b - b.b)
Base.zero(::RGB) = RGB(0.0, 0.0, 0.0)
Base.zero(::Type{RGB}) = RGB(0.0, 0.0, 0.0)
@implement Base.Additive RGB
end
module O6Mean
using TraitWorld
@enforce_fully_typed @trait_module
export total
function total(v::Vector{T})::T where {T <: Base.Additive}
    s = 0
    for x in v
        s = s + x
    end
    return s
end
end
""", ok = ["s = 0", "s = s + x"], fix = ["s = 0\n" => "s = zero(T)\n"], main = "O6Mean.total([O6Color.RGB(1.0, 0.0, 0.0)]).r == 1.0 ? 0 : 1"),
(id = "O7", way = "a dependency's new version takes an argument as a keyword", pkg = raw"""
module O7Dep
using TraitWorld
@enforce_fully_typed @trait_module
export resample
resample(x::Vector{Float64}; n::Int = 10)::Vector{Float64} = x[1:min(n, length(x))]
end
module O7Use
using TraitWorld, ..O7Dep
@enforce_fully_typed @trait_module
export short
short(x::Vector{Float64})::Int = length(resample(x, 3))
end
""", ok = ["short(x::Vector{Float64})"], fix = ["resample(x, 3)" => "resample(x; n = 3)"], main = "O7Use.short([1.0 * length(args)])"),
(id = "O8", way = "two packages' matrix types, each with its method of `mul` against any matrix, meet", pkg = raw"""
module O8Core
using TraitWorld
@enforce_fully_typed @trait_module
export Mat, entry, mul, gram
@trait Mat begin
    entry(m::Mat)::Float64
end
@declare mul(a, b)::Float64
mul(a::Mat, b::Mat) = entry(a) * entry(b)
gram(a::Mat, b::Mat)::Float64 = mul(a, b) + 1.0
end
module O8Diag
using TraitWorld
using ..O8Core
import ..O8Core
@enforce_fully_typed @trait_module
export DiagA
struct DiagA; d::Float64; end
@implement Mat DiagA begin
    entry(m) = m.d
end
O8Core.mul(a::DiagA, b::Mat) = a.d * entry(b)
end
module O8Sparse
using TraitWorld
using ..O8Core
import ..O8Core
@enforce_fully_typed @trait_module
export SparseB
struct SparseB; nz::Float64; end
@implement Mat SparseB begin
    entry(m) = m.nz
end
O8Core.mul(a::Mat, b::SparseB) = b.nz * entry(a)
end
""", ok = ["O8Core.mul(a::DiagA", "O8Core.mul(a::Mat, b::SparseB)", "mul(a::Mat, b::Mat) ="], fix = ["O8Core.mul(a::Mat, b::SparseB) = b.nz * entry(a)" => ""], main = "round(Int, O8Core.gram(O8Diag.DiagA(1.0), O8Sparse.SparseB(1.0 * length(args))))"),
(id = "O9", way = "an iterator whose `eltype` is not what it yields", pkg = raw"""
module O9Gen
using TraitWorld
@enforce_fully_typed @trait_module
export gather
function gather(xs::Iterable{T})::Vector{T} where {T}
    out = T[]
    for x in xs
        push!(out, x)
    end
    return out
end
end
module O9User
using TraitWorld
@enforce_fully_typed @trait_module
export Readings
struct Readings; n::Int; end
Base.iterate(r::Readings, k::Int = 1)::Union{Nothing, Tuple{Float64, Int}} = k > r.n ? nothing : (k * 0.5, k + 1)
Base.eltype(::Type{Readings}) = Int
@implement Iterable{Int} Readings
end
""", ok = ["Base.eltype(::Type{Readings})", "@implement Iterable{Int} Readings"], fix = ["(::Type{Readings}) = Int" => "(::Type{Readings}) = Float64", "@implement Iterable{Int} Readings" => "@implement Iterable{Float64} Readings"],
 main = "length(O9Gen.gather(O9User.Readings(length(args))))"),
(id = "O10", way = "DifferentialEquations: a callback that returns a vector where the solver wants a number", pkg = raw"""
module O10Solve
using TraitWorld
@enforce_fully_typed @trait_module
export solve
function solve(f::Callable{Tuple{Float64}, Float64}, u0::Float64, n::Int)::Float64
    u = u0
    for i in 1:n
        u = u + 0.1 * f(u)
    end
    return u
end
end
module O10User
using TraitWorld, ..O10Solve
@enforce_fully_typed @trait_module
export simulate
rhs(u::Float64) = [-u]
simulate(n::Int)::Float64 = solve(rhs, 1.0, n)
end
""", ok = ["rhs(u::Float64)", "simulate(n::Int)"], fix = ["= [-u]" => "= -u"], main = "round(Int, O10User.simulate(length(args)))"),
(id = "O11", way = "an error message's helper is broken; no test raises the error", pkg = raw"""
module O11Meas
using TraitWorld
@enforce_fully_typed @trait_module
export Meas, checked
struct Meas; v::Float64; end
label(m::Meas) = string(m.v, m.unit)
checked(m::Meas)::Meas = m.v < 0.0 ? throw(ArgumentError(label(m))) : m
end
""", ok = ["label(m::Meas)"], fix = ["m.unit" => "\" m\""], main = "O11Meas.checked(O11Meas.Meas(1.0 * length(args))).v > 1.0 ? 1 : 0"),
(id = "O12", way = "a table's text column summed", pkg = raw"""
module O12Table
using TraitWorld
@enforce_fully_typed @trait_module
export Col12, cell12, n12, sum12
@trait Col12{T} begin
    T = eltype(Self)
    n12(c::Col12)::Int
    cell12(c::Col12{T}, i::Int)::T
end
@implement Col12{T} Vector{T} where {T} begin
    n12(c) = length(c)
    cell12(c, i) = c[i]
end
function sum12(c::Col12{T})::Float64 where {T}
    s = 0.0
    for i in 1:n12(c)
        s += cell12(c, i)
    end
    return s
end
end
""", ok = ["function sum12(", "s += cell12(c, i)", "main(args"], fix = ["(c::Col12{T})::Float64 where {T}" => "(c::Col12{T})::Float64 where {T <: ConvertsTo{Float64}}", "s += cell12(c, i)" => "s += convert(Float64, cell12(c, i))", "sum12(args)" => "sum12([1.0 * length(args)])"], main = "round(Int, O12Table.sum12(args))"),
]
