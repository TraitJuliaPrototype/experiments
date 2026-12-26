# project: TraitWorld
# Gate (C-38; compiler §7.2): a set's candidates are ordered by their declarers' packages, by name, and within a
# package in the order of declaration, so no load order changes them. In a session: two memberships of one module
# keep their order of declaration, and the membership's method shows the declaration's file and line. Across images:
# two packages, `CB` and `CA`, each declare a member of `CX`'s set; loaded in either order, `CA`'s member comes first.
using TraitWorld
const CORE_CANDS(X) = collect(Any, ccall(:jl_candidates_of, Any, (Any,), X))

module M
using TraitWorld
@trait X
struct A end
struct B end
end
include_string(M, "\n"^29 * "@implement X B\n", "order.jl")
include_string(M, "\n"^9 * "@implement X A\n", "order.jl")
@assert CORE_CANDS(M.X) == Any[M.B, M.A] "one module's members in their order of declaration: $(CORE_CANDS(M.X))"
m = only(methods(Core.implements, Tuple{Type{M.X}, Type{M.A}}))
@assert endswith(String(m.file), "order.jl") && m.line == 10 "the membership's method shows its declaration: $(m.file):$(m.line)"

const ROOT = mktempdir()
const PKGS = joinpath(ROOT, "pkgs"); const DEPOT = joinpath(ROOT, "depot"); mkpath(DEPOT)
const TWU = "7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14"
uuidof(name) = name == "TraitWorld" ? TWU : string(Base.UUID((UInt128(Base._crc32c(name)) << 64) | 0x7113))
const DEPS = Dict("CX" => ["TraitWorld"], "CA" => ["TraitWorld", "CX"], "CB" => ["TraitWorld", "CX"])
const SRC = Dict("CX" => "using TraitWorld\n@trait X\nstruct SA end\nstruct SB end\n",
                 "CA" => "using TraitWorld, CX\n@implement CX.X CX.SA\n",
                 "CB" => "using TraitWorld, CX\n@implement CX.X CX.SB\n")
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
    Pkg.develop([Pkg.PackageSpec(path = pkgdir(TraitWorld)); [Pkg.PackageSpec(path = joinpath(PKGS, n)) for n in ("CX", "CA", "CB")]]; io = devnull)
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
show_cands = "print(join(string.(ccall(:jl_candidates_of, Any, (Any,), CX.X)), ' '))"
ok, out1, err = session("using CX, CA, CB\n" * show_cands)
@assert ok "CA, then CB: $out1 $err"
ok, out2, err = session("using CX, CB, CA\n" * show_cands)
@assert ok "CB, then CA: $out2 $err"
@assert out1 == out2 == "CX.SA CX.SB" "the candidates do not follow the load order: $out1 | $out2"
rm(ROOT; recursive = true, force = true)
println("n68_candidate_order: OK")
