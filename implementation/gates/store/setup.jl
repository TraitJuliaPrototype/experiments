# The store's gates (W-178; facts §12, compiler §9): three packages on a fresh depot, and sessions under
# `--compile-by-facts=all` with the store on. StoreA's `total` runs at StoreB's type only in a session, so its
# instance is a root no image holds; StoreC is a stakeholder's change made by a pirate: it wins at `weight(::P)`.
const ROOT = mktempdir()
const PKGS = joinpath(ROOT, "pkgs")
const DEPOT = joinpath(ROOT, "depot")
mkpath(DEPOT)
uuidof(name) = Base.UUID((UInt128(Base._crc32c(name)) << 64) | 0x5e55)
function pkg(name, deps, body)
    mkpath(joinpath(PKGS, name, "src"))
    write(joinpath(PKGS, name, "src", name * ".jl"), "module $name\n$body\nend\n")
    u = uuidof(name)
    write(joinpath(PKGS, name, "Project.toml"), "name = \"$name\"\nuuid = \"$u\"\n" *
        (isempty(deps) ? "" : "[deps]\n" * join(("$d = \"$(uuidof(d))\"" for d in deps), "\n") * "\n"))
end
pkg("StoreA", String[], "weight(x) = 2.0\ntotal(v) = sum(w -> w.a * weight(w), v)\n")
pkg("StoreB", String[], "struct P\n    a::Float64\nend\n")
pkg("StoreC", ["StoreA", "StoreB"], "using StoreA, StoreB\nStoreA.weight(::StoreB.P) = 3.0\n")
pkg("StoreD", ["StoreA", "StoreB"], "using StoreA, StoreB\nf(v) = StoreA.total(v) + 1\n")

# an environment that holds the four packages by path
const ENVDIR = joinpath(ROOT, "env")
mkpath(ENVDIR)
write(joinpath(ENVDIR, "Project.toml"), "[deps]\n" * join(("$n = \"$(uuidof(n))\"" for n in ("StoreA", "StoreB", "StoreC", "StoreD")), "\n") * "\n")
write(joinpath(ENVDIR, "Manifest.toml"), "manifest_format = \"2.0\"\n\n" * join(("""
[[deps.$n]]
$(n in ("StoreC", "StoreD") ? "deps = [\"StoreA\", \"StoreB\"]\n" : "")path = "$(joinpath(PKGS, n))"
uuid = "$(uuidof(n))"
""" for n in ("StoreA", "StoreB", "StoreC", "StoreD")), "\n"))

const JULIA = Base.julia_cmd()
function session(code; store = "1", trace = false)
    env = copy(ENV)
    env["JULIA_DEPOT_PATH"] = DEPOT * ":" * join(DEPOT_PATH[2:end], ":")
    env["JULIA_LOAD_PATH"] = join([ENVDIR, "@stdlib"], ":")
    env["JULIA_SESSION_STORE"] = store
    delete!(env, "JULIA_PROJECT")
    flags = trace ? `--trace-compile=stderr` : ``
    cmd = setenv(`$JULIA --compile-by-facts=all --startup-file=no $flags -e $code`, env)
    out = IOBuffer(); err = IOBuffer()
    ok = success(pipeline(cmd; stdout = out, stderr = err))
    return ok, String(take!(out)), String(take!(err))
end
storedir() = joinpath(DEPOT, "compiled", "v$(VERSION.major).$(VERSION.minor)-facts", "sessionstore")
# wait for the writers a session started (Base.SessionStore.wait, in a process with the store's depot)
waitstore() = session("Base.SessionStore.wait() || error(\"writer still running\")"; store = "0")
writerlog() = (f = joinpath(storedir(), "writer.log"); isfile(f) ? read(f, String) : "")
