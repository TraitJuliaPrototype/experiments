# Gate (W-192 FT-5; the design of fully typed packages, rule 19, the second net; traits §14.4): a package's precompile
# checks, at its own types, the checked packages' code its methods and memberships change.
# - QNet is fully typed (`@enforce_fully_typed @trait_module`): `double(v::Vector{T})` calls Base's `similar(v)`, which
#   Base does not declare: rule 14's residual, listed by QNet's check ("rests on Base's `similar`") and kept in its image.
#   Its trait `Bag{T}` has a method `dup(b::Bag{T})` with the same call.
# - PNet (a plain package) adds `Base.similar(::Vector{Cell})` returning `nothing`, and declares `Sack` a member of
#   `Bag{Cell}`. Its precompile reports, naming QNet's `double` and `dup` and its own method and membership, and
#   precompiles. In a session `check_added_behaviour(PNet)` gives the same findings.
# - PGood adds `similar(::Vector{Cell2})` with the result `double` needs: no report.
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
    w = similar(v)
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
    w = similar(v)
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
Base.similar(v::Vector{Cell}) = nothing          # the result breaks QNet's double and dup at Cell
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
Base.similar(v::Vector{Cell2}) = Vector{Cell2}(undef, length(v))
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
Base.similar(v::Vector{Cell3})::Nothing = nothing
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
    env["JULIA_LOAD_PATH"] = join([envdir, "@stdlib"], ":")
    delete!(env, "JULIA_PROJECT")
    for (k, v) in extra; env[k] = v; end
    out = IOBuffer()
    ok = success(pipeline(setenv(`$(Base.julia_cmd()) --startup-file=no -e $code`, env); stdout = out, stderr = out))
    return ok, String(take!(out))
end
precompile_of(p; extra = Dict{String,String}()) = run_julia("Base.compilecache(Base.identify_package(\"$p\"))"; extra)

precompile_of("QNet"); precompile_of("PNet")
ok, out = run_julia("""
    using TraitWorld, QNet, PNet
    TW = TraitWorld
    println("residual fns: ", collect(keys(TW._RESIDUALS)))
    w = Base.get_world_counter()
    for pm in Base.methods(similar)
        pm.module === PNet || continue
        println("pm ", pm.sig, " own ", TW._names_own_type(pm.sig, PNet))
        for r in TW._RESIDUALS[similar]
            res = ccall(:jl_type_intersection_with_env, Any, (Any, Any), pm.sig, r[3])
            println("  pat ", r[3], " -> ", res, " ks ", TW._pattern_ks(r[3]))
        end
        items = Any[]; TW._residual_items!(items, pm, PNet, w); println("  items ", length(items))
        for it in items; println("  ", it[3].sig); end
    end
    its = Any[]; for pm in Base.methods(similar); pm.module === PNet && TW._residual_items!(its, pm, PNet, w); end
    for it in its
        c = TW._check_methods([it[2]]; root = QNet, css = [it[3]], walk = false, boundary = false, lists = (1, 2))[1]
        println("check ", it[3].sig, ": result ", c.result, " faults ", c.faults, " notes ", c.notes)
    end
    ft = fully_typed(QNet.double, (Vector{PNet.Cell},); package = true)
    println("fully_typed: ", length(ft.nomethods), " ", length(ft.nomethods_reported), " ", length(ft.nomethods_elsewhere), " result ", ft.result)
    for x in ft.nomethods_elsewhere; println("   ", x); end
    println(Base.return_types(QNet.double, (Vector{PNet.Cell},)))
    r = check_added_behaviour(PNet)
    println("found ", length(r))
    for a in r; show(stdout, MIME"text/plain"(), a); println(); end
    """)
println(out)
