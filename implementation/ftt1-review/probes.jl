# The review of FT-T1: probes that are no package-check verdict. Each line prints what it found.
#     julia --project=<TraitWorld ftt1> probes.jl
using TraitWorld, InteractiveUtils
const TB = TraitWorld.TraitBase
tryshow(label, f) = (r = try f() catch e; string("raises ", typeof(e), ": ", first(split(sprint(showerror, e), '\n'))) end; println(rpad(label, 64), " ", r))

println("## A. the state's type as a parameter of a box (choice 1)")
tryshow("Dynamic{Iterable{Float64, Any}}([1.0])", () -> typeof(Dynamic{Iterable{Float64, Any}}([1.0])))
tryshow("Dynamic{Iterable{Float64}}([1.0])", () -> typeof(Dynamic{Iterable{Float64}}([1.0])))
tryshow("Dynamic{Iterable{Char, Any}}(\"abc\")", () -> typeof(Dynamic{Iterable{Char, Any}}("abc")))
tryshow("Dynamic{Iterable{Char, Int}}(\"abc\")", () -> typeof(Dynamic{Iterable{Char, Int}}("abc")))
tryshow("Dynamic{Iterable{Char, Int}}(['a'])", () -> typeof(Dynamic{Iterable{Char, Int}}(['a'])))
tryshow("Dynamic{Iterable{String, Any}}(eachline(..))", () -> typeof(Dynamic{Iterable{String, Any}}(eachline(IOBuffer("a\nb")))))
tryshow("\"abc\" isa Iterable{Char, Any}", () -> "abc" isa Iterable{Char, Any})
tryshow("['a'] isa Iterable{Char, Int}", () -> ['a'] isa Iterable{Char, Int})
tryshow("Dynamic{Indexable{Float64, Any}}(1.0:2.0)", () -> typeof(Dynamic{Indexable{Float64, Any}}(1.0:2.0)))
tryshow("Dynamic{HasLength}([1])", () -> typeof(Dynamic{HasLength}([1])))
# a heterogeneous vector of boxes of "iterables of Char"
tryshow("Dynamic{Iterable{Char, Any}}[['a'], \"b\"]", () -> Dynamic{Iterable{Char, Any}}[['a'], "b"])
# the state at a box
b = Dynamic{Iterable{Float64, Any}}([1.0, 2.0])
tryshow("iterate(box) inferred", () -> Base.return_types(iterate, (typeof(b),)))
tryshow("sum over box", () -> (s = 0.0; for x in b; s += x; end; s))

println("## B. ConvertsTo's law at the sign of zero and at NaN (choice 5)")
tryshow("convert(Int, -0.0)", () -> convert(Int, -0.0))
tryshow("Float64 <: ConvertsTo{Int}", () -> Float64 <: ConvertsTo{Int})
tryshow("isequal(convert(Float64, convert(Int, -0.0)), -0.0)", () -> isequal(convert(Float64, convert(Int, -0.0)), -0.0))
tryshow("check_laws(ConvertsTo{Int}, [-0.0, 2.0])", () -> check_laws(ConvertsTo{Int}, Any[-0.0, 2.0]))
tryshow("check_laws(ConvertsTo{Float64}, [NaN32, NaN16, 1f0])", () -> check_laws(ConvertsTo{Float64}, Any[NaN32, NaN16, 1f0]))
tryshow("check_laws(ConvertsTo{UInt8}, [-0.0])", () -> check_laws(ConvertsTo{UInt8}, Any[-0.0]))
tryshow("Int <: ConvertsTo{Float64}", () -> Int <: ConvertsTo{Float64})
tryshow("convert(Bool, 1.0), Float64 <: ConvertsTo{Bool}", () -> (convert(Bool, 1.0), Float64 <: ConvertsTo{Bool}))

println("## C. open issue 282 (c): Equatable's kept forms and a call at a value known by a set")
@trait ShpC begin
    arC(s::ShpC)::Float64
end
struct CirC; r::Float64; end
@implement ShpC CirC begin
    arC(c) = c.r
end
for (name, f) in (("convert(Union{Nothing,ShpC}, x)", x -> convert(Union{Nothing, ShpC}, x)), ("isequal(x, x)", x -> isequal(x, x)),
                  ("hash(x)", x -> hash(x)), ("x == x", x -> x == x), ("convert(ShpC, x)", x -> convert(ShpC, x)))
    ci = code_typed(f, (ShpC,))[1].first
    dyn = [st for st in ci.code if Meta.isexpr(st, :call) && !(st.args[1] isa GlobalRef && st.args[1].mod === Core)]
    println(rpad("  " * name * " at ::ShpC", 64), " dynamic calls left: ", length(dyn), dyn == [] ? "" : string(" ", first(string(dyn[1]), 120)))
end
# the method lookup's ambiguity flag at those calls
for (name, tt) in (("isequal(ShpC, ShpC)", Tuple{typeof(isequal), ShpC, ShpC}), ("hash(ShpC)", Tuple{typeof(hash), ShpC}),
                   ("==(ShpC, ShpC)", Tuple{typeof(==), ShpC, ShpC}), ("convert(Type{Union{Nothing,ShpC}}, ShpC)", Tuple{typeof(convert), Type{Union{Nothing, ShpC}}, ShpC}))
    r = Base._methods_by_ftype(tt, -1, Base.get_world_counter())
    am = Ref{Int32}(0)
    ms = ccall(:jl_matching_methods, Any, (Any, Any, Cint, Cint, UInt, Ptr{UInt}, Ptr{UInt}, Ptr{Int32}), tt, nothing, -1, 0, Base.get_world_counter(), Ref(typemin(UInt)), Ref(typemax(UInt)), am)
    println(rpad("  lookup " * name, 64), " matches ", ms === nothing ? "none" : length(ms), ", ambiguous ", am[] != 0)
end

println("## D. the surface's name check: a module reached through a local (field access admitted)")
include_string(Main, raw"""
module PD
using TraitWorld
@trait_module surface = TraitBase
f1(v::Vector{Float64}) = (m = Base; m.similar(v))
f2(v::Vector{Float64}) = Base.similar(v)
end
""")
tryshow("surface_uses(PD)", () -> [string(u.name, " (line ", u.line, ")") for u in TraitWorld.surface_uses(PD)])

println("## E. Base's trait functions: a constructor's entries beside its instances' calls")
tryshow("declared_signatures(IteratorSize)", () -> TraitWorld.declared_signatures(Base.IteratorSize))
tryshow("IteratorSize(Vector{Int})", () -> Base.IteratorSize(Vector{Int}))
tryshow("return_type IteratorSize(::Type{T}) at a free T", () -> Base.return_types(Base.IteratorSize, (Type,)))
