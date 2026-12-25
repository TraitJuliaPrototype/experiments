# genimg.jl <directory> <seed> <lookups> <events>: the random lookups of gen.jl as package images.
#   A   the types, traits, four memberships, the functions and their callers, compiled while A's image is written
#   U   on A: callers of the same functions, compiled while U's image is written
#   L1, L2   on A: the later memberships, half in each
#   V   on A and L1: more callers, compiled with L1's memberships in force
include("gen.jl"); using UUIDs
const D = ARGS[1]; seed, nl, ne = parse.(Int, ARGS[2:4]); rng = Xoshiro(seed); const LIB = ENV["LIB"]
uid(n) = string(uuid5(UUID("5b7f0a52-6a0e-4c39-8a53-1f3d5e2b9c10"), "$seed$n"))
const TWID = match(r"uuid\s*=\s*\"([^\"]+)\"", read(joinpath(LIB, "Project.toml"), String))[1]
nm(n) = "Rd$(seed)$n"
function pkg(n, deps, src)
    mkpath(joinpath(D, nm(n), "src")); write(joinpath(D, nm(n), "src", nm(n) * ".jl"), "module $(nm(n))\nusing TraitWorld\n$src\nend\n")
    write(joinpath(D, nm(n), "Project.toml"), "name = \"$(nm(n))\"\nuuid = \"$(uid(n))\"\nversion = \"0.1.0\"\n\n[deps]\nTraitWorld = \"$TWID\"\n" * join(["$(nm(d)) = \"$(uid(d))\"\n" for d in deps]))
end
ls = [lookup(rng, i) for i in 1:nl]
# two methods of one signature (`W5(x1::T) where {T}` beside the struct's own): a package may not overwrite its own methods,
# so the later one goes
module Scratch end
Core.eval(Scratch, Meta.parseall("using TraitWorld\n" * TYPES))
all_methods() = (s = Method[]; Base.visit(m -> (m isa Method && m.module === Scratch && push!(s, m); true), Core.methodtable); s)
for l in ls
    try Core.eval(Scratch, Meta.parseall(l.pre)) catch; end
    old = Any[m.sig for m in all_methods()]
    filter!(l.methods) do m
        w = Base.get_world_counter(); try Core.eval(Scratch, Meta.parseall(m)) catch; return true end
        new = Any[x.sig for x in Base.invokelatest(all_methods) if x.primary_world > w]; again = any(x -> any(==(x), old), new); append!(old, new); !again
    end
end
tryev(s) = "try; eval(Meta.parseall($(repr(s)))); catch; end"
first4 = shuffle(rng, EVENTS)[1:4]; later = setdiff(shuffle(rng, EVENTS)[1:ne], first4) # (a membership is declared once)
mk(l, c) = "precompile($c$(l.name), (H$(l.name),))"
callers(c) = join([replace(l.caller, "c$(l.name)(" => "$c$(l.name)("; count = 1) * "\n" * mk(l, c) for l in ls], "\n")
names_ = "import $(nm("A")): AD, AP, D1, D2, D3, N1, Ph, Qh, X, Y, Z, X2, P, R1, Bd, Bv, V, " * join(["H$(l.name)" for l in ls], ", ")
pkg("A", String[], TYPES * join([tryev("@implement $e") for e in first4], "\n") * "\n" * join([join([l.pre; [tryev(m) for m in l.methods]], "\n") for l in ls], "\n") * "\n" * callers("a"))
pkg("U", ["A"], "using $(nm("A"))\n$names_\n" * callers("u"))
half = length(later) ÷ 2
pkg("L1", ["A"], "using $(nm("A"))\n$names_\n" * join([tryev("@implement $e") for e in later[1:half]], "\n"))
pkg("L2", ["A"], "using $(nm("A"))\n$names_\n" * join([tryev("@implement $e") for e in later[half+1:end]], "\n"))
pkg("V", ["A", "L1"], "using $(nm("A")), $(nm("L1"))\n$names_\n" * callers("v"))
write(joinpath(D, "lookups-$seed.txt"), join([string(l.name, " at ", l.types, " methods ", l.methods) for l in ls], "\n"))
write(joinpath(D, "events-$seed.txt"), join(["A: " * join(first4, "; "), "L1: " * join(later[1:half], "; "), "L2: " * join(later[half+1:end], "; ")], "\n"))
