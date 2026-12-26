# project: TraitWorld
# Gate (W-181; traits §12.3, T-112; compiler §9, §10.2): strict mode at an image's load reads a pirate's family
# membership from its method's signature as the declaration named it (`_image_membership`): `Fam{T} where T` in `X`.
# TPir's image declares it; code compiled by facts called `f` at `Fam{Int}`, which the membership would send to
# `f(::X)`: under strict mode the membership is refused at load and the call keeps its method; without strict mode
# the same load declares it.
using TraitWorld
const ROOT = mktempdir()
const PKGS = joinpath(ROOT, "pkgs"); const DEPOT = joinpath(ROOT, "depot"); mkpath(DEPOT)
const TWU = "7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14"
uuidof(name) = name == "TraitWorld" ? TWU : string(Base.UUID((UInt128(Base._crc32c(name)) << 64) | 0x7112))
const DEPS = Dict("TLib" => ["TraitWorld"], "TTy" => String[], "TPir" => ["TraitWorld", "TLib", "TTy"])
const SRC = Dict("TLib" => "using TraitWorld\n@trait X\nf(x) = :any\nf(::X) = :x\n",
                 "TTy" => "struct Fam{T}; v::T; end\n",
                 "TPir" => "using TraitWorld, TLib, TTy\n@implement TLib.X TTy.Fam{T} where {T}\n")
for (n, body) in SRC
    mkpath(joinpath(PKGS, n, "src"))
    write(joinpath(PKGS, n, "src", n * ".jl"), "module $n\n$body\nend\n")
    write(joinpath(PKGS, n, "Project.toml"), "name = \"$n\"\nuuid = \"$(uuidof(n))\"\n[deps]\n" *
          join(("$d = \"$(uuidof(d))\"" for d in DEPS[n]), "\n") * "\n")
end
envdir = joinpath(ROOT, "env"); mkpath(envdir)
using Pkg
Pkg.offline(true)
withenv("JULIA_PKG_PRECOMPILE_AUTO" => "0") do
    Pkg.activate(envdir; io = devnull)
    Pkg.develop([Pkg.PackageSpec(path = pkgdir(TraitWorld)); [Pkg.PackageSpec(path = joinpath(PKGS, n)) for n in ("TTy", "TLib", "TPir")]]; io = devnull)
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
pre = """
using TraitWorld, TLib, TTy
module U
Base.Experimental.@compiler_options facts=true
import TLib, TTy
g(x::TTy.Fam{Int}) = TLib.f(x)
end
@assert U.g(TTy.Fam(1)) === :any
"""
ok, out, err = session(pre * "TraitWorld.strict!(true)\nusing TPir\nprint(Base.invokelatest(U.g, TTy.Fam(1)), ' ', Base.invokelatest(<:, TTy.Fam{Int}, TLib.X))")
@assert ok "strict session: $out $err"
@assert out == "any false" "strict mode: the image's family membership is refused at load: $out"
@assert occursin("refused", err) "the refusal is reported: $err"
ok, out, err = session(pre * "using TPir\nprint(Base.invokelatest(U.g, TTy.Fam(1)), ' ', Base.invokelatest(<:, TTy.Fam{Int}, TLib.X))")
@assert ok && out == "x true" "without strict mode the load declares it: $out $err"
println("n67_strict_image_family: OK")
