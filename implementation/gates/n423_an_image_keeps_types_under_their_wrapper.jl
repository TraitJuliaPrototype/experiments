# project: TraitWorld
# Gate (compiler §4.5, §9; E-1023): types whose wrapper's bound a membership met, in package images. TGlue makes TMem.M a member of TMk.Marked; TUse's
# image holds `W{Int,M}`, its joins and code compiled for them. In each order of loading, in strict mode too, where the third package's membership is
# refused at the load and the types are in the image all the same, and after the membership is taken back in the session, `W{Int,M}` is under `W`, and
# the image's code and code compiled in the session say the same.
using TraitWorld
const ROOT = mktempdir()
const PKGS = joinpath(ROOT, "pkgs"); const DEPOT = joinpath(ROOT, "depot"); mkpath(DEPOT)
const TWU = "7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14"
uuidof(name) = name == "TraitWorld" ? TWU : string(Base.UUID((UInt128(Base._crc32c(name)) << 64) | 0x7423))
const DEPS = Dict("TMk" => ["TraitWorld"], "TMem" => String[], "TGlue" => ["TraitWorld", "TMk", "TMem"], "TUse" => ["TraitWorld", "TMk", "TMem", "TGlue"])
const SRC = Dict("TMk" => """
    using TraitWorld
    @trait Marked begin; end
    struct W{P, X<:Marked}; p::P; x::X; end
    struct V{P, X}; p::P; x::X; end
    abstract type AW{X<:Marked} end
    struct C1{X<:Marked} <: AW{X}; x::X; end
    f(::W) = :wrapper; f(::Any) = :any
    h(::AW) = :super; h(::Any) = :any
    v(::V{P,X}) where {P, X<:Marked} = :tighter; v(::Any) = :any
    """, "TMem" => "struct M end\n", "TGlue" => "using TraitWorld, TMk, TMem\n@implement TMk.Marked TMem.M\n", "TUse" => """
    using TraitWorld, TMk, TMem, TGlue
    const w = TMk.W(1, TMem.M()); const wf = TMk.W(1.0, TMem.M()); const c = TMk.C1(TMem.M()); const u = TMk.V(1, TMem.M())
    const J = typejoin(typeof(w), typeof(wf)); const U = Union{typeof(w), TMk.W}; const E = eltype([w, wf])
    struct H; w::Union{typeof(w), TMk.W}; end
    say() = (TMk.f(w), TMk.h(c), w isa TMk.W, H(w).w === w, eltype([w, wf]) === E)
    part(r) = (x = r[]; (TMk.f(x), x isa TMk.W))
    asked() = (TMk.v(u), TMem.M() isa TMk.Marked)
    precompile(say, ()); precompile(part, (Base.RefValue{J},)); precompile(asked, ())
    """)
for (n, body) in SRC
    mkpath(joinpath(PKGS, n, "src"))
    write(joinpath(PKGS, n, "src", n * ".jl"), "module $n\n$body\nend\n")
    write(joinpath(PKGS, n, "Project.toml"), "name = \"$n\"\nuuid = \"$(uuidof(n))\"\n[deps]\n" * join(("$d = \"$(uuidof(d))\"" for d in DEPS[n]), "\n") * "\n")
end
envdir = joinpath(ROOT, "env"); mkpath(envdir)
using Pkg
Pkg.offline(true)
withenv("JULIA_PKG_PRECOMPILE_AUTO" => "0") do
    Pkg.activate(envdir; io = devnull)
    Pkg.develop([Pkg.PackageSpec(path = pkgdir(TraitWorld)); [Pkg.PackageSpec(path = joinpath(PKGS, n)) for n in ("TMk", "TMem", "TGlue", "TUse")]]; io = devnull)
    Pkg.activate(; io = devnull)
end
function session(code)
    env = copy(ENV)
    env["JULIA_DEPOT_PATH"] = DEPOT * ":" * join(DEPOT_PATH, ":")
    env["JULIA_LOAD_PATH"] = join([envdir; filter(isdir, LOAD_PATH); "@stdlib"], ":")
    delete!(env, "JULIA_PROJECT")
    out = IOBuffer(); err = IOBuffer()
    ok = success(pipeline(setenv(`$(Base.julia_cmd()) --startup-file=no -e $code`, env); stdout = out, stderr = err))
    return ok, String(take!(out)), String(take!(err))
end
ok, out, err = session("using TUse"); @assert ok "the images: $err"
const ASK = """
function ask(member)
    WM, WF, CM = typeof(TUse.w), typeof(TUse.wf), typeof(TUse.c); WP = TMk.W{P,TMem.M} where P
    rel = [WM <: TMk.W, CM <: TMk.AW, Base.subtype_declared(WM, TMk.W), Base.subtype_declared(CM, TMk.AW), typejoin(WM, WF) == TUse.J, TUse.J == TUse.E, TUse.U === TMk.W, Union{WM,TMk.W} === TMk.W, fieldtype(TUse.H, 1) === TMk.W,
        typeintersect(Tuple{WM,Any}, Tuple{TMk.W,Int}) === Tuple{WM,Int}, [TUse.w, TUse.wf] isa Vector{TUse.J}]
    all(rel) || error("the relation: ", rel)
    want = (:wrapper, :super, true, true, true)
    (Base.invokelatest(TUse.say), Base.invokelatest(TUse.part, Ref{TUse.J}(TUse.w))) == (want, (:wrapper, true)) || error("the image's code: ", Base.invokelatest(TUse.say), Base.invokelatest(TUse.part, Ref{TUse.J}(TUse.w)))
    s = @eval () -> (TMk.f(TUse.w), TMk.h(TUse.c), TUse.w isa TMk.W)
    Base.invokelatest(s) == (:wrapper, :super, true) || error("compiled here: ", Base.invokelatest(s))
    a = Base.invokelatest(TUse.asked); a == (member ? (:tighter, true) : (:any, false)) || error("what asks the membership: ", a)
end
"""
for (name, load) in ("TUse first" => "using TUse, TraitWorld, TMk, TMem", "TUse last" => "using TMem, TMk, TraitWorld; Base.invokelatest(TMk.f, TMk); using TUse", "the third package before" => "using TGlue, TMk, TMem, TraitWorld; TMk.W(0x1, TMem.M()); using TUse",
                     "a type and a join made before" => "using TMk, TMem, TGlue, TraitWorld; const before = [TMk.W(1, TMem.M()), TMk.W(1.0, TMem.M())]; using TUse; before isa Vector{TUse.J} || error(typeof(before))")
    ok, out, err = session(load * "\n" * ASK * "ask(true); delete_membership(TMk.Marked, TMem.M); ask(false); Core.eval(Main, :(@implement TMk.Marked TMem.M)); ask(true); print(:fine)")
    @assert ok && endswith(out, "fine") "$name: $out $err"
end
ok, out, err = session("using TraitWorld, TMk, TMem\nTraitWorld.strict!(true)\nusing TUse\n" * ASK * "ask(TMem.M <: TMk.Marked); print(TMem.M <: TMk.Marked)")
@assert ok "strict mode: $out $err"
rm(ROOT; recursive = true, force = true)
println("n423_an_image_keeps_types_under_their_wrapper: OK")
