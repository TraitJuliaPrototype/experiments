# E-942 (a): what the report prints, by shape. Each shape of the review's list (s475-critic/prog/report.jl), defined one
# method at a time in Main, then by a membership, then in a module; and the forms the report is known to be silent at.
#     julia shapes.jl
using TraitWorld, Logging
struct Take <: AbstractLogger; out::Vector{String}; end
Logging.min_enabled_level(::Take) = Logging.Warn; Logging.shouldlog(::Take, a...) = true; Logging.catch_exceptions(::Take) = false
Logging.handle_message(l::Take, level, msg, a...; k...) = (push!(l.out, string(msg)); nothing)
const T = Take(String[]); global_logger(T); const BAD = Ref(0); const ERRF = tempname()
# run an expression in Main; its messages and the runtime's own report on stderr
function said(ex)
    empty!(T.out)
    r = open(ERRF, "w") do io; redirect_stderr(io) do
        try Core.eval(Main, ex); nothing catch e; e isa LoadError && (e = e.error); sprint(showerror, e) end
    end; end
    rt = read(ERRF, String)
    named = filter(s -> occursin("traits §6.3", s), T.out)
    others = filter(s -> !occursin("traits §6.3", s), T.out)
    (; named, others = vcat(others, isempty(rt) ? String[] : [rt]), err = r)
end
function row(name, want::Symbol, ex)       # want: :report, :none, :refused
    s = said(ex)
    got = s.err !== nothing ? :refused : isempty(s.named) ? :none : :report
    ok = got === want; BAD[] += !ok
    println(rpad(name, 60), rpad(got, 9), ok ? "as expected" : "NOT AS EXPECTED")
    foreach(x -> println("      ", replace(x, "\n" => "\n      ")), s.named)
    foreach(x -> println("      (another report) ", replace(first(split(x, "\n")), "\n" => " ")), s.others)
    s.err === nothing || println("      ", replace(s.err, "\n" => "\n      "))
end
const S = TraitWorld.STRICT[]; hit = S ? :refused : :report
Core.eval(Main, quote
    @trait Shape; @trait Table; @trait Sup; @trait Sub <: Sup; @trait PP; @trait Ix; @trait Er begin @default_dynamic; erop(::Er)::Int end; erop(::Float64) = 1
    abstract type AV end; abstract type AW <: AV end; struct V1 <: AW end; struct V2 <: AV end; struct A1 end
    struct Circle end; struct Disk end; struct Sq end; struct Sq2 end; struct Sq3 end; struct Sq4 end; struct Sq5 end
    @implement Shape Float64; @implement Shape Circle; @implement Shape Disk; @implement PP V1; @implement Sub Circle; @implement Ix AbstractVector
    @implement Er Float64
end)
println("## at a definition, the union second")
row("f1  ::Number, ::Union{Int,Shape}", hit, :(f1(::Number) = 1; f1(::Union{Int,Shape}) = 2))
row("f1b ::Real", hit, :(f1b(::Real) = 1; f1b(::Union{Int,Shape}) = 2))
row("f1d ::Any", :none, :(f1d(x) = 1; f1d(::Union{Int,Shape}) = 2))
row("f1e the deciding method first", :none, :(f1e(::Number) = 1; f1e(::Int) = 3; f1e(::Union{Int,Shape}) = 2))
row("g2  a type's own supertype", hit, :(g2(::AV) = 1; g2(::Union{V2,PP}) = 2))
row("h3  ::Shape, ::Union{Circle,Shape}, Circle a member", hit, :(h3(::Shape) = 1; h3(::Union{Circle,Shape}) = 2))
row("k4  an unrelated trait", hit, :(k4(::Shape) = 1; k4(::Union{Disk,Table}) = 2))
row("n5  ::Any, ::Union{Nothing,Shape}", :none, :(n5(x) = 1; n5(::Union{Nothing,Shape}) = 2))
row("n5b ::Union{Nothing,Missing} (known: one too many)", hit, :(n5b(::Union{Nothing,Missing}) = 1; n5b(::Union{Nothing,Shape}) = 2))
row("n5c ::Shape, ::Union{Missing,Shape}", :none, :(n5c(::Shape) = 1; n5c(::Union{Missing,Shape}) = 2))
row("n5d ::Sup, ::Union{Missing,Sub}", :none, :(n5d(::Sup) = 1; n5d(::Union{Missing,Sub}) = 2))
row("a6  ::AbstractArray, ::Union{AbstractVector,Table}", hit, :(a6(::AbstractArray) = 1; a6(::Union{AbstractVector,Table}) = 2))
row("a6b ::AbstractVector, ::Union{AbstractArray,Table}", :none, :(a6b(::AbstractVector) = 1; a6b(::Union{AbstractArray,Table}) = 2))
row("a6c ::Ix, AbstractVector in Ix", hit, :(a6c(::Ix) = 1; a6c(::Union{AbstractVector,Table}) = 2))
row("v7  Vector{<:Union{Int,Table}}", hit, :(v7(::Vector{<:Number}) = 1; v7(::Vector{<:Union{Int,Table}}) = 2))
row("w7  x::T where T<:Union{Int,Table}", hit, :(w7(::Number) = 1; w7(x::T) where {T<:Union{Int,Table}} = 2))
row("p7  two arguments", hit, :(p7(::Number, y) = 1; p7(::Union{Int,Table}, ::Int) = 2))
row("t7  a tuple's element", hit, :(t7(::Tuple{Number}) = 1; t7(::Tuple{Union{Int,Table}}) = 2))
row("q8  a third method takes them", :none, :(q8(::Union{A1,V1}) = 1; q8(::AW) = 2; q8(::Core.All{AV,PP}) = 3))
row("x1  Vararg", hit, :(x1(::Number...) = 1; x1(::Union{Int,Table}...) = 2))
row("x2  Union{Int,T} where T<:Table", hit, :(x2(::Number) = 1; x2(::Union{Int,T}) where {T<:Table} = 2))
row("x3  an optional argument", hit, :(x3(::Number) = 1; x3(::Union{Int,Table}, b = 1) = 2))
row("x4  a keyword method, said once", hit, :(x4(::Number; a = 1) = 1; x4(::Union{Int,Table}; a = 1) = 2))
row("x5  a constructor", hit, :(struct X5; X5(::Number) = new(); end; X5(::Union{Int,Table}) = 2))
row("x6  a callable", hit, :(struct X6 end; (::X6)(::Number) = 1; (::X6)(::Union{Int,Table}) = 2))
row("x7  the twin does not come first either: an ambiguity", :none, :(x7(::Number, ::Int) = 1; x7(::Union{Int,Table}, y) = 2))
row("x8  the one argument is another trait", hit, :(x8(::Shape, ::Any) = 1; x8(::Union{Disk,Table}, ::Int) = 2))
println("## at a definition, the union first")
row("r1  ::Union{Int,Shape}, then ::Number", hit, :(r1(::Union{Int,Shape}) = 2; r1(::Number) = 1))
row("r2  ... and ::Int before ::Number", :none, :(r2(::Union{Int,Shape}) = 2; r2(::Int) = 3; r2(::Number) = 1))
println("## at a membership")
row("h9  ::Shape, ::Union{Sq,Shape}, Sq no member", :none, :(h9(::Shape) = 1; h9(::Union{Sq,Shape}) = 2))
row("h9  Sq joins Shape", hit, :(@implement Shape Sq))
S && row("    and the membership is not there", :none, :(@assert !(Sq <: Shape)))
row("h9  a second time: nothing new", S ? :refused : :none, :(@implement Shape Sq))
row("h9b beside: an unrelated type joins Shape", :none, :(@implement Shape Sq2))
row("s1  ::Sup, ::Union{Sq3,Table}", :none, :(s1(::Sup) = 1; s1(::Union{Sq3,Table}) = 2))
row("s1  Sq3 joins Sub, a trait that joins Sup: the ambiguity report", S ? :refused : :none, :(@implement Sub Sq3))
row("s2  ::PP, ::Union{Sq4,Shape}", :none, :(s2(::PP) = 1; s2(::Union{Sq4,Shape}) = 2))
row("s2  Sq4 joins Shape", :none, :(@implement Shape Sq4))
row("s2  Sq4 joins PP: the ambiguity report", S ? :refused : :none, :(@implement PP Sq4))
println("## at a method's deletion, or a trait that joins a trait")
row("j1  ::Table, ::Union{Circle,Shape}", :none, :(j1(::Table) = 1; j1(::Union{Circle,Shape}) = 2))
row("j1  Shape joins Table: the union is the narrower", :none, :(@implement Table Shape))
row("j2  ::Up, ::Union{Sq5,Up}; Sq5 in Low", :none, :(@trait Up; @trait Low; @implement Low Sq5; j2(::Up) = 1; j2(::Union{Sq5,Up}) = 2))
row("j2  Low joins Up", hit, :(@implement Up Low))
row("d1  decided by a closed method", :none, :(d1(::Int) = 0; d1(::Number) = 1; d1(::Union{Int,Shape}) = 2))
row("d1  that method deleted (known: silent)", :none, :(Base.delete_method(which(d1, (Int,)))))
println("## in a module: judged at its end")
row("m1  the case", hit, :(module M1; using ..Main: Shape; f(::Number) = 1; f(::Union{Int,Shape}) = 2; end))
row("m2  decided later in the module", :none, :(module M2; using ..Main: Shape; f(::Number) = 1; f(::Union{Int,Shape}) = 2; f(::Int) = 3; end))
row("m3  a module in it: once", hit, :(module M3; using ..Main: Shape; module In; using ..M3: Shape; f(::Number) = 1; f(::Union{Int,Shape}) = 2; end; end))
row("m4  a membership in it", hit, :(module M4; using TraitWorld; using ..Main: Shape; struct C end; f(::Shape) = 1; f(::Union{C,Shape}) = 2; @implement Shape C; end))
println("## the silent forms")
row("z1  an arm that is an intersection (known)", :none, :(z1(::AV) = 1; z1(::Union{A1,Core.All{AV,PP}}) = 2))
row("z2  the other method is the twin itself", :none, :(z2(::Union{Int,Float64}) = 1; z2(::Union{Int,Float64,Shape}) = 2))
row("z3  Vector{Union{Int,Shape}}, an invariant parameter", :none, :(z3(::Vector) = 1; z3(::Vector{Union{Int,Shape}}) = 2))
row("z4  Type{<:Union{Int,Shape}}", hit, :(z4(::Type{<:Number}) = 1; z4(::Type{<:Union{Int,Shape}}) = 2))
row("z5  an erasing trait's union", hit, :(z5(::Number) = 1; z5(::Union{Int,Er}) = 2))
println("the calls: z1(V1()) ", z1(V1()), ", z3(Union{Int,Shape}[1]) ", z3(Union{Int,Shape}[1]), S ? "" : string(", z4(Int) ", z4(Int), ", z5(1) ", z5(1), ", z5(1.5) ", z5(1.5), ", d1(1) ", d1(1)))
println("rows not as expected: ", BAD[])
