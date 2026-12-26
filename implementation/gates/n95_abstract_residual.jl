# Gate (traits §14.3, §14.4; compiler §2.7, §7.6): no method of a function the package does not own is final in its
# check. A call the check resolves at an abstract type that is no set rests on the function's methods there, which
# another package can add to: at a site a build may not close, they change whether the call resolves (past the methods
# inference splits) and its result, which the code after it reads.
# - PAbs is fully typed (`@enforce_fully_typed @trait_module`). `bump(x::Float64)` calls Base's `identity` at an internal
#   place typed `Shape` (a `Ref{Shape}`; an abstract type of its own, no set), then its own internal `width`. `bump2`
#   makes the same call at a value read by a foreign call (`ccall` returning `Any`, asserted `::Shape`), a value no
#   build follows. Its check lists both calls as rule 14's residuals ("rests on Base's `identity`"), with no variable,
#   and keeps them in its image.
# - QAbs (plain) adds six types under `Shape`, each with its `Base.identity`. At `bump2`'s site the call then has more
#   methods than inference splits, so it stays dynamic, which a build refuses: QAbs's precompile reports it (rule 19),
#   naming PAbs's `bump2` and one of its own methods. **At `bump`'s site the report is compiler C-180's interim:** in
#   the intended design the place is closed and the call branches over `Square`, the one type stored there (compiler
#   §7.6), whatever methods QAbs adds; C-180 records that this rule is not built, so the report there is true today.
#   Once C-180 is built, `bump`'s case passes without a report (its assertion below changes), and `bump2`'s keeps the
#   residual's point.
# - QGood adds one `identity(::Circle2)`: the call still resolves; no report.
# - A module in `@warn_not_fully_typed` that calls QGood's undeclared `measure` at a place typed `Shape`: a fault (another
#   package's function at an abstract type), where Base's `identity` there is a residual (with QGood's one method, the
#   call still resolves; with QAbs's six it would stay dynamic, a refusal).
# project: TraitWorld
#     julia --project=<TraitWorld tree> n95_abstract_residual.jl
using Test, TraitWorld, Pkg, UUIDs

const ROOT = mktempdir()
const PKGS = joinpath(ROOT, "pkgs"); const DEPOT = joinpath(ROOT, "depot"); mkpath(DEPOT)
const TWU = "7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14"
const U = Dict(n => string(uuid4()) for n in ("PAbs", "QAbs", "QGood"))
function package(name, deps, src)
    mkpath(joinpath(PKGS, name, "src"))
    d = join(["$k = \"$(k == "TraitWorld" ? TWU : U[k])\"" for k in deps], "\n")
    write(joinpath(PKGS, name, "Project.toml"), "name = \"$name\"\nuuid = \"$(U[name])\"\n[deps]\n$d\n")
    write(joinpath(PKGS, name, "src", "$name.jl"), src)
end
package("PAbs", ["TraitWorld"], """
module PAbs
using TraitWorld
@enforce_fully_typed @trait_module
export bump, bump2
abstract type Shape end
struct Square <: Shape
    s::Float64
end
const LAST = Ref{Shape}(Square(0.0))  # internal: a place typed by the abstract type
width(x::Shape) = 1.0                  # internal, the module's own function
function bump(x::Float64)::Float64
    LAST[] = Square(x)
    return width(identity(LAST[])) + 1.0
end
function bump2(x::Float64)::Float64   # a value no build follows: a foreign call's result
    s = ccall(:jl_get_nth_field_checked, Any, (Any, Csize_t), LAST, 0)::Shape
    return width(identity(s)) + x
end
end
""")
package("QAbs", ["TraitWorld", "PAbs"], """
module QAbs
using TraitWorld, PAbs
for k in 1:6                                  # past the methods inference splits: PAbs's call stays dynamic
    @eval struct \$(Symbol(:C, k)) <: PAbs.Shape end
    @eval Base.identity(c::\$(Symbol(:C, k))) = c
end
end
""")
package("QGood", ["TraitWorld", "PAbs"], """
module QGood
using TraitWorld, PAbs
export measure
struct Circle2 <: PAbs.Shape end
Base.identity(c::Circle2) = c
measure(x::PAbs.Shape) = 1.0
end
""")
envdir = joinpath(ROOT, "env"); mkpath(envdir)
Pkg.offline(true)
withenv("JULIA_PKG_PRECOMPILE_AUTO" => "0") do
    Pkg.activate(envdir; io = devnull)
    Pkg.develop([Pkg.PackageSpec(path = pkgdir(TraitWorld));
                 [Pkg.PackageSpec(path = joinpath(PKGS, n)) for n in ("PAbs", "QAbs", "QGood")]]; io = devnull)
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

# (1) PAbs: its check passes; its residual at the abstract type, with no variable, is kept
ok, out = precompile_of("PAbs")
ok || println(out)
@test ok
ok, out = run_julia("""
    using PAbs
    for x in PAbs.__tw_residuals__; println("RESIDUAL ", nameof(x[2]), " ", x[3], " ", x[4]); end
    """)
println(out)
@test ok
@test count(r"RESIDUAL identity Tuple\{typeof\(identity\), .*Shape\}", out) >= 2

# (2) QAbs: rule 19 reports, naming PAbs's bump and QAbs's method
ok, out = precompile_of("QAbs")
println("--- QAbs's precompile ---\n", out, "---")
@test ok
@test occursin("the second net (rule 19)", out)
@test occursin(r"identity\(::(QAbs\.)?C[1-6]\)", out)
@test occursin("bump2(::Float64)", out)             # a site no build follows: the residual's point
@test occursin("bump(::Float64)", out)              # a closed site: C-180's interim (the header)
@test occursin("abstract type that is no set", out)

# (3) QGood: no report
ok, out = precompile_of("QGood")
ok || println(out)
@test ok
@test !occursin("the second net", out)

# (4) another package's undeclared function at an abstract type: a fault; Base's there: a residual
ok, out = run_julia("""
    using TraitWorld, PAbs, QGood
    Core.eval(Main, :(module M4
        using TraitWorld, PAbs, QGood
        @warn_not_fully_typed @trait_module
        export f4, g4
        const L4 = Ref{PAbs.Shape}(PAbs.Square(0.0))
        f4(x::Float64)::Float64 = measure(L4[])
        g4(x::Float64)::Bool = identity(L4[]) isa PAbs.Square
    end))
    r = check_fully_typed(Main.M4; own = true)
    for c in r.methods, f in c.faults; println("FAULT ", f.what); end
    for c in r.methods, x in c.rests_on; println("RESTS ", x); end
    """)
println(out)
@test ok
@test occursin(r"FAULT .*measure.*abstract type that is no set", out)
@test occursin(r"RESTS .*Base's `identity`", out)
println("n95_abstract_residual: OK")
