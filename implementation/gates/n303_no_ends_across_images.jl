# Gate (stage ends, E-988, finding 750; compiler §5.5): n302's "no" where the caller, the membership or both are in package images. EndA has the traits, the types and
# callers compiled into its image while `Dose` is no `Cell`; EndU on it more callers; EndL on it says `@implement Cell Dose`. Each order answers as the one
# in which the membership came first; the callers of a type in no set keep their "no".
# On fcec20aeef the orders with the membership last answer MethodError or the fallback.   The full sweep: ../ends/images.sh
# project: TraitWorld
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const PR = dirname(Base.active_project()); const T = mktempdir(); const PK = mktempdir()
const TWU = match(r"uuid\s*=\s*\"([^\"]+)\"", read(joinpath(PR, "Project.toml"), String))[1]
const U = Dict("EndA" => "5b0f1c1e-0000-4000-8000-0000000003a1", "EndU" => "5b0f1c1e-0000-4000-8000-0000000003a2", "EndL" => "5b0f1c1e-0000-4000-8000-0000000003a3")
function pkg(n, deps, src)
    mkpath(joinpath(PK, n, "src")); write(joinpath(PK, n, "src", "$n.jl"), "module $n\nusing TraitWorld\n$src\nend\n")
    write(joinpath(PK, n, "Project.toml"), "name = \"$n\"\nuuid = \"$(U[n])\"\nversion = \"0.1.0\"\n\n[deps]\nTraitWorld = \"$TWU\"\n" * join("$d = \"$(U[d])\"\n" for d in deps))
end
const CALLERS = """
store(c) = (v = Vector{Col}(undef, 1); v[1] = c; length(v))
union_(c) = (v = Vector{Union{Nothing, Col}}(undef, 1); v[1] = c; length(v))
rel(c) = t(Col, c)
relu(c) = t(Union{Nothing, Col}, c)
reld(c) = t(Cell, c[1])
ask(f, c) = try string(f(c)) catch e; e isa MethodError ? "none" : rethrow() end
asks(c) = join([ask(f, c) for f in (store, union_, rel, relu, reld)], " ")
const WHILE = (asks([Dose(1.0)]), asks([Other(1.0)]), asks([1]))
"""
pkg("EndA", [], """
export Cell, Col, Dose, Other, t
@trait Cell
@implement Cell Int
@trait Col{T}
@implement Col{T} Vector{T} where {T <: Cell}
struct Dose; mg::Float64; end
struct Other; mg::Float64; end
t(::Type{T}, ::T) where T = 1
t(@nospecialize(a), @nospecialize(b)) = 0
""" * CALLERS)
pkg("EndU", ["EndA"], "using EndA\n" * CALLERS)
pkg("EndL", ["EndA"], "using EndA\n@implement Cell Dose")
cmd(s) = addenv(`$J --startup-file=no --project=$PR -e $s`, "JULIA_DEPOT_PATH" => join([T; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$PK:@stdlib")
run(pipeline(cmd("using EndA, EndU; using EndL"); stdout = devnull, stderr = devnull))
const NONE = "none none 0 0 0"; const ALL = "1 1 1 1 1"
fails = 0
# order => the steps; every module of callers loaded is asked before the membership and after it
for (what, steps) in ("caller in the image, membership in the session" => ("using EndA, EndU", "@implement Cell Dose"),
                      "caller in the image, membership in an image" => ("using EndA, EndU", "using EndL"),
                      "membership loaded before the callers' image" => ("using EndA", "using EndL; using EndU"),
                      "membership in the session before the callers' image" => ("using EndA", "@implement Cell Dose; using EndU"))
    b = IOBuffer()
    p = run(pipeline(ignorestatus(cmd("""
        using TraitWorld; $(steps[1]); $CALLERS
        out(when) = for m in (isdefined(Main, :EndU) ? (Main, EndA, EndU) : (Main, EndA)); println(when, "|", nameof(m), "|", join([Base.invokelatest(m.asks, c) for c in ([Dose(1.0)], [Other(1.0)], [1])], "|")); end
        out("before"); $(steps[2]); out("after"); println("image|", EndA.WHILE == EndU.WHILE == ("$NONE", "$NONE", "$ALL"))""")); stdout = b, stderr = b)); s = String(take!(b)); ls = split(s, '\n'; keepempty = false)
    good = success(p) && "image|true" in ls && count(startswith("after|"), ls) == 3 &&
        all(l -> !startswith(l, "before|") || endswith(l, "|$NONE|$NONE|$ALL"), ls) && all(l -> !startswith(l, "after|") || endswith(l, "|$ALL|$NONE|$ALL"), ls)
    global fails += !good; println(good ? "PASS " : "FAIL ", what); good || println("    ", replace(first(s, 1500), "\n" => "\n    "))
end
fails == 0 || (println("n303_no_ends_across_images: FAILED: ", fails); exit(1))
println("n303_no_ends_across_images: OK")
