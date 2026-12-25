# genimg.jl <directory> <seed> <callers> <events>: a random program of gen.jl as package images.
#   A   the types, traits, methods and memberships, and callers, run while A's image is written (a call run there leaves the member and its instance, as a workload does)
#   U   on A: more callers, run while U's image is written
#   L1, L2   on A: later methods and memberships, half in each (nothing a package cannot do: no method replaced, none deleted)
#   V   on A and L1: callers compiled with L1's in force
include("gen.jl"); using UUIDs
const D = ARGS[1]; seed, nc, ne = parse.(Int, ARGS[2:4]); const g = Gen(Xoshiro(seed + 100000), 0); const LIB = ENV["LIB"]
uid(n) = string(uuid5(UUID("0f3c7a11-52de-4b0c-8f5e-6d1a9b7c4e21"), "$seed$n")); nm(n) = "Re$(seed)$n"
const TWID = match(r"uuid\s*=\s*\"([^\"]+)\"", read(joinpath(LIB, "Project.toml"), String))[1]
function pkg(n, deps, src)
    mkpath(joinpath(D, nm(n), "src")); write(joinpath(D, nm(n), "src", nm(n) * ".jl"), "module $(nm(n))\nusing TraitWorld\n$src\nend\n")
    write(joinpath(D, nm(n), "Project.toml"), "name = \"$(nm(n))\"\nuuid = \"$(uid(n))\"\nversion = \"0.1.0\"\n\n[deps]\nTraitWorld = \"$TWID\"\n" * join(["$(nm(d)) = \"$(uid(d))\"\n" for d in deps]))
end
tryev(s) = "try; eval(Meta.parseall($(repr(s)))); catch; end"
include("draws.jl"); (; ms, mems, later, cs) = draw(g, nc, ne)
callers(p, l) = join([define(c, "$p$i") for (i, c) in enumerate(l)], "\n") * "\n" * join(["try; c$p$i(); catch; end" for i in shuffle(g.rng, 1:length(l))], "\n")
imp = "import $(nm("A")): $EXPORTS"; half = length(later) ÷ 2
pkg("A", String[], BASE * join([tryev(m) for m in ms], "\n") * "\n" * join([tryev("@implement $m") for m in mems], "\n") * "\n" * callers("a", cs[1]))
pkg("U", ["A"], "using $(nm("A"))\n$imp\n" * callers("u", cs[2]))
pkg("L1", ["A"], "using $(nm("A"))\n$imp\n" * join([tryev(s) for s in later[1:half]], "\n"))
pkg("L2", ["A"], "using $(nm("A"))\n$imp\n" * join([tryev(s) for s in later[half+1:end]], "\n"))
pkg("V", ["A", "L1"], "using $(nm("A")), $(nm("L1"))\n$imp\n" * callers("v", cs[3]))
write(joinpath(D, "events-$seed.txt"), "L1: " * join(later[1:half], "; ") * "\nL2: " * join(later[half+1:end], "; ") * "\n")
