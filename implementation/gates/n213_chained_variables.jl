# Gate (finding 498; traits §2, §14; lowering §6): a signature whose variables are bounded by other variables.
# - A method that names no trait defines without an error and without a warning with TraitWorld loaded, in a plain module,
#   in a trait module and in a package that precompiles. On TraitWorld 4cdd2d5 `r(x::S) where {T,S<:T}` raises "unhandled
#   TypeVar".
# - A type written bare beside a variable (`x::S, v::Vector`) does not take the variable's value: `sin(v[1])` is not refused.
# - A trait at the end of a chain (`f(x::S) where {X<:Tr, S<:X}`) is that trait, in each check: the bounded check, the
#   pirate rule, the forwarder of an erasing trait, `Callable`, a declared function, the ambiguity check, the check of a
#   fully typed module and of a package. Each case is written with and without the chain, and both must do what the case says.
#     julia --project=<TraitWorld tree> n213_chained_variables.jl
# project: TraitWorld
using TraitWorld
const BAD = String[]
ok(name, good, got = "") = (println(good ? "PASS " : "FAIL ", name, good ? "" : "   got: $(first(replace(string(got), '\n' => ' '), 300))"); good || push!(BAD, name); good)
const K = Ref(0)
# a module's source, evaluated: (the module, the error's type or nothing, what it printed)
function mod(opt, src)
    nm = Symbol("M", K[] += 1); path, io = mktemp(); err = nothing
    redirect_stderr(io) do
        Base.CoreLogging.with_logger(Base.CoreLogging.SimpleLogger(io)) do
            try Core.eval(Main, Meta.parse("module $nm\nusing TraitWorld, Main.P\n$opt\n$src\nend")) catch e; err = e isa LoadError ? e.error : e; end
        end
    end
    close(io)
    return (Base.invokelatest(getglobal, Main, nm), err === nothing ? nothing : nameof(typeof(err)), read(path, String), err)
end
val(M, code) = try Core.eval(M, Meta.parse(code)) catch e; nameof(typeof(e)); end
module P
using TraitWorld
export Sh, Er, Add, A, B, Pt, area, size2, plus, pf, declared, two
@trait Sh begin; area(s::Self)::Float64; end
@trait Er begin; @default_dynamic; size2(s::Self)::Int; end
@trait Add begin; plus(a::Self, b::Self)::Self; end
struct A; end; struct B; end; struct Pt; end
area(::A) = 1.0; area(::B) = 2.0; size2(::A) = 1; size2(::B) = 2; plus(a::A, ::A) = a; plus(a::B, ::B) = a
for T in (A, B); @eval begin @implement Sh $T; @implement Er $T; @implement Add $T; end; end
function pf end
function two end
@declare declared(x::T)::Bool where {T<:Sh}
end
using .P

# --- 1. methods that name no trait
const PLAIN = ["r1(x::S) where {T,S<:T} = 1" => ("r1(1)", 1),
    "r2(x::S, y::T) where {T,S<:T} = 1" => ("r2(1, 2.0)", 1),
    "r3(x::S) where {T,S>:T} = 1" => ("r3(1)", 1),
    "r4(v::Vector{S}) where {T,S<:T} = S" => ("r4([1])", Int),
    "r5(v::Vector{T}, x::S) where {T,S<:T} = (T, S)" => ("r5(Any[1], 2)", (Any, Int)),
    "r6(xs::S...) where {T,S<:T} = length(xs)" => ("r6(1, 2)", 2),
    "r7(x::S; k = 1) where {T,S<:T} = k" => ("r7(1; k = 3)", 3),
    "r8(::Type{S}) where {T,S<:T} = S" => ("r8(Int)", Int),
    "r9(x::Union{S,Nothing}) where {T<:Real,S<:T} = 1" => ("r9(nothing)", 1),
    "r10(x::S) where {A,B<:A,C<:B,S<:C} = 1" => ("r10(1)", 1),
    "r11(x::S) where {T<:Real,U<:T,S<:Union{T,Vector{U}}} = 1" => ("r11(1)", 1),
    "r12(x::(Vector{S} where S<:T)) where {T<:Real} = T" => ("r12([1])", :any),
    "r13(x::S) where {Int<:S<:Real} = 1" => ("r13(1)", 1),
    "r14(x::S, y::Vector{R}) where {T<:Real,R<:T,S<:Vector{<:R}} = 1" => ("r14([1], [1])", 1),
    "function r15(x::S)::T where {T,S<:T}; return x; end" => ("r15(1)", 1),
    "struct W16{T,S<:T}; x::T; y::Vector{S}; end; r16(w::W16{T,S}) where {T,S<:T} = S" => ("r16(W16{Real,Int}(1, [2]))", Int),
    "r17(x::NTuple{N,S}) where {N,T,S<:T} = N" => ("r17((1, 2))", 2),
    "r18(xs::Vector{<:S}...) where {S<:Real} = length(xs)" => ("r18([1], [2.0])", 2)]
for (what, opt) in ("a plain module" => "", "a trait module" => "@trait_module", "a module that warns" => "@warn_not_fully_typed @trait_module"), (def, (call, want)) in PLAIN
    M, err, said, e = mod(opt, def)
    got = val(M, call)
    ok("defined in $what: $def", err === nothing && (what == "a module that warns" || isempty(said)) && (want === :any || got == want), (err === nothing ? "" : sprint(showerror, e), said, got))
end

# --- 2. a package with such methods precompiles
mktempdir() do dir
    mkpath(joinpath(dir, "pkgs", "ChainPkg", "src")); mkpath(joinpath(dir, "depot"))
    uuid = Base.PkgId(TraitWorld).uuid
    write(joinpath(dir, "pkgs", "ChainPkg", "Project.toml"), "name = \"ChainPkg\"\nuuid = \"0f1f6f2e-2f0e-4c55-9d1a-213213213213\"\n[deps]\nTraitWorld = \"$uuid\"\n")
    write(joinpath(dir, "pkgs", "ChainPkg", "src", "ChainPkg.jl"), """module ChainPkg
        using TraitWorld
        $(join(first.(PLAIN), "\n        "))
        @trait Er2 begin; @default_dynamic; sz(s::Self)::Int; end
        struct M2 end
        sz(::M2) = 7
        @implement Er2 M2
        g(x::S) where {X<:Er2,S<:X} = (sz(x), typeof(x))
        end""")
    sep = Sys.iswindows() ? ';' : ':'
    env = ("JULIA_LOAD_PATH" => join(["@", joinpath(dir, "pkgs"), "@stdlib"], sep), "JULIA_DEPOT_PATH" => join([joinpath(dir, "depot"); DEPOT_PATH], sep))
    code = "using ChainPkg; print(ChainPkg.r1(1), ChainPkg.r7(1; k = 3), ' ', ChainPkg.g(ChainPkg.M2()) == (7, ChainPkg.TraitWorld.Dynamic{ChainPkg.Er2}))"
    out = IOBuffer(); err = IOBuffer()
    p = run(pipeline(ignorestatus(addenv(`$(joinpath(Sys.BINDIR, Base.julia_exename())) --startup-file=no --project=$(dirname(Base.active_project())) -e $code`, env...)); stdout = out, stderr = err))
    cache = joinpath(dir, "depot", "compiled", "v$(VERSION.major).$(VERSION.minor)", "ChainPkg")
    e = String(take!(err))
    ok("a package precompiles, and runs from its image", success(p) && String(take!(out)) == "13 true" && isdir(cache) && any(endswith(".ji"), readdir(cache)) && !occursin("unhandled", e), e)
end

# --- 3. a trait at a chain's end is that trait
# (name, module options, plainly written, with chains, the error's type or nothing, what the output must hold, a call and its value)
const BM = "@trait_module"; const NP = "@trait_module bounded=false"; const EN = "@enforce_fully_typed @trait_module"
const TRAITS = [
    ("bounded: a call the contract has", BM, "f(x::S) where {S<:Sh} = area(x)", "f(x::S) where {X<:Sh,S<:X} = area(x)", nothing, "", "f(A())" => 1.0),
    ("bounded: a call outside the contract is refused", BM, "f(x::S) where {S<:Sh} = sin(x)", "f(x::S) where {X<:Sh,Y<:X,S<:Y} = sin(x)", :TraitUseError, "", nothing),
    ("bounded: a field outside the contract is refused", BM, "f(x::S, y::Int) where {S<:Sh} = x.field", "f(x::S, y::R) where {X<:Sh,S<:X,Z<:Int,R<:Z} = x.field", :TraitUseError, "", nothing),
    ("bounded: a vararg", BM, "f(xs::S...) where {S<:Sh} = sin(xs[1])", "f(xs::S...) where {X<:Sh,S<:X} = sin(xs[1])", :TraitUseError, "", nothing),
    ("bounded: a keyword method", BM, "f(x::S; k::Int = 1) where {S<:Sh} = sin(x)", "f(x::S; k::Int = 1) where {X<:Sh,S<:X} = sin(x)", :TraitUseError, "", nothing),
    ("bounded: `Union{S,Nothing}`", BM, "f(x::Union{S,Nothing}) where {S<:Sh} = x === nothing ? 0.0 : area(x)", "f(x::Union{S,Nothing}) where {X<:Sh,S<:X} = x === nothing ? 0.0 : area(x)", nothing, "", "f(B())" => 2.0),
    ("bounded: an untyped argument above another is untyped", BM, "f(x::S, y::Z) where {S<:Sh,Z} = (area(x), sin(y))", "f(x::S, y::Z) where {X<:Sh,S<:X,Z>:S} = (area(x), sin(y))", nothing, "", "f(A(), 0.0)" => (1.0, 0.0)),
    ("bounded: a family written bare beside it is not of the trait", BM, "f(x::S, v::Vector) where {S<:Sh} = (area(x), sin(v[1]))", "f(x::S, v::Vector) where {X<:Sh,S<:X} = (area(x), sin(v[1]))", nothing, "", "f(A(), [0.0])" => (1.0, 0.0)),
    ("bounded: two traits, one chain each", BM, "f(x::S, y::R) where {S<:Sh,R<:Add} = plus(x, y)", "f(x::S, y::R) where {X<:Sh,S<:X,Y<:Add,R<:Y} = plus(x, y)", :TraitUseError, "", nothing),
    ("no_pirates: a method of another module's function at its trait", NP, "P.pf(x::S) where {S<:Sh} = 1", "P.pf(x::S) where {X<:Sh,S<:X} = 1", :OwnershipError, "", nothing),
    ("no_pirates: a union reached through a variable", NP, "struct Own end\nP.pf(x::Union{Own,Int}) = 1", "struct Own end\nP.pf(x::S) where {X<:Union{Own,Int},S<:X} = 1", :OwnershipError, "", nothing),
    ("no_pirates: one's own type at a chain's end", NP, "struct Own end\nP.pf(x::S) where {S<:Own} = 1", "struct Own end\nP.pf(x::S) where {X<:Own,S<:X} = 1", nothing, "", nothing),
    ("an erasing trait: the argument is in its box", "", "f(x::S) where {S<:Er} = (size2(x), typeof(x))", "f(x::S) where {X<:Er,S<:X} = (size2(x), typeof(x))", nothing, "", "f(A())" => (1, Dynamic{Er})),
    ("an erasing trait: two arguments under one variable", "", "f(x::S, y::R) where {S<:Er,R<:Er} = (typeof(x), typeof(y))", "f(x::S, y::R) where {X<:Er,S<:X,R<:X} = (typeof(x), typeof(y))", nothing, "", "f(A(), B())" => (Dynamic{Er}, Dynamic{Er})),
    ("an erasing trait: beside an argument that is not boxed", "", "f(x::S, y::R, z::Vector{R}) where {S<:Er,R<:Er} = (typeof(x), typeof(y))", "f(x::S, y::R, z::Vector{R}) where {X<:Er,Z<:X,Y<:X,S<:Z,R<:Y} = (typeof(x), typeof(y))", nothing, "", "f(A(), B(), [B()])" => (Dynamic{Er}, B)),
    ("an erasing trait: an untyped argument above it", "", "f(x::S, y::Z) where {S<:Er,Z} = (typeof(x), typeof(y))", "f(x::S, y::Z) where {X<:Er,S<:X,Z>:S} = (typeof(x), typeof(y))", nothing, "", "f(A(), 1)" => (Dynamic{Er}, Int)),
    ("an erasing trait: a vector's members keep their type", "", "f(v::Vector{S}) where {S<:Er} = S", "f(v::Vector{S}) where {X<:Er,S<:X} = S", nothing, "", "f([A()])" => A),
    ("`Callable`: the function's result, checked", "", "f(g::C) where {C<:Callable{Tuple{Int},Int}} = g(1)", "f(g::C) where {D<:Callable{Tuple{Int},Int},C<:D} = g(1)", nothing, "", "f(abs)" => 1),
    ("`Callable`: a variable under its result", "", "f(g::Callable{Tuple{Int},R}, y::R) where {R} = R", "f(g::Callable{Tuple{Int},R}, y::S) where {R,S<:R} = R", nothing, "", nothing),
    ("a declared function: a result outside the declared one", BM, "P.declared(x::S) where {S<:Er} = \"no\"", "P.declared(x::S) where {X<:Er,S<:X} = \"no\"", :any, "", nothing),
    ("fully typed: `plus` of two members of one trait", EN, "export f\nfunction f(x::S, y::R)::Int where {S<:Add,R<:Add}; plus(x, y); return 1; end", "export f\nfunction f(x::S, y::R)::Int where {X<:Add,S<:X,R<:X}; plus(x, y); return 1; end", :PackageCheckError, "", nothing),
    ("fully typed: a call of the contract", EN, "export f\nfunction f(x::S)::Float64 where {S<:Sh}; return area(x); end", "export f\nfunction f(x::S)::Float64 where {X<:Sh,S<:X}; return area(x); end", nothing, "", "f(A())" => 1.0),
]
for (name, opt, plain, chain, want, holds, call) in TRAITS
    rs = map((plain, chain)) do def
        M, err, said, e = mod(opt, def)
        got = call === nothing ? nothing : val(M, first(call))
        (err, isempty(holds) ? err !== nothing || isempty(said) : occursin(holds, said), got, e === nothing ? said : sprint(showerror, e))
    end
    good = map(rs) do (err, held, got, _)
        (want === :any ? err !== nothing : err === want) && held && (call === nothing || got == last(call))
    end
    ok("$name, written plainly", good[1], rs[1]); ok("$name, with chains", good[2] && rs[1][1] === rs[2][1], rs[2])
end

# --- 4. a variable that another argument fixes: what lies under it is of one type, or one below it, not every type under its bound
let (M, err, _, _) = mod("", "f(v::Vector{T}, x::S) where {T<:Er,S<:T} = (T, typeof(x))")
    ok("an argument below a vector's element type is not boxed", err === nothing && val(M, "f([A()], A())") == (A, A) && val(M, "f([A()], B())") === :MethodError, val(M, "f([A()], A())"))
end
for (name, def, fails) in [("`w[1]` put into a vector of the type above it", "export f\nfunction f(v::Vector{X}, w::Vector{S})::Int where {X,S<:X}; v[1] = w[1]; return 1; end", false),
        ("`v[1]` put into a vector of the type below it", "export f\nfunction f(v::Vector{X}, w::Vector{S})::Int where {X,S<:X}; w[1] = v[1]; return 1; end", true)]
    _, err, said, e = mod(EN, def)
    ok("fully typed: $name is $(fails ? "refused" : "accepted")", (err !== nothing) == fails, e === nothing ? said : sprint(showerror, e))
end
# the check signature and the declarations read signatures of other shapes (on 4cdd2d5 the second and the third raise an internal error)
for (what, def) in [("a tuple of a number of elements", "function f(x::NTuple{N,T}, i::Int)::Int where {N,T}; return i; end"),
        ("a union with an arm the check cannot form", "function f(x::StridedMatrix{Float64}, y::StridedMatrix)::Int; return 1; end"),
        ("a constructor at a union", "struct W{A}; a::A; end\nconst EU = Union{W{Int},W{Float64}}\nfunction (::Type{EU})(x::String)::Int; return 1; end"),
        ("a method at `Type{Union{}}`", "function f(::Type{Union{}})::Int; return 1; end"),
        ("a struct's parameter bounded by a family written bare", "struct V{T,A<:AbstractVector{T}}; a::A; end\nfunction f(w::V{T,A}, a::A, i::Int)::Int where {T,A<:AbstractVector}; return i; end"),
        ("a bare vararg", "function f(x::Int, y::Vararg)::Int; return x; end")]
    _, err, said, e = mod("@warn_not_fully_typed @trait_module", "export f\nfunction f end\n" * def)
    ok("in a fully typed module, $what", err === nothing && !occursin(r"TypeError|MethodError|UndefRefError", said), e === nothing ? said : sprint(showerror, e))
end
# rule 17: two modules' methods of one function at two traits that have a member in common
for (how, a, b) in [("written plainly", "S<:Sh", "S<:Add"), ("with chains", "X<:Sh,S<:X", "X<:Add,Y<:X,S<:Y")]
    M1, e1, _, _ = mod("", "P.two(x::S, ::Val{:$(how[1])}) where {$a} = 1")
    M2, e2, _, _ = mod("", "P.two(x::S, ::Val{:$(how[1])}) where {$b} = 2")
    ms = filter(m -> m.module === M2, collect(methods(P.two)))
    found = try length(TraitWorld.method_ambiguities(only(ms))) catch e; e; end
    ok("the ambiguity of two traits, $how", e1 === e2 === nothing && found == 1, (e1, e2, found))
end
isempty(BAD) || (println("n213_chained_variables: FAILED: ", length(BAD), " cases"); exit(1))
println("n213_chained_variables: OK")
