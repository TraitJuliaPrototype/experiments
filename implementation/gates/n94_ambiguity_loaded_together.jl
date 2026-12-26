# Gate (W-192 FT-5; the design of fully typed packages, rule 17, with rule 3; traits §14.4): an ambiguity between two
# packages' memberships or methods is reported when they are loaded together, to the one who loads them; nothing is
# refused.
# - The review's P5 across two packages: PA owns `g5`; PB puts `PA.g5(::Y5)` at its trait and declares
#   `Vector{Float64}` a member of `Y5`; PC does the same with `Z5`. Neither knows the other. `using PB, PC`: the report at
#   the second load names both methods and the member (the runtime's report at the membership's activation); each loads.
# - Methods: PD, in `@warn_not_fully_typed @trait_module`, adds `PA.k5(::BT, ::Any)`; PE, a plain package, adds
#   `PA.k5(::Any, ::CU)`. `using PD, PE`: the library's report at the second load (rule 17), naming both methods.
# - Controls: `using PB` alone, and `using PE` alone, report nothing; the program that defines `PA.g5(::Vector{Float64})`
#   resolves P5's case and loads with no report of it.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n94_ambiguity_loaded_together.jl
using Test, TraitWorld, Pkg, UUIDs

const ROOT = mktempdir()
const PKGS = joinpath(ROOT, "pkgs"); const DEPOT = joinpath(ROOT, "depot"); mkpath(DEPOT)
const TWU = "7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14"
const NAMES = ("PA", "PB", "PC", "PD", "PE")
const U = Dict(n => string(uuid4()) for n in NAMES)
function package(name, deps, src)
    mkpath(joinpath(PKGS, name, "src"))
    d = join(["$k = \"$(k == "TraitWorld" ? TWU : U[k])\"" for k in deps], "\n")
    write(joinpath(PKGS, name, "Project.toml"), "name = \"$name\"\nuuid = \"$(U[name])\"\n[deps]\n$d\n")
    write(joinpath(PKGS, name, "src", "$name.jl"), src)
end
package("PA", ["TraitWorld"], "module PA\nfunction g5 end\nfunction k5 end\nend\n")
package("PB", ["TraitWorld", "PA"], """
module PB
using TraitWorld, PA
@trait Y5 begin
    w5(y::Y5)::Float64
end
PA.g5(y::Y5) = w5(y) * 2
@implement Y5 Vector{Float64} begin
    w5(y) = sum(y)
end
end
""")
package("PC", ["TraitWorld", "PA"], """
module PC
using TraitWorld, PA
@trait Z5 begin
    v5(z::Z5)::Float64
end
PA.g5(z::Z5) = v5(z) + 1.0
@implement Z5 Vector{Float64} begin
    v5(z) = first(z)
end
end
""")
package("PD", ["TraitWorld", "PA"], """
module PD
using TraitWorld, PA
@warn_not_fully_typed @trait_module
struct BT
    x::Int
end
PA.k5(b::BT, y)::Int = b.x
end
""")
package("PE", ["TraitWorld", "PA"], """
module PE
using PA
struct CU
    x::Int
end
PA.k5(y, c::CU) = c.x
end
""")
envdir = joinpath(ROOT, "env"); mkpath(envdir)
Pkg.offline(true)
withenv("JULIA_PKG_PRECOMPILE_AUTO" => "0") do
    Pkg.activate(envdir; io = devnull)
    Pkg.develop([Pkg.PackageSpec(path = pkgdir(TraitWorld)); [Pkg.PackageSpec(path = joinpath(PKGS, n)) for n in NAMES]]; io = devnull)
    Pkg.activate(; io = devnull)
end
function session(code)
    env = copy(ENV)
    env["JULIA_DEPOT_PATH"] = DEPOT * ":" * join(DEPOT_PATH, ":")
    env["JULIA_LOAD_PATH"] = join([envdir; filter(isdir, LOAD_PATH); "@stdlib"], ":")      # (an environment of preferences stays)
    delete!(env, "JULIA_PROJECT")
    out = IOBuffer()
    ok = success(pipeline(setenv(`$(Base.julia_cmd()) --startup-file=no -e $code`, env); stdout = out, stderr = out))
    return ok, String(take!(out))
end
# precompile each alone first, so that a report below is the load's, not a precompile's
for n in NAMES
    ok, out = session("Base.compilecache(Base.identify_package(\"$n\"))")
    ok || println(out)
    @test ok
end

# (1) P5 across two packages: the report at the second load
ok, out = session("using TraitWorld, PB; println(\"--- second ---\"); using PC; println(\"loaded\")")
println("--- using PB, PC ---\n", out, "---")
@test ok
second = split(out, "--- second ---")[end]
@test occursin("ambiguous", second)
@test occursin("Y5", second) && occursin("Z5", second)
@test occursin("Vector{Float64}", second) || occursin("Array{Float64, 1}", second)
@test !occursin("ambiguous", split(out, "--- second ---")[1])

# (2) methods of two packages: the report at the second load (rule 17)
ok, out = session("using TraitWorld, PD; println(\"--- second ---\"); using PE")
println("--- using PD, PE ---\n", out, "---")
@test ok
second = split(out, "--- second ---")[end]
@test occursin("rule 17", second)
@test occursin("k5(::BT, ::Any)", second) && occursin("k5(::Any, ::CU)", second)

# (3) controls: one package alone; the program resolves P5's case by defining the method at the member
ok, out = session("using TraitWorld, PB; using PE")
@test ok
@test !occursin("ambiguous", out)
ok, out = session("using TraitWorld, PA, PB, PC; PA.g5(v::Vector{Float64}) = 0.0; println(PA.g5([1.0]))")
@test ok
@test occursin("0.0", out)

println("n94_ambiguity_loaded_together: OK")
