# Gate (W-192 FT-5; the design of fully typed packages, rule 19, the second net; traits §14.4): a package's precompile
# checks, at its own types, the checked packages' code its methods and memberships change.
# - QNet is fully typed (`@enforce_fully_typed @trait_module`): `double(v::Vector{T})` calls Base's `reverse!(v)`, which
#   Base does not declare: rule 14's residual, listed by QNet's check ("rests on Base's `reverse!`") and kept in its image.
#   Its trait `Bag{T}` has a method `dup(b::Bag{T})` with the same call.
# - PNet (a plain package) adds `Base.reverse!(::Vector{Cell})` returning `nothing`, and declares `Sack` a member of
#   `Bag{Cell}`. Its precompile reports, naming QNet's `double` and `dup` and its own method and membership, and
#   precompiles. In a session `check_added_behaviour(PNet)` gives the same findings.
# - PGood adds `reverse!(::Vector{Cell2})` with the result `double` needs: no report.
# - PStrict, in `@enforce_fully_typed @trait_module`, adds the breaking method: its precompile fails
#   (`AddedBehaviourError`).
# - The control: with `JULIA_TW_SECOND_NET=0`, PNet precompiles with no report.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n93_added_behaviour_checked.jl
using Test, TraitWorld, Pkg, UUIDs

const ROOT = mktempdir()
const PKGS = joinpath(ROOT, "pkgs"); const DEPOT = joinpath(ROOT, "depot"); mkpath(DEPOT)
const TWU = "7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14"
const U = Dict(n => string(uuid4()) for n in ("QNet", "PNet", "PGood", "PStrict"))
function package(name, deps, src)
    mkpath(joinpath(PKGS, name, "src"))
    d = join(["$k = \"$(k == "TraitWorld" ? TWU : U[k])\"" for k in deps], "\n")
    write(joinpath(PKGS, name, "Project.toml"), "name = \"$name\"\nuuid = \"$(U[name])\"\n[deps]\n$d\n")
    write(joinpath(PKGS, name, "src", "$name.jl"), src)
end
package("QNet", ["TraitWorld"], """
module QNet
using TraitWorld
@enforce_fully_typed @trait_module
export double, Bag, items, dup
function double(v::Vector{T})::Vector{T} where {T}
    w = reverse!(v)
    for i in eachindex(v)
        w[i] = v[i]
    end
    return w
end
@trait Bag{T} begin
    items(b::Bag{T})::Vector{T}
end
function dup(b::Bag{T})::Vector{T} where {T}
    v = items(b)
    w = reverse!(v)
    copyto!(w, v)
    return w
end
end
""")
package("PNet", ["TraitWorld", "QNet"], """
module PNet
using TraitWorld, QNet
export Cell, Sack
struct Cell
    x::Int
end
Base.reverse!(v::Vector{Cell}) = nothing          # the result breaks QNet's double and dup at Cell
struct Sack
    v::Vector{Cell}
end
@implement Bag{Cell} Sack begin
    items(b) = b.v
end
end
""")
package("PGood", ["TraitWorld", "QNet"], """
module PGood
using TraitWorld, QNet
struct Cell2
    x::Int
end
Base.reverse!(v::Vector{Cell2}) = Vector{Cell2}(undef, length(v))
end
""")
package("PStrict", ["TraitWorld", "QNet"], """
module PStrict
using TraitWorld, QNet
@enforce_fully_typed @trait_module
export Cell3
struct Cell3
    x::Int
end
Base.reverse!(v::Vector{Cell3})::Nothing = nothing
end
""")
envdir = joinpath(ROOT, "env"); mkpath(envdir)
Pkg.offline(true)
withenv("JULIA_PKG_PRECOMPILE_AUTO" => "0") do
    Pkg.activate(envdir; io = devnull)
    Pkg.develop([Pkg.PackageSpec(path = pkgdir(TraitWorld));
                 [Pkg.PackageSpec(path = joinpath(PKGS, n)) for n in ("QNet", "PNet", "PGood", "PStrict")]]; io = devnull)
    Pkg.activate(; io = devnull)
end
# a precompile, or a session, in a process of its own: (success, its output)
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
precompile_of(p; extra = Dict{String,String}()) = run_julia("Base.compilecache(Base.identify_package(\"$p\"))"; extra)

# (1) QNet: its check passes; its image keeps the residuals
ok, out = precompile_of("QNet")
@test ok
ok || println(out)
ok, out = run_julia("using QNet; r = QNet.__tw_residuals__; println(length(r), \" \", join(sort(unique(string(nameof(x[2])) for x in r)), \",\"))")
@test ok
println("QNet's residuals: ", strip(out))
@test occursin("reverse!", out)

# (2) PNet: its precompile reports, naming QNet's entries and its own method and membership
ok, out = precompile_of("PNet")
println("--- PNet's precompile ---\n", out, "---")
@test ok
@test occursin("the second net (rule 19)", out)
@test occursin("reverse!(::Vector{Cell})", out)                 # P's method
@test occursin("double", out)                                   # Q's entry
@test occursin("dup", out)
@test occursin("@implement QNet.Bag", out) || occursin("@implement Bag", out)   # P's membership
@test occursin("has no method", out) || occursin("no method", out)

# (3) the same findings in a session
ok, out = run_julia("""
    using TraitWorld, QNet, PNet
    r = check_added_behaviour(PNet)
    println(length(r), " ", join(sort(unique(string(a.entry.name) for a in r)), ","))
    """)
println("in a session: ", strip(out))
@test ok
@test occursin("double", out)

# (4) PGood: no report
ok, out = precompile_of("PGood")
@test ok
@test !occursin("the second net", out)
ok || println(out)

# (5) PStrict, in enforce mode: refused
ok, out = precompile_of("PStrict")
@test !ok
@test occursin("AddedBehaviourError", out)
@test occursin("double", out)

# (6) the control: the second net off
ok, out = precompile_of("PNet"; extra = Dict("JULIA_TW_SECOND_NET" => "0"))
@test ok
@test !occursin("the second net", out)

println("n93_added_behaviour_checked: OK")
