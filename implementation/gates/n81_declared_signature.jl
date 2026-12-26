# project: TraitWorld
# Gate (W-192 FT-3; compiler §6.8, §7.1, §10.1; traits §6.5, §6.8; facts §3): declared signatures. A function's
# owner declares `f(a::T, …)::R where {…}`, several per function, on the function's TypeName; where two overlap, the
# narrower one's result lies within the wider one's. In fully typed code a call whose types do not settle it (a value
# known by its trait) is typed by the declarations it falls under: in a session the dynamic call and a check whose
# `TypeError` names the method and the declaration; a declared `Nothing` is not used. A trimmed build reads no
# declaration: it branches over the members and asserts nothing. A method another module adds is checked where it is
# defined: within, outside, disjoint, wider, by the definer's mode. Plain code reads no declaration. An image keeps the
# entries. On `next` 9b73c8eb01 (no `declared` slot, no `@declare`) the gate fails at its first line.
#     julia --project=<TraitWorld tree> n81_declared_signature.jl
using TraitWorld, Test
const CC = Base.Compiler

function thrown(ex, mod = Main)
    try
        Core.eval(mod, ex)
        return nothing
    catch e
        while e isa LoadError; e = e.error; end
        return e
    end
end
latest(f, args...) = Base.invokelatest(f, args...)
rts(f, T) = latest(Base.return_types, f, T)
code(f, T) = first(only(latest(code_typed, f, T)))
calls_of(ci, name) = count(st -> Meta.isexpr(st, :call) && st.args[1] == GlobalRef(Core, name), ci.code)

@test isdefined(Core, :_declared_result) && fieldindex(Core.TypeName, :declared) > 0

# (1) the declarations: the owner, the nesting, a result fixed once declared
module Q
using TraitWorld
@trait Shape begin
    area(s::Shape)::Float64
end
@trait Eqt
@declare describe(s::Shape)::String
@declare eq(a::A, b::B)::Bool where {A <: Eqt, B <: Eqt}
@declare eq(a, b)::Union{Bool, Missing}
@declare note(s::Shape)::Nothing
@declare scale(s::Shape; by::Float64)::Float64
@declare first_of(v::Vector{T})::T where {T <: Shape}
describe(s::Shape) = "a shape"
eq(a, b) = missing
note(s::Shape) = nothing
scale(s::Shape; by::Float64 = 1.0) = by * area(s)
first_of(v::Vector{T}) where {T <: Shape} = v[1]
end
const ds = declared_signatures(Q.eq)
@test length(ds) == 2
@test Set(d.rt for d in ds) == Set([Bool, Union{Bool, Missing}])
@test length(declared_signatures(Q.describe)) == 1 && declared_signatures(Q.describe)[1].mod === Q
@test declared_signatures(Q.scale)[1].kw == NamedTuple{(:by,), Tuple{Float64}}
# not nested: the narrower declaration's result outside the wider one's
e = thrown(:(@declare eq(a::Q.Eqt, b::Int)::Int), Q)
@test e isa DeclarationError && occursin("do not nest", e.msg)
e = thrown(:(@declare eq(a::Int, b::Int)::Union{Bool, Missing, Nothing}), Q)
@test e isa DeclarationError
# a result fixed once declared; the same declaration again is accepted
e = thrown(:(@declare describe(s::Shape)::Symbol), Q)
@test e isa DeclarationError && occursin("fixed once declared", e.msg)
@test thrown(:(@declare describe(s::Shape)::String), Q) === nothing
@test length(declared_signatures(Q.describe)) == 1
# only the owner declares
module Other
using TraitWorld
import ..Q
end
e = thrown(:(@declare Q.describe(s::Q.Shape)::String), Other)
@test e isa ErrorException && occursin("owner", e.msg)
e = thrown(:(@declare length(x::Main.Q.Shape)::Int), Other)
@test e isa DeclarationError && occursin("owner", e.msg)
# a result variable that no argument fixes
e = thrown(:(@declare g9(s::Shape)::T where {T}), Q)
@test e isa DeclarationError

# (2) rule 10: a method another module adds, by the definer's mode
module E
using TraitWorld
@enforce_fully_typed @trait_module
import ..Q
struct Sq; a::Float64; end
Q.area(s::Sq) = s.a^2
@implement Q.Shape Sq
Q.describe(s::Sq) = "a square"                 # within, result within
struct Foo end
struct Sq1; a::Float64; end
Q.area(s::Sq1) = s.a
@implement Q.Shape Sq1
struct Sq2; a::Float64; end
Q.area(s::Sq2) = s.a
@implement Q.Shape Sq2
end
@test latest(Q.describe, E.Sq(1.0)) == "a square"
e = thrown(:(Q.describe(x::Foo) = "foo"), E)                       # outside every declared signature
@test e isa DeclarationError && occursin("no declared signature", e.msg)
e = thrown(:(Q.describe(s::Sq1) = 1), E)                           # disjoint
@test e isa DeclarationError && occursin("outside String", e.msg)
e = thrown(:(Q.describe(s::Sq2) = s.a > 0 ? "x" : :y), E)          # wider: Union{String, Symbol}
@test e isa DeclarationError && occursin("wider", e.msg)
defined(f, T) = any(m -> m.sig == T, methods(f))
@test !defined(Q.describe, Tuple{typeof(Q.describe), E.Sq1}) && !defined(Q.describe, Tuple{typeof(Q.describe), E.Sq2}) &&
      !defined(Q.describe, Tuple{typeof(Q.describe), E.Foo})
# several declared signatures: a method at `Eqt` arguments is checked against `Bool`, one elsewhere against the wider
module E2
using TraitWorld
@enforce_fully_typed @trait_module
import ..Q
struct V; x::Int; end
@implement Q.Eqt V
struct W; x::Int; end
end
e = thrown(:(Q.eq(a::V, b::V) = missing), E2)
@test e isa DeclarationError && occursin("Bool", e.msg)
@test thrown(:(Q.eq(a::V, b::V) = a.x == b.x), E2) === nothing
@test thrown(:(Q.eq(a::W, b::W) = missing), E2) === nothing       # under the wider signature only
# warn mode: reported, defined
module E3
using TraitWorld
@warn_not_fully_typed @trait_module
import ..Q
struct Sq3; a::Float64; end
Q.area(s::Sq3) = s.a
@implement Q.Shape Sq3
end
@test_logs (:warn, r"outside String") match_mode = :any Core.eval(E3, :(Q.describe(s::Sq3) = 3))
@test latest(Q.describe, E3.Sq3(1.0)) == 3
# a plain module: accepted; a disjoint result is reported where its author sees it (here, at the prompt)
module P
using TraitWorld
import ..Q
struct Sp; a::Float64; end
Q.area(s::Sp) = s.a
@implement Q.Shape Sp
Q.describe(s::Sp) = 42
Q.note(s::Sp) = 3
end
@test latest(Q.describe, P.Sp(1.0)) == 42
r = check_declared(P)
@test any(v -> v.kind === :disjoint && v.method.module === P, r.faults)
@test any(v -> v.kind === :disjoint && v.declared === Nothing, r.faults)
@test check_declared(E).within >= 1 && isempty(check_declared(E).faults)

# (3) the caller: fully typed code reads the declarations where the types do not settle the call
module C
using TraitWorld
import ..Q
@enforce_fully_typed use(v::Vector{Q.Shape}) = Q.describe(v[1])
@enforce_fully_typed both(v::Vector{Q.Eqt}) = Q.eq(v[1], v[2])
@enforce_fully_typed mixed(v::Vector{Q.Shape}) = Q.eq(v[1], v[1])
@enforce_fully_typed noted(v::Vector{Q.Shape}) = Q.note(v[1])
@enforce_fully_typed scaled(v::Vector{Q.Shape}) = Q.scale(v[1]; by = 2.0)
@enforce_fully_typed atmember(s::Q.Shape) = Q.describe(s)       # compiled per member: the types settle the call
plain(v::Vector{Q.Shape}) = Q.describe(v[1])                     # plain code reads no declaration
end
@test rts(C.use, (Vector{Q.Shape},)) == [String]
@test rts(C.both, (Vector{Q.Eqt},)) == [Bool]
@test rts(C.mixed, (Vector{Q.Shape},)) == [Union{Bool, Missing}]
@test rts(C.noted, (Vector{Q.Shape},)) == [Nothing]
@test rts(C.scaled, (Vector{Q.Shape},)) == [Float64]
@test rts(C.plain, (Vector{Q.Shape},)) == [Any]
@test calls_of(code(C.use, (Vector{Q.Shape},)), :_declared_result) == 1
@test calls_of(code(C.plain, (Vector{Q.Shape},)), :_declared_result) == 0
@test rts(C.atmember, (P.Sp,)) == [Int]
# a member within the declaration: its value; one that breaks it: the TypeError, with the hint
@test latest(C.use, Q.Shape[E.Sq(2.0)]) == "a square"
@test latest(C.plain, Q.Shape[P.Sp(1.0)]) == 42
e = try latest(C.use, Q.Shape[P.Sp(1.0)]); nothing catch err; err end
@test e isa TypeError && e.func === :declared && e.expected === String && e.got === 42
msg = sprint(showerror, e)
@test occursin("describe(::Main.P.Sp)", msg) && occursin("describe(::Main.Q.Shape)::String", msg) && occursin("breaks the declaration", msg)
@test latest(C.both, Q.Eqt[E2.V(1), E2.V(1)]) === true
@test latest(C.noted, Q.Shape[P.Sp(1.0)]) === nothing         # a declared `Nothing` is not used
@test latest(C.scaled, Q.Shape[E.Sq(1.0)]) == 2.0
# the mode raises nowhere: a declared function's call is no fault of the mode
@test latest(C.use, Q.Shape[E.Sq(1.0)]) isa String
# operations(x) lists the declared functions that take the value
ops = TraitWorld.operations(E.Sq(1.0))
@test any(l -> occursin("describe(::Main.Q.Shape)::String", l.text), ops.declared)

# (4) the closed check (a build's rules in the session) reads no declaration: it branches over the members
rep = fully_typed(C.use, (Vector{Q.Shape},))
@test isempty(rep.refusals)

# (5) the implicit form: a public method written with its result, in a module in a mode
module D
using TraitWorld
@warn_not_fully_typed @trait_module
export summed
summed(v::Vector{Float64})::Float64 = sum(v)
summed(v::Vector{Int})::Int = sum(v)
helper(x::Int)::Int = x                                          # not public: no declaration
end
@test length(declared_signatures(D.summed)) == 2
@test isempty(declared_signatures(D.helper))

# (6) a trimmed program: the build branches over the members and asserts nothing (a member that breaks the declaration
# prints its value there, where the session raises)
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const DRIVER = joinpath(Sys.BINDIR, "..", "..", "test", "trimming", "juliac-buildscript.jl")
const LIBDIR = normpath(joinpath(Sys.BINDIR, "..", "lib"))
dir = mktempdir()
prog = joinpath(dir, "prog.jl")
write(prog, """
using TraitWorld
module TQ
using TraitWorld
@trait Shape begin
    area(s::Shape)::Float64
end
@declare describe(s::Shape)::String
struct A; x::Float64; end
area(a::A) = a.x
describe(a::A) = "an A"
@implement Shape A
struct B; x::Float64; end
area(b::B) = b.x
describe(b::B) = "a B"
@implement Shape B
@enforce_fully_typed use(v::Vector{Shape}) = describe(v[1])
end
function @main(args::Vector{String})::Cint
    v = TQ.Shape[TQ.A(1.0), TQ.B(2.0)]
    println(Core.stdout, TQ.use(v), " ", TQ.use(reverse(v)))
    return 0
end
""")
exe = joinpath(dir, "prog")
buildlog = IOBuffer()
p = run(pipeline(ignorestatus(`$J -J $(joinpath(LIBDIR, "julia", "sys.so")) --startup-file=no --history-file=no
                               --project=$(pkgdir(TraitWorld)) --output-o $exe-o.a --output-incremental=no
                               --strip-ir --strip-metadata --experimental --trim=safe $DRIVER $prog --output-exe true`);
                 stdout = buildlog, stderr = buildlog))
blog = String(take!(buildlog))
@test p.exitcode == 0
if p.exitcode == 0
    cfg = `$J --startup-file=no $(joinpath(Sys.BINDIR, Base.DATAROOTDIR, "julia", "julia-config.jl")) --ldflags --ldlibs`
    run(`cc -o $exe -Wl,--whole-archive $exe-o.a -Wl,--no-whole-archive -lm -L$LIBDIR -L$(joinpath(LIBDIR, "julia"))
         -Wl,-rpath,$LIBDIR -Wl,-rpath,$(joinpath(LIBDIR, "julia")) $(split(readchomp(cfg))) -ljulia-internal`)
    @test readchomp(`$exe`) == "an A a B"
    syms = read(`nm $exe`, String)
    @test !occursin("_declared_result", syms)
else
    println(blog)
end

# (7) an image keeps the entries: a second session reads them, typed, without the declaration running
const ROOT = mktempdir()
const PKGS = joinpath(ROOT, "pkgs"); const DEPOT = joinpath(ROOT, "depot"); mkpath(DEPOT)
const TWU = "7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14"
const DU = "4b1d6f2e-8f3a-4c55-9e61-0d2a7c9b1e81"
mkpath(joinpath(PKGS, "PkgDecl", "src"))
write(joinpath(PKGS, "PkgDecl", "Project.toml"), "name = \"PkgDecl\"\nuuid = \"$DU\"\n[deps]\nTraitWorld = \"$TWU\"\n")
write(joinpath(PKGS, "PkgDecl", "src", "PkgDecl.jl"), """
module PkgDecl
using TraitWorld
@trait Shape begin
    area(s::Shape)::Float64
end
@declare describe(s::Shape)::String
const DECLARED_RAN = Ref(0)
DECLARED_RAN[] += 1
@enforce_fully_typed use(v::Vector{Shape}) = describe(v[1])
end
""")
envdir = joinpath(ROOT, "env"); mkpath(envdir)
using Pkg
Pkg.offline(true)
withenv("JULIA_PKG_PRECOMPILE_AUTO" => "0") do
    Pkg.activate(envdir; io = devnull)
    Pkg.develop([Pkg.PackageSpec(path = pkgdir(TraitWorld)), Pkg.PackageSpec(path = joinpath(PKGS, "PkgDecl"))]; io = devnull)
    Pkg.activate(; io = devnull)
end
function session(code)
    env = copy(ENV)
    env["JULIA_DEPOT_PATH"] = DEPOT * ":" * join(DEPOT_PATH, ":")
    env["JULIA_LOAD_PATH"] = join([envdir; filter(isdir, LOAD_PATH); "@stdlib"], ":")      # (an environment of preferences stays)
    delete!(env, "JULIA_PROJECT")
    out = IOBuffer(); err = IOBuffer()
    ok = success(pipeline(setenv(`$(Base.julia_cmd()) --startup-file=no -e $code`, env); stdout = out, stderr = err))
    return ok, String(take!(out)), String(take!(err))
end
ok, out, err = session("using PkgDecl")
@test ok
ok, out, err = session("""
    using PkgDecl, TraitWorld
    print(Base.isprecompiled(Base.identify_package("PkgDecl")), " ", PkgDecl.DECLARED_RAN[], " ",
          length(declared_signatures(PkgDecl.describe)), " ", Base.return_types(PkgDecl.use, (Vector{PkgDecl.Shape},)))
    """)
@test ok
@test out == "true 1 1 Any[String]"
ok || println(err)

println("n81_declared_signature: OK")
