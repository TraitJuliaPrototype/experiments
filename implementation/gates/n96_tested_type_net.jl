# Gate (traits §14.4; the design of fully typed packages, rule 19, the second net; the review of FT-6c's choices,
# item 4): a type test met in Julia's code at a checked entry's variable is a residual. A package that declares a type
# under the tested type has the entry checked again at that type, which takes the branch the check did not.
# - LTest is plain: `describe(x) = x isa Number ? x + one(x) : x`.
# - PTest (`@warn_not_fully_typed @trait_module`): `pdesc(x::T) where {T}` calls `LTest.describe(x)`. Its check meets the
#   test `isa(Opaque{1}, Number)` in LTest's code, takes the other branch at the stand-in, lists the test ("a type test")
#   and keeps it as a residual in its image. (The call itself is a fault of rule 14, reported in warn mode; the residual
#   does not depend on it. Base's generic code met at a stand-in tests Julia's own kinds of type, which no package
#   declares under, and `Function`: the count is in the ledger's open issue 279.)
# - QTest (plain) declares `struct QN <: Number end`, with no method: its precompile reports (rule 19), naming PTest's
#   `pdesc`, the type and the test; at `QN` the branch calls `+` and `one`, which have no method.
# - QPlain declares a type under no tested type: no report.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n96_tested_type_net.jl
using Test, TraitWorld, Pkg, UUIDs
# (the bounds engine keeps no such residual: it reads both branches of a type test at an open value, or refuses the entry, as `pdesc` here)
if isdefined(TraitWorld, :Bounds) && TraitWorld.Bounds.use_bounds()
    println("n96_tested_type_net: OK (the present check's net alone)")
    exit(0)
end

const ROOT = mktempdir()
const PKGS = joinpath(ROOT, "pkgs"); const DEPOT = joinpath(ROOT, "depot"); mkpath(DEPOT)
const TWU = "7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14"
const U = Dict(n => string(uuid4()) for n in ("LTest", "PTest", "QTest", "QPlain"))
function package(name, deps, src)
    mkpath(joinpath(PKGS, name, "src"))
    d = join(String["$k = \"$(k == "TraitWorld" ? TWU : U[k])\"" for k in deps], "\n")
    write(joinpath(PKGS, name, "Project.toml"), "name = \"$name\"\nuuid = \"$(U[name])\"\n[deps]\n$d\n")
    write(joinpath(PKGS, name, "src", "$name.jl"), src)
end
package("LTest", String[], """
module LTest
describe(x) = x isa Number ? x + one(x) : x
end
""")
package("PTest", ["TraitWorld", "LTest"], """
module PTest
using TraitWorld
@warn_not_fully_typed @trait_module
import LTest
export pdesc
pdesc(x::T) where {T} = (LTest.describe(x); nothing)
end
""")
package("QTest", ["TraitWorld", "PTest"], """
module QTest
using TraitWorld, PTest
struct QN <: Number end
end
""")
package("QPlain", ["TraitWorld", "PTest"], """
module QPlain
using TraitWorld, PTest
struct QS end
end
""")
envdir = joinpath(ROOT, "env"); mkpath(envdir)
Pkg.offline(true)
withenv("JULIA_PKG_PRECOMPILE_AUTO" => "0") do
    Pkg.activate(envdir; io = devnull)
    Pkg.develop([Pkg.PackageSpec(path = pkgdir(TraitWorld));
                 [Pkg.PackageSpec(path = joinpath(PKGS, n)) for n in ("LTest", "PTest", "QTest", "QPlain")]]; io = devnull)
    Pkg.activate(; io = devnull)
end
function run_julia(code; extra = Dict{String,String}())
    env = copy(ENV)
    env["JULIA_DEPOT_PATH"] = DEPOT * ":" * join(DEPOT_PATH, ":")
    env["JULIA_LOAD_PATH"] = join([envdir; filter(isdir, LOAD_PATH); "@stdlib"], ":")      # (an environment of preferences stays)
    delete!(env, "JULIA_PROJECT")
    for (k, v) in extra; env[k] = v; end
    out = IOBuffer()
    ok = success(pipeline(setenv(`$(Base.julia_cmd()) --startup-file=no -e $code`, env); stdout = out, stderr = out))
    return ok, String(take!(out))
end
precompile_of(p) = run_julia("Base.compilecache(Base.identify_package(\"$p\"))")

# (1) PTest: its check lists the test in LTest's code and keeps it as a residual
ok, out = precompile_of("PTest")
println("--- PTest's precompile ---\n", last(out, 1500), "---")
@test ok
@test occursin("a type test, isa(", out) && occursin("Number)", out)
ok, out = run_julia("""
    using PTest
    for x in PTest.__tw_residuals__; println("RESIDUAL ", nameof(x[2]), " ", x[3], " ", x[1].name); end
    """)
println(out)
@test ok
@test occursin("RESIDUAL isa Number pdesc", out)

# (2) QTest: rule 19 reports, naming PTest's pdesc, the type and the test
ok, out = precompile_of("QTest")
println("--- QTest's precompile ---\n", out, "---")
@test ok
@test occursin("the second net (rule 19)", out)
@test occursin("QN <: Number", out) && occursin("pdesc", out) && occursin("a type test", out)
@test occursin("no method", out)

# (3) QPlain: no report
ok, out = precompile_of("QPlain")
ok || println(out)
@test ok
@test !occursin("the second net", out)
println("n96_tested_type_net: OK")
