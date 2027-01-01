# project: TraitWorld
# Gate (compiler §7.1; E-1020): whom a declared result binds. KnP declares a trait whose `getindex` gives an `Int`, and says (wrongly) that
# `Vector{Any}` is one. Its own code, and a package's that knows it, gets the error that names the claim. KnQ does not know KnP and reads the
# same vector: its answer is Julia's, in its image's code and in code compiled in the session, in every order of loading. The same between code
# of `Main`, which knows every trait loaded, and a package, which knows none of `Main`'s.
using TraitWorld
fails = 0; ok(c, what) = (c || (global fails += 1; println("WRONG ", what)); c)
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const PR = dirname(Base.active_project()); const DD = mktempdir(); const PK = mktempdir()
const TWU = match(r"uuid\s*=\s*\"([^\"]+)\"", read(joinpath(PR, "Project.toml"), String))[1]
const NS = ["KnP", "KnQ", "KnR"]; const U = Dict(n => "5b0f1c1e-0000-4000-8000-00000000042$i" for (i, n) in enumerate(NS))
function pkg(n, deps, src)
    mkpath(joinpath(PK, n, "src")); write(joinpath(PK, n, "src", "$n.jl"), "module $n\nusing $(join(["TraitWorld"; deps], ", "))\n@trait_module\n$src\nend\n")
    write(joinpath(PK, n, "Project.toml"), "name = \"$n\"\nuuid = \"$(U[n])\"\nversion = \"0.1.0\"\n\n[deps]\nTraitWorld = \"$TWU\"\n" * join("$d = \"$(U[d])\"\n" for d in deps))
end
const READ = "pick(v) = v[1]\npick(v, x) = v[1]\nprecompile(pick, (Vector{Any},))"
pkg("KnP", [], "export Tbl\n@trait Tbl begin\n    Base.getindex(x::Tbl, i::Int)::Int\nend\n@implement Tbl Vector{Any}\n$READ")
pkg("KnQ", [], READ); pkg("KnR", ["KnP"], READ)
const ASK = """
ans(f, xs...) = try; repr(Base.invokelatest(f, xs...)); catch e; string(nameof(typeof(e))); end
L = (n) -> only(m for (k, m) in Base.loaded_modules if k.name == n)
struct New end
using TraitWorld; @trait Own begin; Base.getindex(x::Own, i::Int)::Int; end; @implement Own Vector{Real}
mine(v::Own) = v[1]; isdefined(Main, :KnP) && (yours(v::KnP.Tbl) = v[1])
print("Main ", ans(mine, Real[1.5]), " ", isdefined(Main, :KnP) ? ans(yours, Any["a"]) : "TypeError", " ", ans(L("KnQ").pick, Real[1.5], New()), "; ")
for n in ("KnP", "KnQ", "KnR"); print(n, " ", ans(L(n).pick, Any["a"]), " ", ans(L(n).pick, Any["a"], New()), " ", ans(L(n).pick, Any[1]), "; "); end
"""
cmd(s, fl) = addenv(`$J --startup-file=no $fl --project=$PR -e $s`, "JULIA_DEPOT_PATH" => join([DD; DEPOT_PATH], ":"), "JULIA_LOAD_PATH" => "@:$PK:@stdlib")
for fl in (``, `--compile-by-facts=all`), o in (["KnP", "KnQ", "KnR"], ["KnQ", "KnP", "KnR"], ["KnR", "KnQ"])
    out = read(ignorestatus(cmd(join("using $n; " for n in o) * ASK, fl)), String)
    ok(out == "Main TypeError TypeError 1.5; KnP TypeError TypeError 1; KnQ \"a\" \"a\" 1; KnR TypeError TypeError 1; ", "$(join(o, ", ")) $fl: $out")
end
println(fails == 0 ? "n412_a_result_binds_who_knows_it: OK" : "n412_a_result_binds_who_knows_it: FAILED: $fails"); fails == 0 || exit(1)
