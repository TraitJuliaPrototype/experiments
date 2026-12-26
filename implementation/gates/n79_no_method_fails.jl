# Gate (W-192 FT-1 and FT-1b, rule 15; traits §14, §16; compiler §2.7): a call that no method takes at the types it
# knows is a fault where its owner can act. The verifier lists `Core.throw_methoderror(f, args…)` where no method
# applies at those types, or the call is ambiguous at concrete types, as a "no method"; where a method applies at those
# types the statement is the rest of a split and no fault. Who answers for it is the owner of its frame: the method of
# its innermost inlining scope, that method's mode first, then its module's; else the program's own code (the entry
# method's module and its submodules, which a check asks to be fully typed). Lifting: a statement is also the first
# owned frame's on its chain whose call there can only raise because of it, named at that frame's line.
# - refused (`nomethods`, not fully typed): the review's P3 (`describe3` returns a `String`, then
#   `+(::String, ::Float64)`) and P5 (`g5` ambiguous at the member of two traits) in a module in
#   `@enforce_fully_typed`, called by a program in another module; the program's own `Int + String`; lifting:
#   `push!(::Vector{Int}, ::String)`, `s.count = "a"` and a call of P3's `use3` (which can only raise) in the program's
#   code, each at the program's line, though the failing call is Base's or P3's;
# - reported (`nomethods_reported`, fully typed): the same code in a module in `@warn_not_fully_typed`;
# - counted (`nomethods_elsewhere`, fully typed): the same code in a plain module, and, without the bounds engine, TraitTables' J (a column of the
#   program's own `Real` that Julia's `hash` does not take; the program, which owns `Cents`, is among the call's owners);
# - fully typed, no "no method": `findfirst(…) + 1` (a union's rest), an explicit `throw`, the hello program,
#   TraitTables' A.
# One process in W-134's demo environment (w134/env_demo, for TraitTables), its library replaced by this gate's.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n79_no_method_fails.jl
using Test
if get(ENV, "N79_CHILD", "") != "1"
    U = normpath(joinpath(@__DIR__, ".."))
    WS = normpath(joinpath(U, "..", ".."))   # where the environment's relative paths lead from here
    R = normpath(get(ENV, "TW_ROOT", WS))    # the workspace: TW_ROOT (tools/oracles/oracles.sh sets it), else from this path
    lib = dirname(Base.active_project())
    env = mktempdir()
    run(`python3 $(joinpath(U, "w159", "mkenv.py")) $(joinpath(U, "w134", "env_demo")) $env $WS=$R $(joinpath(WS, "TraitWorld"))=$lib`)
    ok = success(pipeline(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$env $(@__FILE__)`, "N79_CHILD" => "1");
                          stdout = stdout, stderr = stderr))
    @test ok
    ok && println("n79_no_method_fails: OK")
    exit(ok ? 0 : 1)
end

using TraitWorld
calls(xs) = [s.call for s in xs]
function verdict(name, f, argtypes)
    r = fully_typed(f, argtypes)
    println(name, ": fully typed ", isfullytyped(r), ", refused ", calls(r.nomethods), ", reported ",
            calls(r.nomethods_reported), ", counted ", nomethod_counts(r), ", sites ", calls(r.sites))
    return r
end
has(xs, ws...) = any(c -> all(w -> occursin(w, c), ws), calls(xs))
refused(r, ws...) = !isfullytyped(r) && has(r.nomethods, ws...)
reported(r, ws...) = isfullytyped(r) && isempty(r.nomethods) && has(r.nomethods_reported, ws...)
counted(r, ws...) = isfullytyped(r) && isempty(r.nomethods) && isempty(r.nomethods_reported) && has(r.nomethods_elsewhere, ws...)

# P3 and P5, each in three modes: E in `@enforce_fully_typed`, W in `@warn_not_fully_typed`, P plain. `use3` can only
# raise at a member whose `describe3` returns a `String`; `maybe3` raises in one branch only. P5's `g5` is ambiguous at
# a member of both traits.
for (sfx, mode) in (("E", "@enforce_fully_typed @trait_module"), ("W", "@warn_not_fully_typed @trait_module"),
                    ("P", "@trait_module"))
    srcs = split("""
    module P3$sfx
    using TraitWorld
    $mode
    export X3, val3, describe3, use3, maybe3
    @trait X3 begin
        val3(x::X3)::Float64
    end
    describe3(x::X3) = val3(x)
    use3(x::X3) = describe3(x) + 1.0
    maybe3(x::X3, k::Int) = k > 0 ? describe3(x) + 1.0 : val3(x)
    end
    ;;
    module P5A$sfx
    using TraitWorld
    $mode
    export X5, v5, g5, use5, maybe5
    @trait X5 begin
        v5(x::X5)::Float64
    end
    g5(x::X5) = v5(x)
    use5(x::X5) = g5(x) + 1.0
    maybe5(x::X5, k::Int) = k > 0 ? g5(x) + 1.0 : v5(x)
    end
    ;;
    module P5B$sfx
    using TraitWorld
    import ..P5A$sfx
    @trait_module
    export Y5, w5
    @trait Y5 begin
        w5(y::Y5)::Float64
    end
    P5A$sfx.g5(y::Y5) = w5(y) * 2
    end
    """, ";;\n")
    # (FT-4: a module in `@enforce_fully_typed` whose package check finds a fault is refused at its end, here by rule 5;
    # its methods stay in this session, where a program's check attributes its "no method"s)
    for src in srcs
        try
            include_string(Main, src)
        catch e
            while e isa LoadError; e = e.error; end
            e isa TraitWorld.PackageCheckError || rethrow()
            println("refused at its end (FT-4): ", e.report.mod)
        end
    end
end

# the program: its own module, whose types join the packages' traits (P3's owner of a member adds a method of the
# package's exported function at its own type)
module Prog
using TraitWorld
import ..P3E, ..P3W, ..P3P, ..P5AE, ..P5AW, ..P5AP, ..P5BE, ..P5BW, ..P5BP
struct M3; v::Float64; end
P3E.val3(m::M3) = m.v
P3W.val3(m::M3) = m.v
P3P.val3(m::M3) = m.v
@implement P3E.X3 M3
@implement P3W.X3 M3
@implement P3P.X3 M3
P3E.describe3(m::M3) = "m3"
P3W.describe3(m::M3) = "m3"
P3P.describe3(m::M3) = "m3"
struct M5; v::Float64; end
P5AE.v5(m::M5) = m.v
P5AW.v5(m::M5) = m.v
P5AP.v5(m::M5) = m.v
P5BE.w5(m::M5) = m.v
P5BW.w5(m::M5) = m.v
P5BP.w5(m::M5) = m.v
@implement P5AE.X5 M5
@implement P5AW.X5 M5
@implement P5AP.X5 M5
@implement P5BE.Y5 M5
@implement P5BW.Y5 M5
@implement P5BP.Y5 M5
m3(::Val{:E}, m::M3, k::Int) = P3E.maybe3(m, k)
m3(::Val{:W}, m::M3, k::Int) = P3W.maybe3(m, k)
m3(::Val{:P}, m::M3, k::Int) = P3P.maybe3(m, k)
m5(::Val{:E}, m::M5, k::Int) = P5AE.maybe5(m, k)
m5(::Val{:W}, m::M5, k::Int) = P5AW.maybe5(m, k)
m5(::Val{:P}, m::M5, k::Int) = P5AP.maybe5(m, k)
# lifting: calls in the program's own code that can only raise, because of a "no method" in Base's or P3's code
mutable struct Counter; count::Int; end
liftuse3(m::M3) = P3P.use3(m) * 2.0
pushwrong(v::Vector{Int}) = (push!(v, "a"); length(v))
setwrong(s::Counter) = (s.count = "a"; s.count)
end

for (sfx, check) in (("E", refused), ("W", reported), ("P", counted))
    local r = verdict("P3 maybe3 at M3, mode $sfx", Prog.m3, (Val{Symbol(sfx)}, Prog.M3, Int))
    @test check(r, "+", "String")
    r = verdict("P5 maybe5 at M5, mode $sfx", Prog.m5, (Val{Symbol(sfx)}, Prog.M5, Int))
    @test check(r, "g5")
    xs = sfx == "E" ? r.nomethods : sfx == "W" ? r.nomethods_reported : r.nomethods_elsewhere
    @test any(s -> occursin("ambiguous", s.cause[1]), xs)
    @test all(s -> s.owner === getfield(Main, Symbol("P5A", sfx)), xs)
end
# the counted ones are counted per owner, and the report prints the count, not the list
r = fully_typed(Prog.m3, (Val{:P}, Prog.M3, Int))
@test nomethod_counts(r) == [P3P => 1]
@test occursin("counted", sprint(show, MIME"text/plain"(), r)) && !occursin("String", sprint(show, MIME"text/plain"(), r))

# lifting: each refused at the program's line, naming the program's call; the failing call below it is the cause
line(f, tt) = only(methods(f, tt)).line
for (f, tt, w) in ((Prog.liftuse3, (Prog.M3,), "use3"), (Prog.pushwrong, (Vector{Int},), "push!"),
                   (Prog.setwrong, (Prog.Counter,), "setproperty!"))
    local r = verdict("lifting: $f", f, tt)
    @test refused(r, w)
    @test any(s -> occursin(w, s.call) && s.line == line(f, tt) && s.owner === Prog, r.nomethods)
end
# a call that can only raise is refused in a branch the data may never take: the call is what can only raise
pushmaybe(v::Vector{Int}, k::Int) = k > 0 ? (push!(v, "a"); 0) : length(v)
r = verdict("push! in one branch", pushmaybe, (Vector{Int}, Int))
@test refused(r, "push!") && any(s -> s.line == line(pushmaybe, (Vector{Int}, Int)), r.nomethods)
# the same failing call below a call that also returns is Base's, counted: `push!` at a union, read as written (one
# call, whatever arms a split makes of it)
pushany(v::Vector{Int}, x::Union{Int,String}) = (push!(v, x); length(v))
r = verdict("push! at a union", pushany, (Vector{Int}, Union{Int,String}))
@test counted(r, "convert")
@test nomethod_counts(r) == [Base => 1]

# TraitTables: A (its own column types) and J (a column of the program's own Real, no member of `Floatable`: the table counts its
# distinct values, and Julia's `hash` of a `Real` needs a `decompose`)
using TraitTables
using TraitTables.TableCore
base() = (t = TableCore.emptytable(); addcolumn!(t, "x", [0.5, 1.5]); addcolumn!(t, "s", ["a", "b"]); t)
mainA(args::Vector{String}) = (t = base(); length(TraitTables.summary_text(t)))
struct Cents <: Real; c::Int; end
mainJ(args::Vector{String}) = (t = base(); addcolumn!(t, "c", [Cents(1), Cents(2)]); length(TraitTables.summary_text(t)))
r = verdict("TraitTables J", mainJ, (Vector{String},))
# (TableCore is in `@enforce_fully_typed` by the bounds engine, `check = bounds`: with the engine its `push!(seen, x)` can only raise at a `Cents`, and is
# refused at its line; without the engine it is in no mode, and the call is counted as Base's. Finding 1027: two runners with two checkouts of TraitTables)
if Base.Compiler.method_fully_typed(first(methods(TableCore.othersummary))) == 2
    @test refused(r, "push!", "Cents") && any(s -> s.owner === TableCore && Main in s.stakeholders, r.nomethods)
else
    @test counted(r, "decompose", "Cents") && any(s -> occursin("Cents", s.call) && Main in s.stakeholders, r.nomethods_elsewhere)
end
r = verdict("TraitTables A", mainA, (Vector{String},))
@test isfullytyped(r)

# controls
unionidiom(x::Int) = (i = findfirst(==(x), [1, 2, 3]); i + 1)          # `+(::Nothing, ::Int)`: a union's rest
@test isfullytyped(verdict("findfirst(…) + 1", unionidiom, (Int,)))
raises(x::Int) = x > 0 ? x : throw(ArgumentError("negative"))           # a raise on purpose
@test isfullytyped(verdict("an explicit throw", raises, (Int,)))
hello(args::Vector{String}) = (println(Core.stdout, "n = ", length(args)); 0)
@test isfullytyped(verdict("hello", hello, (Vector{String},)))
# the smallest case: a call no method takes, at concrete types, in the program's own code
strerr(x::Int) = x + "a"
@test refused(verdict("Int + String", strerr, (Int,)), "+", "String")
println("cases: OK")
