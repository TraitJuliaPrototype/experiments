# Gate (W-192 FT-1, rule 15; traits §14, §16; compiler §2.7): a call that no method takes at the types it knows fails
# the check. The verifier lists `Core.throw_methoderror(f, args…)` where no method applies at those types, or the call
# is ambiguous at concrete types, as an error of its own kind, "no method"; `fully_typed` lists it in `nomethods`, and
# the code is not fully typed. Where a method applies at those types the statement is the rest of a split and no fault.
# - refused, with the call named: the review's P3 at `M3` (`describe3` returns a `String`, then `+(::String, ::Float64)`),
#   P5 at the member of two traits (`g5` ambiguous), TraitTables' J (a column of the program's own `Real` with no
#   `Float64` method: `Float64(::Cents)` in `summarize`);
# - fully typed: `findfirst(…) + 1` (a union's rest), an explicit `throw`, the hello program, TraitTables' A (the
#   package's own column types: the rest of a split over the columns).
# One process in W-134's demo environment (w134/env_demo, for TraitTables), its library replaced by this gate's.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n79_no_method_fails.jl
using Test
if get(ENV, "N79_CHILD", "") != "1"
    U = normpath(joinpath(@__DIR__, ".."))
    R = normpath(joinpath(U, "..", ".."))
    lib = dirname(Base.active_project())
    env = mktempdir()
    run(`python3 $(joinpath(U, "w159", "mkenv.py")) $(joinpath(U, "w134", "env_demo")) $env $(joinpath(R, "TraitWorld"))=$lib`)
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
    println(name, ": fully typed ", isfullytyped(r), ", no method ", calls(r.nomethods), ", sites ", calls(r.sites))
    return r
end
nomethod(r, ws...) = !isfullytyped(r) && any(c -> all(w -> occursin(w, c), ws), calls(r.nomethods))

# P3: the owner of a member adds a method of the trait package's exported function at its own type
module P3
using TraitWorld
@trait_module
export X3, val3, describe3, use3
@trait X3 begin
    val3(x::X3)::Float64
end
describe3(x::X3) = val3(x)
use3(x::X3) = describe3(x) + 1.0
end
module P3Prog
using TraitWorld
import ..P3
struct M3; v::Float64; end
P3.val3(m::M3) = m.v
@implement P3.X3 M3
P3.describe3(m::M3) = "m3"
end
r = verdict("P3 use3 at M3", P3.use3, (P3Prog.M3,))
@test nomethod(r, "+", "String")

# P5: two packages each add a method at their own trait to one function; a program's type joins both
module P5A
using TraitWorld
@trait_module
export X5, v5, g5, use5
@trait X5 begin
    v5(x::X5)::Float64
end
g5(x::X5) = v5(x)
use5(x::X5) = g5(x) + 1.0
end
module P5B
using TraitWorld
import ..P5A
@trait_module
export Y5, w5
@trait Y5 begin
    w5(y::Y5)::Float64
end
P5A.g5(y::Y5) = w5(y) * 2
end
module P5Prog
using TraitWorld
import ..P5A, ..P5B
struct M5; v::Float64; end
P5A.v5(m::M5) = m.v
P5B.w5(m::M5) = m.v
@implement P5A.X5 M5
@implement P5B.Y5 M5
end
r = verdict("P5 use5 at M5", P5A.use5, (P5Prog.M5,))
@test nomethod(r, "g5")
@test any(s -> occursin("ambiguous", s.cause[1]), r.nomethods)

# TraitTables: A (its own column types) and J (a column of the program's own Real, no Float64 method)
using TraitTables
using TraitTables.TableCore
base() = (t = TableCore.emptytable(); addcolumn!(t, "x", [0.5, 1.5]); addcolumn!(t, "s", ["a", "b"]); t)
mainA(args::Vector{String}) = (t = base(); length(TraitTables.summary_text(t)))
struct Cents <: Real; c::Int; end
mainJ(args::Vector{String}) = (t = base(); addcolumn!(t, "c", [Cents(1), Cents(2)]); length(TraitTables.summary_text(t)))
r = verdict("TraitTables J", mainJ, (Vector{String},))
@test nomethod(r, "Float64", "Cents")
r = verdict("TraitTables A", mainA, (Vector{String},))
@test isfullytyped(r)

# controls
unionidiom(x::Int) = (i = findfirst(==(x), [1, 2, 3]); i + 1)          # `+(::Nothing, ::Int)`: a union's rest
@test isfullytyped(verdict("findfirst(…) + 1", unionidiom, (Int,)))
raises(x::Int) = x > 0 ? x : throw(ArgumentError("negative"))           # a raise on purpose
@test isfullytyped(verdict("an explicit throw", raises, (Int,)))
hello(args::Vector{String}) = (println(Core.stdout, "n = ", length(args)); 0)
@test isfullytyped(verdict("hello", hello, (Vector{String},)))
# the smallest case: a call no method takes, at concrete types
strerr(x::Int) = x + "a"
@test nomethod(verdict("Int + String", strerr, (Int,)), "+", "String")
println("cases: OK")
